import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'spotter_provider.g.dart';

@riverpod
Stream<Map<String, dynamic>?> partnerStatus(PartnerStatusRef ref) async* {
  yield null;
}

@riverpod
Future<String?> myPartnerId(MyPartnerIdRef ref) async {
  return null;
}
