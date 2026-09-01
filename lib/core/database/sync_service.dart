import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zero_smoke/core/settings/domain/models/settings_model.dart';
import 'package:zero_smoke/features/dashboard/domain/models/tree_model.dart';
import '../auth/data/auth_service.dart';
import 'firestore_service.dart';
import 'isar_service.dart';
import '../auth/domain/models/user_model.dart';

final Provider<SyncService> syncServiceProvider = Provider<SyncService>((ProviderRef<SyncService> ref) => SyncService(ref));

class SyncService {
  final Ref ref;

  SyncService(this.ref);

  Future<void> syncAll() async {
    final AuthService auth = ref.read(authServiceProvider);
    final User? user = auth.currentUser;
    if (user == null) return;

    final String uid = user.uid;
    final IsarService isar = ref.read(isarServiceProvider);
    final FirestoreService firestore = ref.read(firestoreServiceProvider);

    await _syncTree(uid, isar, firestore);
    await _syncSettings(uid, isar, firestore);
    await _syncUser(uid, isar, firestore);
  }

  Future<void> _syncTree(String uid, IsarService isar, FirestoreService firestore) async {
    final TreeModel? localTree = await isar.getTreeState();
    final TreeModel? remoteTree = await firestore.getTreeModel(uid);

    if (localTree == null && remoteTree != null) {
      await isar.saveTreeState(remoteTree);
    } else if (localTree != null && remoteTree == null) {
      await firestore.saveTreeModel(uid, localTree);
    } else if (localTree != null && remoteTree != null) {
      final DateTime localMod = localTree.lastModified ?? DateTime(2000);
      final DateTime remoteMod = remoteTree.lastModified ?? DateTime(2000);

      if (localMod.isAfter(remoteMod)) {
        await firestore.saveTreeModel(uid, localTree);
      } else if (remoteMod.isAfter(localMod)) {
        await isar.saveTreeState(remoteTree);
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
      final DateTime localMod = localSettings.lastModified ?? DateTime(2000);
      final DateTime remoteMod = remoteSettings.lastModified ?? DateTime(2000);

      if (localMod.isAfter(remoteMod)) {
        await firestore.saveSettingsModel(uid, localSettings);
      } else if (remoteMod.isAfter(localMod)) {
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
      localUser.uid = uid; // Ensure UID is set
      await firestore.saveUserModel(uid, localUser);
    } else if (localUser != null && remoteUser != null) {
      final DateTime localMod = localUser.lastModified ?? DateTime(2000);
      final DateTime remoteMod = remoteUser.lastModified ?? DateTime(2000);

      if (localMod.isAfter(remoteMod)) {
        await firestore.saveUserModel(uid, localUser);
      } else if (remoteMod.isAfter(localMod)) {
        await isar.saveUser(remoteUser);
      }
    } else if (localUser == null && remoteUser == null) {
      // Initialize if both are empty
      final UserModel newUser = UserModel(uid: uid, lastModified: DateTime.now());
      await isar.saveUser(newUser);
      await firestore.saveUserModel(uid, newUser);
    }
  }
}
