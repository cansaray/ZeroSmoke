import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final StateProvider<AppLifecycleState> appLifecycleProvider = StateProvider<AppLifecycleState>((StateProviderRef<AppLifecycleState> ref) {
  final _AppLifecycleObserver observer = _AppLifecycleObserver((AppLifecycleState state) {
    ref.controller.state = state;
  });
  WidgetsBinding.instance.addObserver(observer);
  ref.onDispose(() => WidgetsBinding.instance.removeObserver(observer));
  return AppLifecycleState.resumed;
});

class _AppLifecycleObserver extends WidgetsBindingObserver {
  final void Function(AppLifecycleState) onStateChanged;

  _AppLifecycleObserver(this.onStateChanged);

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    onStateChanged(state);
  }
}
