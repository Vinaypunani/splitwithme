import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final Expense expense;

  const ExpenseDetailScreen({super.key, required this.expense});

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
        middle: const Text('Expense Details'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () {
            // TODO: Add edit functionality
            _showEditOptions(context);
          },
          child: Icon(
            CupertinoIcons.ellipsis_circle,
            color: AppTheme.primaryBlue,
          ),
        ),
      ),
      child: SafeArea(
        child: Consumer<AppStateProvider>(
          builder: (context, appState, child) {
            final paidByUser = appState.getUserById(expense.paidBy);
            final currentUser = appState.currentUser;
            final group = expense.groupId != null
                ? appState.getGroupById(expense.groupId!)
                : null;
            final splitAmount = expense.amount / expense.splitWith.length;
            final isCurrentUserPayer = expense.paidBy == currentUser?.id;
            final isCurrentUserInvolved = expense.splitWith.contains(
              currentUser?.id,
            );

            return SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Hero expense card
                  Hero(
                    tag: 'expense_${expense.id}',
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 20),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkCardBackground
                            : AppTheme.lightCardBackground,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: isDark
                                ? CupertinoColors.black.withOpacity(0.3)
                                : CupertinoColors.black.withOpacity(0.1),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Category icon and name
                          Row(
                            children: [
                              Container(
                                width: 60,
                                height: 60,
                                decoration: BoxDecoration(
                                  color: _getCategoryColor(
                                    expense.category,
                                  ).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  _getCategoryIcon(expense.category),
                                  color: _getCategoryColor(expense.category),
                                  size: 30,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      expense.description,
                                      style: AppTheme.title2.copyWith(
                                        color: isDark
                                            ? AppTheme.darkPrimaryText
                                            : AppTheme.lightPrimaryText,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      expense.category ?? 'Other',
                                      style: AppTheme.subheadline.copyWith(
                                        color: _getCategoryColor(
                                          expense.category,
                                        ),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 24),

                          // Amount display
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 16,
                              horizontal: 20,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppTheme.darkBackground
                                  : AppTheme.lightBackground,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '\$${expense.amount.toStringAsFixed(2)}',
                                  style: AppTheme.largeTitle.copyWith(
                                    color: isDark
                                        ? AppTheme.darkPrimaryText
                                        : AppTheme.lightPrimaryText,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (isCurrentUserInvolved) ...[
                            const SizedBox(height: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    (isCurrentUserPayer
                                            ? AppTheme.primaryGreen
                                            : AppTheme.primaryRed)
                                        .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    isCurrentUserPayer
                                        ? CupertinoIcons.arrow_up_circle_fill
                                        : CupertinoIcons.arrow_down_circle_fill,
                                    color: isCurrentUserPayer
                                        ? AppTheme.primaryGreen
                                        : AppTheme.primaryRed,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    isCurrentUserPayer
                                        ? 'You are owed \$${(expense.amount - splitAmount).toStringAsFixed(2)}'
                                        : 'You owe \$${splitAmount.toStringAsFixed(2)}',
                                    style: AppTheme.subheadline.copyWith(
                                      color: isCurrentUserPayer
                                          ? AppTheme.primaryGreen
                                          : AppTheme.primaryRed,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Details sections
                  _buildDetailSection(context, 'Payment Details', [
                    _buildDetailRow(
                      context,
                      'Paid by',
                      paidByUser?.name ?? 'Unknown',
                      icon: CupertinoIcons.person_circle,
                    ),
                    _buildDetailRow(
                      context,
                      'Date',
                      _formatFullDate(expense.date),
                      icon: CupertinoIcons.calendar,
                    ),
                    _buildDetailRow(
                      context,
                      'Time',
                      _formatTime(expense.date),
                      icon: CupertinoIcons.clock,
                    ),
                  ]),

                  const SizedBox(height: 20),

                  // Split details section
                  _buildDetailSection(context, 'Split Details', [
                    _buildDetailRow(
                      context,
                      'Split between',
                      '${expense.splitWith.length} people',
                      icon: CupertinoIcons.person_2,
                    ),
                    _buildDetailRow(
                      context,
                      'Amount per person',
                      '\$${splitAmount.toStringAsFixed(2)}',
                      icon: CupertinoIcons.money_dollar_circle,
                    ),
                  ]),

                  const SizedBox(height: 20),

                  // People involved section
                  _buildPeopleSection(context, appState),

                  if (group != null) ...[
                    const SizedBox(height: 20),
                    _buildDetailSection(context, 'Group', [
                      _buildDetailRow(
                        context,
                        'Group name',
                        group.name,
                        icon: CupertinoIcons.group,
                      ),
                      if (group.description != null)
                        _buildDetailRow(
                          context,
                          'Description',
                          group.description!,
                          icon: CupertinoIcons.info_circle,
                        ),
                    ]),
                  ],

                  const SizedBox(height: 40),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildDetailSection(
    BuildContext context,
    String title,
    List<Widget> children,
  ) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? CupertinoColors.black.withOpacity(0.2)
                : CupertinoColors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              title,
              style: AppTheme.headline.copyWith(
                color: isDark
                    ? AppTheme.darkPrimaryText
                    : AppTheme.lightPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...children,
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildDetailRow(
    BuildContext context,
    String label,
    String value, {
    IconData? icon,
  }) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 18,
              color: isDark
                  ? AppTheme.darkSecondaryText
                  : AppTheme.lightSecondaryText,
            ),
            const SizedBox(width: 12),
          ],
          Expanded(
            child: Text(
              label,
              style: AppTheme.body.copyWith(
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
            ),
          ),
          Text(
            value,
            style: AppTheme.body.copyWith(
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPeopleSection(BuildContext context, AppStateProvider appState) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final splitAmount = expense.amount / expense.splitWith.length;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isDark
                ? CupertinoColors.black.withOpacity(0.2)
                : CupertinoColors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
            child: Text(
              'People Involved',
              style: AppTheme.headline.copyWith(
                color: isDark
                    ? AppTheme.darkPrimaryText
                    : AppTheme.lightPrimaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ...expense.splitWith.map((userId) {
            final user = appState.getUserById(userId);
            final isPayer = userId == expense.paidBy;
            final isCurrentUser = userId == appState.currentUser?.id;

            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkBackground
                    : AppTheme.lightBackground,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isPayer
                          ? AppTheme.primaryGreen.withOpacity(0.1)
                          : AppTheme.primaryBlue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(
                      isPayer
                          ? CupertinoIcons.creditcard
                          : CupertinoIcons.person,
                      color: isPayer
                          ? AppTheme.primaryGreen
                          : AppTheme.primaryBlue,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              user?.name ?? 'Unknown',
                              style: AppTheme.body.copyWith(
                                color: isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (isCurrentUser) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryBlue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'You',
                                  style: AppTheme.caption1.copyWith(
                                    color: AppTheme.primaryBlue,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isPayer
                              ? 'Paid the full amount'
                              : 'Owes \$${splitAmount.toStringAsFixed(2)}',
                          style: AppTheme.footnote.copyWith(
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    isPayer
                        ? '\$${expense.amount.toStringAsFixed(2)}'
                        : '\$${splitAmount.toStringAsFixed(2)}',
                    style: AppTheme.subheadline.copyWith(
                      color: isPayer
                          ? AppTheme.primaryGreen
                          : (isDark
                                ? AppTheme.darkPrimaryText
                                : AppTheme.lightPrimaryText),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showEditOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Expense Options'),
        actions: [
          CupertinoActionSheetAction(
            child: const Text('Edit Expense'),
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Navigate to edit expense screen
              _showComingSoon(context, 'Edit functionality');
            },
          ),
          CupertinoActionSheetAction(
            child: const Text('Duplicate Expense'),
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement duplicate functionality
              _showComingSoon(context, 'Duplicate functionality');
            },
          ),
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            child: const Text('Delete Expense'),
            onPressed: () {
              Navigator.of(context).pop();
              _showDeleteConfirmation(context);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Expense'),
        content: const Text(
          'Are you sure you want to delete this expense? This action cannot be undone.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () {
              Navigator.of(context).pop();
              // TODO: Implement delete functionality
              _showComingSoon(context, 'Delete functionality');
            },
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Coming Soon'),
        content: Text('$feature will be available in a future update.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
        return AppTheme.primaryOrange;
      case 'transport':
        return AppTheme.primaryBlue;
      case 'accommodation':
        return AppTheme.primaryPurple;
      case 'entertainment':
        return AppTheme.primaryRed;
      case 'utilities':
        return AppTheme.primaryGreen;
      case 'shopping':
        return AppTheme.primaryPurple;
      default:
        return AppTheme.primaryGreen;
    }
  }

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
        return CupertinoIcons.bag;
      case 'transport':
        return CupertinoIcons.car;
      case 'accommodation':
        return CupertinoIcons.house;
      case 'entertainment':
        return CupertinoIcons.game_controller;
      case 'utilities':
        return CupertinoIcons.lightbulb;
      case 'shopping':
        return CupertinoIcons.shopping_cart;
      default:
        return CupertinoIcons.money_dollar_circle;
    }
  }

  String _formatFullDate(DateTime date) {
    final months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else {
      return '${months[date.month - 1]} ${date.day}, ${date.year}';
    }
  }

  String _formatTime(DateTime date) {
    final hour = date.hour;
    final minute = date.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    final displayMinute = minute.toString().padLeft(2, '0');

    return '$displayHour:$displayMinute $period';
  }
}
