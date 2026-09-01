import 'package:firebase_auth/firebase_auth.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../data/spotter_service.dart';

part 'spotter_provider.g.dart';

@riverpod
Stream<Map<String, dynamic>?> partnerStatus(PartnerStatusRef ref) async* {
  final User? user = ref.watch(currentUserProvider);
  if (user == null) {
    yield null;
    return;
  }

  final SpotterService spotterService = ref.watch(spotterServiceProvider);
  
  // First get the partner ID from user doc (could be cached or watched)
  final String? partnerId = await spotterService.getPartnerId(user.uid);
  
  if (partnerId != null) {
    yield* spotterService.watchPartnerStatus(partnerId);
  } else {
    yield null;
  }
}

@riverpod
Future<String?> myPartnerId(MyPartnerIdRef ref) async {
  final User? user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(spotterServiceProvider).getPartnerId(user.uid);
}
