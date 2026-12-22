import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/settings/domain/models/settings_model.dart';
import '../../features/dashboard/domain/models/user_stats.dart';
import '../auth/data/auth_service.dart';
import '../auth/domain/models/user_model.dart';
import 'firestore_service.dart';
import 'isar_service.dart';

enum SyncResolution {
  uploadLocal,
  downloadRemote,
  inSync,
}

final Provider<SyncService> syncServiceProvider = Provider<SyncService>((Ref ref) => SyncService(ref));

class SyncService {
  final Ref ref;

  SyncService(this.ref);

  /// Pure timestamp-based conflict resolver for last-write-wins sync.
  static SyncResolution resolveByTimestamp(DateTime? localModified, DateTime? remoteModified) {
    final DateTime localMod = localModified ?? DateTime(2000);
    final DateTime remoteMod = remoteModified ?? DateTime(2000);

    if (localMod.isAfter(remoteMod)) return SyncResolution.uploadLocal;
    if (remoteMod.isAfter(localMod)) return SyncResolution.downloadRemote;
    return SyncResolution.inSync;
  }

  /// Resolves conflicts between local and remote [UserStats] by favoring higher
  /// cumulative progress (volume seconds / longest streak) when both exist.
  static SyncResolution resolveUserStatsConflict(UserStats local, UserStats remote) {
    if (local.totalVolumeSeconds != remote.totalVolumeSeconds) {
      return local.totalVolumeSeconds > remote.totalVolumeSeconds
          ? SyncResolution.uploadLocal
          : SyncResolution.downloadRemote;
    }
    if (local.longestStreakDays != remote.longestStreakDays) {
      return local.longestStreakDays > remote.longestStreakDays
          ? SyncResolution.uploadLocal
          : SyncResolution.downloadRemote;
    }
    if (local.quitDate != remote.quitDate) {
      return local.quitDate.isAfter(remote.quitDate)
          ? SyncResolution.uploadLocal
          : SyncResolution.downloadRemote;
    }
    return SyncResolution.inSync;
  }

  Future<void> syncAll() async {
    final AuthService auth = ref.read(authServiceProvider);
    final User? user = auth.currentUser;
    if (user == null) return;

    await syncForUser(user.uid);
  }

  Future<void> syncForUser(String uid) async {
    final IsarService isar = ref.read(isarServiceProvider);
    final FirestoreService firestore = ref.read(firestoreServiceProvider);

    await _runIsolated('settings', () => _syncSettings(uid, isar, firestore));
    await _runIsolated('user', () => _syncUser(uid, isar, firestore));
    await _runIsolated('user_stats', () => _syncUserStats(uid, isar, firestore));
  }

  Future<void> _runIsolated(String label, Future<void> Function() task) async {
    try {
      await task();
    } catch (e, stack) {
      debugPrint('SyncService [$label] error: $e');
      if (kDebugMode) {
        debugPrint(stack.toString());
      }
    }
  }

  Future<void> _syncSettings(String uid, IsarService isar, FirestoreService firestore) async {
    final SettingsModel? localSettings = await isar.getSettings();
    final SettingsModel? remoteSettings = await firestore.getSettingsModel(uid);

    if (localSettings == null && remoteSettings != null) {
      await isar.saveSettings(remoteSettings);
    } else if (localSettings != null && remoteSettings == null) {
      await firestore.saveSettingsModel(uid, localSettings);
    } else if (localSettings != null && remoteSettings != null) {
      final SyncResolution resolution =
          resolveByTimestamp(localSettings.lastModified, remoteSettings.lastModified);
      if (resolution == SyncResolution.uploadLocal) {
        await firestore.saveSettingsModel(uid, localSettings);
      } else if (resolution == SyncResolution.downloadRemote) {
        await isar.saveSettings(remoteSettings);
      }
    }
  }

  Future<void> _syncUser(String uid, IsarService isar, FirestoreService firestore) async {
    final UserModel? localUser = await isar.getUser();
    final UserModel? remoteUser = await firestore.getUserModel(uid);

    if (localUser == null && remoteUser != null) {
      await isar.saveUser(remoteUser);
    } else if (localUser != null && remoteUser == null) {
      localUser.uid = uid;
      await firestore.saveUserModel(uid, localUser);
    } else if (localUser != null && remoteUser != null) {
      final SyncResolution resolution = resolveByTimestamp(localUser.lastModified, remoteUser.lastModified);
      if (resolution == SyncResolution.uploadLocal) {
        localUser.uid = uid;
        await firestore.saveUserModel(uid, localUser);
      } else if (resolution == SyncResolution.downloadRemote) {
        await isar.saveUser(remoteUser);
      }
    } else if (localUser == null && remoteUser == null) {
      final UserModel newUser = UserModel(uid: uid, lastModified: DateTime.now());
      await isar.saveUser(newUser);
      await firestore.saveUserModel(uid, newUser);
    }
  }

  Future<void> _syncUserStats(String uid, IsarService isar, FirestoreService firestore) async {
    final UserStats? localStats = await isar.getUserStats();
    final UserStats? remoteStats = await firestore.getUserStats(uid);

    if (localStats == null && remoteStats != null) {
      await isar.saveUserStats(remoteStats);
    } else if (localStats != null && remoteStats == null) {
      localStats.uid = uid;
      await firestore.saveUserStats(uid, localStats);
    } else if (localStats != null && remoteStats != null) {
      final SyncResolution resolution = resolveUserStatsConflict(localStats, remoteStats);
      if (resolution == SyncResolution.uploadLocal) {
        localStats.uid = uid;
        await firestore.saveUserStats(uid, localStats);
      } else if (resolution == SyncResolution.downloadRemote) {
        await isar.saveUserStats(remoteStats);
      }
    }
  }
}
