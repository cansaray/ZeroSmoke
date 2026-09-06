import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:printing/printing.dart';
import '../../../../core/services/certificate_service.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../../../../features/dashboard/presentation/providers/stats_provider.dart';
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

    return PopScope(
      onPopInvokedWithResult: (bool didPop, dynamic result) {
        if (!didPop) {
          _handleBackNavigation(context);
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF0D0F12),
        appBar: CustomAppBar(
          title: "SERTİFİKALARIM",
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
              // Header Controls (Filter Bar, Search & Sort)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  children: <Widget>[
                    _buildFilterBar(currentDuration),
                    const SizedBox(height: 12),
                    _buildSearchAndSortBar(),
                  ],
                ),
              ),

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
    );
  }

  Widget _buildFilterBar(Duration currentDuration) {
    final int totalCount = allCertificates.length;
    final int earnedCount = allCertificates.where((c) => c.isUnlocked(currentDuration)).length;
    final int lockedCount = allCertificates.where((c) => !c.isUnlocked(currentDuration)).length;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: <Widget>[
          _buildFilterChip(
            label: "Tüm Sertifikalar",
            count: totalCount,
            isSelected: _selectedFilter == CertificateFilterTab.all,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedFilter = CertificateFilterTab.all);
            },
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: "Kazanılanlar",
            count: earnedCount,
            isSelected: _selectedFilter == CertificateFilterTab.earned,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedFilter = CertificateFilterTab.earned);
            },
          ),
          const SizedBox(width: 8),
          _buildFilterChip(
            label: "Kilitliler",
            count: lockedCount,
            isSelected: _selectedFilter == CertificateFilterTab.locked,
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedFilter = CertificateFilterTab.locked);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required int count,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final Color bgColor = isSelected
        ? const Color(0xFFD4AF37).withValues(alpha: 0.15)
        : const Color(0xFF12161F);
    final Color borderColor = isSelected
        ? const Color(0xFFD4AF37).withValues(alpha: 0.20)
        : Colors.white.withValues(alpha: 0.12);
    final Color textColor = isSelected ? const Color(0xFFD4AF37) : Colors.white60;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: borderColor, width: isSelected ? 1.2 : 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: textColor,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.25)
                    : Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$count",
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? const Color(0xFFD4AF37) : Colors.white54,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndSortBar() {
    return Row(
      children: <Widget>[
        // Compact Search Input Field
        Expanded(
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF12161F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: _searchFocusNode.hasFocus
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.40)
                    : Colors.white.withValues(alpha: 0.12),
                width: 0.8,
              ),
            ),
            child: TextField(
              controller: _searchController,
              focusNode: _searchFocusNode,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
              cursorColor: const Color(0xFFD4AF37),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                hintText: "Sertifika veya gün ara...",
                hintStyle: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: Colors.white38,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFFD4AF37),
                  size: 20,
                ),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close_rounded, color: Colors.white54, size: 18),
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

        // Multi-Criteria Sort Action Button
        InkWell(
          onTap: () {
            HapticFeedback.lightImpact();
            setState(() {
              _selectedSort = _selectedSort == CertificateSortMode.requiredDays
                  ? CertificateSortMode.earnedDate
                  : CertificateSortMode.requiredDays;
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF12161F),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFFD4AF37).withValues(alpha: 0.30),
                width: 0.8,
              ),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.swap_vert_rounded,
                  color: Color(0xFFD4AF37),
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  _selectedSort == CertificateSortMode.requiredDays ? "Süreye Göre" : "Tarihe Göre",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFD4AF37),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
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
                "Filtreleri Temizle",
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
    required this.onPreview,
    required this.onShare,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final Color glassCardBg = isUnlocked ? const Color(0xFF12161F) : const Color(0xFF12161F).withValues(alpha: 0.6);
    final Color borderColor = isUnlocked
        ? const Color(0xFFD4AF37).withValues(alpha: 0.25)
        : Colors.white.withValues(alpha: 0.12);

    return RepaintBoundary(
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              color: glassCardBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isExpanded && isUnlocked
                    ? const Color(0xFFD4AF37).withValues(alpha: 0.5)
                    : borderColor,
                width: isExpanded ? 1.2 : 0.8,
              ),
              boxShadow: isUnlocked && isExpanded
                  ? <BoxShadow>[
                      BoxShadow(
                        color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                        blurRadius: 16,
                        spreadRadius: 1,
                      )
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Collapsed Header Row (Always Visible & Tap Target)
                  InkWell(
                    onTap: onToggleExpand,
                    borderRadius: BorderRadius.circular(20),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: <Widget>[
                          // Category Icon Avatar
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isUnlocked
                                  ? const Color(0xFFD4AF37).withValues(alpha: 0.18)
                                  : Colors.white.withValues(alpha: 0.05),
                              border: Border.all(
                                color: isUnlocked
                                    ? const Color(0xFFD4AF37).withValues(alpha: 0.40)
                                    : Colors.white10,
                                width: 0.8,
                              ),
                            ),
                            child: Icon(
                              cert.icon,
                              size: 22,
                              color: isUnlocked
                                  ? const Color(0xFFD4AF37)
                                  : Colors.white38,
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Certificate Title
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  cert.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14,
                                    color: isUnlocked ? Colors.white : Colors.white70,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                if (!isUnlocked) ...<Widget>[
                                  const SizedBox(height: 2),
                                  Text(
                                    cert.requiredHours > 0 && cert.requiredDays == 0
                                        ? "1 SAAT HEDEFİ"
                                        : "${cert.requiredDays} GÜN HEDEFİ",
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFFD4AF37).withValues(alpha: 0.80),
                                      letterSpacing: 0.4,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),

                          // Dynamic Trailing Control
                          _buildTrailingControl(),
                        ],
                      ),
                    ),
                  ),

                  // Collapsible Body Section (Expanded Content)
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
                              color: Colors.white.withValues(alpha: 0.75),
                              height: 1.45,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // Milestone Threshold Badge
                          _buildMilestoneBadge(),

                          const SizedBox(height: 16),

                          // Dual-State Action Controls Row (Preview, Share, Download)
                          _buildActionButtons(context),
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

  Widget _buildTrailingControl() {
    if (isUnlocked) {
      // Prestigious Metallic Gold Medal Badge serving as tap target
      return Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFD4AF37).withValues(alpha: 0.20),
          border: Border.all(
            color: const Color(0xFFD4AF37).withValues(alpha: 0.50),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: const Color(0xFFD4AF37).withValues(alpha: 0.25),
              blurRadius: 8,
            ),
          ],
        ),
        child: const Icon(
          Icons.military_tech_rounded,
          color: Color(0xFFD4AF37),
          size: 20,
        ),
      );
    } else {
      // Animated rotating down chevron
      return AnimatedRotation(
        turns: isExpanded ? 0.5 : 0.0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeInOut,
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: 0.06),
            border: Border.all(color: Colors.white12, width: 0.8),
          ),
          child: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: Colors.white70,
            size: 20,
          ),
        ),
      );
    }
  }

  Widget _buildMilestoneBadge() {
    final String timeLabel = cert.requiredHours > 0 && cert.requiredDays == 0
        ? "1 SAAT"
        : "${cert.requiredDays} GÜN";

    if (isUnlocked) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFF10B981).withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFF10B981).withValues(alpha: 0.4), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 14),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                "KAZANILDI • $timeLabel",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF10B981),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      final Duration currentDuration = stats?.duration ?? Duration.zero;
      String remainingText;
      if (cert.requiredHours > 0 && cert.requiredDays == 0) {
        final int remainingHours = (cert.requiredHours - currentDuration.inHours).clamp(1, 24);
        remainingText = "$remainingHours SAAT KALDI (1 SAAT HEDEFİ)";
      } else {
        final int remainingDays = (cert.requiredDays - currentDuration.inDays).clamp(1, 9999);
        remainingText = "$remainingDays GÜN KALDI (${cert.requiredDays} GÜN HEDEFİ)";
      }

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: const Color(0xFFD4AF37).withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.3), width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.lock_clock_rounded, color: Color(0xFFD4AF37), size: 14),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                "KİLİTLİ • $remainingText",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFFD4AF37),
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }

  Widget _buildActionButtons(BuildContext context) {
    if (isUnlocked) {
      return Row(
        children: <Widget>[
          Expanded(
            child: _ActionButton(
              icon: Icons.visibility_rounded,
              label: "Önizle",
              isPrimary: false,
              onTap: onPreview,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              icon: Icons.share_rounded,
              label: "Paylaş",
              isPrimary: true,
              onTap: onShare,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _ActionButton(
              icon: Icons.file_download_rounded,
              label: "İndir",
              isPrimary: false,
              onTap: onDownload,
            ),
          ),
        ],
      );
    } else {
      final Duration currentDuration = stats?.duration ?? Duration.zero;
      final String timeRequirementText = cert.requiredHours > 0 && cert.requiredDays == 0
          ? "1 saat"
          : "${cert.requiredDays - currentDuration.inDays} gün";

      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white10, width: 0.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.lock_rounded, color: Colors.white38, size: 16),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                "Açmak için $timeRequirementText daha dumansız kalın",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Colors.white54,
                ),
              ),
            ),
          ],
        ),
      );
    }
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color bgColor = isPrimary
        ? const Color(0xFFD4AF37)
        : const Color(0xFFD4AF37).withValues(alpha: 0.12);
    final Color textColor = isPrimary ? const Color(0xFF0D0F12) : const Color(0xFFD4AF37);
    final Color iconColor = isPrimary ? const Color(0xFF0D0F12) : const Color(0xFFD4AF37);
    final Border? border = isPrimary
        ? null
        : Border.all(color: const Color(0xFFD4AF37).withValues(alpha: 0.35), width: 0.8);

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
