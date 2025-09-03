import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/app_state_provider.dart';
import '../theme/app_theme.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStateProvider>(
      builder: (context, appState, child) {
        final balance = appState.getTotalBalance();
        final isPositive = balance >= 0;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(24.0),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isPositive
                  ? [
                      AppTheme.primaryGreen,
                      AppTheme.primaryGreen.withOpacity(0.8),
                    ]
                  : [AppTheme.primaryRed, AppTheme.primaryRed.withOpacity(0.8)],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color:
                    (isPositive ? AppTheme.primaryGreen : AppTheme.primaryRed)
                        .withOpacity(0.3),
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
                    'Total Balance',
                    style: AppTheme.callout.copyWith(
                      color: CupertinoColors.white.withOpacity(0.9),
                    ),
                  ),
                  Icon(
                    isPositive
                        ? CupertinoIcons.arrow_up_circle_fill
                        : CupertinoIcons.arrow_down_circle_fill,
                    color: CupertinoColors.white,
                    size: 20,
                  ),
                ],
              ),

              const SizedBox(height: 8),

              Text(
                isPositive
                    ? '+\$${balance.abs().toStringAsFixed(2)}'
                    : '-\$${balance.abs().toStringAsFixed(2)}',
                style: AppTheme.largeTitle.copyWith(
                  color: CupertinoColors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                isPositive ? 'You are owed' : 'You owe',
                style: AppTheme.footnote.copyWith(
                  color: CupertinoColors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
