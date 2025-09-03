import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../theme/app_theme.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;
  DateTime? _selectedDateOfBirth;
  String _selectedCurrency = 'USD';
  String _selectedSplitMethod = 'equal';

  final List<String> _currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'CAD',
    'AUD',
    'JPY',
  ];
  final List<String> _splitMethods = [
    'equal',
    'percentage',
    'amount',
    'shares',
  ];

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _nameController = TextEditingController(text: user?.name ?? '');
    _phoneController = TextEditingController(text: user?.phone ?? '');
    _bioController = TextEditingController(text: user?.bio ?? '');
    _selectedDateOfBirth = user?.dateOfBirth;
    _selectedCurrency = user?.currency ?? 'USD';
    _selectedSplitMethod = user?.defaultSplitMethod ?? 'equal';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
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
            middle: const Text('Edit Profile'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: authProvider.isLoading ? null : _saveProfile,
              child: authProvider.isLoading
                  ? const CupertinoActivityIndicator()
                  : Text(
                      'Save',
                      style: TextStyle(
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile Avatar
                  _buildProfileAvatar(isDark),

                  const SizedBox(height: 30),

                  // Form Fields
                  _buildFormSection(isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileAvatar(bool isDark) {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTheme.primaryBlue.withOpacity(0.1),
          ),
          child: Icon(
            CupertinoIcons.person_fill,
            size: 50,
            color: AppTheme.primaryBlue,
          ),
        ),
        const SizedBox(height: 12),
        CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            _showComingSoonAlert('Change Photo');
          },
          child: Text(
            'Change Photo',
            style: TextStyle(color: AppTheme.primaryBlue, fontSize: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildFormSection(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          _buildTextField(
            controller: _nameController,
            label: 'Full Name',
            placeholder: 'Enter your full name',
            isDark: isDark,
          ),
          _buildDivider(isDark),
          _buildTextField(
            controller: _phoneController,
            label: 'Phone Number',
            placeholder: 'Enter your phone number',
            isDark: isDark,
            keyboardType: TextInputType.phone,
          ),
          _buildDivider(isDark),
          _buildTextField(
            controller: _bioController,
            label: 'Bio',
            placeholder: 'Tell us about yourself',
            isDark: isDark,
            maxLines: 3,
          ),
          _buildDivider(isDark),
          _buildDatePicker(isDark),
          _buildDivider(isDark),
          _buildCurrencyPicker(isDark),
          _buildDivider(isDark),
          _buildSplitMethodPicker(isDark),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String placeholder,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: AppTheme.callout.copyWith(
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CupertinoTextField(
              controller: controller,
              placeholder: placeholder,
              keyboardType: keyboardType,
              maxLines: maxLines,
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              'Birthday',
              style: AppTheme.callout.copyWith(
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              onPressed: () => _showDatePicker(),
              child: Text(
                _selectedDateOfBirth != null
                    ? '${_selectedDateOfBirth!.day}/${_selectedDateOfBirth!.month}/${_selectedDateOfBirth!.year}'
                    : 'Select date',
                style: AppTheme.body.copyWith(
                  color: _selectedDateOfBirth != null
                      ? (isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText)
                      : (isDark
                            ? AppTheme.darkTertiaryText
                            : AppTheme.lightTertiaryText),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrencyPicker(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              'Currency',
              style: AppTheme.callout.copyWith(
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              onPressed: () => _showCurrencyPicker(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCurrency,
                    style: AppTheme.body.copyWith(
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: isDark
                        ? AppTheme.darkTertiaryText
                        : AppTheme.lightTertiaryText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSplitMethodPicker(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              'Split Method',
              style: AppTheme.callout.copyWith(
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: CupertinoButton(
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
              onPressed: () => _showSplitMethodPicker(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedSplitMethod.capitalize(),
                    style: AppTheme.body.copyWith(
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: isDark
                        ? AppTheme.darkTertiaryText
                        : AppTheme.lightTertiaryText,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
    );
  }

  void _showDatePicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Done'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoDatePicker(
                mode: CupertinoDatePickerMode.date,
                initialDateTime:
                    _selectedDateOfBirth ??
                    DateTime.now().subtract(const Duration(days: 365 * 20)),
                maximumDate: DateTime.now(),
                onDateTimeChanged: (date) {
                  setState(() {
                    _selectedDateOfBirth = date;
                  });
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencyPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Done'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 32,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedCurrency = _currencies[index];
                  });
                },
                children: _currencies
                    .map((currency) => Text(currency))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSplitMethodPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 300,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  CupertinoButton(
                    child: const Text('Cancel'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  CupertinoButton(
                    child: const Text('Done'),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: CupertinoPicker(
                itemExtent: 32,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedSplitMethod = _splitMethods[index];
                  });
                },
                children: _splitMethods
                    .map((method) => Text(method.capitalize()))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveProfile() async {
    final authProvider = context.read<AuthProvider>();

    final success = await authProvider.updateProfile(
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      phone: _phoneController.text.trim().isEmpty
          ? null
          : _phoneController.text.trim(),
      bio: _bioController.text.trim().isEmpty
          ? null
          : _bioController.text.trim(),
      dateOfBirth: _selectedDateOfBirth,
      currency: _selectedCurrency,
      defaultSplitMethod: _selectedSplitMethod,
    );

    if (success) {
      _showSuccessAlert('Profile updated successfully!');
    } else {
      _showErrorAlert(authProvider.errorMessage ?? 'Failed to update profile');
    }
  }

  void _showSuccessAlert(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop(); // Go back to profile screen
            },
          ),
        ],
      ),
    );
  }

  void _showErrorAlert(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Error'),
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

  void _showComingSoonAlert(String feature) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(feature),
        content: const Text('This feature is coming soon!'),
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

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}
