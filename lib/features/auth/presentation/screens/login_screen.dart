import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zero_smoke/features/auth/services/auth_service.dart';
import '../../../../core/theme/glass_card.dart';
import 'package:zero_smoke/features/auth/providers/auth_provider.dart';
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
  bool _rememberPassword = false;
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
    _rememberEmail = prefs.rememberEmail;
    _rememberPassword = prefs.rememberPassword;
    
    final String? email = _rememberEmail ? await prefs.savedEmail : "";
    final String? password = _rememberPassword ? await prefs.savedPassword : "";
    
    if (mounted) {
      setState(() {
        _emailController.text = email ?? "";
        _passwordController.text = password ?? "";
      });
    }

    if (_isLogin && _rememberEmail && _rememberPassword && 
        _emailController.text.isNotEmpty && _passwordController.text.isNotEmpty) {
      if (mounted) unawaited(_submit(skipValidation: true));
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
      if (_rememberPassword) await prefs.savePassword(password);
      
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
    // final theme = Theme.of(context);
    final AppLocalizations l10n = AppLocalizations.of(context)!;

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: <Widget>[
          // Background Motivation Image
          Positioned.fill(
            child: Image.network(
              'https://images.unsplash.com/photo-1506744038136-46273834b3fb?q=80&w=1920&auto=format&fit=crop',
              fit: BoxFit.cover,
              errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) => Container(color: const Color(0xFF0D1B2A)),
            ),
          ),
          // Dark Gradient Overlay
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Colors.black.withValues(alpha: 0.3),
                    Colors.black.withValues(alpha: 0.6),
                  ],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 30),
                child: _buildAnimatedItem(0, 
                  GlassCard(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
                    borderRadius: 32,
                    blur: 20,
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            _isLogin ? l10n.login : l10n.signUp,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _isLogin 
                                ? l10n.welcomeBackSubtitle 
                                : l10n.signUpSubtitle,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              color: Colors.white70,
                            ),
                          ),
                          const SizedBox(height: 30),

                          _buildTextField(
                            controller: _emailController,
                            hint: l10n.emailHint,
                            icon: Icons.person_outline_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 16),
                          _buildTextField(
                            controller: _passwordController,
                            hint: l10n.passwordHint,
                            icon: _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                            isPasswordField: true,
                            obscureText: _obscurePassword,
                            onIconTap: () => setState(() => _obscurePassword = !_obscurePassword),
                          ),
                          
                          const SizedBox(height: 16),
                          _buildCheckbox(
                            label: l10n.rememberMe,
                            value: _rememberEmail,
                            onChanged: (bool? val) {
                              setState(() {
                                _rememberEmail = val!;
                                _rememberPassword = val;
                              });
                              ref.read(preferencesServiceProvider).setRememberEmail(val!);
                              ref.read(preferencesServiceProvider).setRememberPassword(val);
                            },
                          ),

                          if (_errorMessage != null) ...<Widget>[
                            const SizedBox(height: 16),
                            Text(
                              _errorMessage!,
                              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
                            ),
                          ],

                          const SizedBox(height: 24),
                          
                          // Gradient Login Button
                          GestureDetector(
                            onTap: _isLoading ? null : () => _submit(),
                            child: Container(
                              width: double.infinity,
                              height: 56,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                gradient: const LinearGradient(
                                  colors: <Color>[
                                    Color(0xFFB5C92B), // Yellowish Green
                                    Color(0xFF38B273), // Emerald Green
                                  ],
                                ),
                                boxShadow: <BoxShadow>[
                                  BoxShadow(
                                    color: const Color(0xFF38B273).withValues(alpha: 0.3),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 24,
                                        width: 24,
                                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                      )
                                    : Text(
                                        _isLogin ? l10n.login : l10n.signUp,
                                        style: GoogleFonts.plusJakartaSans(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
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
                                Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  child: Text(
                                    l10n.orContinueWith,
                                    style: GoogleFonts.plusJakartaSans(
                                      color: Colors.white38,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: Colors.white.withValues(alpha: 0.1))),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildSocialButton(
                              icon: Icons.g_mobiledata_rounded,
                              label: l10n.signInWithGoogle,
                              onTap: () async {
                                if (_isLoading) return;
                                setState(() {
                                  _isLoading = true;
                                  _errorMessage = null;
                                });
                                try {
                                  await ref.read(authServiceProvider).signInWithGoogle();
                                } catch (e) {
                                  setState(() => _errorMessage = e.toString());
                                } finally {
                                  if (mounted) setState(() => _isLoading = false);
                                }
                              },
                            ),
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
                                  style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13),
                                  children: <InlineSpan>[
                                    TextSpan(text: _isLogin ? l10n.dontHaveAccount : l10n.alreadyHaveAccount),
                                    TextSpan(
                                      text: _isLogin ? l10n.signupText : l10n.login,
                                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),
                          Center(
                            child: Text(
                              l10n.createdBy,
                              style: GoogleFonts.plusJakartaSans(
                                color: Colors.white30,
                                fontSize: 11,
                                fontStyle: FontStyle.italic,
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
        ],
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
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          height: 56,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(icon, color: Colors.white, size: 32),
              const SizedBox(width: 12),
              Text(
                label,
                style: GoogleFonts.plusJakartaSans(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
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
      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(color: Colors.white54, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        suffixIcon: GestureDetector(
          onTap: onIconTap,
          child: Icon(icon, color: Colors.white60, size: 22),
        ),
        filled: false,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.white, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
        ),
      ),
      validator: validator,
    );
  }

  Widget _buildCheckbox({
    required String label,
    required bool value,
    required ValueChanged<bool?> onChanged,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Theme(
          data: ThemeData(unselectedWidgetColor: Colors.white30),
          child: Checkbox(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFF38B273),
            checkColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          ),
        ),
        Text(
          label,
          style: GoogleFonts.plusJakartaSans(color: Colors.white70, fontSize: 13),
        ),
      ],
    );
  }
}
