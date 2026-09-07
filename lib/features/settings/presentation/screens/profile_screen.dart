import 'dart:io';
import 'dart:ui';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/widgets/custom_app_bar.dart';
import '../../../../core/security/biometric_auth_service.dart';
import '../../../../core/services/auth_cleanup_service.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../dashboard/presentation/providers/stats_provider.dart';
import '../../../dashboard/presentation/providers/willpower_score_provider.dart';
import '../../../dashboard/presentation/providers/theme_provider.dart';
import 'edit_settings_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _isLoading = false;
  String? _avatarPath;

  @override
  void initState() {
    super.initState();
    _loadAvatarPath();
  }

  Future<void> _loadAvatarPath() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _avatarPath = prefs.getString('user_avatar_path');
    });
  }

  Future<void> _pickAvatar(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      if (image != null) {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        await prefs.setString('user_avatar_path', image.path);
        setState(() {
          _avatarPath = image.path;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text("Profil fotoğrafınız güncellendi! 🎉"),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint("Avatar pick error: $e");
    }
  }

  void _showAvatarPickerModal() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.85),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          border: Border.all(color: Colors.white24, width: 0.8),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white30,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              "Profil Fotoğrafı Seç",
              style: GoogleFonts.plusJakartaSans(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAvatarOptionTile(
                  icon: Icons.camera_alt_rounded,
                  label: "Kamera",
                  onTap: () {
                    Navigator.pop(context);
                    _pickAvatar(ImageSource.camera);
                  },
                ),
                _buildAvatarOptionTile(
                  icon: Icons.photo_library_rounded,
                  label: "Galeri",
                  onTap: () {
                    Navigator.pop(context);
                    _pickAvatar(ImageSource.gallery);
                  },
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatarOptionTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: 110,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white12, width: 0.8),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF00E5FF), size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await AuthCleanupService.performFullSignOut(ref: ref, context: context);
  }

  Future<void> _changePassword() async {
    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: 'Şifrenizi değiştirmek için lütfen kimliğinizi doğrulayın',
    );
    if (!authenticated || !mounted) return;

    final TextEditingController controller = TextEditingController();
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text("Şifre Değiştir"),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(hintText: "Yeni Şifre"),
        ),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("İptal")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Güncelle")),
        ],
      ),
    );

    if (confirmed == true && controller.text.length >= 6) {
      try {
        setState(() => _isLoading = true);
        await ref.read(authServiceProvider).updatePassword(controller.text);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Şifreniz başarıyla güncellendi")));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text("Hata: $e")));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _deleteAccount() async {
    final bool authenticated = await BiometricAuthService.authenticateForSensitiveAction(
      context: context,
      reason: 'Hesabınızı silmek için lütfen kimliğinizi doğrulayın',
    );
    if (!authenticated || !mounted) return;

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: const Text("Hesabı Sil"),
        content: const Text(
            "Hesabınızı ve tüm verilerinizi silmek istediğinize emin misiniz? Bu işlem geri alınamaz."),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("İptal")),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text("HESABI SİL",
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        setState(() => _isLoading = true);
        await ref.read(authServiceProvider).deleteAccount();
        if (mounted) Navigator.pop(context);
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text("Hata: $e")));
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final User? user = ref.watch(currentUserProvider);
    final stats = ref.watch(quitStatsProvider).value;
    final willpowerData = ref.watch(willpowerScoreProvider);
    final bool isMaster = ref.watch(isMasterThemeEnabledProvider);
    final Color activeColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color glassFill = isLightGlobal
        ? Colors.black.withOpacity(0.15)
        : Colors.white.withOpacity(0.08);

    final Color glassBorderColor = Colors.white.withOpacity(0.12);

    final String fullName = user?.displayName ?? "Kadir Can Saray";
    final String email = user?.email ?? "cansaray@gmail.com";

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: CustomAppBar(
        title: "PROFİL",
        titleStyle: GoogleFonts.plusJakartaSans(
          fontWeight: FontWeight.w900,
          letterSpacing: 1.5,
          color: Colors.white,
          fontSize: 16,
        ),
      ),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  // 1. Interactive Avatar Section
                  Center(
                    child: Column(
                      children: [
                        GestureDetector(
                          onTap: _showAvatarPickerModal,
                          child: Stack(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(3.5),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(
                                    colors: [
                                      activeColor,
                                      Colors.purpleAccent.shade100,
                                    ],
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: activeColor.withOpacity(0.35),
                                      blurRadius: 20,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: CircleAvatar(
                                  radius: 48,
                                  backgroundColor: Colors.black26,
                                  backgroundImage: (_avatarPath != null &&
                                          File(_avatarPath!).existsSync())
                                      ? FileImage(File(_avatarPath!))
                                          as ImageProvider
                                      : null,
                                  child: (_avatarPath == null ||
                                          !File(_avatarPath!).existsSync())
                                      ? Text(
                                          fullName.substring(0, 1).toUpperCase(),
                                          style: GoogleFonts.plusJakartaSans(
                                            fontSize: 38,
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                              Positioned(
                                bottom: 2,
                                right: 2,
                                child: Container(
                                  padding: const EdgeInsets.all(7),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: activeColor,
                                    border: Border.all(width: 2),
                                  ),
                                  child: const Icon(Icons.camera_alt_rounded,
                                      size: 15, color: Colors.black),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Full Name
                        Text(
                          fullName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),

                        // Email
                        Text(
                          email,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13,
                            color: Colors.white70,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Premium Membership Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 5),
                          decoration: BoxDecoration(
                            color: activeColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                                color: activeColor.withOpacity(0.4),
                                width: 0.8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.workspace_premium_rounded,
                                  size: 14, color: activeColor),
                              const SizedBox(width: 6),
                              Text(
                                "PREMIUM ÜYE",
                                style: GoogleFonts.plusJakartaSans(
                                  color: activeColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // 2. Pro-Coach Summary Strip
                  _buildSummaryBadgeStrip(
                    stats,
                    willpowerData,
                    activeColor,
                    glassFill,
                    glassBorderColor,
                  ),

                  const SizedBox(height: 20),

                  // Edit Quit Info Section
                  _buildGlassSectionCard(
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    children: [
                      _buildProfileTile(
                        icon: Icons.edit_note_rounded,
                        title: "Bilgilerimi Düzenle",
                        activeColor: activeColor,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute<void>(builder: (_) => const EditSettingsScreen()),
                          );
                        },
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 3. Security & Actions Glass Card
                  _buildGlassSectionCard(
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    children: [
                      _buildProfileTile(
                        icon: Icons.lock_reset_rounded,
                        title: "Şifre Değiştir",
                        activeColor: activeColor,
                        onTap: _changePassword,
                      ),
                      Divider(
                          color: Colors.white.withOpacity(0.1),
                          indent: 56,
                          endIndent: 16),
                      _buildProfileTile(
                        icon: Icons.logout_rounded,
                        title: "Güvenli Çıkış",
                        activeColor: activeColor,
                        onTap: _signOut,
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // 4. Danger Zone Section
                  Padding(
                    padding: const EdgeInsets.only(left: 8, bottom: 10),
                    child: Text(
                      "KRİTİK İŞLEMLER",
                      style: GoogleFonts.plusJakartaSans(
                        color: Colors.white38,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),

                  _buildGlassSectionCard(
                    glassFill: glassFill,
                    glassBorderColor: glassBorderColor,
                    children: [
                      _buildProfileTile(
                        icon: Icons.delete_forever_rounded,
                        title: "Hesabımı Sil",
                        color: Colors.redAccent,
                        activeColor: Colors.redAccent,
                        onTap: _deleteAccount,
                      ),
                    ],
                  ),

                  if (_isLoading)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: CircularProgressIndicator(color: activeColor),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBadgeStrip(
    QuitStats? stats,
    WillpowerScoreData willpowerData,
    Color activeColor,
    Color glassFill,
    Color glassBorderColor,
  ) {
    final cleanDays = stats?.days ?? 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildBadgeSummaryItem(
                icon: Icons.local_fire_department_rounded,
                value: "$cleanDays Gün",
                label: "Temiz Seri",
                color: Colors.orangeAccent,
              ),
              Container(width: 1, height: 28, color: Colors.white12),
              _buildBadgeSummaryItem(
                icon: Icons.workspace_premium_rounded,
                value: "${willpowerData.willpowerScore} P",
                label: willpowerData.resilienceTier,
                color: Colors.amberAccent,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadgeSummaryItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 14,
                fontWeight: FontWeight.w900,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            color: Colors.white60,
          ),
        ),
      ],
    );
  }

  Widget _buildGlassSectionCard({
    required Color glassFill,
    required Color glassBorderColor,
    required List<Widget> children,
  }) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12.0, sigmaY: 12.0),
        child: Container(
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Column(
            children: children,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color color = Colors.white,
    required Color activeColor,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: activeColor.withOpacity(0.12),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(icon, color: activeColor, size: 20),
      ),
      title: Text(
        title,
        style: GoogleFonts.plusJakartaSans(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
      trailing: const Icon(Icons.chevron_right_rounded, color: Colors.white24),
      onTap: onTap,
    );
  }
}
