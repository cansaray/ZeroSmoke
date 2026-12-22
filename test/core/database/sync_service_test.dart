import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/auth/domain/models/user_model.dart';
import 'package:zero_smoke/core/database/firestore_service.dart';
import 'package:zero_smoke/core/database/isar_service.dart';
import 'package:zero_smoke/core/database/sync_service.dart';
import 'package:zero_smoke/core/settings/domain/models/settings_model.dart';
import 'package:zero_smoke/features/dashboard/domain/models/user_stats.dart';

class _FakeIsarService extends IsarService {
  SettingsModel? settings;
  UserModel? user;
  UserStats? stats;

  @override
  Future<SettingsModel?> getSettings() async => settings;

  @override
  Future<void> saveSettings(SettingsModel s) async => settings = s;

  @override
  Future<UserModel?> getUser() async => user;

  @override
  Future<void> saveUser(UserModel u) async => user = u;

  @override
  Future<UserStats?> getUserStats() async => stats;

  @override
  Future<void> saveUserStats(UserStats s) async => stats = s;
}

class _FakeFirestoreService implements FirestoreService {
  SettingsModel? settings;
  UserModel? user;
  UserStats? stats;
  bool throwOnSettings = false;

  @override
  Future<SettingsModel?> getSettingsModel(String uid) async {
    if (throwOnSettings) throw Exception('Network error');
    return settings;
  }

  @override
  Future<void> saveSettingsModel(String uid, SettingsModel s) async => settings = s;

  @override
  Future<UserModel?> getUserModel(String uid) async => user;

  @override
  Future<void> saveUserModel(String uid, UserModel u) async => user = u;

  @override
  Future<UserStats?> getUserStats(String uid) async => stats;

  @override
  Future<void> saveUserStats(String uid, UserStats s) async => stats = s;

  @override
  Future<void> uploadData(String uid, String collection, Map<String, dynamic> data) async {}
}

void main() {
  group('SyncService conflict resolvers', () {
    test('resolveByTimestamp picks newer timestamp', () {
      final DateTime older = DateTime(2026);
      final DateTime newer = DateTime(2026, 2);

      expect(SyncService.resolveByTimestamp(newer, older), SyncResolution.uploadLocal);
      expect(SyncService.resolveByTimestamp(older, newer), SyncResolution.downloadRemote);
      expect(SyncService.resolveByTimestamp(newer, newer), SyncResolution.inSync);
    });

    test('resolveUserStatsConflict favors higher cumulative volume and streak', () {
      final UserStats local = UserStats()
        ..quitDate = DateTime(2026)
        ..dailyConsumption = 20
        ..packetCost = 100
        ..cigarettesInPacket = 20
        ..yearsSmoked = 5
        ..totalVolumeSeconds = 86400
        ..longestStreakDays = 10;

      final UserStats remote = UserStats()
        ..quitDate = DateTime(2026)
        ..dailyConsumption = 20
        ..packetCost = 100
        ..cigarettesInPacket = 20
        ..yearsSmoked = 5
        ..totalVolumeSeconds = 172800
        ..longestStreakDays = 10;

      expect(SyncService.resolveUserStatsConflict(local, remote), SyncResolution.downloadRemote);
      expect(SyncService.resolveUserStatsConflict(remote, local), SyncResolution.uploadLocal);
    });
  });

  group('SyncService.syncForUser', () {
    test('syncs settings, user, and user stats bidirectionally', () async {
      final _FakeIsarService fakeIsar = _FakeIsarService()
        ..settings = SettingsModel(languageCode: 'tr', lastModified: DateTime(2026, 5))
        ..stats = (UserStats()
          ..quitDate = DateTime(2026)
          ..dailyConsumption = 20
          ..packetCost = 130
          ..cigarettesInPacket = 20
          ..yearsSmoked = 5
          ..totalVolumeSeconds = 50000);

      final _FakeFirestoreService fakeFirestore = _FakeFirestoreService()
        ..settings = SettingsModel(lastModified: DateTime(2026, 3))
        ..user = UserModel(uid: 'u1', isPremium: true, lastModified: DateTime(2026, 4));

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          isarServiceProvider.overrideWithValue(fakeIsar),
          firestoreServiceProvider.overrideWithValue(fakeFirestore),
        ],
      );
      addTearDown(container.dispose);

      await container.read(syncServiceProvider).syncForUser('u1');

      expect(fakeFirestore.settings?.languageCode, 'tr');
      expect(fakeIsar.user?.isPremium, isTrue);
      expect(fakeFirestore.stats?.totalVolumeSeconds, 50000);
      expect(fakeFirestore.stats?.uid, 'u1');
    });

    test('isolates failures so user and stats still sync if settings fails', () async {
      final _FakeIsarService fakeIsar = _FakeIsarService();
      final _FakeFirestoreService fakeFirestore = _FakeFirestoreService()
        ..throwOnSettings = true
        ..stats = (UserStats()
          ..quitDate = DateTime(2026)
          ..dailyConsumption = 10
          ..packetCost = 100
          ..cigarettesInPacket = 20
          ..yearsSmoked = 2
          ..totalVolumeSeconds = 9999);

      final ProviderContainer container = ProviderContainer(
        overrides: <Override>[
          isarServiceProvider.overrideWithValue(fakeIsar),
          firestoreServiceProvider.overrideWithValue(fakeFirestore),
        ],
      );
      addTearDown(container.dispose);

      await container.read(syncServiceProvider).syncForUser('u2');

      expect(fakeIsar.stats?.totalVolumeSeconds, 9999);
      expect(fakeIsar.user?.uid, 'u2');
    });
  });
}
