import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../localization/locale_provider.dart';
import '../models/quote.dart';
import 'remote_config_service.dart';

final Provider<QuoteService> quoteServiceProvider = Provider<QuoteService>((ProviderRef<QuoteService> ref) {
  final RemoteConfigService remoteConfig = ref.watch(remoteConfigServiceProvider);
  final String activeLanguageCode = ref.watch(localeProvider).languageCode;
  return QuoteService(remoteConfig, activeLanguageCode);
});

class QuoteService {
  final RemoteConfigService _remoteConfigService;
  final String activeLanguageCode;

  // Multi-language in-memory quote cache
  final Map<String, List<Quote>> _cachedQuotesMap = <String, List<Quote>>{};

  // Filter out removed quote IDs as an additional safety guard
  static const Set<int> _removedQuoteIds = <int>{
    9, 14, 18, 23, 25, 30, 33, 36, 43, 44, 48, 68, 73, 78, 82, 83, 98, 105, 109,
    118, 124, 130, 145, 146, 150, 151, 164, 165, 166, 172, 175, 177, 178, 192, 193,
    194, 195, 196, 197, 226, 228, 234, 257, 263
  };

  QuoteService(this._remoteConfigService, [this.activeLanguageCode = 'tr']);

  /// Loads quotes for a specific language or active locale from Remote Config / JSON asset.
  Future<List<Quote>> getQuotes({String? langCode}) async {
    final String targetLang = (langCode ?? activeLanguageCode).toLowerCase();

    if (_cachedQuotesMap.containsKey(targetLang)) {
      return _cachedQuotesMap[targetLang]!;
    }

    // 1. Check Remote Config first
    final List<Quote> remoteQuotes = _remoteConfigService.getRemoteQuotes();
    if (remoteQuotes.isNotEmpty) {
      final List<Quote> filteredRemote = remoteQuotes
          .where((Quote q) => !_removedQuoteIds.contains(q.id))
          .toList();
      _cachedQuotesMap[targetLang] = filteredRemote;
      return filteredRemote;
    }

    // 2. Load localized JSON asset with fallback logic
    List<Quote> quotes = await _loadQuotesFromAsset('assets/tactical_quotes_$targetLang.json');
    if (quotes.isEmpty) {
      // Fallback to default asset
      quotes = await _loadQuotesFromAsset('assets/tactical_quotes.json');
    }

    // Apply safety filter for removed IDs
    final List<Quote> cleanQuotes = quotes
        .where((Quote q) => !_removedQuoteIds.contains(q.id))
        .toList();

    _cachedQuotesMap[targetLang] = cleanQuotes;
    return cleanQuotes;
  }

  Future<List<Quote>> _loadQuotesFromAsset(String assetPath) async {
    try {
      final String jsonString = await rootBundle.loadString(assetPath);
      final dynamic decoded = json.decode(jsonString);
      if (decoded is List) {
        return decoded
            .map((dynamic item) => Quote.fromJson(item as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // Asset not found or decode error, return empty list
    }
    return <Quote>[];
  }

  /// Fetches a random quote for current or specified locale.
  Future<Quote?> getRandomQuote({String? langCode, bool isCrisis = false}) async {
    final List<Quote> quotes = await getQuotes(langCode: langCode);
    if (quotes.isEmpty) return null;

    List<Quote> targetQuotes = quotes;
    if (isCrisis) {
      targetQuotes = quotes
          .where((Quote q) => q.category.toLowerCase() == 'discipline')
          .toList();
      if (targetQuotes.isEmpty) targetQuotes = quotes;
    }

    final Random random = Random();
    return targetQuotes[random.nextInt(targetQuotes.length)];
  }

  /// Fetches a random quote filtered by category and language.
  Future<Quote?> getRandomQuoteByCategory(String category, {String? langCode}) async {
    final List<Quote> quotes = await getQuotes(langCode: langCode);
    final List<Quote> filteredQuotes = quotes
        .where((Quote q) => q.category.toLowerCase() == category.toLowerCase())
        .toList();

    if (filteredQuotes.isEmpty) return null;

    final Random random = Random();
    return filteredQuotes[random.nextInt(filteredQuotes.length)];
  }

  /// Fetches all unique categories available in the quotes.
  Future<List<String>> getCategories({String? langCode}) async {
    final List<Quote> quotes = await getQuotes(langCode: langCode);
    return quotes.map((Quote q) => q.category).toSet().toList();
  }

  /// Fetches multiple random quotes, optionally filtered by categories.
  Future<List<Quote>> getRandomQuotes({
    int count = 1,
    List<String>? categories,
    String? langCode,
  }) async {
    final List<Quote> quotes = await getQuotes(langCode: langCode);
    List<Quote> sourceQuotes = quotes;

    if (categories != null && categories.isNotEmpty) {
      final Set<String> lowerCategories = categories.map((String c) => c.toLowerCase()).toSet();
      sourceQuotes = quotes.where((Quote q) => lowerCategories.contains(q.category.toLowerCase())).toList();
    }

    if (sourceQuotes.isEmpty) return <Quote>[];

    final Random random = Random();
    final int resultCount = min(count, sourceQuotes.length);
    final List<Quote> selectedQuotes = <Quote>[];
    final List<Quote> availableQuotes = List<Quote>.from(sourceQuotes);

    for (int i = 0; i < resultCount; i++) {
      final int index = random.nextInt(availableQuotes.length);
      selectedQuotes.add(availableQuotes.removeAt(index));
    }

    return selectedQuotes;
  }
}
