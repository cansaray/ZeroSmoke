import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'stats_provider.dart';
import '../../models/health_milestone.dart';
import '../../../../core/services/notification_service.dart';
import '../../../settings/presentation/providers/notification_provider.dart';

final milestonePulseProvider = StateProvider<bool>((ref) => false);

final milestoneObserverProvider = Provider<void>((ref) {
  ref.listen(quitStatsProvider, (previous, next) {
    if (next.hasValue && previous?.hasValue == true) {
      final prevStats = previous!.value!;
      final nextStats = next.value!;
      
      for (final milestone in milestones) {
        final prevProgress = milestone.getProgress(prevStats.duration);
        final nextProgress = milestone.getProgress(nextStats.duration);
        
        if (nextProgress >= 1.0 && prevProgress < 1.0) {
          final isEnabled = ref.read(notificationProvider).milestonesEnabled;
          if (isEnabled) {
            NotificationService.showNotification(
              id: milestone.hashCode,
              title: "Tebrikler! 🎉",
              body: "${milestone.title} iyileşmesi tamamlandı. Sağlıklı bir yaşama bir adım daha yaklaştın!",
            );
          }
          ref.read(milestonePulseProvider.notifier).state = true;
        }
      }
    }
  });
});
