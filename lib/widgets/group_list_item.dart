import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';
import '../screens/group/group_detail_screen.dart';

class GroupListItem extends StatelessWidget {
  final Group group;

  const GroupListItem({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final expenses = appState.getExpensesForGroup(group.id);
        final totalAmount = expenses.fold(
          0.0,
          (sum, expense) => sum + expense.amount,
        );

        return GestureDetector(
          onTap: () {
            Navigator.of(context).push(
              CupertinoPageRoute(
                builder: (context) => GroupDetailScreen(group: group),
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
            child: Row(
              children: [
                // Group avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    CupertinoIcons.group_solid,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                ),

                const SizedBox(width: 16),

                // Group info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: AppTheme.headline.copyWith(
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      if (group.description != null) ...[
                        Text(
                          group.description!,
                          style: AppTheme.footnote.copyWith(
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Row(
                        children: [
                          Icon(
                            CupertinoIcons.person_2,
                            size: 12,
                            color: isDark
                                ? AppTheme.darkTertiaryText
                                : AppTheme.lightTertiaryText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${group.members.length} members',
                            style: AppTheme.caption1.copyWith(
                              color: isDark
                                  ? AppTheme.darkTertiaryText
                                  : AppTheme.lightTertiaryText,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Icon(
                            CupertinoIcons.money_dollar_circle,
                            size: 12,
                            color: isDark
                                ? AppTheme.darkTertiaryText
                                : AppTheme.lightTertiaryText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${expenses.length} expenses',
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

                // Total amount and arrow
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (totalAmount > 0) ...[
                      Text(
                        '\$${totalAmount.toStringAsFixed(2)}',
                        style: AppTheme.headline.copyWith(
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                    ],
                    Icon(
                      CupertinoIcons.chevron_right,
                      size: 16,
                      color: isDark
                          ? AppTheme.darkTertiaryText
                          : AppTheme.lightTertiaryText,
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
