import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/services/app_update_service.dart';

void main() {
  group('AppUpdateService.isNewerVersion', () {
    test('detects newer patch, minor, and major tags', () {
      expect(AppUpdateService.isNewerVersion('v2027.1.2', localTag: 'v2027.1.1'), isTrue);
      expect(AppUpdateService.isNewerVersion('v2027.2.0', localTag: 'v2027.1.9'), isTrue);
      expect(AppUpdateService.isNewerVersion('v2028.0.0', localTag: 'v2027.9.9'), isTrue);
    });

    test('returns false for identical or older tags', () {
      expect(AppUpdateService.isNewerVersion('v2027.1.1', localTag: 'v2027.1.1'), isFalse);
      expect(AppUpdateService.isNewerVersion('v2027.1.0', localTag: 'v2027.1.1'), isFalse);
      expect(AppUpdateService.isNewerVersion('v2026.9.9', localTag: 'v2027.1.1'), isFalse);
    });
  });
}
