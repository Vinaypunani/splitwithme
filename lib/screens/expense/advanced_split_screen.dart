import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';
import '../../models/split_template.dart';

enum AdvancedSplitMethod {
  equally, // Split Equally (Default)
  unequally, // Split by Exact Amounts
  byPercentages, // Split by Percentages
  byShares, // Split by Shares (Ratios)
  byAdjustment, // Split by Adjustment (Manual Settling)
  multiplePayers, // Multiple people paid, split among group
}

class SplitPerson {
  final ApiUser user;
  double amount; // What they owe in the split
  double percentage; // Percentage of total expense
  int shares; // Number of shares for ratio-based splitting
  bool isIncluded; // Whether they're included in this expense
  bool isPayer; // Whether they paid for this expense
  double paidAmount; // How much they actually paid
  double adjustment; // Manual adjustment amount
  bool isExcluded; // Explicitly excluded from this expense
  String splitReason; // Reason for their split amount

  SplitPerson({
    required this.user,
    this.amount = 0.0,
    this.percentage = 0.0,
    this.shares = 1,
    this.isIncluded = true,
    this.isPayer = false,
    this.paidAmount = 0.0,
    this.adjustment = 0.0,
    this.isExcluded = false,
    this.splitReason = '',
  });

  SplitPerson copyWith({
    double? amount,
    double? percentage,
    int? shares,
    bool? isIncluded,
    bool? isPayer,
    double? paidAmount,
    double? adjustment,
    bool? isExcluded,
    String? splitReason,
  }) {
    return SplitPerson(
      user: user,
      amount: amount ?? this.amount,
      percentage: percentage ?? this.percentage,
      shares: shares ?? this.shares,
      isIncluded: isIncluded ?? this.isIncluded,
      isPayer: isPayer ?? this.isPayer,
      paidAmount: paidAmount ?? this.paidAmount,
      adjustment: adjustment ?? this.adjustment,
      isExcluded: isExcluded ?? this.isExcluded,
      splitReason: splitReason ?? this.splitReason,
    );
  }
}

class AdvancedSplitScreen extends StatefulWidget {
  final List<ApiUser> members;
  final double totalAmount;
  final String currency;
  final List<Map<String, dynamic>>? initialSplits;
  final AdvancedSplitMethod initialMethod;

  const AdvancedSplitScreen({
    super.key,
    required this.members,
    required this.totalAmount,
    required this.currency,
    this.initialSplits,
    this.initialMethod = AdvancedSplitMethod.equally,
  });

  @override
  State<AdvancedSplitScreen> createState() => _AdvancedSplitScreenState();
}

class _AdvancedSplitScreenState extends State<AdvancedSplitScreen> {
  late AdvancedSplitMethod _splitMethod;
  late List<SplitPerson> _splitPeople;
  final Map<String, TextEditingController> _controllers = {};

  double get _totalSplitAmount => _splitPeople
      .where((p) => p.isIncluded)
      .fold(0.0, (sum, p) => sum + p.amount);

  double get _totalPercentage => _splitPeople
      .where((p) => p.isIncluded)
      .fold(0.0, (sum, p) => sum + p.percentage);

  int get _totalShares => _splitPeople
      .where((p) => p.isIncluded)
      .fold(0, (sum, p) => sum + p.shares);

  bool get _isValid {
    switch (_splitMethod) {
      case AdvancedSplitMethod.equally:
        return _splitPeople.any((p) => p.isIncluded);
      case AdvancedSplitMethod.unequally:
        return (_totalSplitAmount - widget.totalAmount).abs() < 0.01;
      case AdvancedSplitMethod.byPercentages:
        return (_totalPercentage - 100.0).abs() < 0.01;
      case AdvancedSplitMethod.byShares:
        return _totalShares > 0;
      case AdvancedSplitMethod.byAdjustment:
        return (_totalSplitAmount - widget.totalAmount).abs() < 0.01;
      case AdvancedSplitMethod.multiplePayers:
        final totalPaid = _splitPeople
            .where((p) => p.isPayer)
            .fold(0.0, (sum, p) => sum + p.paidAmount);
        return (totalPaid - widget.totalAmount).abs() < 0.01 &&
            _splitPeople.any((p) => p.isPayer);
    }
  }

  @override
  void initState() {
    super.initState();
    _splitMethod = widget.initialMethod;
    _initializeSplitPeople();
    _calculateSplits();
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _initializeSplitPeople() {
    final currentUser = context.read<AuthProvider>().user;

    _splitPeople = widget.members.map((member) {
      final controller = TextEditingController();
      _controllers[member.id] = controller;

      return SplitPerson(
        user: member,
        isIncluded: true,
        isPayer: member.id == currentUser?.id,
      );
    }).toList();

    // Load initial splits if provided
    if (widget.initialSplits != null) {
      for (var split in widget.initialSplits!) {
        final person = _splitPeople.firstWhere(
          (p) => p.user.id == split['user'],
          orElse: () => _splitPeople.first,
        );
        person.amount = (split['amount'] ?? 0.0).toDouble();
        person.percentage = (split['percentage'] ?? 0.0).toDouble();
        person.shares = split['shares'] ?? 1;
      }
    }
  }

  void _calculateSplits() {
    switch (_splitMethod) {
      case AdvancedSplitMethod.equally:
        _calculateEqualSplits();
        break;
      case AdvancedSplitMethod.unequally:
        // Keep manual amounts
        break;
      case AdvancedSplitMethod.byPercentages:
        _calculatePercentageSplits();
        break;
      case AdvancedSplitMethod.byShares:
        _calculateShareSplits();
        break;
      case AdvancedSplitMethod.byAdjustment:
        _calculateAdjustmentSplits();
        break;
      case AdvancedSplitMethod.multiplePayers:
        _calculateMultiplePayersSplits();
        break;
    }
    _updateControllers();
    setState(() {});
  }

  void _calculateEqualSplits() {
    final includedPeople = _splitPeople.where((p) => p.isIncluded).toList();
    if (includedPeople.isEmpty) return;

    final equalAmount = widget.totalAmount / includedPeople.length;
    final equalPercentage = 100.0 / includedPeople.length;

    for (var person in _splitPeople) {
      if (person.isIncluded) {
        person.amount = equalAmount;
        person.percentage = equalPercentage;
        person.shares = 1;
      } else {
        person.amount = 0.0;
        person.percentage = 0.0;
        person.shares = 0;
      }
    }
  }

  void _calculatePercentageSplits() {
    for (var person in _splitPeople) {
      if (person.isIncluded) {
        person.amount = (widget.totalAmount * person.percentage) / 100.0;
      } else {
        person.amount = 0.0;
        person.percentage = 0.0;
      }
    }
  }

  void _calculateShareSplits() {
    if (_totalShares == 0) return;

    final amountPerShare = widget.totalAmount / _totalShares;

    for (var person in _splitPeople) {
      if (person.isIncluded && person.shares > 0) {
        person.amount = amountPerShare * person.shares;
        person.percentage = (person.amount / widget.totalAmount) * 100.0;
      } else {
        person.amount = 0.0;
        person.percentage = 0.0;
      }
    }
  }

  void _calculateAdjustmentSplits() {
    // Start with equal split, then apply adjustments
    _calculateEqualSplits();

    for (var person in _splitPeople) {
      if (person.isIncluded) {
        person.amount += person.adjustment;
        person.percentage = (person.amount / widget.totalAmount) * 100.0;
      }
    }
  }

  void _calculateMultiplePayersSplits() {
    // Calculate total paid by all payers
    final totalPaid = _splitPeople
        .where((p) => p.isPayer)
        .fold(0.0, (sum, p) => sum + p.paidAmount);

    // If total paid matches expense amount, calculate net amounts
    if ((totalPaid - widget.totalAmount).abs() < 0.01) {
      // Start with equal split
      _calculateEqualSplits();

      // Adjust for what people actually paid
      for (var person in _splitPeople) {
        if (person.isIncluded) {
          final netAmount = person.amount - person.paidAmount;
          person.adjustment = netAmount;
          person.splitReason = netAmount > 0
              ? 'Owes ${widget.currency} ${netAmount.toStringAsFixed(2)}'
              : netAmount < 0
              ? 'Owed ${widget.currency} ${netAmount.abs().toStringAsFixed(2)}'
              : 'Settled';
        }
      }
    } else {
      // Total paid doesn't match - show warning but continue with equal split
      _calculateEqualSplits();
    }
  }

  void _updateControllers() {
    for (var person in _splitPeople) {
      final controller = _controllers[person.user.id];
      if (controller != null) {
        switch (_splitMethod) {
          case AdvancedSplitMethod.equally:
            controller.text = person.amount.toStringAsFixed(2);
            break;
          case AdvancedSplitMethod.unequally:
          case AdvancedSplitMethod.byAdjustment:
          case AdvancedSplitMethod.multiplePayers:
            if (controller.text.isEmpty) {
              controller.text = person.amount.toStringAsFixed(2);
            }
            break;
          case AdvancedSplitMethod.byPercentages:
            if (controller.text.isEmpty) {
              controller.text = person.percentage.toStringAsFixed(1);
            }
            break;
          case AdvancedSplitMethod.byShares:
            if (controller.text.isEmpty) {
              controller.text = person.shares.toString();
            }
            break;
        }
      }
    }
  }

  void _onSplitMethodChanged(AdvancedSplitMethod method) {
    setState(() {
      _splitMethod = method;

      // Reset values when changing methods
      if (method == AdvancedSplitMethod.byPercentages) {
        final includedCount = _splitPeople.where((p) => p.isIncluded).length;
        if (includedCount > 0) {
          final equalPercentage = 100.0 / includedCount;
          for (var person in _splitPeople) {
            person.percentage = person.isIncluded ? equalPercentage : 0.0;
          }
        }
      } else if (method == AdvancedSplitMethod.byShares) {
        for (var person in _splitPeople) {
          person.shares = person.isIncluded ? 1 : 0;
        }
      }

      _calculateSplits();
    });
  }

  void _onPersonToggle(SplitPerson person) {
    setState(() {
      if (_splitMethod == AdvancedSplitMethod.multiplePayers) {
        // In multiple payers mode, toggle between payer and included
        if (person.isPayer) {
          person.isPayer = false;
          person.paidAmount = 0.0;
          person.isIncluded = true;
        } else if (person.isIncluded) {
          person.isIncluded = false;
          person.isExcluded = true;
        } else {
          person.isExcluded = false;
          person.isIncluded = true;
        }
      } else {
        // Regular toggle for inclusion
        person.isIncluded = !person.isIncluded;
        if (!person.isIncluded) {
          person.amount = 0.0;
          person.percentage = 0.0;
          person.shares = 0;
          person.isExcluded = true;
        } else {
          person.isExcluded = false;
        }
      }
      _calculateSplits();
    });
  }

  void _onPersonLongPress(SplitPerson person) {
    // Long press to show options (exclude, make payer, etc.)
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text('Options for ${person.user.name}'),
        actions: [
          if (!person.isPayer)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  person.isPayer = true;
                  person.isIncluded = true;
                  person.isExcluded = false;
                  if (_splitMethod != AdvancedSplitMethod.multiplePayers) {
                    _splitMethod = AdvancedSplitMethod.multiplePayers;
                  }
                  _calculateSplits();
                });
              },
              child: const Text('Make Payer'),
            ),
          if (person.isPayer)
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  person.isPayer = false;
                  person.paidAmount = 0.0;
                  person.isIncluded = true;
                  _calculateSplits();
                });
              },
              child: const Text('Remove as Payer'),
            ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              setState(() {
                person.isExcluded = !person.isExcluded;
                person.isIncluded = !person.isExcluded;
                if (person.isExcluded) {
                  person.amount = 0.0;
                  person.percentage = 0.0;
                  person.shares = 0;
                  person.isPayer = false;
                  person.paidAmount = 0.0;
                }
                _calculateSplits();
              });
            },
            child: Text(
              person.isExcluded ? 'Include in Expense' : 'Exclude from Expense',
            ),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _onAmountChanged(SplitPerson person, String value) {
    final amount = double.tryParse(value) ?? 0.0;
    person.amount = amount;

    if (_splitMethod == AdvancedSplitMethod.byPercentages) {
      person.percentage = widget.totalAmount > 0
          ? (amount / widget.totalAmount) * 100.0
          : 0.0;
    }

    setState(() {});
  }

  void _onPercentageChanged(SplitPerson person, String value) {
    final percentage = double.tryParse(value) ?? 0.0;
    person.percentage = percentage;
    person.amount = (widget.totalAmount * percentage) / 100.0;
    setState(() {});
  }

  void _onSharesChanged(SplitPerson person, String value) {
    final shares = int.tryParse(value) ?? 0;
    person.shares = shares;
    _calculateShareSplits();
  }

  void _onPaidAmountChanged(SplitPerson person, String value) {
    final paidAmount = double.tryParse(value) ?? 0.0;
    person.paidAmount = paidAmount;
    if (_splitMethod == AdvancedSplitMethod.multiplePayers) {
      _calculateMultiplePayersSplits();
    }
    setState(() {});
  }

  void _autoBalance() {
    if (_splitMethod == AdvancedSplitMethod.unequally) {
      final difference = widget.totalAmount - _totalSplitAmount;
      if (difference.abs() > 0.01) {
        // Add difference to the first included person
        final firstIncluded = _splitPeople.firstWhere(
          (p) => p.isIncluded,
          orElse: () => _splitPeople.first,
        );
        firstIncluded.amount += difference;
        _updateControllers();
        setState(() {});
      }
    } else if (_splitMethod == AdvancedSplitMethod.byPercentages) {
      final difference = 100.0 - _totalPercentage;
      if (difference.abs() > 0.01) {
        final firstIncluded = _splitPeople.firstWhere(
          (p) => p.isIncluded,
          orElse: () => _splitPeople.first,
        );
        firstIncluded.percentage += difference;
        _calculatePercentageSplits();
        _updateControllers();
        setState(() {});
      }
    }
  }

  void _applyTemplate(SplitTemplate template) {
    final members = widget.members;
    final userRoles = <String, String>{};

    // For now, assign default roles - in a real app, users could select roles
    for (int i = 0; i < members.length; i++) {
      final member = members[i];
      switch (template.id) {
        case 'family_dinner':
          userRoles[member.id] = i < members.length ~/ 2 ? 'adult' : 'child';
          break;
        case 'income_based':
          if (i == 0)
            userRoles[member.id] = 'high_income';
          else if (i == 1)
            userRoles[member.id] = 'medium_income';
          else
            userRoles[member.id] = 'low_income';
          break;
        case 'couples_split':
          userRoles[member.id] = i < members.length ~/ 2
              ? 'couple1'
              : 'couple2';
          break;
        default:
          userRoles[member.id] = 'member';
      }
    }

    final splits = TemplateApplier.applySplitTemplate(
      template,
      members,
      widget.totalAmount,
      userRoles: userRoles,
    );

    // Update split method
    setState(() {
      _splitMethod = template.method;

      // Reset all split people
      for (var person in _splitPeople) {
        person.amount = 0.0;
        person.percentage = 0.0;
        person.shares = 0;
        person.isIncluded = false;
      }

      // Apply template splits
      for (var split in splits) {
        final person = _splitPeople.firstWhere(
          (p) => p.user.id == split['user'],
          orElse: () => _splitPeople.first,
        );
        person.amount = (split['amount'] ?? 0.0).toDouble();
        person.percentage = (split['percentage'] ?? 0.0).toDouble();
        person.shares = split['shares'] ?? 1;
        person.isIncluded = true;
      }

      _updateControllers();
    });
  }

  void _showTemplateSelector() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => _buildTemplateSelector(),
    );
  }

  void _saveSplits() {
    if (!_isValid) {
      _showValidationError();
      return;
    }

    final splits = _splitPeople
        .map(
          (p) => {
            'user': p.user.id,
            'amount': p.amount,
            'percentage': p.percentage,
            'shares': p.shares,
            'adjustment': p.adjustment,
            'isIncluded': p.isIncluded,
            'isExcluded': p.isExcluded,
            'splitReason': p.splitReason,
            'netAmount': p.amount - p.paidAmount, // Calculate net amount
          },
        )
        .toList();

    Navigator.of(
      context,
    ).pop({'splits': splits, 'method': _getSplitMethodString()});
  }

  String _getSplitMethodString() {
    switch (_splitMethod) {
      case AdvancedSplitMethod.equally:
        return 'equal';
      case AdvancedSplitMethod.unequally:
        return 'unequal';
      case AdvancedSplitMethod.byPercentages:
        return 'percentage';
      case AdvancedSplitMethod.byShares:
        return 'shares';
      case AdvancedSplitMethod.byAdjustment:
        return 'adjustment';
      case AdvancedSplitMethod.multiplePayers:
        return 'multiple_payers';
    }
  }

  void _showValidationError() {
    String message = '';
    switch (_splitMethod) {
      case AdvancedSplitMethod.unequally:
        final difference = _totalSplitAmount - widget.totalAmount;
        message =
            'Split amounts total ${widget.currency} ${_totalSplitAmount.toStringAsFixed(2)} '
            'but expense is ${widget.currency} ${widget.totalAmount.toStringAsFixed(2)}. '
            'Difference: ${widget.currency} ${difference.toStringAsFixed(2)}';
        break;
      case AdvancedSplitMethod.byPercentages:
        message =
            'Percentages total ${_totalPercentage.toStringAsFixed(1)}% but must equal 100%';
        break;
      case AdvancedSplitMethod.equally:
      case AdvancedSplitMethod.byShares:
      case AdvancedSplitMethod.byAdjustment:
        message = 'Please select at least one person to split with';
        break;
      case AdvancedSplitMethod.multiplePayers:
        final totalPaid = _splitPeople
            .where((p) => p.isPayer)
            .fold(0.0, (sum, p) => sum + p.paidAmount);
        final difference = totalPaid - widget.totalAmount;
        message =
            'Total paid: ${widget.currency} ${totalPaid.toStringAsFixed(2)} '
            'but expense is ${widget.currency} ${widget.totalAmount.toStringAsFixed(2)}. '
            'Difference: ${widget.currency} ${difference.toStringAsFixed(2)}';
        break;
    }

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Invalid Split'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
          if (_splitMethod == AdvancedSplitMethod.unequally ||
              _splitMethod == AdvancedSplitMethod.byPercentages)
            CupertinoDialogAction(
              onPressed: () {
                Navigator.of(context).pop();
                _autoBalance();
              },
              child: const Text('Auto Balance'),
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
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Split Expense'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: _saveSplits,
          child: Text(
            'Save',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: _isValid
                  ? AppTheme.primaryBlue
                  : AppTheme.lightSecondaryText,
            ),
          ),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Split Summary
            _buildSplitSummary(isDark),

            // Split Method Selector
            _buildSplitMethodSelector(isDark),

            // Split Templates and Suggestions
            _buildSplitTemplates(isDark),

            // People List
            Expanded(child: _buildPeopleList(isDark)),

            // Validation Status
            _buildValidationStatus(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildSplitSummary(bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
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
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '${widget.currency} ${widget.totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Split Amount',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
              Text(
                '${widget.currency} ${_totalSplitAmount.toStringAsFixed(2)}',
                style: TextStyle(
                  color: _isValid ? Colors.white : AppTheme.primaryRed,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSplitMethodSelector(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Split Method',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: AdvancedSplitMethod.values.map((method) {
                final isSelected = _splitMethod == method;
                return Container(
                  margin: const EdgeInsets.only(right: 8),
                  child: CupertinoButton(
                    onPressed: () => _onSplitMethodChanged(method),
                    padding: EdgeInsets.zero,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppTheme.primaryBlue
                            : (isDark
                                  ? AppTheme.darkCardBackground
                                  : AppTheme.lightCardBackground),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : (isDark
                                    ? AppTheme.darkSeparator
                                    : AppTheme.lightSeparator),
                        ),
                      ),
                      child: Text(
                        _getSplitMethodDisplayName(method),
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
                              : (isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  String _getSplitMethodDisplayName(AdvancedSplitMethod method) {
    switch (method) {
      case AdvancedSplitMethod.equally:
        return 'Equally';
      case AdvancedSplitMethod.unequally:
        return 'Exact Amounts';
      case AdvancedSplitMethod.byPercentages:
        return 'Percentages';
      case AdvancedSplitMethod.byShares:
        return 'Shares/Ratios';
      case AdvancedSplitMethod.byAdjustment:
        return 'Adjustments';
      case AdvancedSplitMethod.multiplePayers:
        return 'Multi-Payers';
    }
  }

  Widget _buildSplitTemplates(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Split Templates',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                ),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _showTemplateSelector,
                child: Text(
                  'View All',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: SplitTemplates.getCommonTemplates()
                  .take(4)
                  .map((template) => _buildTemplateChip(template, isDark))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTemplateChip(SplitTemplate template, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: CupertinoButton(
        onPressed: () => _applyTemplate(template),
        padding: EdgeInsets.zero,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: AppTheme.primaryTeal.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primaryTeal.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                template.name,
                style: TextStyle(
                  color: AppTheme.primaryTeal,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                template.description,
                style: TextStyle(
                  color: AppTheme.primaryTeal.withOpacity(0.7),
                  fontSize: 10,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTemplateSelector() {
    final templates = SplitTemplates.getCommonTemplates();
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoActionSheet(
      title: const Text('Choose Split Template'),
      message: const Text('Select a template to quickly set up your split'),
      actions: templates
          .map(
            (template) => CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(context).pop();
                _applyTemplate(template);
              },
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    template.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      cancelButton: CupertinoActionSheetAction(
        isDestructiveAction: true,
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
    );
  }

  Widget _buildPeopleList(bool isDark) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: _splitPeople.length,
      itemBuilder: (context, index) {
        final person = _splitPeople[index];
        return _buildPersonItem(person, isDark);
      },
    );
  }

  Widget _buildPersonItem(SplitPerson person, bool isDark) {
    final controller = _controllers[person.user.id]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: person.isIncluded
              ? AppTheme.primaryBlue.withOpacity(0.3)
              : (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator),
        ),
      ),
      child: Row(
        children: [
          // Toggle Button
          GestureDetector(
            onTap: () => _onPersonToggle(person),
            onLongPress: () => _onPersonLongPress(person),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: person.isIncluded
                    ? AppTheme.primaryBlue
                    : Colors.transparent,
                border: Border.all(
                  color: person.isIncluded
                      ? AppTheme.primaryBlue
                      : AppTheme.lightSeparator,
                  width: 2,
                ),
              ),
              child: person.isIncluded
                  ? const Icon(
                      CupertinoIcons.check_mark,
                      color: Colors.white,
                      size: 16,
                    )
                  : null,
            ),
          ),

          const SizedBox(width: 12),

          // User Avatar
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.2),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Center(
              child: Text(
                person.user.name.isNotEmpty
                    ? person.user.name[0].toUpperCase()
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

          // User Name
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.user.name,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: person.isExcluded
                        ? (isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText)
                        : person.isIncluded
                        ? (isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText)
                        : (isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText),
                    decoration: person.isExcluded
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                Row(
                  children: [
                    if (person.isPayer)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'PAYER',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.primaryGreen,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    if (person.isExcluded)
                      Container(
                        margin: EdgeInsets.only(left: person.isPayer ? 4 : 0),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.primaryRed.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'EXCLUDED',
                          style: TextStyle(
                            fontSize: 10,
                            color: AppTheme.primaryRed,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                if (person.splitReason.isNotEmpty)
                  Text(
                    person.splitReason,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
              ],
            ),
          ),

          // Input Field
          if (person.isIncluded || person.isPayer)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Main input field
                SizedBox(
                  width: 80,
                  child: CupertinoTextField(
                    controller: controller,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textAlign: TextAlign.right,
                    enabled: _splitMethod != AdvancedSplitMethod.equally,
                    onChanged: (value) {
                      if (_splitMethod == AdvancedSplitMethod.byPercentages) {
                        _onPercentageChanged(person, value);
                      } else if (_splitMethod == AdvancedSplitMethod.byShares) {
                        _onSharesChanged(person, value);
                      } else {
                        _onAmountChanged(person, value);
                      }
                    },
                    decoration: BoxDecoration(
                      color: _splitMethod == AdvancedSplitMethod.equally
                          ? (isDark
                                    ? AppTheme.darkBackground
                                    : AppTheme.lightBackground)
                                .withOpacity(0.5)
                          : (isDark
                                ? AppTheme.darkBackground
                                : AppTheme.lightBackground),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                    suffix: Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: Text(
                        _getInputSuffix(),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText,
                        ),
                      ),
                    ),
                  ),
                ),

                // Paid amount input for multiple payers mode
                if (_splitMethod == AdvancedSplitMethod.multiplePayers &&
                    person.isPayer)
                  Column(
                    children: [
                      const SizedBox(height: 4),
                      Text(
                        'Paid:',
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText,
                        ),
                      ),
                      SizedBox(
                        width: 80,
                        child: CupertinoTextField(
                          placeholder: '0.00',
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textAlign: TextAlign.right,
                          onChanged: (value) =>
                              _onPaidAmountChanged(person, value),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.primaryGreen.withOpacity(0.3),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryGreen,
                          ),
                          suffix: Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Text(
                              widget.currency,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
        ],
      ),
    );
  }

  String _getInputSuffix() {
    switch (_splitMethod) {
      case AdvancedSplitMethod.byPercentages:
        return '%';
      case AdvancedSplitMethod.byShares:
        return 'x';
      default:
        return widget.currency;
    }
  }

  Widget _buildValidationStatus(bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _isValid
            ? AppTheme.primaryGreen.withOpacity(0.1)
            : AppTheme.primaryRed.withOpacity(0.1),
        border: Border(
          top: BorderSide(
            color: _isValid ? AppTheme.primaryGreen : AppTheme.primaryRed,
            width: 2,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(
            _isValid
                ? CupertinoIcons.check_mark_circled
                : CupertinoIcons.exclamationmark_triangle,
            color: _isValid ? AppTheme.primaryGreen : AppTheme.primaryRed,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _getValidationMessage(),
              style: TextStyle(
                fontSize: 14,
                color: _isValid ? AppTheme.primaryGreen : AppTheme.primaryRed,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (!_isValid &&
              (_splitMethod == AdvancedSplitMethod.unequally ||
                  _splitMethod == AdvancedSplitMethod.byPercentages))
            CupertinoButton(
              onPressed: _autoBalance,
              padding: EdgeInsets.zero,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryBlue,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Text(
                  'Auto Balance',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _getValidationMessage() {
    if (_isValid) {
      return 'Split is valid and ready to save';
    }

    switch (_splitMethod) {
      case AdvancedSplitMethod.unequally:
        final difference = _totalSplitAmount - widget.totalAmount;
        return 'Difference: ${widget.currency} ${difference.toStringAsFixed(2)}';
      case AdvancedSplitMethod.byPercentages:
        return 'Total: ${_totalPercentage.toStringAsFixed(1)}% (need 100%)';
      default:
        return 'Please select at least one person';
    }
  }
}
