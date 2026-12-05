import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/diary_state.dart';
import '../models/theme_preset.dart';
import '../theme/app_theme.dart';
import 'main_shell_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _isLoading = false;

  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _usernameOrEmailController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  String? _errorMessage;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _usernameOrEmailController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _errorMessage = null;
    });

    final diary = DiaryProvider.of(context);
    final usernameOrEmail = _usernameOrEmailController.text.trim();
    final password = _passwordController.text.trim();

    String? authError;

    if (_isSignUp) {
      final firstName = _firstNameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final email = _emailController.text.trim();
      final confirmPassword = _confirmPasswordController.text.trim();

      if (firstName.isEmpty ||
          lastName.isEmpty ||
          usernameOrEmail.isEmpty ||
          email.isEmpty ||
          password.isEmpty) {
        setState(() {
          _errorMessage = "Please fill in all required fields to continue.";
        });
        return;
      }

      if (password != confirmPassword) {
        setState(() {
          _errorMessage = "Passwords do not match.";
        });
        return;
      }

      setState(() {
        _isLoading = true;
      });

      authError = await diary.signUp(
        firstName: firstName,
        lastName: lastName,
        username: usernameOrEmail,
        email: email,
        password: password,
      );
    } else {
      if (usernameOrEmail.isEmpty || password.isEmpty) {
        setState(() {
          _errorMessage = "Please enter both your email and password.";
        });
        return;
      }

      setState(() {
        _isLoading = true;
      });

      authError = await diary.signIn(
        email: usernameOrEmail,
        password: password,
      );
    }

    if (!mounted) return;

    if (authError != null) {
      setState(() {
        _isLoading = false;
        _errorMessage = authError;
      });
      return;
    }

    setState(() {
      _isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const MainShellScreen()),
    );
  }

  void _skipAsGuest() {
    DiaryProvider.of(context).enterGuestMode();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (ctx) => const MainShellScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diary = DiaryProvider.of(context);
    final theme = diary.currentTheme;

    return Scaffold(
      backgroundColor: theme.surface,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Top App Bar / Title
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: theme.outlineVariant,
                                width: 0.8,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.asset(
                              'assets/Tala Arawan Star Monogram.png',
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'Tala Arawan',
                            style: GoogleFonts.literata(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                              color: theme.onSurface,
                            ),
                          ),
                        ],
                      ),
                      TextButton(
                        onPressed: _skipAsGuest,
                        child: Text(
                          "Skip",
                          style: GoogleFonts.dmSans(
                            color: theme.primaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Scrapbook Icon Card Header
                  Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.topCenter,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                        decoration: BoxDecoration(
                          color: theme.cardBackground,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: theme.outlineVariant,
                            width: 0.8,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: theme.onSurface.withValues(alpha: 0.05),
                              blurRadius: 16,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: theme.surface,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: theme.outlineVariant,
                                  width: 1.0,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: theme.primaryContainer.withValues(
                                      alpha: 0.25,
                                    ),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset(
                                'assets/Tala Arawan Star Monogram.png',
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              _isSignUp ? "Create Account" : "Welcome Back",
                              style: GoogleFonts.literata(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: theme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _isSignUp
                                  ? "Join Tala Arawan to start journaling your days."
                                  : "Log in to continue your journaling journey.",
                              textAlign: TextAlign.center,
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                color: theme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Decorative Washi Tape
                      Positioned(
                        top: -8,
                        child: ScrapbookTape(
                          width: 80,
                          height: 18,
                          angle: -0.02,
                          color: theme.accentTape,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Error Banner
                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFDAD6),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFBA1A1A).withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFBA1A1A),
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _errorMessage!,
                              style: GoogleFonts.dmSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF93000A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Form Inputs
                  Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // First Name & Last Name (Sign Up only)
                        if (_isSignUp) ...[
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("First Name", theme),
                                    TextField(
                                      controller: _firstNameController,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        color: theme.onSurface,
                                      ),
                                      decoration: _buildInputDecoration(
                                        "Aria",
                                        theme,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    _buildLabel("Last Name", theme),
                                    TextField(
                                      controller: _lastNameController,
                                      style: GoogleFonts.dmSans(
                                        fontSize: 14,
                                        color: theme.onSurface,
                                      ),
                                      decoration: _buildInputDecoration(
                                        "Cruz",
                                        theme,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _buildLabel("Email Address", theme),
                          TextField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: theme.onSurface,
                            ),
                            decoration: _buildInputDecoration(
                              "aria.cruz@example.com",
                              theme,
                              icon: Icons.email_outlined,
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Username or Email
                        _buildLabel(
                          _isSignUp ? "Choose Username" : "Username or Email",
                          theme,
                        ),
                        TextField(
                          controller: _usernameOrEmailController,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: theme.onSurface,
                          ),
                          decoration: _buildInputDecoration(
                            _isSignUp
                                ? "aria_cruz"
                                : "aria.cruz or your@email.com",
                            theme,
                            icon: Icons.person_outline_rounded,
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Password Field
                        _buildLabel("Password", theme),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          style: GoogleFonts.dmSans(
                            fontSize: 14,
                            color: theme.onSurface,
                          ),
                          decoration: _buildInputDecoration(
                            "••••••••",
                            theme,
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off_outlined
                                    : Icons.visibility_outlined,
                                size: 18,
                                color: theme.onSurfaceVariant,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscurePassword = !_obscurePassword;
                                });
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),

                        // Confirm Password (Sign Up only)
                        if (_isSignUp) ...[
                          _buildLabel("Confirm Password", theme),
                          TextField(
                            controller: _confirmPasswordController,
                            obscureText: _obscureConfirmPassword,
                            style: GoogleFonts.dmSans(
                              fontSize: 14,
                              color: theme.onSurface,
                            ),
                            decoration: _buildInputDecoration(
                              "••••••••",
                              theme,
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscureConfirmPassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                  size: 18,
                                  color: theme.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscureConfirmPassword =
                                        !_obscureConfirmPassword;
                                  });
                                },
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        const SizedBox(height: 10),

                        // Primary Action Button (Log In / Create Account)
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _submit,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: theme.primaryContainer,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                              elevation: 2,
                            ),
                            child: _isLoading
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        _isSignUp ? "Create Account" : "Log In",
                                        style: GoogleFonts.dmSans(
                                          fontSize: 15,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 18,
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),

                        // Toggle Login / Sign Up Mode
                        Center(
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                _isSignUp = !_isSignUp;
                                _errorMessage = null;
                              });
                            },
                            child: RichText(
                              text: TextSpan(
                                style: GoogleFonts.dmSans(
                                  fontSize: 13,
                                  color: theme.onSurfaceVariant,
                                ),
                                children: [
                                  TextSpan(
                                    text: _isSignUp
                                        ? "Already have an account? "
                                        : "Don't have an account? ",
                                  ),
                                  TextSpan(
                                    text: _isSignUp ? "Log In" : "Sign Up",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: theme.primaryContainer,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Guest Mode Button
                        Center(
                          child: OutlinedButton.icon(
                            onPressed: _skipAsGuest,
                            icon: const Icon(Icons.menu_book_rounded, size: 16),
                            label: Text(
                              "Open Diary in Demo Mode",
                              style: GoogleFonts.dmSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: theme.onSurfaceVariant,
                              side: BorderSide(
                                color: theme.outlineVariant,
                                width: 0.8,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 18,
                                vertical: 10,
                              ),
                            ),
                          ),
                        ),
                      ],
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

  Widget _buildLabel(String text, ThemePreset theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: GoogleFonts.dmSans(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: theme.onSurfaceVariant,
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration(
    String hint,
    ThemePreset theme, {
    IconData? icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.dmSans(
        color: theme.onSurfaceVariant.withValues(alpha: 0.5),
        fontSize: 14,
      ),
      prefixIcon: icon != null
          ? Icon(
              icon,
              size: 18,
              color: theme.onSurfaceVariant.withValues(alpha: 0.7),
            )
          : null,
      suffixIcon: suffixIcon,
      fillColor: theme.surfaceContainerLow,
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: theme.outlineVariant, width: 0.8),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: theme.outlineVariant, width: 0.8),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: theme.primaryContainer, width: 1.5),
      ),
    );
  }
}
