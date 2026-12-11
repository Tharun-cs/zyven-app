import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../../services/google_auth_service.dart';
import '../../../services/email_otp_service.dart';
import '../providers/auth_provider.dart';

class SignUpScreen extends ConsumerStatefulWidget {
  const SignUpScreen({super.key});

  @override
  ConsumerState<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends ConsumerState<SignUpScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _collegeController = TextEditingController();
  final _degreeController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _loadingProvider;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _collegeController.dispose();
    _degreeController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleStudentSignUp() async {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final college = _collegeController.text.trim();
    final degree = _degreeController.text.trim();
    final password = _passwordController.text;
    final confirmPassword = _confirmPasswordController.text;

    if (name.isEmpty || email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in your name, student email, and password.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid student email address.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password != confirmPassword) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Passwords do not match. Please re-enter.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must be at least 6 characters long.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(authProvider.notifier).signUp(
        name: name,
        email: email,
        password: password,
        college: college.isEmpty ? 'Campus University' : college,
        degree: degree.isEmpty ? 'B.Tech Computer Science' : degree,
        year: '3rd Year',
        skills: ['Flutter', 'Python', 'React', 'Problem Solving'],
      );

      var otpSent = false;
      try {
        await emailOtpService.sendOtp(email: email);
        otpSent = true;
      } catch (otpErr) {
        debugPrint('[Auth] Optional OTP server skipped: $otpErr');
      }

      if (!mounted) return;

      if (otpSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification code sent to $email 📩'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3),
          ),
        );

        context.push(
          '/auth/verify-otp',
          extra: {
            'email': email,
            'isAdmin': false,
          },
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Account created! Welcome to Zyven 🎉'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        context.go('/home');
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      final msg = switch (e.code) {
        'email-already-in-use' => 'An account already exists with this email. Please sign in.',
        'weak-password' => 'Password is too weak. Use at least 6 characters.',
        'invalid-email' => 'Please enter a valid email address.',
        _ => e.message ?? 'Registration failed.',
      };
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(msg),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Registration error: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleGoogleSignUp() async {
    setState(() => _loadingProvider = 'Google');

    try {
      final credential = await googleAuthService.signInWithGoogle();
      final user = credential.user;

      if (user == null) {
        throw Exception('Google sign-in did not return a user.');
      }

      final email = user.email ?? '';
      final displayName =
          user.displayName ?? (email.isNotEmpty ? email.split('@').first : 'Student');
      final photoUrl = user.photoURL;

      await ref.read(authProvider.notifier).signUp(
        name: displayName,
        email: email,
        college: _collegeController.text.trim().isNotEmpty
            ? _collegeController.text.trim()
            : 'Campus University',
        degree: _degreeController.text.trim().isNotEmpty
            ? _degreeController.text.trim()
            : 'B.Tech Computer Science',
        year: '3rd Year',
        skills: ['Flutter', 'Python', 'UI/UX'],
      );

      if (photoUrl != null && photoUrl.isNotEmpty) {
        await ref.read(authProvider.notifier).updateProfile(avatarUrl: photoUrl);
      }

      var otpSent = false;
      if (email.isNotEmpty) {
        try {
          await emailOtpService.sendOtp(email: email);
          otpSent = true;
        } catch (otpErr) {
          debugPrint('[Auth] Optional OTP server skipped: $otpErr');
        }
      }

      if (!mounted) return;

      if (otpSent) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Verification code sent to $email 📩'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 3),
          ),
        );

        context.push(
          '/auth/verify-otp',
          extra: {
            'email': email,
            'isAdmin': false,
          },
        );
      } else {
        context.go('/home');
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.message ?? 'Authentication failed'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e) {
      debugPrint('[Auth] Google Sign-Up error: $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Google Sign-Up unavailable: ${e.toString().replaceAll("Exception: ", "")}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingProvider = null);
      }
    }
  }

  void _handleSocialSignUp(String provider, String _) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$provider OAuth is not enabled on the Spark plan. Please use Email/Password or Google Sign-Up.'),
        backgroundColor: AppColors.warning,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget _buildField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    bool isPassword = false,
    bool? obscureText,
    VoidCallback? onToggleObscure,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: context.textPrimaryColor,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          obscureText: isPassword ? (obscureText ?? true) : false,
          keyboardType: keyboardType,
          textAlignVertical: TextAlignVertical.center,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            color: context.textPrimaryColor,
          ),
          decoration: InputDecoration(
            filled: true,
            fillColor: context.isDark ? AppColors.darkCard : Colors.white,
            hintText: hintText,
            hintStyle: TextStyle(
              fontSize: 14,
              color: context.textMutedColor,
              fontWeight: FontWeight.normal,
            ),
            prefixIcon: Icon(
              prefixIcon,
              color: context.textSecondaryColor,
              size: 20,
            ),
            suffixIcon: isPassword
                ? IconButton(
                    icon: Icon(
                      (obscureText ?? true) ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      size: 20,
                      color: context.textSecondaryColor,
                    ),
                    onPressed: onToggleObscure,
                  )
                : null,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: context.borderColor, width: 1.1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
            ),
          ),
        ),
        const SizedBox(height: 15),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 8),

              // Top Bar: Back Button (no background) + Zyven Logo in center of page
              SizedBox(
                height: 44,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: GestureDetector(
                        onTap: () {
                          if (context.canPop()) {
                            context.pop();
                          } else {
                            context.go('/auth/signin');
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.centerLeft,
                          child: Icon(
                            Icons.arrow_back_ios_new_rounded,
                            color: context.textPrimaryColor,
                            size: 22,
                          ),
                        ),
                      ),
                    ),
                    Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFF0F0F12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: context.isDark ? const Color(0xFF27272A) : const Color(0xFFE4E4E7),
                                width: 1,
                              ),
                            ),
                            padding: const EdgeInsets.all(5),
                            child: Image.asset(
                              'assets/images/z_logo_transparent.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          RichText(
                            text: TextSpan(
                              style: AppTypography.appName(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.6,
                              ),
                              children: [
                                TextSpan(
                                  text: 'Zyv',
                                  style: TextStyle(color: context.textPrimaryColor),
                                ),
                                const TextSpan(
                                  text: 'en',
                                  style: TextStyle(color: AppColors.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Title & Subtitle
              Text(
                'Create Account 🚀',
                style: AppTypography.heading(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: context.textPrimaryColor,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Sign up to discover opportunities, hackathons & events',
                style: AppTypography.description(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: context.textSecondaryColor,
                ),
              ),

              const SizedBox(height: 24),

              // Interactive Role Switcher: Student vs Admin
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.isDark ? AppColors.darkCard : const Color(0xFFF1F3F7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 9),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(11),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.school_rounded, size: 16, color: Colors.white),
                            SizedBox(width: 6),
                            Text(
                              'Student',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => context.go('/admin/signup'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 9),
                          decoration: BoxDecoration(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(11),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.admin_panel_settings_rounded, size: 16, color: context.textSecondaryColor),
                              const SizedBox(width: 6),
                              Text(
                                'Admin',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: context.textSecondaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Fields floating directly on canvas (no double-nested card box)
              _buildField(
                label: 'Full Name',
                controller: _nameController,
                hintText: 'e.g. Jordan Smith',
                prefixIcon: Icons.person_outline_rounded,
              ),

              _buildField(
                label: 'Student Email',
                controller: _emailController,
                hintText: 'student@campus.edu',
                prefixIcon: Icons.mail_outline_rounded,
                keyboardType: TextInputType.emailAddress,
              ),

              _buildField(
                label: 'University / College',
                controller: _collegeController,
                hintText: 'e.g. Stanford University',
                prefixIcon: Icons.school_outlined,
              ),

              _buildField(
                label: 'Degree & Major',
                controller: _degreeController,
                hintText: 'e.g. B.Tech Computer Science',
                prefixIcon: Icons.workspace_premium_outlined,
              ),

              _buildField(
                label: 'Password',
                controller: _passwordController,
                hintText: 'Enter a secure password',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                obscureText: _obscurePassword,
                onToggleObscure: () => setState(() => _obscurePassword = !_obscurePassword),
              ),

              _buildField(
                label: 'Confirm Password',
                controller: _confirmPasswordController,
                hintText: 'Re-enter your password',
                prefixIcon: Icons.lock_outline_rounded,
                isPassword: true,
                obscureText: _obscureConfirmPassword,
                onToggleObscure: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
              ),

              const SizedBox(height: 6),

              // Create Student Account Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleStudentSignUp,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                        )
                      : const Text(
                          'Create Student Account',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                ),
              ),

              const SizedBox(height: 28),

              // or continue with divider
              Row(
                children: [
                  Expanded(child: Divider(color: context.borderColor, thickness: 1)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Text(
                      'or continue with',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                        color: context.textSecondaryColor,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: context.borderColor, thickness: 1)),
                ],
              ),

              const SizedBox(height: 22),

              // 3 Social Login Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSocialCard(
                      icon: Image.asset('assets/images/google_logo.png', width: 22, height: 22, fit: BoxFit.contain),
                      isLoading: _loadingProvider == 'Google',
                      onTap: _handleGoogleSignUp,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSocialCard(
                      icon: _buildMicrosoftLogo(),
                      isLoading: _loadingProvider == 'Microsoft',
                      onTap: () => _handleSocialSignUp('Microsoft', 'jordan.student@microsoft.edu'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSocialCard(
                      icon: Icon(Icons.apple, size: 26, color: context.textPrimaryColor),
                      isLoading: _loadingProvider == 'Apple',
                      onTap: () => _handleSocialSignUp('Apple', 'jordan.student@apple.com'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // Footer
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: TextStyle(
                      fontSize: 13.5,
                      color: context.textSecondaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => context.go('/auth/signin'),
                    child: const Text(
                      'Sign In',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSocialCard({
    required Widget icon,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isLoading ? null : onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: context.isDark ? AppColors.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: context.borderColor, width: 1.1),
            boxShadow: context.isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ],
          ),
          child: Center(
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primary),
                  )
                : icon,
          ),
        ),
      ),
    );
  }

  Widget _buildMicrosoftLogo() {
    const double squareSize = 8.0;
    const double gap = 2.5;
    return SizedBox(
      width: squareSize * 2 + gap,
      height: squareSize * 2 + gap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: squareSize, height: squareSize, color: const Color(0xFFF25022)),
              const SizedBox(width: gap),
              Container(width: squareSize, height: squareSize, color: const Color(0xFF7FBA00)),
            ],
          ),
          const SizedBox(height: gap),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(width: squareSize, height: squareSize, color: const Color(0xFF00A4EF)),
              const SizedBox(width: gap),
              Container(width: squareSize, height: squareSize, color: const Color(0xFFFFB900)),
            ],
          ),
        ],
      ),
    );
  }
}
