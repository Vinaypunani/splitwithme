import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../screens/expense/expense_detail_screen.dart';

class ExpenseListItem extends StatelessWidget {
  final Expense expense;

  const ExpenseListItem({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final paidByUser = appState.getUserById(expense.paidBy);
        final currentUser = appState.currentUser;
        final splitAmount = expense.amount / expense.splitWith.length;
        final isCurrentUserPayer = expense.paidBy == currentUser?.id;
        final isCurrentUserInvolved = expense.splitWith.contains(
          currentUser?.id,
        );

        return Hero(
          tag: 'expense_${expense.id}',
          child: GestureDetector(
            onTap: () {
              Navigator.of(context).push(
                CupertinoPageRoute(
                  builder: (context) => ExpenseDetailScreen(expense: expense),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(16.0),
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.darkCardBackground
                    : AppTheme.lightCardBackground,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: isDark
                        ? CupertinoColors.black.withOpacity(0.3)
                        : CupertinoColors.black.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Category icon
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _getCategoryColor(
                            expense.category,
                          ).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          _getCategoryIcon(expense.category),
                          color: _getCategoryColor(expense.category),
                          size: 20,
                        ),
                      ),

                      const SizedBox(width: 12),

                      // Expense details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              expense.description,
                              style: AppTheme.headline.copyWith(
                                color: isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Paid by ${paidByUser?.name ?? 'Unknown'}',
                              style: AppTheme.footnote.copyWith(
                                color: isDark
                                    ? AppTheme.darkSecondaryText
                                    : AppTheme.lightSecondaryText,
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Amount
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${expense.amount.toStringAsFixed(2)}',
                            style: AppTheme.headline.copyWith(
                              color: isDark
                                  ? AppTheme.darkPrimaryText
                                  : AppTheme.lightPrimaryText,
                            ),
                          ),
                          if (isCurrentUserInvolved) ...[
                            const SizedBox(height: 2),
                            Text(
                              isCurrentUserPayer
                                  ? '+\$${(expense.amount - splitAmount).toStringAsFixed(2)}'
                                  : '-\$${splitAmount.toStringAsFixed(2)}',
                              style: AppTheme.footnote.copyWith(
                                color: isCurrentUserPayer
                                    ? AppTheme.primaryGreen
                                    : AppTheme.primaryRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Split info
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.person_2,
                        size: 14,
                        color: isDark
                            ? AppTheme.darkTertiaryText
                            : AppTheme.lightTertiaryText,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Split ${expense.splitWith.length} ways',
                        style: AppTheme.caption1.copyWith(
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        _formatDate(expense.date),
                        style: AppTheme.caption1.copyWith(
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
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
      default:
        return CupertinoIcons.money_dollar_circle;
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date).inDays;

    if (difference == 0) {
      return 'Today';
    } else if (difference == 1) {
      return 'Yesterday';
    } else if (difference < 7) {
      return '${difference}d ago';
    } else {
      return '${date.day}/${date.month}';
    }
  }
}
