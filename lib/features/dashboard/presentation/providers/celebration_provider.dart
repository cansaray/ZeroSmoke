import 'package:confetti/confetti.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final AutoDisposeProvider<CelebrationNotifier> celebrationProvider = Provider.autoDispose((AutoDisposeProviderRef<Object?> ref) {
  final CelebrationNotifier notifier = CelebrationNotifier();
  ref.onDispose(() => notifier.dispose());
  return notifier;
});

class CelebrationNotifier {
  final ConfettiController controller = ConfettiController(duration: const Duration(seconds: 3));

  void play() => controller.play();
  
  void dispose() => controller.dispose();
}
