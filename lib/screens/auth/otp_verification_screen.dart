import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class OTPVerificationScreen extends StatefulWidget {
  final String email;

  const OTPVerificationScreen({super.key, required this.email});

  @override
  State<OTPVerificationScreen> createState() => _OTPVerificationScreenState();
}

class _OTPVerificationScreenState extends State<OTPVerificationScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (index) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  void dispose() {
    for (var controller in _otpControllers) {
      controller.dispose();
    }
    for (var node in _focusNodes) {
      node.dispose();
    }
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  String get _otpCode {
    return _otpControllers.map((controller) => controller.text).join();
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
            middle: const Text('Verify Code'),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 20),

                  // Icon
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                    ),
                    child: Icon(
                      CupertinoIcons.checkmark_shield,
                      size: 40,
                      color: AppTheme.primaryBlue,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Title
                  Text(
                    'Enter Verification Code',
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
                    'We sent a 6-digit code to\n${widget.email}',
                    style: AppTheme.body.copyWith(
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                    ),
                    textAlign: TextAlign.center,
                  ),

                  const SizedBox(height: 40),

                  // OTP Input
                  _buildOTPInput(isDark),

                  const SizedBox(height: 30),

                  // New Password Section
                  _buildPasswordSection(isDark),

                  const SizedBox(height: 30),

                  // Reset Password Button
                  SizedBox(
                    height: 50,
                    child: CupertinoButton.filled(
                      onPressed: authProvider.isLoading ? null : _resetPassword,
                      child: authProvider.isLoading
                          ? const CupertinoActivityIndicator(
                              color: CupertinoColors.white,
                            )
                          : const Text('Reset Password'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Resend Code
                  CupertinoButton(
                    onPressed: authProvider.isLoading ? null : _resendOTP,
                    child: Text(
                      'Didn\'t receive the code? Resend',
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

  Widget _buildOTPInput(bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(6, (index) {
        return Container(
          width: 45,
          height: 55,
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _otpControllers[index].text.isNotEmpty
                  ? AppTheme.primaryBlue
                  : (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator),
              width: 2,
            ),
          ),
          child: CupertinoTextField(
            controller: _otpControllers[index],
            focusNode: _focusNodes[index],
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            maxLength: 1,
            decoration: const BoxDecoration(),
            style: AppTheme.title2.copyWith(
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
            ),
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (value) {
              if (value.isNotEmpty && index < 5) {
                _focusNodes[index + 1].requestFocus();
              } else if (value.isEmpty && index > 0) {
                _focusNodes[index - 1].requestFocus();
              }
              setState(() {});
            },
          ),
        );
      }),
    );
  }

  Widget _buildPasswordSection(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          // New Password
          CupertinoTextField(
            controller: _passwordController,
            placeholder: 'New Password',
            obscureText: !_isPasswordVisible,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                CupertinoIcons.lock,
                color: isDark
                    ? AppTheme.darkTertiaryText
                    : AppTheme.lightTertiaryText,
              ),
            ),
            suffix: CupertinoButton(
              padding: const EdgeInsets.only(right: 16),
              onPressed: () {
                setState(() {
                  _isPasswordVisible = !_isPasswordVisible;
                });
              },
              child: Icon(
                _isPasswordVisible
                    ? CupertinoIcons.eye_slash
                    : CupertinoIcons.eye,
                color: isDark
                    ? AppTheme.darkTertiaryText
                    : AppTheme.lightTertiaryText,
              ),
            ),
          ),

          // Divider
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            height: 1,
            color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
          ),

          // Confirm Password
          CupertinoTextField(
            controller: _confirmPasswordController,
            placeholder: 'Confirm New Password',
            obscureText: !_isConfirmPasswordVisible,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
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
                CupertinoIcons.lock,
                color: isDark
                    ? AppTheme.darkTertiaryText
                    : AppTheme.lightTertiaryText,
              ),
            ),
            suffix: CupertinoButton(
              padding: const EdgeInsets.only(right: 16),
              onPressed: () {
                setState(() {
                  _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                });
              },
              child: Icon(
                _isConfirmPasswordVisible
                    ? CupertinoIcons.eye_slash
                    : CupertinoIcons.eye,
                color: isDark
                    ? AppTheme.darkTertiaryText
                    : AppTheme.lightTertiaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _resetPassword() async {
    if (_otpCode.length != 6) {
      _showAlert('Error', 'Please enter the complete 6-digit code');
      return;
    }

    if (_passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showAlert('Error', 'Please fill in all password fields');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showAlert('Error', 'Passwords do not match');
      return;
    }

    if (_passwordController.text.length < 6) {
      _showAlert('Error', 'Password must be at least 6 characters long');
      return;
    }

    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.resetPasswordOTP(
      email: widget.email,
      otp: _otpCode,
      newPassword: _passwordController.text,
    );

    if (success) {
      HapticFeedback.lightImpact();
      _showSuccessAlert();
    } else {
      // Show error message
      if (authProvider.errorMessage != null) {
        _showAlert('Error', authProvider.errorMessage!);
      }
    }
  }

  void _resendOTP() async {
    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.forgotPasswordOTP(widget.email);

    if (success) {
      HapticFeedback.lightImpact();
      _showAlert('Success', 'Verification code sent again');

      // Clear OTP fields
      for (var controller in _otpControllers) {
        controller.clear();
      }
      _focusNodes[0].requestFocus();
    } else {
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

  void _showSuccessAlert() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Success'),
        content: const Text(
          'Your password has been reset successfully. Please log in with your new password.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () {
              // Go back to login screen
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
          ),
        ],
      ),
    );
  }
}
