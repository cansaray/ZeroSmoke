import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/theme/day_cycle_controller.dart';
import '../../../../core/theme/day_cycle_theme.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/dashboard/presentation/providers/stats_provider.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/models/certificate_model.dart';
import 'certificate_viewer_screen.dart';

enum CertificateFilterTab { all, earned, locked }

enum CertificateSortMode { requiredDays, earnedDate }

class CertificatesScreen extends ConsumerStatefulWidget {
  const CertificatesScreen({super.key});

  static Future<void> navigateTo(BuildContext context) {
    HapticFeedback.mediumImpact();
    return Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => const CertificatesScreen()),
    );
  }

  @override
  ConsumerState<CertificatesScreen> createState() => _CertificatesScreenState();
}

class _CertificatesScreenState extends ConsumerState<CertificatesScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();

  CertificateFilterTab _selectedFilter = CertificateFilterTab.all;
  CertificateSortMode _selectedSort = CertificateSortMode.requiredDays;
  String _searchQuery = '';

  final Set<String> _expandedCertIds = <String>{};

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.trim().toLowerCase();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _handleBackNavigation(BuildContext context) {
    HapticFeedback.lightImpact();
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).pushReplacementNamed('/');
    }
  }

  void _toggleExpand(String certId) {
    HapticFeedback.lightImpact();
    setState(() {
      if (_expandedCertIds.contains(certId)) {
        _expandedCertIds.remove(certId);
      } else {
        _expandedCertIds.add(certId);
      }
    });
  }

  void _openCertificateViewer(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) {
    HapticFeedback.mediumImpact();
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CertificateViewerScreen(params: params),
      ),
    );
  }

  Future<void> _shareCertificate(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) async {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Sertifika paylaşım için hazırlanıyor... 📄"),
        backgroundColor: Color(0xFFD4AF37),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    try {
      final pdfBytes = await CertificateService.generateCertificatePdfBytes(params);
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'ZeroSmoke_${cert.title.replaceAll(' ', '_')}.pdf',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Paylaşım hatası: $e")),
        );
      }
    }
  }

  Future<void> _downloadCertificate(BuildContext context, WidgetRef ref, Certificate cert, QuitStats? stats) async {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Sertifika yüksek kalitede indiriliyor... 🖼️"),
        backgroundColor: Color(0xFF10B981),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
    final user = ref.read(currentUserProvider);
    final String userName = (user?.displayName != null && user!.displayName!.trim().isNotEmpty)
        ? user.displayName!
        : "Kadir Can Saray";

    final params = CertificateParams(
      userName: userName,
      startDate: stats?.startDate ?? DateTime.now().subtract(Duration(days: cert.requiredDays)),
      daysReached: cert.requiredDays,
      certificateTitle: cert.title,
      certificateDescription: cert.description,
    );

    try {
      final pdfBytes = await CertificateService.generateCertificatePdfBytes(params);
      final imageBytes = await CertificateService.exportCertificateAsImageBytes(pdfBytes);
      await Printing.sharePdf(
        bytes: imageBytes,
        filename: 'ZeroSmoke_${cert.title.replaceAll(' ', '_')}_HD.png',
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("İndirme hatası: $e")),
        );
      }
    }
  }

  List<Certificate> _getFilteredAndSortedCertificates(QuitStats? stats) {
    final Duration currentDuration = stats?.duration ?? Duration.zero;

    return allCertificates.where((cert) {
      final bool isUnlocked = cert.isUnlocked(currentDuration);

      switch (_selectedFilter) {
        case CertificateFilterTab.earned:
          if (!isUnlocked) return false;
          break;
        case CertificateFilterTab.locked:
          if (isUnlocked) return false;
          break;
        case CertificateFilterTab.all:
          break;
      }

      if (_searchQuery.isNotEmpty) {
        final String query = _searchQuery;
        final bool titleMatch = cert.title.toLowerCase().contains(query);
        final bool descMatch = cert.description.toLowerCase().contains(query);
        final bool daysMatch = cert.requiredDays.toString().contains(query);
        final bool hoursMatch = cert.requiredHours.toString().contains(query);

        if (!titleMatch && !descMatch && !daysMatch && !hoursMatch) {
          return false;
        }
      }

      return true;
    }).toList()
      ..sort((a, b) {
        final int aVal = a.requiredDays * 24 + a.requiredHours;
        final int bVal = b.requiredDays * 24 + b.requiredHours;

        if (_selectedSort == CertificateSortMode.requiredDays) {
          return aVal.compareTo(bVal);
        } else {
          final bool aUnlocked = a.isUnlocked(currentDuration);
          final bool bUnlocked = b.isUnlocked(currentDuration);

          if (aUnlocked && !bUnlocked) return -1;
          if (!aUnlocked && bUnlocked) return 1;

          return bVal.compareTo(aVal);
        }
      });
  }

  @override
  Widget build(BuildContext context) {
    final QuitStats? stats = ref.watch(quitStatsProvider).value;
    final Duration currentDuration = stats?.duration ?? Duration.zero;
    final List<Certificate> filteredCertificates = _getFilteredAndSortedCertificates(stats);
    final DayCycleTheme theme = DayCycleTheme.of(context) ??
        ref.watch(dayCycleThemeProvider) ??
        DayCycleTheme.night;
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          _handleBackNavigation(context);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              theme.topSkyColor,
              theme.horizonColor,
            ],
          ),
        ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
        appBar: CustomAppBar(
          title: l10n.certificatesTitle,
          titleStyle: GoogleFonts.plusJakartaSans(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: Colors.white,
            letterSpacing: 1.2,
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            tooltip: "Geri Dön",
            onPressed: () => _handleBackNavigation(context),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: <Widget>[
              // Top Control & Filter Area (Consolidated Search, Sort & Chips)
              _buildTopControlArea(theme, currentDuration),

              const Divider(color: Colors.white10, height: 1, thickness: 0.8),

              // Certificate List
              Expanded(
                child: filteredCertificates.isEmpty
                    ? SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: _buildEmptyState(),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        physics: const BouncingScrollPhysics(),
                        itemCount: filteredCertificates.length,
                        itemBuilder: (BuildContext context, int index) {
                          final cert = filteredCertificates[index];
                          final bool isUnlocked = cert.isUnlocked(currentDuration);
                          final bool isExpanded = _expandedCertIds.contains(cert.id);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: CertificateAccordionCard(
                              cert: cert,
                              isUnlocked: isUnlocked,
                              isExpanded: isExpanded,
                              stats: stats,
                              theme: theme,
                              onToggleExpand: () => _toggleExpand(cert.id),
                              onPreview: () => _openCertificateViewer(context, ref, cert, stats),
                              onShare: () => _shareCertificate(context, ref, cert, stats),
                              onDownload: () => _downloadCertificate(context, ref, cert, stats),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

  Widget _buildTopControlArea(DayCycleTheme theme, Duration currentDuration) {
    final int totalCount = allCertificates.length;
    final int earnedCount = allCertificates.where((c) => c.isUnlocked(currentDuration)).length;
    final int lockedCount = allCertificates.where((c) => !c.isUnlocked(currentDuration)).length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          // Top row: Enlarged search bar and compact sorting icon (IconButton)
          Row(
            children: <Widget>[
              Expanded(
                child: Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: const Color(0xFF12161F),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _searchFocusNode.hasFocus
                          ? theme.accentColor.withValues(alpha: 0.50)
                          : Colors.white.withValues(alpha: 0.12),
                      width: 0.8,
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      color: theme.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                    cursorColor: theme.accentColor,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      hintText: "Sertifika veya gün ara...",
                      hintStyle: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: theme.textSecondary.withValues(alpha: 0.60),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: theme.accentColor,
                        size: 22,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: theme.textSecondary,
                                size: 18,
                              ),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      border: InputBorder.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Compact sorting icon (IconButton)
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFF12161F),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: theme.accentColor.withValues(alpha: 0.30),
                    width: 0.8,
                  ),
                ),
                child: IconButton(
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    setState(() {
                      _selectedSort = _selectedSort == CertificateSortMode.requiredDays
                          ? CertificateSortMode.earnedDate
                          : CertificateSortMode.requiredDays;
                    });
                  },
                  tooltip: _selectedSort == CertificateSortMode.requiredDays ? "Süreye Göre" : "Tarihe Göre",
                  icon: Icon(
                    Icons.swap_vert_rounded,
                    color: theme.accentColor,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Bottom row: Horizontally scrollable minimal chips (ChoiceChip / FilterChip)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: <Widget>[
                _buildFilterChip(
                  label: "${AppLocalizations.of(context)!.filterAll} ($totalCount)",
                  isSelected: _selectedFilter == CertificateFilterTab.all,
                  theme: theme,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedFilter = CertificateFilterTab.all);
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: "${AppLocalizations.of(context)!.filterEarned} ($earnedCount)",
                  isSelected: _selectedFilter == CertificateFilterTab.earned,
                  theme: theme,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedFilter = CertificateFilterTab.earned);
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  label: "${AppLocalizations.of(context)!.filterLocked} ($lockedCount)",
                  isSelected: _selectedFilter == CertificateFilterTab.locked,
                  theme: theme,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedFilter = CertificateFilterTab.locked);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required DayCycleTheme theme,
    required ValueChanged<bool> onSelected,
  }) {
    return FilterChip(
      label: Text(
        label,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          color: isSelected ? theme.accentColor : theme.textSecondary,
        ),
      ),
      selected: isSelected,
      onSelected: onSelected,
      showCheckmark: false,
      backgroundColor: Colors.transparent,
      selectedColor: theme.accentColor.withValues(alpha: 0.20),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected
              ? theme.accentColor
              : theme.textSecondary.withValues(alpha: 0.25),
          width: isSelected ? 1.2 : 0.8,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.04),
              border: Border.all(color: Colors.white10, width: 0.8),
            ),
            child: const Icon(
              Icons.workspace_premium_outlined,
              size: 40,
              color: Colors.white38,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "Sertifika Bulunamadı",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty
                ? "'$_searchQuery' aramasına uygun sertifika bulunamadı."
                : "Seçili filtre kategorisinde gösterilecek sertifika yok.",
            textAlign: TextAlign.center,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: Colors.white54,
            ),
          ),
          if (_searchQuery.isNotEmpty || _selectedFilter != CertificateFilterTab.all) ...<Widget>[
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: () {
                HapticFeedback.lightImpact();
                setState(() {
                  _searchController.clear();
                  _selectedFilter = CertificateFilterTab.all;
                });
              },
              icon: const Icon(Icons.refresh_rounded, color: Color(0xFFD4AF37), size: 18),
              label: Text(
                AppLocalizations.of(context)!.clearFilters,
                style: GoogleFonts.plusJakartaSans(
                  color: const Color(0xFFD4AF37),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class CertificateAccordionCard extends StatelessWidget {
  final Certificate cert;
  final bool isUnlocked;
  final bool isExpanded;
  final VoidCallback onToggleExpand;
  final QuitStats? stats;
  final DayCycleTheme theme;
  final VoidCallback onPreview;
  final VoidCallback onShare;
  final VoidCallback onDownload;

  const CertificateAccordionCard({
    super.key,
    required this.cert,
    required this.isUnlocked,
    required this.isExpanded,
    required this.onToggleExpand,
    required this.stats,
    required this.theme,
    required this.onPreview,
    required this.onShare,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    if (!isUnlocked) {
      return Opacity(
        opacity: 0.5,
        child: _buildLockedCard(context),
      );
    }

    return _buildEarnedCard(context);
  }

  Widget _buildLockedCard(BuildContext context) {
    final Duration currentDuration = stats?.duration ?? Duration.zero;
    double progress = 0.0;
    if (cert.requiredHours > 0 && cert.requiredDays == 0) {
      progress = (currentDuration.inHours / cert.requiredHours).clamp(0.0, 1.0);
    } else if (cert.requiredDays > 0) {
      progress = (currentDuration.inDays / cert.requiredDays).clamp(0.0, 1.0);
    }

    final String targetText = cert.requiredHours > 0 && cert.requiredDays == 0
        ? "1 SAAT"
        : "${cert.requiredDays} GÜN";

    final Color cardBg = theme.glassCardColor;
    final Color titleColor = theme.textPrimary;
    final Color iconCircleBg = theme.isLightPhase
        ? const Color(0xFF0284C7).withValues(alpha: 0.15)
        : Colors.white10;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
        child: Container(
          constraints: const BoxConstraints(minHeight: 76),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: theme.glassBorderColor,
            ),
          ),
          child: Row(
            children: <Widget>[
              // Lock Icon on Far Left
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconCircleBg,
                  border: Border.all(
                    color: theme.isLightPhase
                        ? const Color(0xFF0284C7).withValues(alpha: 0.3)
                        : theme.accentColor.withValues(alpha: 0.3),
                  ),
                ),
                child: Icon(
                  cert.icon,
                  size: 20,
                  color: theme.textSecondary,
                ),
              ),
              const SizedBox(width: 12),

              // Certificate Title & Progress Detail
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      cert.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: titleColor,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "Hedef: $targetText • %${(progress * 100).toInt()} Tamamlandı",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: theme.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(2),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 4,
                        backgroundColor: theme.textSecondary.withValues(alpha: 0.15),
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.isLightPhase ? const Color(0xFF0284C7) : theme.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Vertically Centered Lock Badge
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.textSecondary.withValues(alpha: 0.12),
                ),
                child: Icon(
                  Icons.lock_rounded,
                  color: theme.textSecondary,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEarnedCard(BuildContext context) {
    final String timeLabel = cert.requiredHours > 0 && cert.requiredDays == 0
        ? "1 SAAT"
        : "${cert.requiredDays} GÜN";

    final Color cardBg = theme.glassCardColor;
    final Color titleColor = theme.textPrimary;
    final Color iconCircleBg = theme.isLightPhase
        ? const Color(0xFF0284C7).withValues(alpha: 0.15)
        : Colors.white10;

    final Color iconColor = theme.isLightPhase
        ? const Color(0xFF0284C7)
        : theme.accentColor;

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: theme.isLightPhase
                    ? Colors.white.withValues(alpha: 0.45)
                    : theme.accentColor.withValues(alpha: isExpanded ? 0.60 : 0.35),
                width: isExpanded ? 1.2 : 1.0,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: theme.isLightPhase
                      ? Colors.black.withValues(alpha: 0.06)
                      : theme.accentColor.withValues(alpha: isExpanded ? 0.25 : 0.10),
                  blurRadius: isExpanded ? 20 : 12,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Collapsed Header Row (76 dp min height)
                  InkWell(
                    onTap: onToggleExpand,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 76),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: <Widget>[
                          // Category Icon Avatar
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: iconCircleBg,
                              border: Border.all(
                                color: iconColor.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Icon(
                              cert.icon,
                              size: 22,
                              color: iconColor,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // Certificate Title & Achievement Detail
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  cert.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
                                    height: 1.25,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "$timeLabel Tamamlandı",
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                    color: theme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Medal Icon on Right (Vertically Centered)
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.accentColor.withValues(alpha: 0.20),
                              border: Border.all(
                                color: theme.accentColor.withValues(alpha: 0.50),
                              ),
                              boxShadow: <BoxShadow>[
                                BoxShadow(
                                  color: theme.accentColor.withValues(alpha: 0.25),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.military_tech_rounded,
                              color: theme.accentColor,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // Collapsible Body Section
                  AnimatedCrossFade(
                    duration: const Duration(milliseconds: 250),
                    firstCurve: Curves.easeInOut,
                    secondCurve: Curves.easeInOut,
                    sizeCurve: Curves.easeInOut,
                    crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                    firstChild: const SizedBox(width: double.infinity, height: 0),
                    secondChild: Padding(
                      padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16, top: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const Divider(color: Colors.white10, height: 16, thickness: 0.8),
                          const SizedBox(height: 4),

                          // Description
                          Text(
                            cert.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              color: Colors.white.withValues(alpha: 0.85),
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Earned Badge
                          _buildEarnedBadge(),

                          const SizedBox(height: 16),

                          // Action Buttons Row (Preview, Share, Download)
                          _buildEarnedActionButtons(context),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEarnedBadge() {
    final String timeLabel = cert.requiredHours > 0 && cert.requiredDays == 0
        ? "1 SAAT"
        : "${cert.requiredDays} GÜN";

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.accentColor.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: theme.accentColor.withValues(alpha: 0.40), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.check_circle_rounded, color: theme.accentColor, size: 14),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              "KAZANILDI • $timeLabel",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: theme.accentColor,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEarnedActionButtons(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Row(
      children: <Widget>[
        // Preview: neutral glass style
        Expanded(
          child: _ActionButton(
            icon: Icons.visibility_rounded,
            label: l10n.preview,
            bgColor: Colors.white.withValues(alpha: 0.08),
            textColor: theme.textPrimary,
            iconColor: theme.textPrimary,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
            onTap: onPreview,
          ),
        ),
        const SizedBox(width: 8),
        // Share: primary action button with theme.accentColor fill and theme.textPrimary contrast
        Expanded(
          child: _ActionButton(
            icon: Icons.share_rounded,
            label: l10n.share,
            bgColor: theme.accentColor,
            textColor: theme.textPrimary,
            iconColor: theme.textPrimary,
            onTap: onShare,
          ),
        ),
        const SizedBox(width: 8),
        // Download: neutral glass style
        Expanded(
          child: _ActionButton(
            icon: Icons.file_download_rounded,
            label: l10n.download,
            bgColor: Colors.white.withValues(alpha: 0.08),
            textColor: theme.textPrimary,
            iconColor: theme.textPrimary,
            border: Border.all(color: Colors.white.withValues(alpha: 0.12), width: 0.8),
            onTap: onDownload,
          ),
        ),
      ],
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bgColor;
  final Color textColor;
  final Color iconColor;
  final BoxBorder? border;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.bgColor,
    required this.textColor,
    required this.iconColor,
    this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: border,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 15, color: iconColor),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
