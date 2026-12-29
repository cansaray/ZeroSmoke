import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zero_smoke/core/services/new_year_2027_service.dart';
import 'package:zero_smoke/core/utils/app_logger.dart';

class AppUpdateInfo {
  final String latestTag;
  final String title;
  final String releaseNotes;
  final String downloadUrl;

  const AppUpdateInfo({
    required this.latestTag,
    required this.title,
    required this.releaseNotes,
    required this.downloadUrl,
  });
}

/// Checks GitHub Releases (`cansaray/ZeroSmoke`) for newer APK releases
/// and presents a clean 1-tap in-app update dialog. Zero backend cost.
class AppUpdateService {
  AppUpdateService._();

  /// Keep in sync with GitHub Release tag whenever publishing a new release.
  static const String currentReleaseTag = 'v2027.1.4';
  static const String _latestReleaseApiUrl =
      'https://api.github.com/repos/cansaray/ZeroSmoke/releases/latest';
  static const String _fallbackApkUrl = 'https://nefesplus.web.app/apk';
  static const String _keyDismissedTag = 'update_dismissed_tag_v1';
  static const String _keyDismissedAt = 'update_dismissed_at_v1';

  static bool _checkedThisSession = false;

  /// Parses tags like `v2027.1.1` or `2027.2.0` into integer parts `[2027, 1, 1]`.
  static List<int> parseVersionParts(String tag) {
    final String cleaned = tag.trim().replaceFirst(RegExp(r'^[vV]'), '');
    final String core = cleaned.split('-').first.split('+').first;
    return core
        .split('.')
        .map((String part) => int.tryParse(part.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0)
        .toList();
  }

  /// Returns true strictly if [remoteTag] is semantically newer than [localTag].
  static bool isNewerVersion(String remoteTag, {String localTag = currentReleaseTag}) {
    final List<int> remote = parseVersionParts(remoteTag);
    final List<int> local = parseVersionParts(localTag);
    final int maxLen = remote.length > local.length ? remote.length : local.length;
    for (int i = 0; i < maxLen; i++) {
      final int r = i < remote.length ? remote[i] : 0;
      final int l = i < local.length ? local[i] : 0;
      if (r > l) return true;
      if (r < l) return false;
    }
    return false;
  }

  /// Fetches latest GitHub Release metadata. Returns [AppUpdateInfo] if newer, else null.
  static Future<AppUpdateInfo?> fetchAvailableUpdate({
    bool ignoreDismissCooldown = false,
  }) async {
    try {
      final http.Response response = await http.get(
        Uri.parse(_latestReleaseApiUrl),
        headers: const <String, String>{
          'Accept': 'application/vnd.github+json',
          'User-Agent': 'NefesPlus-App',
        },
      ).timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) return null;

      final Map<String, dynamic> json =
          jsonDecode(response.body) as Map<String, dynamic>;
      final String latestTag = (json['tag_name'] as String? ?? '').trim();
      if (latestTag.isEmpty || !isNewerVersion(latestTag)) {
        return null;
      }

      if (!ignoreDismissCooldown) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        final String? dismissedTag = prefs.getString(_keyDismissedTag);
        final int dismissedAtMs = prefs.getInt(_keyDismissedAt) ?? 0;
        final bool withinCooldown =
            DateTime.now().millisecondsSinceEpoch - dismissedAtMs <
                const Duration(hours: 24).inMilliseconds;
        if (dismissedTag == latestTag && withinCooldown) {
          return null;
        }
      }

      String downloadUrl = _fallbackApkUrl;
      final List<dynamic> assets = (json['assets'] as List<dynamic>?) ?? <dynamic>[];
      for (final dynamic asset in assets) {
        if (asset is Map<String, dynamic>) {
          final String name = (asset['name'] as String? ?? '').toLowerCase();
          final String url = (asset['browser_download_url'] as String? ?? '').trim();
          if (name.endsWith('.apk') && url.isNotEmpty) {
            downloadUrl = url;
            break;
          }
        }
      }

      final String title = (json['name'] as String? ?? 'Yeni Güncelleme Hazır').trim();
      final String body = (json['body'] as String? ?? '').trim();

      return AppUpdateInfo(
        latestTag: latestTag,
        title: title,
        releaseNotes: body.isNotEmpty
            ? body
            : 'Yeni iyileştirmeler ve hata düzeltmeleri içeren güncel sürüm yayınlandı.',
        downloadUrl: downloadUrl,
      );
    } catch (e) {
      AppLogger.debug('Update check skipped: $e', tag: 'AppUpdate');
      return null;
    }
  }

  /// Silent check run once per app launch from DashboardScreen.
  static Future<void> checkAndPromptIfAvailable(
    BuildContext context, {
    bool manual = false,
  }) async {
    if (kIsWeb) {
      if (manual && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Web sürümünüz her zaman en güncel haldedir! ($currentReleaseTag)',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }
    if (!manual && _checkedThisSession) return;
    _checkedThisSession = true;

    final AppUpdateInfo? update = await fetchAvailableUpdate(
      ignoreDismissCooldown: manual,
    );

    if (!context.mounted) return;

    if (update == null) {
      if (manual) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Uygulamanız güncel! ($currentReleaseTag)',
              style: GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            ),
            backgroundColor: const Color(0xFF10B981),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      return;
    }

    await _showUpdateDialog(context, update);
  }

  static Future<void> _markDismissed(String tag) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyDismissedTag, tag);
    await prefs.setInt(_keyDismissedAt, DateTime.now().millisecondsSinceEpoch);
  }

  static Future<void> _showUpdateDialog(
    BuildContext context,
    AppUpdateInfo update,
  ) async {
    final bool isNewYear = NewYear2027Service.isNewYearWindow();
    final Color accent =
        isNewYear ? NewYear2027Service.champagneGold : const Color(0xFF00D4FF);

    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF111723).withValues(alpha: 0.96),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: accent.withValues(alpha: 0.45),
                width: 1.3,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: accent.withValues(alpha: 0.22),
                  blurRadius: 28,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withValues(alpha: 0.14),
                    border: Border.all(color: accent.withValues(alpha: 0.5)),
                  ),
                  child: Icon(Icons.system_update_rounded, color: accent, size: 28),
                ),
                const SizedBox(height: 14),
                Text(
                  'Yeni Güncelleme Hazır!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '$currentReleaseTag  →  ${update.latestTag}',
                    style: GoogleFonts.jetBrainsMono(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxHeight: 160),
                  child: SingleChildScrollView(
                    child: Text(
                      update.releaseNotes,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: Colors.white70,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Mevcut verileriniz ve sayacınız silinmeden güncellenir.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 11,
                    color: const Color(0xFF10B981),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      HapticFeedback.mediumImpact();
                      Navigator.pop(dialogContext);
                      final Uri uri = Uri.parse(update.downloadUrl);
                      await launchUrl(uri, mode: LaunchMode.externalApplication);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: const Color(0xFF0A0F1A),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    icon: const Icon(Icons.download_rounded, size: 19),
                    label: Text(
                      'Hemen İndir ve Güncelle',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: () {
                    _markDismissed(update.latestTag);
                    Navigator.pop(dialogContext);
                  },
                  child: Text(
                    'Daha Sonra',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12.5,
                      color: Colors.white54,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
