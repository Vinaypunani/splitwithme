import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/expense_list_item.dart';
import '../expense/add_expense_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoPageScaffold(
      backgroundColor: isDark
          ? AppTheme.darkBackground
          : AppTheme.lightBackground,
      child: CustomScrollView(
        slivers: [
          // Navigation bar with large title
          CupertinoSliverNavigationBar(
            heroTag: 'home_nav',
            backgroundColor: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            largeTitle: const Text('SplitWithMe'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).push(
                  CupertinoPageRoute(
                    builder: (context) => const AddExpenseScreen(),
                  ),
                );
              },
              child: const Icon(
                CupertinoIcons.add,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Balance card
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0),
                  child: BalanceCard(),
                ),

                const SizedBox(height: 30),

                // Recent expenses section
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Expenses',
                        style: AppTheme.title3.copyWith(
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      CupertinoButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          // Navigate to all expenses
                        },
                        child: Text(
                          'See All',
                          style: AppTheme.callout.copyWith(
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        minimumSize: Size(0, 0),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),

          // Expenses list
          Consumer<AppStateProvider>(
            builder: (context, appState, child) {
              final recentExpenses = appState.getRecentExpenses();

              if (recentExpenses.isEmpty) {
                return SliverToBoxAdapter(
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
                          'Add your first expense to get started',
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
                );
              }

              return SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final expense = recentExpenses[index];
                  return Padding(
                    padding: EdgeInsets.only(
                      left: 20.0,
                      right: 20.0,
                      bottom: index == recentExpenses.length - 1 ? 110.0 : 8.0,
                    ),
                    child: ExpenseListItem(expense: expense),
                  );
                }, childCount: recentExpenses.length),
              );
            },
          ),
        ],
      ),
    );
  }
}
