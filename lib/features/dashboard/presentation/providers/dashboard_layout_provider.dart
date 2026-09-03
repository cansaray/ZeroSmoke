import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashboardLayoutState {
  final bool showFinancialSummary;
  final bool showCigarettesSummary;
  final bool showNextMilestone;
  final bool showDreamChest;
  final bool showQuickRelief;
  final bool showWillpowerTracker;
  final List<String> cardOrder;

  static const List<String> defaultCardOrder = [
    'motivation',
    'willpower',
    'ticker',
    'financial',
    'cigarettes',
    'milestone',
    'relief',
    'dream_chest',
  ];

  const DashboardLayoutState({
    this.showFinancialSummary = true,
    this.showCigarettesSummary = true,
    this.showNextMilestone = true,
    this.showDreamChest = true,
    this.showQuickRelief = true,
    this.showWillpowerTracker = true,
    this.cardOrder = defaultCardOrder,
  });

  DashboardLayoutState copyWith({
    bool? showFinancialSummary,
    bool? showCigarettesSummary,
    bool? showNextMilestone,
    bool? showDreamChest,
    bool? showQuickRelief,
    bool? showWillpowerTracker,
    List<String>? cardOrder,
  }) {
    return DashboardLayoutState(
      showFinancialSummary: showFinancialSummary ?? this.showFinancialSummary,
      showCigarettesSummary: showCigarettesSummary ?? this.showCigarettesSummary,
      showNextMilestone: showNextMilestone ?? this.showNextMilestone,
      showDreamChest: showDreamChest ?? this.showDreamChest,
      showQuickRelief: showQuickRelief ?? this.showQuickRelief,
      showWillpowerTracker: showWillpowerTracker ?? this.showWillpowerTracker,
      cardOrder: cardOrder ?? this.cardOrder,
    );
  }
}

class DashboardLayoutNotifier extends StateNotifier<DashboardLayoutState> {
  DashboardLayoutNotifier() : super(const DashboardLayoutState()) {
    _loadSettings();
  }

  static const String _keyFinancial = 'dash_show_financial';
  static const String _keyCigarettes = 'dash_show_cigarettes';
  static const String _keyMilestone = 'dash_show_milestone';
  static const String _keyDream = 'dash_show_dream';
  static const String _keyRelief = 'dash_show_relief';
  static const String _keyWillpower = 'dash_show_willpower';
  static const String _keyCardOrder = 'dash_card_order';

  Future<void> _loadSettings() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<String>? savedOrder = prefs.getStringList(_keyCardOrder);

    List<String> order = DashboardLayoutState.defaultCardOrder;
    if (savedOrder != null && savedOrder.isNotEmpty) {
      final validOrder = savedOrder
          .where((k) => DashboardLayoutState.defaultCardOrder.contains(k))
          .toList();
      for (final defaultKey in DashboardLayoutState.defaultCardOrder) {
        if (!validOrder.contains(defaultKey)) {
          validOrder.add(defaultKey);
        }
      }
      order = validOrder;
    }

    state = state.copyWith(
      showFinancialSummary: prefs.getBool(_keyFinancial) ?? true,
      showCigarettesSummary: prefs.getBool(_keyCigarettes) ?? true,
      showNextMilestone: prefs.getBool(_keyMilestone) ?? true,
      showDreamChest: prefs.getBool(_keyDream) ?? true,
      showQuickRelief: prefs.getBool(_keyRelief) ?? true,
      showWillpowerTracker: prefs.getBool(_keyWillpower) ?? true,
      cardOrder: order,
    );
  }

  bool isCardVisible(String key) {
    switch (key) {
      case 'motivation':
        return true;
      case 'willpower':
        return state.showWillpowerTracker;
      case 'ticker':
        return true;
      case 'financial':
        return state.showFinancialSummary;
      case 'cigarettes':
        return state.showCigarettesSummary;
      case 'milestone':
        return state.showNextMilestone;
      case 'relief':
        return state.showQuickRelief;
      case 'dream_chest':
        return state.showDreamChest;
      default:
        return true;
    }
  }

  Future<void> reorderVisibleCards(int oldIndex, int newIndex) async {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }

    final visibleKeys =
        state.cardOrder.where((key) => isCardVisible(key)).toList();
    if (oldIndex < 0 || oldIndex >= visibleKeys.length) return;

    final movedKey = visibleKeys.removeAt(oldIndex);
    visibleKeys.insert(newIndex, movedKey);

    final updatedOrder = <String>[];
    int visibleIdx = 0;
    for (final key in state.cardOrder) {
      if (isCardVisible(key)) {
        updatedOrder.add(visibleKeys[visibleIdx++]);
      } else {
        updatedOrder.add(key);
      }
    }

    state = state.copyWith(cardOrder: updatedOrder);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyCardOrder, updatedOrder);
  }

  Future<void> toggleFinancial(bool value) async {
    state = state.copyWith(showFinancialSummary: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyFinancial, value);
  }

  Future<void> toggleCigarettes(bool value) async {
    state = state.copyWith(showCigarettesSummary: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyCigarettes, value);
  }

  Future<void> toggleNextMilestone(bool value) async {
    state = state.copyWith(showNextMilestone: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyMilestone, value);
  }

  Future<void> toggleDreamChest(bool value) async {
    state = state.copyWith(showDreamChest: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyDream, value);
  }

  Future<void> toggleQuickRelief(bool value) async {
    state = state.copyWith(showQuickRelief: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyRelief, value);
  }

  Future<void> toggleWillpowerTracker(bool value) async {
    state = state.copyWith(showWillpowerTracker: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyWillpower, value);
  }
}

final dashboardLayoutProvider =
    StateNotifierProvider<DashboardLayoutNotifier, DashboardLayoutState>((ref) {
  return DashboardLayoutNotifier();
});
