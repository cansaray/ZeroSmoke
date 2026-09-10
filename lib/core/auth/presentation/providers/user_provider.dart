import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/user_model.dart';
import '../../../database/isar_service.dart';
import '../../../database/sync_service.dart';

final StateNotifierProvider<UserNotifier, UserModel?> userNotifierProvider = StateNotifierProvider<UserNotifier, UserModel?>((StateNotifierProviderRef<UserNotifier, UserModel?> ref) {
  return UserNotifier(ref);
});

class UserNotifier extends StateNotifier<UserModel?> {
  final Ref ref;

  UserNotifier(this.ref) : super(null) {
    _loadUser();
  }

  Future<void> _loadUser() async {
    final IsarService isar = ref.read(isarServiceProvider);
    state = await isar.getUser();
  }

  Future<void> updateStreak(int days, {int? totalVolumeDays}) async {
    if (state == null) return;
    state = state!.copyWith(
      streakDays: days,
      totalVolumeDays: totalVolumeDays ?? state!.totalVolumeDays,
      lastModified: DateTime.now(),
    );
    _save();
  }

  Future<void> setPremium(bool value) async {
    if (state == null) return;
    state = state!.copyWith(
      isPremium: value,
      lastModified: DateTime.now(),
    );
    _save();
  }

  void _save() async {
    if (state == null) return;
    final IsarService isar = ref.read(isarServiceProvider);
    await isar.saveUser(state!);
    unawaited(ref.read(syncServiceProvider).syncAll());
  }
}
