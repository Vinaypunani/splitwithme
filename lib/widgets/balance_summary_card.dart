import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';

class BalanceSummaryCard extends StatelessWidget {
  final Group group;

  const BalanceSummaryCard({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final expenses = appState.getExpensesForGroup(group.id);
        final totalAmount = expenses.fold(
          0.0,
          (sum, expense) => sum + expense.amount,
        );
        final currentUserId = appState.currentUser?.id ?? '';
        final userBalance = _calculateUserBalance(expenses, currentUserId);

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppTheme.primaryPurple,
                AppTheme.primaryPurple.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryPurple.withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Group Summary',
                    style: AppTheme.callout.copyWith(
                      color: CupertinoColors.white.withOpacity(0.9),
                    ),
                  ),
                  Icon(
                    CupertinoIcons.chart_bar_alt_fill,
                    color: CupertinoColors.white,
                    size: 20,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Total spent
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Spent',
                          style: AppTheme.footnote.copyWith(
                            color: CupertinoColors.white.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${totalAmount.toStringAsFixed(2)}',
                          style: AppTheme.title2.copyWith(
                            color: CupertinoColors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // User balance
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        userBalance >= 0 ? 'You are owed' : 'You owe',
                        style: AppTheme.footnote.copyWith(
                          color: CupertinoColors.white.withOpacity(0.8),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        userBalance >= 0
                            ? '+\$${userBalance.abs().toStringAsFixed(2)}'
                            : '-\$${userBalance.abs().toStringAsFixed(2)}',
                        style: AppTheme.title3.copyWith(
                          color: CupertinoColors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Quick stats
              Row(
                children: [
                  Expanded(
                    child: _buildQuickStat(
                      'Expenses',
                      '${expenses.length}',
                      CupertinoIcons.doc_text,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildQuickStat(
                      'Members',
                      '${group.members.length}',
                      CupertinoIcons.person_2,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildQuickStat(
                      'Avg/Person',
                      totalAmount > 0
                          ? '\$${(totalAmount / group.members.length).toStringAsFixed(0)}'
                          : '\$0',
                      CupertinoIcons.person_circle,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStat(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: CupertinoColors.white.withOpacity(0.8), size: 16),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.headline.copyWith(
            color: CupertinoColors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTheme.caption2.copyWith(
            color: CupertinoColors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }

  double _calculateUserBalance(List<Expense> expenses, String userId) {
    double balance = 0.0;

    for (final expense in expenses) {
      if (expense.splitWith.contains(userId)) {
        final splitAmount = expense.amount / expense.splitWith.length;

        if (expense.paidBy == userId) {
          // User paid, others owe them
          balance += expense.amount - splitAmount;
        } else {
          // User owes their share
          balance -= splitAmount;
        }
      }
    }

    return balance;
  }
}
