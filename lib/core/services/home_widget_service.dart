import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'preferences_service.dart';

class HomeWidgetService {
  static const String androidWidgetName = 'ZeroSmokeWidgetProvider';

  static void initialize() {
    // Background callbacks removed as water tracking was removed
  }

  /// Updates the Android Home & Lock Screen tactical widget if enabled.
  static Future<void> updateWidgetIfEnabled({
    required WidgetRef ref,
    required int days,
    required int hours,
    required PreferencesService prefService,
  }) async {
    if (kIsWeb || !prefService.liveWidgetsEnabled) return;

    try {
      final String smokeTime = days > 0 ? "$days Gün $hours Saat" : "$hours Saat";

      await HomeWidget.saveWidgetData<String>('smoke_time', smokeTime);

      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
      );
    } catch (e) {
      debugPrint('HomeWidget update error: $e');
    }
  }
}
