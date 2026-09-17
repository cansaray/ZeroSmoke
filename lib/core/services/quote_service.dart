import 'dart:convert';
import 'dart:math';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quote.dart';
import 'remote_config_service.dart';

final Provider<QuoteService> quoteServiceProvider = Provider<QuoteService>((ProviderRef<QuoteService> ref) {
  final RemoteConfigService remoteConfig = ref.watch(remoteConfigServiceProvider);
  return QuoteService(remoteConfig);
});

class QuoteService {
  final RemoteConfigService _remoteConfigService;
  List<Quote>? _cachedQuotes;

  QuoteService(this._remoteConfigService);

  /// Loads quotes from Remote Config or fallback to JSON asset.
  Future<List<Quote>> _getQuotes() async {
    if (_cachedQuotes != null) return _cachedQuotes!;

    // 1. Try Remote Config first
    final List<Quote> remoteQuotes = _remoteConfigService.getRemoteQuotes();
    if (remoteQuotes.isNotEmpty) {
      _cachedQuotes = remoteQuotes;
      return _cachedQuotes!;
    }

    // 2. Fallback to local assets
    try {
      final String jsonString = await rootBundle.loadString('assets/tactical_quotes.json');
      final dynamic decoded = json.decode(jsonString);
      if (decoded is List) {
        _cachedQuotes = decoded.map((item) => Quote.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        _cachedQuotes = <Quote>[];
      }
      return _cachedQuotes!;
    } catch (e) {
      // debugPrint('Error loading local quotes: $e');
      return <Quote>[];
    }
  }

  /// Fetches a random quote.
  Future<Quote?> getRandomQuote({bool isCrisis = false}) async {
    final List<Quote> quotes = await _getQuotes();
    if (quotes.isEmpty) return null;

    List<Quote> targetQuotes = quotes;
    if (isCrisis) {
      // Elite Macro Cycle: Force Discipline category during crisis days
      targetQuotes = quotes.where((Quote q) => q.category.toLowerCase() == 'discipline').toList();
      // Fallback if no discipline quotes found
      if (targetQuotes.isEmpty) targetQuotes = quotes;
    }

    final Random random = Random();
    return targetQuotes[random.nextInt(targetQuotes.length)];
  }

  /// Fetches a random quote filtered by category.
  Future<Quote?> getRandomQuoteByCategory(String category) async {
    final List<Quote> quotes = await _getQuotes();
    final List<Quote> filteredQuotes = quotes.where((Quote q) => q.category.toLowerCase() == category.toLowerCase()).toList();

    if (filteredQuotes.isEmpty) return null;

    final Random random = Random();
    return filteredQuotes[random.nextInt(filteredQuotes.length)];
  }

  /// Fetches all unique categories available in the quotes.
  Future<List<String>> getCategories() async {
    final List<Quote> quotes = await _getQuotes();
    return quotes.map((Quote q) => q.category).toSet().toList();
  }

  /// Fetches multiple random quotes, optionally filtered by categories.
  Future<List<Quote>> getRandomQuotes({int count = 1, List<String>? categories}) async {
    final List<Quote> quotes = await _getQuotes();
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
