import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/settings/domain/models/notification_settings.dart';
import '../providers/notification_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final NotificationSettings settings = ref.watch(notificationProvider);
    final NotificationNotifier notifier = ref.read(notificationProvider.notifier);

    return Scaffold(
      appBar: const CustomAppBar(title: "Bildirim Ayarları"),
      extendBodyBehindAppBar: true,
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[Colors.green.shade50, Colors.white],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: <Widget>[
              _buildSectionTitle("Genel Hatırlatıcılar"),
              const SizedBox(height: 12),
              _buildNotificationTile(
                title: "Günlük Motivasyon",
                subtitle: "Güne başlarken seni teşvik edecek mesajlar al.",
                value: settings.motivationEnabled,
                onChanged: notifier.toggleMotivation,
                icon: Icons.lightbulb_outline,
              ),
              _buildNotificationTile(
                title: "Başarı Bildirimleri",
                subtitle: "Önemli kilometre taşlarına ulaştığında bildirim al.",
                value: settings.milestonesEnabled,
                onChanged: notifier.toggleMilestones,
                icon: Icons.emoji_events_outlined,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle("Ağaç Bakımı"),
              const SizedBox(height: 12),
              _buildNotificationTile(
                title: "Bakım Hatırlatıcıları",
                subtitle: "Ağacının suya veya güneşe ihtiyacı olduğunda haber ver.",
                value: settings.careRemindersEnabled,
                onChanged: notifier.toggleCareReminders,
                icon: Icons.opacity_outlined,
              ),
              const SizedBox(height: 24),
              _buildSectionTitle("Uygulama"),
              const SizedBox(height: 12),
              _buildNotificationTile(
                title: "Sistem ve Güncellemeler",
                subtitle: "Yeni özellikler ve önemli duyurular.",
                value: settings.systemUpdatesEnabled,
                onChanged: notifier.toggleSystemUpdates,
                icon: Icons.system_update_outlined,
              ),
              const SizedBox(height: 40),
              Text(
                "Not: Bildirimlerin çalışması için cihaz ayarlarından da izin vermiş olmanız gerekmektedir.",
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Text(
        title,
        style: GoogleFonts.poppins(
          fontSize: 13,
          fontWeight: FontWeight.bold,
          color: Colors.green.shade800,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildNotificationTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withAlpha(5),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.green.shade50,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.green.shade700),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: GoogleFonts.poppins(fontSize: 12, color: Colors.black54),
        ),
        trailing: Switch.adaptive(
          value: value,
          onChanged: onChanged,
          activeThumbColor: Colors.green.shade700,
        ),
      ),
    );
  }
}
