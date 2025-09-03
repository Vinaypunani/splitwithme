import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../providers/group_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/modern_bottom_nav.dart';
import '../expense/add_expense_screen.dart';
import 'home_screen.dart';
import 'groups_screen.dart';
import 'activity_screen.dart';
import 'profile_screen.dart';

class MainTabScreen extends StatefulWidget {
  const MainTabScreen({super.key});

  @override
  State<MainTabScreen> createState() => _MainTabScreenState();
}

class _MainTabScreenState extends State<MainTabScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const GroupsScreen(),
    const ActivityScreen(),
    const ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    // Initialize mock data and load groups
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppStateProvider>().initializeMockData();
      context.read<GroupProvider>().initializeGroups();
    });
  }

  void _onTabSelected(int index) {
    setState(() {
      _currentIndex = index;
    });
    HapticFeedback.lightImpact();
  }

  void _onAddExpense() {
    HapticFeedback.mediumImpact();
    Navigator.of(
      context,
    ).push(CupertinoPageRoute(builder: (context) => const AddExpenseScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoPageScaffold(
      backgroundColor: isDark
          ? AppTheme.darkBackground
          : AppTheme.lightBackground,
      child: Stack(
        children: [
          // Main content
          IndexedStack(index: _currentIndex, children: _screens),

          // Modern bottom navigation
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: ModernBottomNav(
              currentIndex: _currentIndex,
              onTabSelected: _onTabSelected,
              onAddPressed: _onAddExpense,
            ),
          ),
        ],
      ),
    );
  }
}
