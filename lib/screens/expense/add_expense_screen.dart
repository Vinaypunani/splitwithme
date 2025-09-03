import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';
import 'advanced_split_screen.dart';

enum SplitMethod { equally, unequally, percentages }

class PaidByMember {
  final ApiUser user;
  double amount;
  bool isSelected;

  PaidByMember({
    required this.user,
    this.amount = 0.0,
    this.isSelected = false,
  });
}

class SplitMember {
  final ApiUser user;
  double amount;
  double percentage;
  int shares;
  bool isIncluded;
  double netAmount; // What they owe (+) or are owed (-)

  SplitMember({
    required this.user,
    this.amount = 0.0,
    this.percentage = 0.0,
    this.shares = 1,
    this.isIncluded = true,
    this.netAmount = 0.0,
  });
}

class AddExpenseScreen extends StatefulWidget {
  final String? groupId;
  final ApiGroup? group;

  const AddExpenseScreen({super.key, this.groupId, this.group});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _descriptionController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  ApiGroup? _selectedGroup;
  String _selectedCurrency = 'USD';
  String _selectedCategory = 'food';
  SplitMethod _splitMethod = SplitMethod.equally;

  List<PaidByMember> _paidByMembers = [];
  List<SplitMember> _splitMembers = [];
  List<ApiGroup> _availableGroups = [];

  bool _isLoadingGroups = false;
  bool _isCreatingExpense = false;

  final List<String> _categories = [
    'food',
    'transport',
    'entertainment',
    'shopping',
    'utilities',
    'accommodation',
    'healthcare',
    'education',
    'other',
  ];

  final Map<String, String> _categoryDisplayNames = {
    'food': 'Food & Dining',
    'transport': 'Transportation',
    'entertainment': 'Entertainment',
    'shopping': 'Shopping',
    'utilities': 'Utilities',
    'accommodation': 'Accommodation',
    'healthcare': 'Healthcare',
    'education': 'Education',
    'other': 'Other',
  };

  final List<String> _currencies = [
    'USD',
    'EUR',
    'GBP',
    'INR',
    'CAD',
    'AUD',
    'JPY',
    'CNY',
    'KRW',
  ];

  @override
  void initState() {
    super.initState();
    _initializeExpenseData();

    // Add listener to amount controller to recalculate splits when amount changes
    _amountController.addListener(() {
      _recalculateSplits();
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _initializeExpenseData() async {
    final authProvider = context.read<AuthProvider>();
    final groupProvider = context.read<GroupProvider>();

    // Set default currency from user profile or group
    if (widget.group != null) {
      _selectedGroup = widget.group;
      _selectedCurrency = widget.group!.currency;
      _initializeMembersFromGroup(widget.group!);
    } else if (widget.groupId != null) {
      // Load the specific group
      await groupProvider.loadGroup(widget.groupId!);
      if (groupProvider.currentGroup != null) {
        _selectedGroup = groupProvider.currentGroup;
        _selectedCurrency = groupProvider.currentGroup!.currency;
        _initializeMembersFromGroup(groupProvider.currentGroup!);
      }
    } else {
      // Load all available groups
      await _loadAvailableGroups();
      // Set currency from user profile
      if (authProvider.user != null) {
        _selectedCurrency = authProvider.user!.currency;
      }
    }

    setState(() {});
  }

  Future<void> _loadAvailableGroups() async {
    setState(() {
      _isLoadingGroups = true;
    });

    try {
      final response = await ApiService.getGroups();
      if (response.success && response.data != null) {
        setState(() {
          _availableGroups = response.data!;
        });
      }
    } catch (e) {
      _showError('Failed to load groups: $e');
    } finally {
      setState(() {
        _isLoadingGroups = false;
      });
    }
  }

  void _initializeMembersFromGroup(ApiGroup group) {
    final currentUser = context.read<AuthProvider>().user;

    _paidByMembers = group.members
        .map(
          (member) => PaidByMember(
            user: member.user,
            isSelected:
                member.user.id == currentUser?.id, // Default to current user
          ),
        )
        .toList();

    _splitMembers = group.members
        .map(
          (member) => SplitMember(
            user: member.user,
            percentage: 100.0 / group.members.length, // Equal split by default
          ),
        )
        .toList();

    _calculateEqualSplit();
  }

  void _onGroupChanged(ApiGroup? group) {
    setState(() {
      _selectedGroup = group;
      if (group != null) {
        _selectedCurrency = group.currency;
        _initializeMembersFromGroup(group);
      } else {
        _paidByMembers.clear();
        _splitMembers.clear();
      }
    });
  }

  void _onAmountChanged() {
    if (_selectedGroup != null) {
      _recalculateSplits();
    }
  }

  void _recalculateSplits() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;

    switch (_splitMethod) {
      case SplitMethod.equally:
        _calculateEqualSplit();
        break;
      case SplitMethod.unequally:
        // Keep custom amounts as they are
        break;
      case SplitMethod.percentages:
        _calculatePercentageSplit(amount);
        break;
    }
    setState(() {});
  }

  void _calculateEqualSplit() {
    final amount = double.tryParse(_amountController.text) ?? 0.0;
    final includedMembers = _splitMembers.where((m) => m.isIncluded).length;

    if (includedMembers > 0) {
      final equalAmount = amount / includedMembers;

      for (var member in _splitMembers) {
        if (member.isIncluded) {
          // Calculate what they should pay (their fair share)
          member.amount = equalAmount;
          member.percentage = 100.0 / includedMembers;
        } else {
          member.amount = 0.0;
          member.percentage = 0.0;
        }
      }

      // Adjust amounts based on what they actually paid
      _adjustForActualPayments();
    }
  }

  void _adjustForActualPayments() {
    // Create a map of what each person actually paid
    final Map<String, double> actualPayments = {};
    for (var payer in _paidByMembers) {
      if (payer.isSelected) {
        actualPayments[payer.user.id] = payer.amount;
      }
    }

    // Calculate net amounts for each member
    for (var member in _splitMembers) {
      if (member.isIncluded) {
        final actualPaid = actualPayments[member.user.id] ?? 0.0;
        final fairShare = member.amount; // What they should pay (their split)

        // Calculate net amount: positive = they owe money, negative = they are owed money
        member.netAmount = fairShare - actualPaid;

        // Keep the original fair share amount for display
        // The netAmount will be used to show who owes what
      } else {
        member.netAmount = 0.0;
      }
    }
  }

  void _calculatePercentageSplit(double totalAmount) {
    for (var member in _splitMembers) {
      if (member.isIncluded) {
        member.amount = (totalAmount * member.percentage) / 100.0;
      } else {
        member.amount = 0.0;
      }
    }

    // Adjust for actual payments
    _adjustForActualPayments();
  }

  void _onSplitMethodChanged(SplitMethod method) {
    setState(() {
      _splitMethod = method;
      _recalculateSplits();
    });
  }

  void _onSplitMemberToggle(SplitMember member) {
    setState(() {
      member.isIncluded = !member.isIncluded;
      if (_splitMethod == SplitMethod.equally) {
        _calculateEqualSplit();
      } else if (_splitMethod == SplitMethod.percentages) {
        // Redistribute percentages equally among included members
        final includedCount = _splitMembers.where((m) => m.isIncluded).length;
        if (includedCount > 0) {
          final equalPercentage = 100.0 / includedCount;
          for (var m in _splitMembers) {
            m.percentage = m.isIncluded ? equalPercentage : 0.0;
          }
          _recalculateSplits();
        }
      }
    });
  }

  void _onPaidByMemberToggle(PaidByMember member) {
    setState(() {
      member.isSelected = !member.isSelected;

      // If switching to single payer, unselect others
      if (member.isSelected &&
          _paidByMembers.where((m) => m.isSelected).length > 1) {
        // Multiple payers - distribute amount equally
        final selectedCount = _paidByMembers.where((m) => m.isSelected).length;
        final totalAmount = double.tryParse(_amountController.text) ?? 0.0;
        final equalAmount = totalAmount / selectedCount;

        for (var m in _paidByMembers) {
          if (m.isSelected) {
            m.amount = equalAmount;
          } else {
            m.amount = 0.0;
          }
        }
      } else if (member.isSelected) {
        // Single payer
        final totalAmount = double.tryParse(_amountController.text) ?? 0.0;
        member.amount = totalAmount;

        // Clear amounts for unselected members
        for (var m in _paidByMembers) {
          if (!m.isSelected) {
            m.amount = 0.0;
          }
        }
      }
    });
  }

  Future<void> _createExpense() async {
    if (!_validateExpense()) return;

    setState(() {
      _isCreatingExpense = true;
    });

    try {
      final currentUser = context.read<AuthProvider>().user;
      if (currentUser == null || _selectedGroup == null) {
        _showError('User not authenticated or group not selected');
        return;
      }

      // Determine who paid - support multiple payers
      final selectedPayers = _paidByMembers.where((m) => m.isSelected).toList();

      dynamic paidByData;
      if (selectedPayers.length == 1) {
        // Single payer (legacy format for compatibility)
        paidByData = selectedPayers.first.user.id;
      } else if (selectedPayers.length > 1) {
        // Multiple payers (new format)
        paidByData = selectedPayers
            .map((p) => {'user': p.user.id, 'amount': p.amount})
            .toList();
      } else {
        // Fallback to first member
        paidByData = _paidByMembers.first.user.id;
      }

      // Create splits data with all new fields
      final splits = _splitMembers.map((m) {
        final splitData = <String, dynamic>{
          'user': m.user.id,
          'amount': m.amount,
          'percentage': m.percentage,
          'shares': m.shares,
          'adjustment': 0.0, // Default adjustment
          'isIncluded': m.isIncluded,
          'isExcluded': !m.isIncluded,
          'netAmount': m.netAmount,
        };

        return splitData;
      }).toList();

      final expenseData = CreateExpenseRequest(
        description: _descriptionController.text.trim(),
        amount: double.parse(_amountController.text),
        currency: _selectedCurrency,
        category: _selectedCategory,
        paidBy: paidByData,
        group: _selectedGroup!.id,
        splitMethod: _getSplitMethodString(),
        splits: splits,
        notes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
      );

      final response = await ApiService.createExpense(expenseData);

      if (response.success) {
        // Refresh the group data to show the new expense
        if (_selectedGroup != null) {
          context.read<GroupProvider>().loadGroup(_selectedGroup!.id);
        }
        Navigator.of(context).pop();
        _showSuccess('Expense created successfully!');
      } else {
        _showError(response.message);
      }
    } catch (e) {
      print('Expense creation error: $e');
      if (e.toString().contains('Network error')) {
        _showError(
          'Network error. Please check your internet connection and try again.',
        );
      } else if (e.toString().contains('Validation failed')) {
        _showError('Please check all fields and try again.');
      } else {
        _showError('Failed to create expense. Please try again.');
      }
    } finally {
      setState(() {
        _isCreatingExpense = false;
      });
    }
  }

  String _getSplitMethodString() {
    switch (_splitMethod) {
      case SplitMethod.equally:
        return 'equal';
      case SplitMethod.unequally:
        return 'unequal';
      case SplitMethod.percentages:
        return 'percentage';
    }
  }

  bool _validateExpense() {
    if (_descriptionController.text.trim().isEmpty) {
      _showError('Please enter expense description');
      return false;
    }

    final amount = double.tryParse(_amountController.text);
    if (amount == null || amount <= 0) {
      _showError('Please enter a valid amount');
      return false;
    }

    if (_selectedGroup == null) {
      _showError('Please select a group');
      return false;
    }

    if (!_paidByMembers.any((m) => m.isSelected)) {
      _showError('Please select who paid for this expense');
      return false;
    }

    if (!_splitMembers.any((m) => m.isIncluded)) {
      _showError('Please select at least one person to split with');
      return false;
    }

    // Validate split amounts add up to total
    final totalSplitAmount = _splitMembers
        .where((m) => m.isIncluded)
        .fold(0.0, (sum, m) => sum + m.amount);

    if ((totalSplitAmount - amount).abs() > 0.01) {
      _showError('Split amounts don\'t add up to total amount');
      return false;
    }

    return true;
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

  void _openAdvancedSplitScreen() async {
    if (_selectedGroup == null) {
      _showError('Please select a group first');
      return;
    }

    final totalAmount = double.tryParse(_amountController.text) ?? 0.0;
    if (totalAmount <= 0) {
      _showError('Please enter a valid amount first');
      return;
    }

    final members = _selectedGroup!.members.map((m) => m.user).toList();

    // Convert current splits to initial data
    final initialSplits = _splitMembers
        .where((m) => m.isIncluded)
        .map(
          (m) => {
            'user': m.user.id,
            'amount': m.amount,
            'percentage': m.percentage,
            'shares': m.shares,
          },
        )
        .toList();

    final result = await Navigator.of(context).push<Map<String, dynamic>>(
      CupertinoPageRoute(
        builder: (context) => AdvancedSplitScreen(
          members: members,
          totalAmount: totalAmount,
          currency: _selectedCurrency,
          initialSplits: initialSplits,
          initialMethod: _getAdvancedSplitMethod(),
        ),
      ),
    );

    if (result != null) {
      final splits = result['splits'] as List<Map<String, dynamic>>;
      final method = result['method'] as String;

      // Update split method
      _splitMethod = _getSplitMethodFromString(method);

      // Update split members with new data
      for (var member in _splitMembers) {
        final splitData = splits.firstWhere(
          (s) => s['user'] == member.user.id,
          orElse: () => <String, dynamic>{},
        );

        if (splitData.isNotEmpty) {
          member.amount = (splitData['amount'] ?? 0.0).toDouble();
          member.percentage = (splitData['percentage'] ?? 0.0).toDouble();
          member.shares = splitData['shares'] ?? 1;
          member.isIncluded = splitData['isIncluded'] ?? true;
          member.netAmount = (splitData['netAmount'] ?? 0.0).toDouble();
        } else {
          member.amount = 0.0;
          member.percentage = 0.0;
          member.shares = 0;
          member.isIncluded = false;
          member.netAmount = 0.0;
        }
      }

      setState(() {});
    }
  }

  AdvancedSplitMethod _getAdvancedSplitMethod() {
    switch (_splitMethod) {
      case SplitMethod.equally:
        return AdvancedSplitMethod.equally;
      case SplitMethod.unequally:
        return AdvancedSplitMethod.unequally;
      case SplitMethod.percentages:
        return AdvancedSplitMethod.byPercentages;
    }
  }

  SplitMethod _getSplitMethodFromString(String method) {
    switch (method) {
      case 'equal':
        return SplitMethod.equally;
      case 'unequal':
      case 'adjustment':
      case 'multiple_payers':
        return SplitMethod.unequally;
      case 'percentage':
      case 'shares':
        return SplitMethod.percentages;
      default:
        return SplitMethod.equally;
    }
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Add Expense'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        trailing: _isCreatingExpense
            ? const CupertinoActivityIndicator()
            : CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _createExpense,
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Basic Information Section
              _buildSection(
                title: 'Basic Information',
                child: Column(
                  children: [
                    _buildTextField(
                      controller: _descriptionController,
                      placeholder: 'What did you pay for?',
                      label: 'Description',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _buildTextField(
                            controller: _amountController,
                            placeholder: '0.00',
                            label: 'Amount',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            onChanged: (_) => _onAmountChanged(),
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _buildCurrencySelector(isDark)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildCategorySelector(isDark),
                  ],
                ),
                isDark: isDark,
              ),

              const SizedBox(height: 24),

              // Group Selection Section
              if (widget.groupId == null && widget.group == null)
                _buildSection(
                  title: 'Select Group',
                  child: _buildGroupSelector(isDark),
                  isDark: isDark,
                ),

              if (_selectedGroup != null) ...[
                if (widget.groupId == null && widget.group == null)
                  const SizedBox(height: 24),

                // Group Info Display
                _buildGroupInfo(_selectedGroup!, isDark),

                const SizedBox(height: 24),

                // Paid By Section
                _buildSection(
                  title: 'Paid By',
                  child: _buildPaidBySection(isDark),
                  isDark: isDark,
                ),

                const SizedBox(height: 24),

                // Split Method Section
                _buildSection(
                  title: 'Split Method',
                  child: _buildSplitMethodSection(isDark),
                  isDark: isDark,
                ),

                const SizedBox(height: 24),

                // Split With Section
                _buildSection(
                  title: 'Split With',
                  child: _buildSplitWithSection(isDark),
                  isDark: isDark,
                ),

                const SizedBox(height: 24),

                // Notes Section
                _buildSection(
                  title: 'Notes (Optional)',
                  child: _buildTextField(
                    controller: _notesController,
                    placeholder: 'Add any additional notes...',
                    label: '',
                    maxLines: 3,
                    isDark: isDark,
                  ),
                  isDark: isDark,
                ),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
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
        if (title.isNotEmpty) ...[
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
            ),
          ),
          const SizedBox(height: 12),
        ],
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color:
                    (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator)
                        .withOpacity(0.3),
                offset: const Offset(0, 2),
                blurRadius: 8,
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String placeholder,
    required String label,
    required bool isDark,
    TextInputType? keyboardType,
    int maxLines = 1,
    void Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label.isNotEmpty) ...[
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
            ),
          ),
          const SizedBox(height: 8),
        ],
        CupertinoTextField(
          controller: controller,
          placeholder: placeholder,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
            ),
          ),
          style: TextStyle(
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
      ],
    );
  }

  Widget _buildCurrencySelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Currency',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showCurrencyPicker(),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkBackground
                  : AppTheme.lightBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? AppTheme.darkSeparator
                    : AppTheme.lightSeparator,
              ),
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
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 16,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategorySelector(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Category',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _showCategoryPicker(),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppTheme.darkBackground
                  : AppTheme.lightBackground,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isDark
                    ? AppTheme.darkSeparator
                    : AppTheme.lightSeparator,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      _getCategoryIcon(_selectedCategory),
                      color: _getCategoryColor(_selectedCategory),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _categoryDisplayNames[_selectedCategory] ??
                          _selectedCategory,
                      style: TextStyle(
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                    ),
                  ],
                ),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 16,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGroupSelector(bool isDark) {
    if (_isLoadingGroups) {
      return const Center(child: CupertinoActivityIndicator());
    }

    if (_availableGroups.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              CupertinoIcons.group,
              size: 48,
              color: isDark
                  ? AppTheme.darkSecondaryText
                  : AppTheme.lightSecondaryText,
            ),
            const SizedBox(height: 12),
            Text(
              'No groups available',
              style: TextStyle(
                fontSize: 16,
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create a group first to add expenses',
              style: TextStyle(
                fontSize: 14,
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return Column(
      children: _availableGroups.map((group) {
        final isSelected = _selectedGroup?.id == group.id;
        return GestureDetector(
          onTap: () => _onGroupChanged(group),
          child: Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.primaryBlue.withOpacity(0.1)
                  : (isDark
                        ? AppTheme.darkBackground
                        : AppTheme.lightBackground),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: isSelected
                    ? AppTheme.primaryBlue
                    : (isDark
                          ? AppTheme.darkSeparator
                          : AppTheme.lightSeparator),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons.group,
                  color: isSelected
                      ? AppTheme.primaryBlue
                      : (isDark
                            ? AppTheme.darkSecondaryText
                            : AppTheme.lightSecondaryText),
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : (isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText),
                        ),
                      ),
                      Text(
                        '${group.members.length} members • ${group.currency}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isSelected)
                  Icon(
                    CupertinoIcons.checkmark_circle_fill,
                    color: AppTheme.primaryBlue,
                    size: 20,
                  ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildGroupInfo(ApiGroup group, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.primaryBlue.withOpacity(0.8),
            AppTheme.primaryBlue.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              CupertinoIcons.group,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  group.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${group.members.length} members • ${group.currency}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaidBySection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Who paid for this expense?',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
        const SizedBox(height: 12),
        ..._paidByMembers.map(
          (member) => _buildPaidByMemberItem(member, isDark),
        ),
      ],
    );
  }

  Widget _buildPaidByMemberItem(PaidByMember member, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _onPaidByMemberToggle(member),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: member.isSelected
                      ? AppTheme.primaryBlue
                      : AppTheme.lightSeparator,
                  width: 2,
                ),
              ),
              child: Icon(
                member.isSelected ? CupertinoIcons.check_mark : null,
                color: AppTheme.primaryBlue,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                member.user.name.isNotEmpty
                    ? member.user.name[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  color: AppTheme.primaryBlue,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              member.user.name,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppTheme.darkPrimaryText
                    : AppTheme.lightPrimaryText,
              ),
            ),
          ),
          if (member.isSelected &&
              _paidByMembers.where((m) => m.isSelected).length > 1)
            SizedBox(
              width: 80,
              child: CupertinoTextField(
                placeholder: '0.00',
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                onChanged: (value) {
                  setState(() {
                    member.amount = double.tryParse(value) ?? 0.0;
                    _recalculateSplits();
                  });
                },
                style: const TextStyle(fontSize: 14),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkBackground
                      : AppTheme.lightBackground,
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSplitMethodSection(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How do you want to split?',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppTheme.darkPrimaryText
                : AppTheme.lightPrimaryText,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSplitMethodOption(
                method: SplitMethod.equally,
                title: 'Equally',
                icon: CupertinoIcons.equal,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSplitMethodOption(
                method: SplitMethod.unequally,
                title: 'Unequally',
                icon: CupertinoIcons.slider_horizontal_3,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _buildSplitMethodOption(
                method: SplitMethod.percentages,
                title: 'Percentages',
                icon: CupertinoIcons.percent,
                isDark: isDark,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSplitMethodOption({
    required SplitMethod method,
    required String title,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _splitMethod == method;

    return GestureDetector(
      onTap: () => _onSplitMethodChanged(method),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.primaryBlue.withOpacity(0.1)
              : (isDark ? AppTheme.darkBackground : AppTheme.lightBackground),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryBlue
                : (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: isSelected
                  ? AppTheme.primaryBlue
                  : (isDark
                        ? AppTheme.darkSecondaryText
                        : AppTheme.lightSecondaryText),
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isSelected
                    ? AppTheme.primaryBlue
                    : (isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitWithSection(bool isDark) {
    final totalAmount = double.tryParse(_amountController.text) ?? 0.0;
    final totalSplitAmount = _splitMembers
        .where((m) => m.isIncluded)
        .fold(0.0, (sum, m) => sum + m.amount);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Split between',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isDark
                    ? AppTheme.darkPrimaryText
                    : AppTheme.lightPrimaryText,
              ),
            ),
            Row(
              children: [
                Text(
                  '${_selectedCurrency} ${totalSplitAmount.toStringAsFixed(2)} / ${totalAmount.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: (totalSplitAmount - totalAmount).abs() > 0.01
                        ? AppTheme.primaryRed
                        : AppTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 12),
                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _openAdvancedSplitScreen,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.primaryBlue.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.settings,
                          color: AppTheme.primaryBlue,
                          size: 14,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Advanced',
                          style: TextStyle(
                            color: AppTheme.primaryBlue,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._splitMembers.map((member) => _buildSplitMemberItem(member, isDark)),
      ],
    );
  }

  Widget _buildSplitMemberItem(SplitMember member, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => _onSplitMemberToggle(member),
            child: Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: member.isIncluded
                      ? AppTheme.primaryGreen
                      : AppTheme.lightSeparator,
                  width: 2,
                ),
              ),
              child: Icon(
                member.isIncluded ? CupertinoIcons.check_mark : null,
                color: AppTheme.primaryGreen,
                size: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Text(
                member.user.name.isNotEmpty
                    ? member.user.name[0].toUpperCase()
                    : '?',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              member.user.name,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppTheme.darkPrimaryText
                    : AppTheme.lightPrimaryText,
              ),
            ),
          ),
          if (member.isIncluded) ...[
            if (_splitMethod == SplitMethod.unequally)
              SizedBox(
                width: 80,
                child: CupertinoTextField(
                  placeholder: '0.00',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      member.amount = double.tryParse(value) ?? 0.0;
                    });
                  },
                  style: const TextStyle(fontSize: 14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkBackground
                        : AppTheme.lightBackground,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                ),
              )
            else if (_splitMethod == SplitMethod.percentages)
              SizedBox(
                width: 80,
                child: CupertinoTextField(
                  placeholder: '0%',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (value) {
                    setState(() {
                      member.percentage = double.tryParse(value) ?? 0.0;
                      _recalculateSplits();
                    });
                  },
                  style: const TextStyle(fontSize: 14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkBackground
                        : AppTheme.lightBackground,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  suffix: const Padding(
                    padding: EdgeInsets.only(right: 8),
                    child: Text('%', style: TextStyle(fontSize: 12)),
                  ),
                ),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Show fair share
                  Text(
                    '${_selectedCurrency} ${member.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                    ),
                  ),
                  // Show net amount (who owes what)
                  if (member.netAmount.abs() > 0.01)
                    Text(
                      member.netAmount > 0
                          ? 'owes ${_selectedCurrency} ${member.netAmount.toStringAsFixed(2)}'
                          : 'owed ${_selectedCurrency} ${member.netAmount.abs().toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: member.netAmount > 0
                            ? AppTheme.primaryRed
                            : AppTheme.primaryGreen,
                      ),
                    )
                  else
                    Text(
                      'settled',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.primaryBlue,
                      ),
                    ),
                ],
              ),
          ],
        ],
      ),
    );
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
        height: 300,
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
              final category = _categories[index];
              return Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _getCategoryIcon(category),
                      color: _getCategoryColor(category),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(_categoryDisplayNames[category] ?? category),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AppTheme.primaryOrange;
      case 'transport':
        return AppTheme.primaryBlue;
      case 'entertainment':
        return AppTheme.primaryPurple;
      case 'shopping':
        return AppTheme.primaryGreen;
      case 'utilities':
        return AppTheme.primaryRed;
      case 'accommodation':
        return AppTheme.primaryTeal;
      case 'healthcare':
        return AppTheme.primaryRed;
      case 'education':
        return AppTheme.primaryBlue;
      default:
        return AppTheme.primaryBlue;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return CupertinoIcons.square_favorites_alt;
      case 'transport':
        return CupertinoIcons.car;
      case 'entertainment':
        return CupertinoIcons.play_circle;
      case 'shopping':
        return CupertinoIcons.bag;
      case 'utilities':
        return CupertinoIcons.lightbulb;
      case 'accommodation':
        return CupertinoIcons.house;
      case 'healthcare':
        return CupertinoIcons.heart;
      case 'education':
        return CupertinoIcons.book;
      default:
        return CupertinoIcons.money_dollar;
    }
  }
}
