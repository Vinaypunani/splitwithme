import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';
import 'otp_verification_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        return CupertinoPageScaffold(
          backgroundColor: isDark
              ? AppTheme.darkBackground
              : AppTheme.lightBackground,
          navigationBar: CupertinoNavigationBar(
            backgroundColor: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            leading: CupertinoNavigationBarBackButton(
              color: AppTheme.primaryBlue,
              onPressed: () => Navigator.of(context).pop(),
            ),
            middle: const Text('Forgot Password'),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 40),

                  // Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                    ),
                    child: Icon(
                      CupertinoIcons.lock_shield,
                      size: 40,
                      color: AppTheme.primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Title
                  Text(
                    'Reset Your Password',
                    style: AppTheme.largeTitle.copyWith(
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 12),

                  // Subtitle
                  Text(
                    'Enter your email address and we\'ll send you a verification code to reset your password.',
                    style: AppTheme.body.copyWith(
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // Email Input
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkCardBackground
                          : AppTheme.lightCardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: CupertinoTextField(
                      controller: _emailController,
                      placeholder: 'Email Address',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: const BoxDecoration(),
                      style: AppTheme.body.copyWith(
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                      placeholderStyle: AppTheme.body.copyWith(
                        color: isDark
                            ? AppTheme.darkTertiaryText
                            : AppTheme.lightTertiaryText,
                      ),
                      prefix: Padding(
                        padding: const EdgeInsets.only(left: 16),
                        child: Icon(
                          CupertinoIcons.mail,
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Send Code Button
                  SizedBox(
                    height: 50,
                    child: CupertinoButton.filled(
                      onPressed: authProvider.isLoading ? null : _sendOTP,
                      child: authProvider.isLoading
                          ? const CupertinoActivityIndicator(
                              color: CupertinoColors.white,
                            )
                          : const Text('Send Verification Code'),
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Back to Login
                  CupertinoButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Back to Login',
                      style: AppTheme.callout.copyWith(
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _sendOTP() async {
    if (_emailController.text.isEmpty) {
      _showAlert('Error', 'Please enter your email address');
      return;
    }

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.forgotPasswordOTP(
      _emailController.text.trim(),
    );

    if (success) {
      HapticFeedback.lightImpact();
      // Navigate to OTP verification screen
      Navigator.of(context).push(
        CupertinoPageRoute(
          builder: (context) =>
              OTPVerificationScreen(email: _emailController.text.trim()),
        ),
      );
    } else {
      // Show error message
      if (authProvider.errorMessage != null) {
        _showAlert('Error', authProvider.errorMessage!);
      }
    }
  }

  void _showAlert(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
