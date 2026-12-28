import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:zero_smoke/core/auth/data/auth_service.dart';
import 'package:zero_smoke/core/utils/app_logger.dart';
import 'package:zero_smoke/core/localization/dynamic_translations.dart';
import 'package:zero_smoke/core/localization/locale_provider.dart';
import 'package:zero_smoke/core/theme/day_cycle_controller.dart';
import '../../../../core/services/preferences_service.dart';
import 'package:zero_smoke/l10n/app_localizations.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final AnimationController _appearanceController;
  
  bool _isLogin = true;
  bool _isLoading = false;
  String? _errorMessage;

  bool _rememberEmail = false;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _appearanceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..forward();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    final PreferencesService prefs = ref.read(preferencesServiceProvider);
    unawaited(prefs.purgeLegacySavedPassword());
    _rememberEmail = prefs.rememberEmail;

    final String? email = _rememberEmail ? await prefs.savedEmail : "";

    if (mounted) {
      setState(() {
        _emailController.text = email ?? "";
      });
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _appearanceController.dispose();
    super.dispose();
  }

  Future<void> _submit({bool skipValidation = false}) async {
    if (_isLoading) return;
    
    final String email = _emailController.text.trim();
    final String password = _passwordController.text.trim();

    if (!skipValidation) {
      if (_formKey.currentState == null || !_formKey.currentState!.validate()) return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final AuthService authService = ref.read(authServiceProvider);
      final PreferencesService prefs = ref.read(preferencesServiceProvider);

      if (_isLogin) {
        await authService.signInWithEmail(email, password);
      } else {
        await authService.signUpWithEmail(email, password);
      }

      if (_rememberEmail) await prefs.saveEmail(email);
      
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().contains(']') 
            ? e.toString().split(']').last.trim() 
            : e.toString();
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final isMaster = ref.watch(isMasterThemeEnabledProvider);

    final int hour = DateTime.now().hour;
    final bool isLightGlobal = hour >= 6 && hour < 18;

    final Color textColor = isLightGlobal ? const Color(0xFF1A1A1A) : Colors.white;
    final Color subtitleColor = isLightGlobal ? Colors.black87 : Colors.white70;
    final Color hintColor = isLightGlobal ? Colors.black45 : Colors.white54;
    final Color fieldBgColor = isLightGlobal ? Colors.black.withOpacity(0.05) : Colors.white.withOpacity(0.06);
    final Color fieldBorderColor = isLightGlobal ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.15);
    final Color glassFill = isLightGlobal ? Colors.black.withOpacity(0.12) : Colors.white.withOpacity(0.08);
    final Color glassBorderColor = isLightGlobal ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.15);
    final Color dividerColor = isLightGlobal ? Colors.black.withOpacity(0.15) : Colors.white.withOpacity(0.15);
    final Color footerTextColor = isLightGlobal ? Colors.black54 : Colors.white30;
    final Color accentColor = isMaster ? Colors.amberAccent : const Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: _buildAnimatedItem(
                0,
                ClipRRect(
                  borderRadius: BorderRadius.circular(32),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 18.0, sigmaY: 18.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                      decoration: BoxDecoration(
                        color: glassFill,
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(color: glassBorderColor, width: 0.8),
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              _isLogin ? l10n.login : l10n.signUp,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 30,
                                fontWeight: FontWeight.w900,
                                color: textColor,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _isLogin
                                  ? "Dumanı dağıtmak ve yaşamın renklerini yeniden keşfetmek için hesabına giriş yap"
                                  : "Dumanı dağıtmak ve yaşamın renklerini yeniden keşfetmek için hesabını oluştur",
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 13.5,
                                color: subtitleColor,
                                height: 1.4,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 28),

                            _buildTextField(
                              controller: _emailController,
                              hint: l10n.emailHint,
                              icon: Icons.person_outline_rounded,
                              textColor: textColor,
                              hintColor: hintColor,
                              fieldBgColor: fieldBgColor,
                              borderColor: fieldBorderColor,
                              keyboardType: TextInputType.emailAddress,
                            ),
                            const SizedBox(height: 16),
                            _buildTextField(
                              controller: _passwordController,
                              hint: l10n.passwordHint,
                              icon: _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                              textColor: textColor,
                              hintColor: hintColor,
                              fieldBgColor: fieldBgColor,
                              borderColor: fieldBorderColor,
                              isPasswordField: true,
                              obscureText: _obscurePassword,
                              onIconTap: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            
                            const SizedBox(height: 14),
                            _buildCheckbox(
                              label: l10n.rememberMe,
                              value: _rememberEmail,
                              textColor: subtitleColor,
                              activeColor: accentColor,
                              onChanged: (bool? val) {
                                final bool remember = val ?? false;
                                setState(() {
                                  _rememberEmail = remember;
                                });
                                ref.read(preferencesServiceProvider).setRememberEmail(remember);
                              },
                            ),

                            if (_errorMessage != null) ...<Widget>[
                              const SizedBox(height: 14),
                              Text(
                                _errorMessage!,
                                style: GoogleFonts.plusJakartaSans(
                                  color: Colors.redAccent,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],

                            const SizedBox(height: 24),
                            
                            // Primary Action Button
                            GestureDetector(
                              onTap: _isLoading ? null : () => _submit(),
                              child: Container(
                                width: double.infinity,
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(18),
                                  gradient: LinearGradient(
                                    colors: isMaster
                                        ? <Color>[Colors.amberAccent, Colors.orangeAccent]
                                        : <Color>[const Color(0xFF00E5FF), const Color(0xFF00B0FF)],
                                  ),
                                  boxShadow: <BoxShadow>[
                                    BoxShadow(
                                      color: accentColor.withOpacity(0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Center(
                                  child: _isLoading
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(color: Color(0xFF0D1B2A), strokeWidth: 2.5),
                                        )
                                      : Text(
                                          _isLogin ? l10n.login : l10n.signUp,
                                          style: GoogleFonts.plusJakartaSans(
                                            color: const Color(0xFF0D1B2A),
                                            fontWeight: FontWeight.w900,
                                            fontSize: 17,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),
                            
                            // Social Login Section
                            if (_isLogin) ...<Widget>[
                              Row(
                                children: <Widget>[
                                  Expanded(child: Divider(color: dividerColor)),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16),
                                    child: Text(
                                      l10n.orContinueWith,
                                      style: GoogleFonts.plusJakartaSans(
                                        color: hintColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Expanded(child: Divider(color: dividerColor)),
                                ],
                              ),
                              const SizedBox(height: 20),
                              _buildSocialButton(
                                icon: Icons.g_mobiledata_rounded,
                                label: l10n.signInWithGoogle,
                                textColor: textColor,
                                glassFill: fieldBgColor,
                                glassBorderColor: fieldBorderColor,
                                onTap: () async {
                                  if (_isLoading) return;
                                  final scaffoldMessenger = ScaffoldMessenger.of(context);
                                  setState(() {
                                    _isLoading = true;
                                    _errorMessage = null;
                                  });
                                  try {
                                    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
                                    if (googleUser == null) {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                      return;
                                    }

                                    final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
                                    final AuthCredential credential = GoogleAuthProvider.credential(
                                      accessToken: googleAuth.accessToken,
                                      idToken: googleAuth.idToken,
                                    );

                                    await FirebaseAuth.instance.signInWithCredential(credential);
                                    // DO NOT fetch Isar stats here.
                                    // DO NOT use Navigator.push or pushReplacement.
                                    // Just let the try block finish. AuthWrapper will automatically detect the state change and route the user!
                                  } catch (e, stackTrace) {
                                    AppLogger.error('Google auth error', error: e, stackTrace: stackTrace, tag: 'Login');
                                    if (!mounted) return;
                                    setState(() {
                                      _errorMessage = "Giriş başarısız: $e";
                                    });
                                    scaffoldMessenger.showSnackBar(
                                      SnackBar(
                                        content: Text("${DynamicTranslations.get(ref.read(localeProvider).languageCode, 'login_failed')}: $e"),
                                        backgroundColor: Colors.redAccent,
                                        behavior: SnackBarBehavior.floating,
                                      ),
                                    );
                                  } finally {
                                    if (mounted) {
                                      setState(() {
                                        _isLoading = false;
                                      });
                                    }
                                  }
                                },
                              ),
                              if (Platform.isIOS || Platform.isMacOS) ...<Widget>[
                                const SizedBox(height: 12),
                                _buildSocialButton(
                                  icon: Icons.apple_rounded,
                                  label: ref.read(localeProvider).languageCode == 'tr'
                                      ? 'Apple ile Devam Et'
                                      : 'Continue with Apple',
                                  textColor: textColor,
                                  glassFill: glassFill,
                                  glassBorderColor: glassBorderColor,
                                  onTap: () async {
                                    if (_isLoading) return;
                                    final ScaffoldMessengerState scaffoldMessenger = ScaffoldMessenger.of(context);
                                    setState(() {
                                      _isLoading = true;
                                      _errorMessage = null;
                                    });
                                    try {
                                      await ref.read(authServiceProvider).signInWithApple();
                                    } catch (e, stackTrace) {
                                      AppLogger.error('Apple auth error', error: e, stackTrace: stackTrace, tag: 'Login');
                                      if (!mounted) return;
                                      setState(() {
                                        _errorMessage = "Giriş başarısız: $e";
                                      });
                                      scaffoldMessenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            "${DynamicTranslations.get(ref.read(localeProvider).languageCode, 'login_failed')}: $e",
                                          ),
                                          backgroundColor: Colors.redAccent,
                                          behavior: SnackBarBehavior.floating,
                                        ),
                                      );
                                    } finally {
                                      if (mounted) {
                                        setState(() {
                                          _isLoading = false;
                                        });
                                      }
                                    }
                                  },
                                ),
                              ],
                            ],

                            const SizedBox(height: 20),
                            Center(
                              child: TextButton(
                                onPressed: () {
                                  setState(() {
                                    _isLogin = !_isLogin;
                                    _errorMessage = null;
                                  });
                                },
                                child: RichText(
                                  text: TextSpan(
                                    style: GoogleFonts.plusJakartaSans(color: subtitleColor, fontSize: 13.5),
                                    children: <InlineSpan>[
                                      TextSpan(text: _isLogin ? l10n.dontHaveAccount : l10n.alreadyHaveAccount),
                                      TextSpan(
                                        text: _isLogin ? l10n.signupText : l10n.login,
                                        style: TextStyle(color: textColor, fontWeight: FontWeight.bold),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),
                            Center(
                              child: Text(
                                "${l10n.appBrandName} • ${l10n.createdBy}",
                                style: GoogleFonts.plusJakartaSans(
                                  color: footerTextColor,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
  }

  Widget _buildAnimatedItem(int index, Widget child) {
    return AnimatedBuilder(
      animation: _appearanceController,
      builder: (BuildContext context, _) {
        final CurvedAnimation curve = CurvedAnimation(
          parent: _appearanceController,
          curve: const Interval(0.0, 1.0, curve: Curves.easeOutQuart),
        );

        return Opacity(
          opacity: curve.value,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - curve.value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildSocialButton({
    required IconData icon,
    required String label,
    required Color textColor,
    required Color glassFill,
    required Color glassBorderColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          width: double.infinity,
          height: 54,
          decoration: BoxDecoration(
            color: glassFill,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: glassBorderColor, width: 0.8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: textColor, size: 32),
              const SizedBox(width: 10),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: textColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color textColor,
    required Color hintColor,
    required Color fieldBgColor,
    required Color borderColor,
    bool isPasswordField = false,
    bool obscureText = false,
    TextInputType? keyboardType,
    VoidCallback? onIconTap,
    FormFieldValidator<String>? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      style: GoogleFonts.plusJakartaSans(
        color: textColor,
        fontSize: 15,
        fontWeight: FontWeight.w600,
      ),
      cursorColor: textColor,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(color: hintColor, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        suffixIcon: GestureDetector(
          onTap: onIconTap,
          child: Icon(icon, color: hintColor, size: 22),
        ),
        filled: true,
        fillColor: fieldBgColor,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor, width: 0.8),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: borderColor, width: 0.8),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: textColor.withOpacity(0.8), width: 1.2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildCheckbox({
    required String label,
    required bool value,
    required Color textColor,
    required Color activeColor,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Theme(
          data: ThemeData(unselectedWidgetColor: textColor.withOpacity(0.4)),
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: activeColor,
            checkColor: const Color(0xFF0D1B2A),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            color: textColor,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
