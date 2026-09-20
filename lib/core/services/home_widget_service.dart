import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'preferences_service.dart';

@pragma('vm:entry-point')
Future<void> backgroundCallback(Uri? uri) async {
  if (uri?.host == 'add_water' || uri?.path.contains('add_water') == true) {
    try {
      final double currentWater = await HomeWidget.getWidgetData<double>('water_liters') ?? 0.0;
      final double targetWater = await HomeWidget.getWidgetData<double>('target_liters') ?? 3.0;
      final double newWater = (currentWater + 0.25).clamp(0.0, targetWater);

      final String waterLevel = 'Su: ${newWater.toStringAsFixed(1)} / ${targetWater.toStringAsFixed(1)} L';

      await HomeWidget.saveWidgetData<double>('water_liters', newWater);
      await HomeWidget.saveWidgetData<String>('water_level', waterLevel);
      await HomeWidget.updateWidget(
        name: HomeWidgetService.androidWidgetName,
        androidName: HomeWidgetService.androidWidgetName,
      );
    } catch (e) {
      debugPrint('HomeWidget background water update error: $e');
    }
  }
}

class HomeWidgetService {
  static const String androidWidgetName = 'ZeroSmokeWidgetProvider';

  static void initialize() {
    try {
      HomeWidget.registerBackgroundCallback(backgroundCallback);
    } catch (_) {}
  }

  /// Updates the Android Home & Lock Screen tactical widget if enabled.
  static Future<void> updateWidgetIfEnabled({
    required WidgetRef ref,
    required int days,
    required int hours,
    required double waterLiters,
    required double targetLiters,
    required PreferencesService prefService,
  }) async {
    if (!prefService.liveWidgetsEnabled) return;

    try {
      final String smokeTime = days > 0 ? "$days Gün $hours Saat" : "$hours Saat";
      final String waterLevel = "Su: ${waterLiters.toStringAsFixed(1)} / ${targetLiters.toStringAsFixed(1)} L";

      await HomeWidget.saveWidgetData<String>('smoke_time', smokeTime);
      await HomeWidget.saveWidgetData<String>('water_level', waterLevel);
      await HomeWidget.saveWidgetData<double>('water_liters', waterLiters);
      await HomeWidget.saveWidgetData<double>('target_liters', targetLiters);

      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
      );
    } catch (e) {
      debugPrint('HomeWidget update error: $e');
    }
  }
}
