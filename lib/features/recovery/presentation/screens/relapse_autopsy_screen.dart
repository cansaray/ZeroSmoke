import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';

class RelapseAutopsyScreen extends ConsumerStatefulWidget {
  const RelapseAutopsyScreen({super.key});

  @override
  ConsumerState<RelapseAutopsyScreen> createState() => _RelapseAutopsyScreenState();
}

class _RelapseAutopsyScreenState extends ConsumerState<RelapseAutopsyScreen> {
  String? _selectedTrigger;
  final List<String> _triggers = <String>["Stres", "Sosyal Ortam", "Alkol", "Öfke", "Can Sıkıntısı", "Yemek Sonrası"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: const CustomAppBar(title: "RELAPSE AUTOPSY"),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text(
              "Seni ne tetikledi?",
              style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text(
              "Dürüst bir analiz, bir sonraki zaferin anahtarıdır.",
              style: TextStyle(color: Colors.white54, fontSize: 16),
            ),
            const SizedBox(height: 32),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _triggers.map((String t) => _buildTriggerChip(t)).toList(),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                onPressed: _selectedTrigger != null ? _completeAnalysis : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'complete_analysis'), style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _completeAnalysis() async {
    // Execute relapse logic
    await ref.read(userStatsNotifierProvider.notifier).reportRelapse();
    
    if (mounted) {
      final String langCode = ref.read(localeProvider).languageCode;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(DynamicTranslations.get(langCode, 'relapse_streak_reset_msg')),
          backgroundColor: Colors.orangeAccent,
        ),
      );
    }
  }

  Widget _buildTriggerChip(String trigger) {
    final bool isSelected = _selectedTrigger == trigger;
    return InkWell(
      onTap: () => setState(() => _selectedTrigger = trigger),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFEF4444).withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: isSelected ? const Color(0xFFEF4444) : Colors.white10),
        ),
        child: Text(
          trigger,
          style: TextStyle(
            color: isSelected ? const Color(0xFFF87171) : Colors.white70,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
