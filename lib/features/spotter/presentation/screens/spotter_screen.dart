import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/core/widgets/glass_container.dart';
import '../../../../core/localization/dynamic_translations.dart';
import '../../../../core/localization/locale_provider.dart';
import '../../data/spotter_service.dart';
import '../providers/spotter_provider.dart';

class SpotterScreen extends ConsumerStatefulWidget {
  const SpotterScreen({super.key});

  @override
  ConsumerState<SpotterScreen> createState() => _SpotterScreenState();
}

class _SpotterScreenState extends ConsumerState<SpotterScreen> {
  final TextEditingController _codeController = TextEditingController();
  bool _isLoading = false;
  String? _generatedCode;

  Future<void> _generateCode() async {
    setState(() => _isLoading = true);
    try {
      final String code = await ref.read(spotterServiceProvider).generateInviteCode("local_user");
      if (mounted) setState(() => _generatedCode = code);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${DynamicTranslations.get(ref.read(localeProvider).languageCode, 'error_label')}: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _joinPartner() async {
    if (_codeController.text.length != 6) return;
    setState(() => _isLoading = true);
    try {
      await ref.read(spotterServiceProvider).joinPartner(_codeController.text, "local_user");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DynamicTranslations.get(ref.read(localeProvider).languageCode, 'spotter_connected'))));
      }
      ref.invalidate(myPartnerIdProvider);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("${DynamicTranslations.get(ref.read(localeProvider).languageCode, 'error_label')}: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final AsyncValue<String?> partnerIdAsync = ref.watch(myPartnerIdProvider);
    
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_title').toUpperCase(), style: GoogleFonts.jetBrainsMono(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildInfoCard(theme),
            const SizedBox(height: 32),
            partnerIdAsync.when(
              data: (String? partnerId) {
                if (partnerId != null) {
                  return _buildPartnerStatus(partnerId);
                } else {
                  return _buildLinkingSection(theme);
                }
              },
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (Object e, StackTrace s) => Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'error_label')}: $e"),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(ThemeData theme) {
    return GlassContainer(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Icon(Icons.security_rounded, color: theme.colorScheme.primary),
              const SizedBox(width: 12),
              Text(
                "SPOTTER SİSTEMİ NEDİR?",
                style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold, color: theme.colorScheme.primary),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            "Bir arkadaşınızı 'Spotter' olarak ekleyin. Siz kriz anındayken veya streak bozduğunuzda o anında bildirim alır ve size destek olur.",
            style: TextStyle(color: theme.colorScheme.onSurface.withValues(alpha: 0.7), height: 1.5, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildLinkingSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_create_code').toUpperCase(), style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        if (_generatedCode != null)
          _buildGeneratedCodeCard(theme)
        else
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _generateCode,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.all(16),
              ),
              child: const Text("6 HANELİ KOD ÜRET", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        const SizedBox(height: 40),
        Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_join').toUpperCase(), style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(
          controller: _codeController,
          keyboardType: TextInputType.number,
          maxLength: 6,
          style: GoogleFonts.jetBrainsMono(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 8),
          decoration: InputDecoration(
            hintText: "000000",
            filled: true,
            fillColor: Colors.white.withValues(alpha: 0.05),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
            counterText: "",
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _joinPartner,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.white10,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              padding: const EdgeInsets.all(16),
            ),
            child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_connect_with_code').toUpperCase(), style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }

  Widget _buildGeneratedCodeCard(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        children: <Widget>[
          Text(
            _generatedCode!,
            style: GoogleFonts.jetBrainsMono(fontSize: 48, fontWeight: FontWeight.w900, letterSpacing: 10, color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 8),
          Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_code_hint'), style: TextStyle(fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _generatedCode!));
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'code_copied'))));
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'copy_code')),
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerStatus(String partnerId) {
    final AsyncValue<Map<String, dynamic>?> statusAsync = ref.watch(partnerStatusProvider);
    // final theme = Theme.of(context);
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_status_title').toUpperCase(), style: GoogleFonts.jetBrainsMono(fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        statusAsync.when(
          data: (Map<String, dynamic>? status) {
            if (status == null) return Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'waiting_data'));
            final bool isCrisis = status['isCrisis'] as bool? ?? false;
            
            return GlassContainer(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: isCrisis ? Colors.red : Colors.green,
                    child: Icon(isCrisis ? Icons.warning_rounded : Icons.check_circle_rounded, color: Colors.white, size: 30),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    isCrisis ? "PARTNERİN KRİZ ANINDA!" : "Partnerin Güvende",
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isCrisis ? Colors.red : Colors.green,
                    ),
                  ),
                  if (isCrisis) ...<Widget>[
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () {
                        // TODO: Implement instant message/nudge
                      },
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      child: Text(DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'spotter_send_support')),
                    ),
                  ],
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (Object e, StackTrace s) => Text("${DynamicTranslations.get(ref.watch(localeProvider).languageCode, 'error_label')}: $e"),
        ),
      ],
    );
  }
}
