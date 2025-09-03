import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';

class CreateGroupScreen extends StatefulWidget {
  const CreateGroupScreen({super.key});

  @override
  State<CreateGroupScreen> createState() => _CreateGroupScreenState();
}

class _CreateGroupScreenState extends State<CreateGroupScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _searchController = TextEditingController();

  String _selectedCurrency = 'USD';
  String _selectedCategory = 'friends';

  List<ApiUser> _allUsers = [];
  List<ApiUser> _filteredUsers = [];
  List<ApiUser> _selectedMembers = [];
  bool _isLoadingUsers = false;
  bool _showMemberSearch = false;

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
    _loadAllUsers();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadAllUsers() async {
    setState(() {
      _isLoadingUsers = true;
    });

    try {
      final response = await ApiService.getAllUsers(limit: 100);
      if (response.success && response.data != null) {
        setState(() {
          _allUsers = response.data!;
          _filteredUsers = _allUsers;
        });
      }
    } catch (e) {
      print('Error loading users: $e');
    } finally {
      setState(() {
        _isLoadingUsers = false;
      });
    }
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _allUsers;
      } else {
        _filteredUsers = _allUsers
            .where(
              (user) =>
                  user.name.toLowerCase().contains(query) ||
                  user.email.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  void _toggleMemberSelection(ApiUser user) {
    setState(() {
      if (_selectedMembers.any((member) => member.id == user.id)) {
        _selectedMembers.removeWhere((member) => member.id == user.id);
      } else {
        _selectedMembers.add(user);
      }
    });
    HapticFeedback.lightImpact();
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

  void _createGroup() async {
    if (_nameController.text.trim().isEmpty) {
      _showError('Please enter a group name');
      return;
    }

    final groupProvider = context.read<GroupProvider>();
    final authProvider = context.read<AuthProvider>();

    if (authProvider.user == null) {
      _showError('You must be logged in to create a group');
      return;
    }

    final memberIds = _selectedMembers.map((member) => member.id).toList();

    final success = await groupProvider.createGroup(
      name: _nameController.text.trim(),
      description: _descriptionController.text.trim().isEmpty
          ? null
          : _descriptionController.text.trim(),
      currency: _selectedCurrency,
      category: _selectedCategory,
      members: memberIds.isNotEmpty ? memberIds : null,
    );

    if (!mounted) return;

    if (success) {
      Navigator.of(context).pop();
      _showSuccess('Group created successfully!');
    } else {
      _showError(groupProvider.errorMessage ?? 'Failed to create group');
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
            middle: const Text('Create Group'),
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            trailing: groupProvider.isLoading
                ? const CupertinoActivityIndicator()
                : CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: _createGroup,
                    child: Text(
                      'Create',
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

                  const SizedBox(height: 24),

                  // Members Selection
                  _buildSection(
                    title: 'Members (Optional)',
                    child: Column(
                      children: [
                        // Add Members Button
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              _showMemberSearch = !_showMemberSearch;
                            });
                          },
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
                                  _selectedMembers.isEmpty
                                      ? 'Add members'
                                      : '${_selectedMembers.length} member${_selectedMembers.length != 1 ? 's' : ''} selected',
                                  style: TextStyle(
                                    color: isDark
                                        ? AppTheme.darkPrimaryText
                                        : AppTheme.lightPrimaryText,
                                    fontSize: 16,
                                  ),
                                ),
                                Icon(
                                  _showMemberSearch
                                      ? CupertinoIcons.chevron_up
                                      : CupertinoIcons.chevron_down,
                                  color: isDark
                                      ? AppTheme.darkSecondaryText
                                      : AppTheme.lightSecondaryText,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Selected Members Display
                        if (_selectedMembers.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryBlue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: _selectedMembers.map((member) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue,
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        member.name,
                                        style: const TextStyle(
                                          color: CupertinoColors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () =>
                                            _toggleMemberSelection(member),
                                        child: const Icon(
                                          CupertinoIcons.xmark,
                                          color: CupertinoColors.white,
                                          size: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],

                        // Member Search
                        if (_showMemberSearch) ...[
                          const SizedBox(height: 12),
                          CupertinoTextField(
                            controller: _searchController,
                            placeholder: 'Search users...',
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkCardBackground
                                  : AppTheme.lightCardBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.darkSeparator
                                    : AppTheme.lightSeparator,
                              ),
                            ),
                            style: TextStyle(
                              color: isDark
                                  ? AppTheme.darkPrimaryText
                                  : AppTheme.lightPrimaryText,
                            ),
                            prefix: Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: Icon(
                                CupertinoIcons.search,
                                color: isDark
                                    ? AppTheme.darkSecondaryText
                                    : AppTheme.lightSecondaryText,
                                size: 18,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            constraints: const BoxConstraints(maxHeight: 200),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkCardBackground
                                  : AppTheme.lightCardBackground,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: isDark
                                    ? AppTheme.darkSeparator
                                    : AppTheme.lightSeparator,
                              ),
                            ),
                            child: _isLoadingUsers
                                ? const Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(20),
                                      child: CupertinoActivityIndicator(),
                                    ),
                                  )
                                : _filteredUsers.isEmpty
                                ? Center(
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Text(
                                        'No users found',
                                        style: TextStyle(
                                          color: isDark
                                              ? AppTheme.darkSecondaryText
                                              : AppTheme.lightSecondaryText,
                                        ),
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    shrinkWrap: true,
                                    itemCount: _filteredUsers.length,
                                    itemBuilder: (context, index) {
                                      final user = _filteredUsers[index];
                                      final isSelected = _selectedMembers.any(
                                        (member) => member.id == user.id,
                                      );

                                      return GestureDetector(
                                        onTap: () =>
                                            _toggleMemberSelection(user),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? AppTheme.primaryBlue
                                                      .withOpacity(0.1)
                                                : Colors.transparent,
                                          ),
                                          child: Row(
                                            children: [
                                              // Avatar
                                              Container(
                                                width: 36,
                                                height: 36,
                                                decoration: BoxDecoration(
                                                  color: AppTheme.primaryBlue
                                                      .withOpacity(0.2),
                                                  borderRadius:
                                                      BorderRadius.circular(18),
                                                ),
                                                child: Center(
                                                  child: Text(
                                                    user.name.isNotEmpty
                                                        ? user.name[0]
                                                              .toUpperCase()
                                                        : '?',
                                                    style: TextStyle(
                                                      color:
                                                          AppTheme.primaryBlue,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              // User Info
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      user.name,
                                                      style: TextStyle(
                                                        color: isDark
                                                            ? AppTheme
                                                                  .darkPrimaryText
                                                            : AppTheme
                                                                  .lightPrimaryText,
                                                        fontWeight:
                                                            FontWeight.w500,
                                                      ),
                                                    ),
                                                    Text(
                                                      user.email,
                                                      style: TextStyle(
                                                        color: isDark
                                                            ? AppTheme
                                                                  .darkSecondaryText
                                                            : AppTheme
                                                                  .lightSecondaryText,
                                                        fontSize: 13,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Selection Indicator
                                              if (isSelected)
                                                Icon(
                                                  CupertinoIcons
                                                      .checkmark_circle_fill,
                                                  color: AppTheme.primaryBlue,
                                                  size: 20,
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                          ),
                        ],
                      ],
                    ),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 32),

                  // Info Text
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          CupertinoIcons.info_circle,
                          color: AppTheme.primaryBlue,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'You\'ll be the admin of this group. You can add more members later using the invite code.',
                            style: TextStyle(
                              color: AppTheme.primaryBlue,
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
