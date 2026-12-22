import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_smoke/core/theme/smoke_free_color_engine.dart';

void main() {
  group('SmokeFreeColorEngine', () {
    test('returns progressive stage colors for key quit durations', () {
      expect(SmokeFreeColorEngine.getColorForDuration(const Duration(minutes: 5)), const Color(0xFFEF4444));
      expect(SmokeFreeColorEngine.getColorForDuration(const Duration(minutes: 30)), const Color(0xFFF97316));
      expect(SmokeFreeColorEngine.getColorForDuration(const Duration(days: 1, hours: 2)), const Color(0xFF10B981));
      expect(SmokeFreeColorEngine.getColorForDuration(const Duration(days: 7)), const Color(0xFF38BDF8));
      expect(SmokeFreeColorEngine.getColorForDuration(const Duration(days: 30)), const Color(0xFF8B5CF6));
    });

    test('getColorFromQuitDate falls back to early stage red for null or future dates', () {
      expect(SmokeFreeColorEngine.getColorFromQuitDate(null), const Color(0xFFEF4444));
      expect(
        SmokeFreeColorEngine.getColorFromQuitDate(DateTime.now().add(const Duration(days: 1))),
        const Color(0xFFEF4444),
      );
    });

    test('contrastOn picks dark ink on light accents and white on dark accents', () {
      expect(SmokeFreeColorEngine.contrastOn(const Color(0xFF38BDF8)), const Color(0xFF0A1428));
      expect(SmokeFreeColorEngine.contrastOn(const Color(0xFFEAB308)), const Color(0xFF0A1428));
      expect(SmokeFreeColorEngine.contrastOn(const Color(0xFF6366F1)), Colors.white);
      expect(SmokeFreeColorEngine.contrastOn(const Color(0xFF8B5CF6)), Colors.white);
    });

    test('getStageLabel returns localized stage names', () {
      expect(SmokeFreeColorEngine.getStageLabel(const Duration(minutes: 5)), 'İlk Kıvılcım');
      expect(SmokeFreeColorEngine.getStageLabel(const Duration(minutes: 5), isTurkish: false), 'First Spark');
      expect(SmokeFreeColorEngine.getStageLabel(const Duration(days: 40)), 'Özgür Yaşam');
    });
  });
}
