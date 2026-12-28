import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'stats_provider.dart';
import '../../models/health_milestone.dart';
import '../../../../core/services/notification_service.dart';
import '../../../settings/presentation/providers/notification_provider.dart';
import '../../../../core/localization/locale_provider.dart';

final milestonePulseProvider = StateProvider<bool>((ref) => false);

final milestoneObserverProvider = Provider<void>((ref) {
  ref.listen(quitStatsProvider, (previous, next) async {
    if (next.hasValue && previous?.hasValue == true) {
      final prevStats = previous!.value!;
      final nextStats = next.value!;
      
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<String> sentMilestones = prefs.getStringList('sent_milestone_notifications_v1') ?? <String>[];

      for (final milestone in milestones) {
        final prevProgress = milestone.getProgress(prevStats.duration);
        final nextProgress = milestone.getProgress(nextStats.duration);
        
        if (nextProgress >= 1.0 && prevProgress < 1.0) {
          final String langCode = ref.read(localeProvider).languageCode;
          final bool isTr = langCode == 'tr';
          final String milestoneTitle = milestone.getLocalizedTitle(langCode);
          if (!sentMilestones.contains(milestoneTitle)) {
            final bool isEnabled = ref.read(notificationProvider).milestonesEnabled;
            if (isEnabled) {
              await NotificationService.showNotification(
                id: milestone.hashCode,
                title: isTr ? 'Tebrikler! 🎉' : 'Congratulations! 🎉',
                body: isTr
                    ? '$milestoneTitle iyileşmesi tamamlandı. Sağlıklı bir yaşama bir adım daha yaklaştın!'
                    : '$milestoneTitle recovery completed. You are one step closer to a healthier life!',
              );
            }
            sentMilestones.add(milestoneTitle);
            await prefs.setStringList('sent_milestone_notifications_v1', sentMilestones);
          }
          ref.read(milestonePulseProvider.notifier).state = true;
        }
      }
    }
  });
});
