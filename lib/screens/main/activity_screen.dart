import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/activity_item.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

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
          CupertinoSliverNavigationBar(
            heroTag: 'activity_nav',
            backgroundColor: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            largeTitle: const Text('Activity'),
          ),

          Consumer<AppStateProvider>(
            builder: (context, appState, child) {
              final expenses = appState.expenses;

              if (expenses.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Icon(
                          CupertinoIcons.bell,
                          size: 60,
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No activity yet',
                          style: AppTheme.headline.copyWith(
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Activity will appear here when you add expenses',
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

              // Sort expenses by date (most recent first)
              final sortedExpenses = List<Expense>.from(expenses);
              sortedExpenses.sort((a, b) => b.date.compareTo(a.date));

              return SliverPadding(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 20.0,
                  bottom: 110.0,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final expense = sortedExpenses[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == sortedExpenses.length - 1 ? 0 : 12.0,
                      ),
                      child: ActivityItem(expense: expense),
                    );
                  }, childCount: sortedExpenses.length),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
