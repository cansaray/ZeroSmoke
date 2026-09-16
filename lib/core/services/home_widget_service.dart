import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:home_widget/home_widget.dart';
import 'preferences_service.dart';
import 'quote_service.dart';

class HomeWidgetService {
  static const String androidWidgetName = 'ZeroSmokeWidgetProvider';

  /// Updates the Android Home & Lock Screen widget if 'live_widgets_enabled' preference is active.
  static Future<void> updateWidgetIfEnabled({
    required WidgetRef ref,
    required int days,
    required PreferencesService prefService,
  }) async {
    if (!prefService.liveWidgetsEnabled) return;

    try {
      final QuoteService quoteService = ref.read(quoteServiceProvider);
      final quote = await quoteService.getRandomQuote();

      final String streakText = "$days GÜN";
      final String quoteText = quote?.text ?? "Dumanı geride bırak, özgürlüğünü keşfet.";
      final String quoteAuthor = quote?.author ?? "ZeroSmoke";

      await HomeWidget.saveWidgetData<String>('streak_text', streakText);
      await HomeWidget.saveWidgetData<String>('quote_text', quoteText);
      await HomeWidget.saveWidgetData<String>('quote_author', quoteAuthor);

      await HomeWidget.updateWidget(
        name: androidWidgetName,
        androidName: androidWidgetName,
      );
    } catch (_) {}
  }
}
