import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

class ProfileMenuItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Color? titleColor;

  const ProfileMenuItem({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color:
                  titleColor ??
                  (isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: AppTheme.callout.copyWith(
                  color:
                      titleColor ??
                      (isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText),
                ),
              ),
            ),
            Icon(
              CupertinoIcons.chevron_right,
              size: 16,
              color: isDark
                  ? AppTheme.darkTertiaryText
                  : AppTheme.lightTertiaryText,
            ),
          ],
        ),
      ),
    );
  }
}
