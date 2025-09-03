import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';

class AddExpenseScreen extends StatefulWidget {
  final Group? group;

  const AddExpenseScreen({super.key, this.group});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();

  String? _selectedCategory;
  String? _selectedPayer;
  List<String> _selectedSplitWith = [];
  Group? _selectedGroup;

  final List<String> _categories = [
    'Food',
    'Transport',
    'Accommodation',
    'Entertainment',
    'Utilities',
    'Shopping',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    _selectedGroup = widget.group;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final appState = context.read<AppStateProvider>();
      _selectedPayer = appState.currentUser?.id;
      if (_selectedGroup != null) {
        _selectedSplitWith = List.from(_selectedGroup!.members);
      } else {
        _selectedSplitWith = [appState.currentUser?.id ?? ''];
      }
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void _saveExpense() {
    if (_descriptionController.text.isEmpty ||
        _amountController.text.isEmpty ||
        _selectedPayer == null ||
        _selectedSplitWith.isEmpty) {
      _showAlert('Error', 'Please fill in all required fields');
      return;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showAlert('Error', 'Please enter a valid amount');
      return;
    }

    final appState = context.read<AppStateProvider>();
    final newExpense = Expense(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      description: _descriptionController.text,
      amount: amount,
      paidBy: _selectedPayer!,
      splitWith: _selectedSplitWith,
      date: DateTime.now(),
      category: _selectedCategory,
      groupId: _selectedGroup?.id,
    );

    appState.addExpense(newExpense);
    HapticFeedback.lightImpact();
    Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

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
        middle: const Text('Add Expense'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saveExpense,
          child: Text(
            'Save',
            style: AppTheme.callout.copyWith(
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
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Description field
              _buildSection(
                title: 'Description',
                child: _buildTextField(
                  controller: _descriptionController,
                  placeholder: 'What did you spend on?',
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),

              // Amount field
              _buildSection(
                title: 'Amount',
                child: _buildTextField(
                  controller: _amountController,
                  placeholder: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  prefix: Text(
                    '\$',
                    style: AppTheme.body.copyWith(
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                ),
              ),

              // Category selection
              _buildSection(
                title: 'Category (Optional)',
                child: _buildCategorySelector(),
              ),

              // Group selection (if not pre-selected)
              if (widget.group == null)
                _buildSection(
                  title: 'Group (Optional)',
                  child: _buildGroupSelector(),
                ),

              // Paid by selection
              _buildSection(title: 'Paid by', child: _buildPayerSelector()),

              // Split with selection
              _buildSection(
                title: 'Split with',
                child: _buildSplitWithSelector(),
              ),

              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: AppTheme.headline.copyWith(
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
        const SizedBox(height: 12),
        child,
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String placeholder,
    TextInputType? keyboardType,
    TextCapitalization? textCapitalization,
    Widget? prefix,
  }) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
          width: 1,
        ),
      ),
      child: CupertinoTextField(
        controller: controller,
        placeholder: placeholder,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization ?? TextCapitalization.none,
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(),
        style: AppTheme.body.copyWith(
          color: isDark ? AppTheme.darkPrimaryText : AppTheme.lightPrimaryText,
        ),
        placeholderStyle: AppTheme.body.copyWith(
          color: isDark
              ? AppTheme.darkSecondaryText
              : AppTheme.lightSecondaryText,
        ),
        prefix: prefix != null
            ? Padding(padding: const EdgeInsets.only(left: 16), child: prefix)
            : null,
      ),
    );
  }

  Widget _buildCategorySelector() {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
          width: 1,
        ),
      ),
      child: CupertinoButton(
        padding: const EdgeInsets.all(16),
        onPressed: () {
          _showCategoryPicker();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _selectedCategory ?? 'Select category',
              style: AppTheme.body.copyWith(
                color: _selectedCategory != null
                    ? (isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText)
                    : (isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_down,
              size: 16,
              color: isDark
                  ? AppTheme.darkTertiaryText
                  : AppTheme.lightTertiaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGroupSelector() {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
              width: 1,
            ),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.all(16),
            onPressed: () {
              _showGroupPicker(appState.groups);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedGroup?.name ?? 'No group',
                  style: AppTheme.body.copyWith(
                    color: isDark
                        ? AppTheme.darkPrimaryText
                        : AppTheme.lightPrimaryText,
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 16,
                  color: isDark
                      ? AppTheme.darkTertiaryText
                      : AppTheme.lightTertiaryText,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPayerSelector() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final availableUsers = _selectedGroup != null
            ? _selectedGroup!.members
                  .map((id) => appState.getUserById(id))
                  .where((user) => user != null)
                  .cast<User>()
                  .toList()
            : [
                appState.currentUser,
                ...appState.friends,
              ].where((user) => user != null).cast<User>().toList();

        final brightness = CupertinoTheme.of(context).brightness;
        final isDark = brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
              width: 1,
            ),
          ),
          child: CupertinoButton(
            padding: const EdgeInsets.all(16),
            onPressed: () {
              _showPayerPicker(availableUsers);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  availableUsers
                      .firstWhere(
                        (user) => user.id == _selectedPayer,
                        orElse: () => availableUsers.first,
                      )
                      .name,
                  style: AppTheme.body.copyWith(
                    color: isDark
                        ? AppTheme.darkPrimaryText
                        : AppTheme.lightPrimaryText,
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 16,
                  color: isDark
                      ? AppTheme.darkTertiaryText
                      : AppTheme.lightTertiaryText,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSplitWithSelector() {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final availableUsers = _selectedGroup != null
            ? _selectedGroup!.members
                  .map((id) => appState.getUserById(id))
                  .where((user) => user != null)
                  .cast<User>()
                  .toList()
            : [
                appState.currentUser,
                ...appState.friends,
              ].where((user) => user != null).cast<User>().toList();

        final brightness = CupertinoTheme.of(context).brightness;
        final isDark = brightness == Brightness.dark;

        return Container(
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
              width: 1,
            ),
          ),
          child: Column(
            children: availableUsers.map((user) {
              final isSelected = _selectedSplitWith.contains(user.id);
              return CupertinoButton(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                onPressed: () {
                  setState(() {
                    if (isSelected) {
                      _selectedSplitWith.remove(user.id);
                    } else {
                      _selectedSplitWith.add(user.id);
                    }
                  });
                },
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? CupertinoIcons.check_mark_circled_solid
                          : CupertinoIcons.circle,
                      color: isSelected
                          ? AppTheme.primaryBlue
                          : (isDark
                                ? AppTheme.darkTertiaryText
                                : AppTheme.lightTertiaryText),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        user.name,
                        style: AppTheme.body.copyWith(
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  void _showCategoryPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                itemExtent: 40,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedCategory = _categories[index];
                  });
                },
                children: _categories
                    .map((category) => Center(child: Text(category)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showGroupPicker(List<Group> groups) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                itemExtent: 40,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedGroup = index == 0 ? null : groups[index - 1];
                    if (_selectedGroup != null) {
                      _selectedSplitWith = List.from(_selectedGroup!.members);
                    } else {
                      final appState = context.read<AppStateProvider>();
                      _selectedSplitWith = [appState.currentUser?.id ?? ''];
                    }
                  });
                },
                children: [
                  const Center(child: Text('No group')),
                  ...groups.map((group) => Center(child: Text(group.name))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPayerPicker(List<User> users) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: 250,
        color: CupertinoColors.systemBackground.resolveFrom(context),
        child: Column(
          children: [
            Container(
              height: 50,
              padding: const EdgeInsets.symmetric(horizontal: 16),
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
                itemExtent: 40,
                onSelectedItemChanged: (index) {
                  setState(() {
                    _selectedPayer = users[index].id;
                  });
                },
                children: users
                    .map((user) => Center(child: Text(user.name)))
                    .toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
