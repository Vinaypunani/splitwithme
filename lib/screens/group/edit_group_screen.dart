import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';

class EditGroupScreen extends StatefulWidget {
  final ApiGroup group;

  const EditGroupScreen({super.key, required this.group});

  @override
  State<EditGroupScreen> createState() => _EditGroupScreenState();
}

class _EditGroupScreenState extends State<EditGroupScreen> {
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late String _selectedCurrency;
  late String _selectedCategory;

  final List<String> _currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'CAD',
    'AUD',
    'JPY',
  ];
  final List<String> _categories = [
    'trip',
    'home',
    'couple',
    'friends',
    'work',
    'other',
  ];

  final Map<String, String> _categoryDisplayNames = {
    'trip': 'Trip',
    'home': 'Home',
    'couple': 'Couple',
    'friends': 'Friends',
    'work': 'Work',
    'other': 'Other',
  };

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.group.name);
    _descriptionController = TextEditingController(
      text: widget.group.description ?? '',
    );
    _selectedCurrency = widget.group.currency;
    _selectedCategory = widget.group.category;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _showCurrencyPicker() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoPicker(
            magnification: 1.22,
            squeeze: 1.2,
            useMagnifier: true,
            itemExtent: 32.0,
            scrollController: FixedExtentScrollController(
              initialItem: _currencies.indexOf(_selectedCurrency),
            ),
            onSelectedItemChanged: (int selectedItem) {
              setState(() {
                _selectedCurrency = _currencies[selectedItem];
              });
            },
            children: List<Widget>.generate(_currencies.length, (int index) {
              return Center(child: Text(_currencies[index]));
            }),
          ),
        ),
      ),
    );
  }

  void _showCategoryPicker() {
    showCupertinoModalPopup<void>(
      context: context,
      builder: (BuildContext context) => Container(
        height: 216,
        padding: const EdgeInsets.only(top: 6.0),
        margin: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: SafeArea(
          top: false,
          child: CupertinoPicker(
            magnification: 1.22,
            squeeze: 1.2,
            useMagnifier: true,
            itemExtent: 32.0,
            scrollController: FixedExtentScrollController(
              initialItem: _categories.indexOf(_selectedCategory),
            ),
            onSelectedItemChanged: (int selectedItem) {
              setState(() {
                _selectedCategory = _categories[selectedItem];
              });
            },
            children: List<Widget>.generate(_categories.length, (int index) {
              return Center(
                child: Text(
                  _categoryDisplayNames[_categories[index]] ??
                      _categories[index],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _saveChanges() async {
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter a group name');
      return;
    }

    final groupProvider = context.read<GroupProvider>();

    final updates = <String, dynamic>{};

    if (_nameController.text.trim() != widget.group.name) {
      updates['name'] = _nameController.text.trim();
    }

    final newDescription = _descriptionController.text.trim();
    if (newDescription != (widget.group.description ?? '')) {
      updates['description'] = newDescription.isEmpty ? null : newDescription;
    }

    if (_selectedCurrency != widget.group.currency) {
      updates['currency'] = _selectedCurrency;
    }

    if (_selectedCategory != widget.group.category) {
      updates['category'] = _selectedCategory;
    }

    if (updates.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final success = await groupProvider.updateGroup(widget.group.id, updates);

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSuccess('Group updated successfully!');
    } else {
      _showError(groupProvider.errorMessage ?? 'Failed to update group');
    }
  }

  void _showError(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<GroupProvider>(
      builder: (context, groupProvider, child) {
        return CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: const Text('Edit Group'),
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            trailing: groupProvider.isLoading
                ? const CupertinoActivityIndicator()
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _saveChanges,
                    child: Text(
                      'Save',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                  ),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Group Name
                  _buildSection(
                    title: 'Group Name',
                    child: CupertinoTextField(
                      controller: _nameController,
                      placeholder: 'Enter group name',
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkCardBackground
                            : AppTheme.lightCardBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                      maxLength: 50,
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 24),

                  // Description
                  _buildSection(
                    title: 'Description (Optional)',
                    child: CupertinoTextField(
                      controller: _descriptionController,
                      placeholder: 'What\'s this group for?',
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkCardBackground
                            : AppTheme.lightCardBackground,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                      maxLines: 3,
                      maxLength: 200,
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 24),

                  // Currency Selection
                  _buildSection(
                    title: 'Currency',
                    child: GestureDetector(
                      onTap: _showCurrencyPicker,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkCardBackground
                              : AppTheme.lightCardBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _selectedCurrency,
                              style: TextStyle(
                                color: isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText,
                                fontSize: 16,
                              ),
                            ),
                            Icon(
                              CupertinoIcons.chevron_right,
                              color: isDark
                                  ? AppTheme.darkSecondaryText
                                  : AppTheme.lightSecondaryText,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 24),

                  // Category Selection
                  _buildSection(
                    title: 'Category',
                    child: GestureDetector(
                      onTap: _showCategoryPicker,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkCardBackground
                              : AppTheme.lightCardBackground,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _categoryDisplayNames[_selectedCategory] ??
                                  _selectedCategory,
                              style: TextStyle(
                                color: isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText,
                                fontSize: 16,
                              ),
                            ),
                            Icon(
                              CupertinoIcons.chevron_right,
                              color: isDark
                                  ? AppTheme.darkSecondaryText
                                  : AppTheme.lightSecondaryText,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 32),

                  // Warning Text
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryOrange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.exclamationmark_triangle,
                          color: AppTheme.primaryOrange,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Changes will be visible to all group members. Currency changes may affect existing expenses.',
                            style: TextStyle(
                              color: AppTheme.primaryOrange,
                              fontSize: 14,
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
        );
      },
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(
            title,
            style: TextStyle(
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        child,
      ],
    );
  }
}
