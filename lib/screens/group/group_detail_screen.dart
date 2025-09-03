import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/expense_list_item.dart';
import '../../widgets/balance_summary_card.dart';
import '../expense/add_expense_screen.dart';

class GroupDetailScreen extends StatelessWidget {
  final Group group;

  const GroupDetailScreen({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoPageScaffold(
      backgroundColor: isDark
          ? AppTheme.darkBackground
          : AppTheme.lightBackground,
      child: Consumer<AppStateProvider>(
        builder: (context, appState, child) {
          final expenses = appState.getExpensesForGroup(group.id);
          final members = group.members
              .map((id) => appState.getUserById(id))
              .where((user) => user != null)
              .cast<User>()
              .toList();

          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                heroTag: 'group_detail_nav',
                backgroundColor: isDark
                    ? AppTheme.darkCardBackground
                    : AppTheme.lightCardBackground,
                largeTitle: Text(group.name),
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.of(context).push(
                      CupertinoPageRoute(
                        builder: (context) => AddExpenseScreen(group: group),
                      ),
                    );
                  },
                  child: const Icon(
                    CupertinoIcons.add,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Group info card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20.0),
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
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    CupertinoIcons.group_solid,
                                    color: AppTheme.primaryBlue,
                                    size: 24,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        group.name,
                                        style: AppTheme.title3.copyWith(
                                          color: isDark
                                              ? AppTheme.darkPrimaryText
                                              : AppTheme.lightPrimaryText,
                                        ),
                                      ),
                                      if (group.description != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          group.description!,
                                          style: AppTheme.callout.copyWith(
                                            color: isDark
                                                ? AppTheme.darkSecondaryText
                                                : AppTheme.lightSecondaryText,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 20),

                            // Members section
                            Text(
                              'Members (${members.length})',
                              style: AppTheme.headline.copyWith(
                                color: isDark
                                    ? AppTheme.darkPrimaryText
                                    : AppTheme.lightPrimaryText,
                              ),
                            ),

                            const SizedBox(height: 12),

                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: members.map((member) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryBlue.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        CupertinoIcons.person_fill,
                                        size: 12,
                                        color: AppTheme.primaryBlue,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        member.name,
                                        style: AppTheme.caption1.copyWith(
                                          color: AppTheme.primaryBlue,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Balance summary
                      BalanceSummaryCard(group: group),

                      const SizedBox(height: 24),

                      // Expenses section header
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Expenses (${expenses.length})',
                            style: AppTheme.title3.copyWith(
                              color: isDark
                                  ? AppTheme.darkPrimaryText
                                  : AppTheme.lightPrimaryText,
                            ),
                          ),
                          if (expenses.isNotEmpty)
                            CupertinoButton(
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                _showSettleUpSheet(context, group, members);
                              },
                              child: Text(
                                'Settle Up',
                                style: AppTheme.callout.copyWith(
                                  color: AppTheme.primaryGreen,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              minimumSize: Size(0, 0),
                            ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),

              // Expenses list
              if (expenses.isEmpty)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Icon(
                          CupertinoIcons.money_dollar_circle,
                          size: 60,
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No expenses yet',
                          style: AppTheme.headline.copyWith(
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Add the first expense for this group',
                          style: AppTheme.callout.copyWith(
                            color: isDark
                                ? AppTheme.darkTertiaryText
                                : AppTheme.lightTertiaryText,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final expense = expenses[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        left: 20.0,
                        right: 20.0,
                        bottom: index == expenses.length - 1 ? 20.0 : 8.0,
                      ),
                      child: ExpenseListItem(expense: expense),
                    );
                  }, childCount: expenses.length),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showSettleUpSheet(
    BuildContext context,
    Group group,
    List<User> members,
  ) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCardBackground
              : AppTheme.lightCardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Consumer<AppStateProvider>(
          builder: (context, appState, child) {
            return Column(
              children: [
                // Handle bar
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppTheme.darkTertiaryText
                        : AppTheme.lightTertiaryText,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Settle Up',
                        style: AppTheme.title2.copyWith(
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Icon(
                          CupertinoIcons.xmark_circle_fill,
                          color: AppTheme.primaryRed,
                        ),
                      ),
                    ],
                  ),
                ),

                // Balance list
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    itemCount: members.length,
                    itemBuilder: (context, index) {
                      final member = members[index];
                      final balance = _calculateMemberBalance(
                        appState,
                        group.id,
                        member.id,
                      );

                      if (balance == 0) return const SizedBox.shrink();

                      final isPositive = balance > 0;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppTheme.darkSecondaryBackground
                              : AppTheme.lightBackground,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isPositive
                                ? AppTheme.primaryGreen
                                : AppTheme.primaryRed,
                            width: 1,
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color:
                                    (isPositive
                                            ? AppTheme.primaryGreen
                                            : AppTheme.primaryRed)
                                        .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPositive
                                    ? CupertinoIcons.arrow_up_circle
                                    : CupertinoIcons.arrow_down_circle,
                                color: isPositive
                                    ? AppTheme.primaryGreen
                                    : AppTheme.primaryRed,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    member.name,
                                    style: AppTheme.headline.copyWith(
                                      color: isDark
                                          ? AppTheme.darkPrimaryText
                                          : AppTheme.lightPrimaryText,
                                    ),
                                  ),
                                  Text(
                                    isPositive ? 'is owed' : 'owes',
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
                              '\$${balance.abs().toStringAsFixed(2)}',
                              style: AppTheme.title3.copyWith(
                                color: isPositive
                                    ? AppTheme.primaryGreen
                                    : AppTheme.primaryRed,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  double _calculateMemberBalance(
    AppStateProvider appState,
    String groupId,
    String memberId,
  ) {
    final expenses = appState.getExpensesForGroup(groupId);
    double balance = 0.0;

    for (final expense in expenses) {
      if (expense.splitWith.contains(memberId)) {
        final splitAmount = expense.amount / expense.splitWith.length;

        if (expense.paidBy == memberId) {
          // Member paid, others owe them
          balance += expense.amount - splitAmount;
        } else {
          // Member owes their share
          balance -= splitAmount;
        }
      }
    }

    return balance;
  }
}
