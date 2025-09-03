import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../providers/theme_provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/profile_menu_item.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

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
            heroTag: 'profile_nav',
            backgroundColor: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            largeTitle: const Text('Profile'),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(
                left: 20.0,
                right: 20.0,
                top: 20.0,
                bottom: 110.0,
              ),
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  // Profile header
                  Consumer<AppStateProvider>(
                    builder: (context, appState, child) {
                      final user = appState.currentUser;
                      return Column(
                        children: [
                          // Avatar
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppTheme.primaryBlue.withOpacity(0.1),
                            ),
                            child: Icon(
                              CupertinoIcons.person_fill,
                              size: 40,
                              color: AppTheme.primaryBlue,
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Name
                          Text(
                            user?.name ?? 'John Doe',
                            style: AppTheme.title2.copyWith(
                              color: isDark
                                  ? AppTheme.darkPrimaryText
                                  : AppTheme.lightPrimaryText,
                            ),
                          ),

                          const SizedBox(height: 4),

                          // Email
                          Text(
                            user?.email ?? 'john@example.com',
                            style: AppTheme.callout.copyWith(
                              color: isDark
                                  ? AppTheme.darkSecondaryText
                                  : AppTheme.lightSecondaryText,
                            ),
                          ),
                        ],
                      );
                    },
                  ),

                  const SizedBox(height: 40),

                  // Menu items
                  Container(
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkCardBackground
                          : AppTheme.lightCardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        ProfileMenuItem(
                          icon: CupertinoIcons.person_badge_plus,
                          title: 'Edit Profile',
                          onTap: () {
                            _showComingSoonAlert(context, 'Edit Profile');
                          },
                        ),
                        _buildDivider(isDark),
                        ProfileMenuItem(
                          icon: CupertinoIcons.bell,
                          title: 'Notifications',
                          onTap: () {
                            _showComingSoonAlert(context, 'Notifications');
                          },
                        ),
                        _buildDivider(isDark),
                        Consumer<ThemeProvider>(
                          builder: (context, themeProvider, child) {
                            return ProfileMenuItem(
                              icon: themeProvider.isDarkMode
                                  ? CupertinoIcons.sun_max
                                  : CupertinoIcons.moon,
                              title: themeProvider.isDarkMode
                                  ? 'Light Mode'
                                  : 'Dark Mode',
                              onTap: () {
                                themeProvider.toggleTheme();
                              },
                            );
                          },
                        ),
                        _buildDivider(isDark),
                        ProfileMenuItem(
                          icon: CupertinoIcons.question_circle,
                          title: 'Help & Support',
                          onTap: () {
                            _showComingSoonAlert(context, 'Help & Support');
                          },
                        ),
                        _buildDivider(isDark),
                        ProfileMenuItem(
                          icon: CupertinoIcons.info_circle,
                          title: 'About',
                          onTap: () {
                            _showAboutDialog(context);
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Sign out button
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppTheme.darkCardBackground
                          : AppTheme.lightCardBackground,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ProfileMenuItem(
                      icon: CupertinoIcons.square_arrow_left,
                      title: 'Sign Out',
                      titleColor: AppTheme.primaryRed,
                      onTap: () {
                        _showSignOutDialog(context);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDivider(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 1,
      color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
    );
  }

  void _showComingSoonAlert(BuildContext context, String feature) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(feature),
        content: const Text('This feature is coming soon!'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('About SplitWithMe'),
        content: const Text(
          'SplitWithMe is a modern expense splitting app built with Flutter.\n\nVersion 1.0.0',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_logged_in', false);
              Navigator.of(context).pop();
              // Navigate back to login - in a real app you'd handle this with proper state management
            },
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );
  }
}
