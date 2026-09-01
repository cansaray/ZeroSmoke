import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/services/certificate_service.dart';

part 'certificate_provider.g.dart';

@riverpod
class CertificateNotifier extends _$CertificateNotifier {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> generate({
    required String userName,
    required DateTime startDate,
    required int daysReached,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => CertificateService.generateMasteryCertificate(
      userName: userName,
      startDate: startDate,
      daysReached: daysReached,
    ));
  }
}
