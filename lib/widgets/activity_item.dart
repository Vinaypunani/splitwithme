import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';

class ActivityItem extends StatelessWidget {
  final Expense expense;

  const ActivityItem({super.key, required this.expense});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final paidByUser = appState.getUserById(expense.paidBy);
        final currentUser = appState.currentUser;
        final isCurrentUserPayer = expense.paidBy == currentUser?.id;

        return Container(
          padding: const EdgeInsets.all(16.0),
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
          child: Row(
            children: [
              // Activity icon
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isCurrentUserPayer
                      ? AppTheme.primaryGreen.withOpacity(0.1)
                      : AppTheme.primaryBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  isCurrentUserPayer
                      ? CupertinoIcons.add_circled
                      : CupertinoIcons.money_dollar_circle,
                  color: isCurrentUserPayer
                      ? AppTheme.primaryGreen
                      : AppTheme.primaryBlue,
                  size: 20,
                ),
              ),

              const SizedBox(width: 12),

              // Activity details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isCurrentUserPayer
                          ? 'You added "${expense.description}"'
                          : '${paidByUser?.name ?? 'Someone'} added "${expense.description}"',
                      style: AppTheme.callout.copyWith(
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _formatDateTime(expense.date),
                      style: AppTheme.caption1.copyWith(
                        color: isDark
                            ? AppTheme.darkSecondaryText
                            : AppTheme.lightSecondaryText,
                      ),
                    ),
                  ],
                ),
              ),

              // Amount
              Text(
                '\$${expense.amount.toStringAsFixed(2)}',
                style: AppTheme.callout.copyWith(
                  color: isDark
                      ? AppTheme.darkPrimaryText
                      : AppTheme.lightPrimaryText,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDateTime(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 1) {
      return 'Just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h ago';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}
