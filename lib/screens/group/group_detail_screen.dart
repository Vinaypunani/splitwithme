import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';
import '../expense/add_expense_screen.dart';
import 'edit_group_screen.dart';
import 'manage_members_screen.dart';

class GroupDetailScreen extends StatefulWidget {
  final String groupId;

  const GroupDetailScreen({super.key, required this.groupId});

  @override
  State<GroupDetailScreen> createState() => _GroupDetailScreenState();
}

class _GroupDetailScreenState extends State<GroupDetailScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ApiExpense> _filteredExpenses = [];
  bool _isSearching = false;
  bool _isLoadingMore = false;
  bool _hasMoreExpenses = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadGroupWithErrorHandling();
    });
    _searchController.addListener(_filterExpenses);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadGroupWithErrorHandling() async {
    try {
      await context.read<GroupProvider>().loadGroup(widget.groupId);
      _updateFilteredExpenses();
    } catch (e) {
      if (mounted) {
        showCupertinoDialog(
          context: context,
          builder: (context) => CupertinoAlertDialog(
            title: const Text('Connection Error'),
            content: Text(
              'Unable to load group details. Please check your internet connection and try again.\n\nError: $e',
            ),
            actions: [
              CupertinoDialogAction(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop(); // Go back to groups list
                },
                child: const Text('Go Back'),
              ),
              CupertinoDialogAction(
                onPressed: () {
                  Navigator.of(context).pop();
                  _loadGroupWithErrorHandling(); // Retry
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        );
      }
    }
  }

  Future<void> _refreshGroup() async {
    await context.read<GroupProvider>().loadGroup(widget.groupId);
    _updateFilteredExpenses();
  }

  void _updateFilteredExpenses() {
    final groupProvider = context.read<GroupProvider>();
    setState(() {
      _filteredExpenses = List.from(groupProvider.currentGroupExpenses);
    });
  }

  void _filterExpenses() {
    final query = _searchController.text.toLowerCase().trim();
    final groupProvider = context.read<GroupProvider>();

    setState(() {
      if (query.isEmpty) {
        _filteredExpenses = List.from(groupProvider.currentGroupExpenses);
        _isSearching = false;
      } else {
        _isSearching = true;
        _filteredExpenses = groupProvider.currentGroupExpenses.where((expense) {
          return expense.description.toLowerCase().contains(query) ||
              expense.paidBy.any(
                (payer) => payer.user.name.toLowerCase().contains(query),
              ) ||
              expense.category.toLowerCase().contains(query);
        }).toList();
      }
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreExpenses();
    }
  }

  Future<void> _loadMoreExpenses() async {
    if (_isLoadingMore || !_hasMoreExpenses) return;

    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading more expenses (implement actual pagination later)
    await Future.delayed(const Duration(milliseconds: 500));

    setState(() {
      _isLoadingMore = false;
      // For now, we'll assume no more expenses to load
      _hasMoreExpenses = false;
    });
  }

  void _addExpense() {
    Navigator.of(context)
        .push(
          CupertinoPageRoute(
            builder: (context) => AddExpenseScreen(groupId: widget.groupId),
          ),
        )
        .then((_) {
          // Refresh group data after adding expense
          _refreshGroup();
        });
  }

  void _editGroup() {
    final group = context.read<GroupProvider>().currentGroup;
    if (group != null) {
      Navigator.of(context)
          .push(
            CupertinoPageRoute(
              builder: (context) => EditGroupScreen(group: group),
            ),
          )
          .then((_) {
            _refreshGroup();
          });
    }
  }

  void _manageMembers() {
    final group = context.read<GroupProvider>().currentGroup;
    if (group != null) {
      Navigator.of(context)
          .push(
            CupertinoPageRoute(
              builder: (context) => ManageMembersScreen(group: group),
            ),
          )
          .then((_) {
            _refreshGroup();
          });
    }
  }

  void _deleteGroup() {
    final group = context.read<GroupProvider>().currentGroup;
    if (group == null) return;

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Group'),
        content: Text(
          'Are you sure you want to delete "${group.name}"? This action cannot be undone and will delete all expenses in this group.',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await context.read<GroupProvider>().deleteGroup(
                widget.groupId,
              );
              if (success && mounted) {
                Navigator.of(context).pop(); // Go back to groups list
                _showSuccess('Group deleted successfully');
              } else {
                _showError('Failed to delete group');
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _leaveGroup() {
    final group = context.read<GroupProvider>().currentGroup;
    final currentUser = context.read<AuthProvider>().user;
    if (group == null || currentUser == null) return;

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Leave Group'),
        content: Text('Are you sure you want to leave "${group.name}"?'),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              Navigator.of(context).pop();
              final success = await context.read<GroupProvider>().removeMember(
                widget.groupId,
                currentUser.id,
              );
              if (success && mounted) {
                Navigator.of(context).pop(); // Go back to groups list
                _showSuccess('Left group successfully');
              } else {
                _showError('Failed to leave group');
              }
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  void _showGroupOptions() {
    final group = context.read<GroupProvider>().currentGroup;
    final currentUser = context.read<AuthProvider>().user;
    if (group == null || currentUser == null) return;

    final isAdmin = group.members.any(
      (member) => member.user.id == currentUser.id && member.role == 'admin',
    );

    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(group.name),
        message: const Text('Group Options'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              _manageMembers();
            },
            child: const Text('Manage Members'),
          ),
          if (isAdmin) ...[
            CupertinoActionSheetAction(
              onPressed: () {
                Navigator.of(context).pop();
                _editGroup();
              },
              child: const Text('Edit Group'),
            ),
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
                _deleteGroup();
              },
              child: const Text('Delete Group'),
            ),
          ] else ...[
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
                _leaveGroup();
              },
              child: const Text('Leave Group'),
            ),
          ],
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  void _showInviteCode() {
    final group = context.read<GroupProvider>().currentGroup;
    if (group == null || group.inviteCode == null) return;

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Invite Code'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Share this code with others to invite them to the group:',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                group.inviteCode!,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: group.inviteCode!));
              Navigator.of(context).pop();
              _showSuccess('Invite code copied to clipboard');
            },
            child: const Text('Copy Code'),
          ),
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Success'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showError(String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Map<String, double> _calculateExpenseSummary(
    List<ApiExpense> expenses,
    String currentUserId,
  ) {
    double totalExpenses = 0;
    double youOwe = 0;
    double youAreOwed = 0;

    for (var expense in expenses) {
      totalExpenses += expense.amount;

      // Calculate what current user owes or is owed
      for (var split in expense.splits) {
        if (split.user.id == currentUserId) {
          if (expense.paidBy.any((payer) => payer.user.id == currentUserId)) {
            // User paid, so others owe them
            youAreOwed += (expense.amount - split.amount);
          } else {
            // User owes for their split
            if (!split.isPaid) {
              youOwe += split.amount;
            }
          }
          break;
        }
      }
    }

    return {'total': totalExpenses, 'youOwe': youOwe, 'youAreOwed': youAreOwed};
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return Consumer<GroupProvider>(
      builder: (context, groupProvider, child) {
        if (groupProvider.isLoading && groupProvider.currentGroup == null) {
          return CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              middle: const Text('Group Details'),
              leading: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).pop(),
                child: const Icon(CupertinoIcons.back),
              ),
            ),
            child: const Center(child: CupertinoActivityIndicator()),
          );
        }

        final group = groupProvider.currentGroup;
        if (group == null) {
          return CupertinoPageScaffold(
            navigationBar: CupertinoNavigationBar(
              middle: const Text('Group Details'),
              leading: CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.of(context).pop(),
                child: const Icon(CupertinoIcons.back),
              ),
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    CupertinoIcons.exclamationmark_triangle,
                    size: 64,
                    color: isDark
                        ? AppTheme.darkSecondaryText
                        : AppTheme.lightSecondaryText,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    groupProvider.status == GroupStatus.error
                        ? 'Error loading group'
                        : 'Group not found',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                  if (groupProvider.errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        groupProvider.errorMessage!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          color: isDark
                              ? AppTheme.darkSecondaryText
                              : AppTheme.lightSecondaryText,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Text(
                    'Group ID: ${widget.groupId}',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppTheme.darkSecondaryText
                          : AppTheme.lightSecondaryText,
                      fontFamily: 'monospace',
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CupertinoButton(
                        onPressed: () => _refreshGroup(),
                        child: const Text('Retry'),
                      ),
                      const SizedBox(width: 16),
                      CupertinoButton.filled(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Go Back'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        final currentUser = context.watch<AuthProvider>().user;
        final isAdmin =
            currentUser != null &&
            group.members.any(
              (member) =>
                  member.user.id == currentUser.id && member.role == 'admin',
            );

        final expenseSummary = currentUser != null
            ? _calculateExpenseSummary(_filteredExpenses, currentUser.id)
            : {'total': 0.0, 'youOwe': 0.0, 'youAreOwed': 0.0};

        return CupertinoPageScaffold(
          navigationBar: CupertinoNavigationBar(
            middle: Text(group.name),
            leading: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () => Navigator.of(context).pop(),
              child: const Icon(CupertinoIcons.back),
            ),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _showGroupOptions,
              child: const Icon(CupertinoIcons.ellipsis),
            ),
          ),
          child: CustomScrollView(
            controller: _scrollController,
            slivers: [
              CupertinoSliverRefreshControl(onRefresh: _refreshGroup),

              // Group Info Header
              SliverToBoxAdapter(
                child: _buildGroupHeader(group, isAdmin, isDark),
              ),

              // Expense Summary
              SliverToBoxAdapter(
                child: _buildExpenseSummary(group, expenseSummary, isDark),
              ),

              // Add Expense Button
              SliverToBoxAdapter(child: _buildAddExpenseButton(isDark)),

              // Search Bar
              SliverToBoxAdapter(child: _buildSearchBar(isDark)),

              // Expenses List
              _buildExpensesList(isDark),

              // Loading indicator for infinite scroll
              if (_isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CupertinoActivityIndicator()),
                  ),
                ),

              // Bottom padding
              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildGroupHeader(ApiGroup group, bool isAdmin, bool isDark) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryBlue.withOpacity(0.8),
            AppTheme.primaryBlue.withOpacity(0.6),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryBlue.withOpacity(0.3),
            offset: const Offset(0, 4),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  CupertinoIcons.group,
                  color: Colors.white,
                  size: 30,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      group.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (group.description != null &&
                        group.description!.isNotEmpty)
                      Text(
                        group.description!,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _buildInfoChip(
                icon: CupertinoIcons.money_dollar,
                text: group.currency,
                color: Colors.white.withOpacity(0.2),
                textColor: Colors.white,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                icon: CupertinoIcons.tag,
                text: group.category.toUpperCase(),
                color: Colors.white.withOpacity(0.2),
                textColor: Colors.white,
              ),
              const SizedBox(width: 12),
              _buildInfoChip(
                icon: CupertinoIcons.person_2,
                text: '${group.members.length} members',
                color: Colors.white.withOpacity(0.2),
                textColor: Colors.white,
              ),
            ],
          ),
          if (isAdmin && group.inviteCode != null) ...[
            const SizedBox(height: 16),
            CupertinoButton(
              onPressed: _showInviteCode,
              padding: EdgeInsets.zero,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      CupertinoIcons.link,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'Invite Code',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildExpenseSummary(
    ApiGroup group,
    Map<String, double> summary,
    bool isDark,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator)
                .withOpacity(0.3),
            offset: const Offset(0, 2),
            blurRadius: 8,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expense Summary',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isDark
                  ? AppTheme.darkPrimaryText
                  : AppTheme.lightPrimaryText,
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'Total Expenses',
                  '${group.currency} ${summary['total']!.toStringAsFixed(2)}',
                  AppTheme.primaryBlue,
                  CupertinoIcons.money_dollar,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'You Owe',
                  '${group.currency} ${summary['youOwe']!.toStringAsFixed(2)}',
                  AppTheme.primaryRed,
                  CupertinoIcons.arrow_up_circle,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildSummaryCard(
                  'You Are Owed',
                  '${group.currency} ${summary['youAreOwed']!.toStringAsFixed(2)}',
                  AppTheme.primaryGreen,
                  CupertinoIcons.arrow_down_circle,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildSummaryCard(
                  'Net Balance',
                  '${group.currency} ${(summary['youAreOwed']! - summary['youOwe']!).toStringAsFixed(2)}',
                  (summary['youAreOwed']! - summary['youOwe']!) >= 0
                      ? AppTheme.primaryGreen
                      : AppTheme.primaryRed,
                  CupertinoIcons.equal_circle,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(
    String title,
    String amount,
    Color color,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddExpenseButton(bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CupertinoButton(
        onPressed: _addExpense,
        padding: EdgeInsets.zero,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppTheme.primaryGreen,
                AppTheme.primaryGreen.withOpacity(0.8),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppTheme.primaryGreen.withOpacity(0.3),
                offset: const Offset(0, 4),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                CupertinoIcons.add_circled,
                color: Colors.white,
                size: 24,
              ),
              const SizedBox(width: 12),
              const Text(
                'Add Expense',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    if (_filteredExpenses.isEmpty && !_isSearching) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: CupertinoTextField(
        controller: _searchController,
        placeholder: 'Search expenses...',
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCardBackground
              : AppTheme.lightCardBackground,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
          ),
        ),
        style: TextStyle(
          color: isDark ? AppTheme.darkPrimaryText : AppTheme.lightPrimaryText,
        ),
        prefix: Padding(
          padding: const EdgeInsets.only(left: 8),
          child: Icon(
            CupertinoIcons.search,
            color: isDark
                ? AppTheme.darkSecondaryText
                : AppTheme.lightSecondaryText,
            size: 18,
          ),
        ),
        suffix: _searchController.text.isNotEmpty
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: () {
                  _searchController.clear();
                  _filterExpenses();
                },
                child: Icon(
                  CupertinoIcons.clear,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                  size: 18,
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildExpensesList(bool isDark) {
    if (_filteredExpenses.isEmpty) {
      return SliverToBoxAdapter(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(
                _isSearching
                    ? CupertinoIcons.search
                    : CupertinoIcons.money_dollar,
                size: 48,
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
              const SizedBox(height: 16),
              Text(
                _isSearching ? 'No expenses found' : 'No expenses yet',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.darkPrimaryText
                      : AppTheme.lightPrimaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _isSearching
                    ? 'Try a different search term'
                    : 'Add your first expense to get started!',
                style: TextStyle(
                  fontSize: 14,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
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
        if (index >= _filteredExpenses.length) return null;

        final expense = _filteredExpenses[index];
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: _buildExpenseItem(expense, isDark),
        );
      }, childCount: _filteredExpenses.length),
    );
  }

  Widget _buildExpenseItem(ApiExpense expense, bool isDark) {
    final currentUser = context.watch<AuthProvider>().user;
    final userSplit = currentUser != null
        ? expense.splits.firstWhere(
            (split) => split.user.id == currentUser.id,
            orElse: () => ExpenseSplit(
              user: currentUser,
              amount: 0,
              percentage: 0,
              shares: 0,
              isPaid: true,
            ),
          )
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark
            ? AppTheme.darkCardBackground
            : AppTheme.lightCardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator)
                .withOpacity(0.3),
            offset: const Offset(0, 2),
            blurRadius: 8,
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
                  color: _getCategoryColor(expense.category).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(25),
                ),
                child: Icon(
                  _getCategoryIcon(expense.category),
                  color: _getCategoryColor(expense.category),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      expense.description,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Paid by ${expense.paidBy.map((p) => p.user.name).join(', ')}',
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? AppTheme.darkSecondaryText
                            : AppTheme.lightSecondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${expense.currency} ${expense.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: expense.isSettled
                          ? AppTheme.primaryGreen.withOpacity(0.2)
                          : AppTheme.primaryOrange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      expense.isSettled ? 'Settled' : 'Pending',
                      style: TextStyle(
                        fontSize: 12,
                        color: expense.isSettled
                            ? AppTheme.primaryGreen
                            : AppTheme.primaryOrange,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (userSplit != null && userSplit.amount > 0) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: userSplit.isPaid
                    ? AppTheme.primaryGreen.withOpacity(0.1)
                    : AppTheme.primaryRed.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    userSplit.isPaid
                        ? CupertinoIcons.checkmark_circle_fill
                        : CupertinoIcons.exclamationmark_circle_fill,
                    color: userSplit.isPaid
                        ? AppTheme.primaryGreen
                        : AppTheme.primaryRed,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    userSplit.isPaid
                        ? 'You paid ${expense.currency} ${userSplit.amount.toStringAsFixed(2)}'
                        : 'You owe ${expense.currency} ${userSplit.amount.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 14,
                      color: userSplit.isPaid
                          ? AppTheme.primaryGreen
                          : AppTheme.primaryRed,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    Color? color,
    Color? textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color ?? AppTheme.primaryBlue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor ?? AppTheme.primaryBlue),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: textColor ?? AppTheme.primaryBlue,
            ),
          ),
        ],
      ),
    );
  }

  Color _getCategoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return AppTheme.primaryOrange;
      case 'transport':
        return AppTheme.primaryBlue;
      case 'entertainment':
        return AppTheme.primaryPurple;
      case 'shopping':
        return AppTheme.primaryGreen;
      case 'utilities':
        return AppTheme.primaryRed;
      default:
        return AppTheme.primaryBlue;
    }
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return CupertinoIcons.square_favorites_alt;
      case 'transport':
        return CupertinoIcons.car;
      case 'entertainment':
        return CupertinoIcons.play_circle;
      case 'shopping':
        return CupertinoIcons.bag;
      case 'utilities':
        return CupertinoIcons.lightbulb;
      default:
        return CupertinoIcons.money_dollar;
    }
  }
}
