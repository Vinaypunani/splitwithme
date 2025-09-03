import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../theme/app_theme.dart';
import '../group/create_group_screen.dart';
import '../group/group_detail_screen.dart';

class GroupsScreen extends StatefulWidget {
  const GroupsScreen({super.key});

  @override
  State<GroupsScreen> createState() => _GroupsScreenState();
}

class _GroupsScreenState extends State<GroupsScreen> {
  @override
  void initState() {
    super.initState();
    // Load groups when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<GroupProvider>().loadGroups();
    });
  }

  void _navigateToCreateGroup() {
    HapticFeedback.lightImpact();
    Navigator.of(
      context,
    ).push(CupertinoPageRoute(builder: (context) => const CreateGroupScreen()));
  }

  Future<void> _refreshGroups() async {
    await context.read<GroupProvider>().refreshGroups();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return CupertinoPageScaffold(
      backgroundColor: isDark
          ? AppTheme.darkBackground
          : AppTheme.lightBackground,
      child: Consumer<GroupProvider>(
        builder: (context, groupProvider, child) {
          return CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                heroTag: 'groups_nav',
                largeTitle: Text(
                  'Groups',
                  style: TextStyle(
                    color: isDark
                        ? AppTheme.darkPrimaryText
                        : AppTheme.lightPrimaryText,
                  ),
                ),
                backgroundColor: isDark
                    ? AppTheme.darkBackground
                    : AppTheme.lightBackground,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _navigateToCreateGroup,
                  child: Icon(
                    CupertinoIcons.add,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                ),
              ),
              CupertinoSliverRefreshControl(onRefresh: _refreshGroups),
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 8,
                  bottom: 100, // Extra padding for bottom nav
                ),
                sliver: _buildGroupsList(groupProvider, isDark),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGroupsList(GroupProvider groupProvider, bool isDark) {
    if (groupProvider.status == GroupStatus.loading &&
        groupProvider.groups.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: CupertinoActivityIndicator()),
      );
    }

    if (groupProvider.status == GroupStatus.error &&
        groupProvider.groups.isEmpty) {
      return SliverFillRemaining(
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
                'Error Loading Groups',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.darkPrimaryText
                      : AppTheme.lightPrimaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                groupProvider.errorMessage ?? 'Something went wrong',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                ),
              ),
              const SizedBox(height: 24),
              CupertinoButton.filled(
                onPressed: _refreshGroups,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (groupProvider.groups.isEmpty) {
      return SliverFillRemaining(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                CupertinoIcons.group,
                size: 64,
                color: isDark
                    ? AppTheme.darkSecondaryText
                    : AppTheme.lightSecondaryText,
              ),
              const SizedBox(height: 16),
              Text(
                'No Groups Yet',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppTheme.darkPrimaryText
                      : AppTheme.lightPrimaryText,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Create your first group to start\nsplitting expenses with friends',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                ),
              ),
              const SizedBox(height: 24),
              CupertinoButton.filled(
                onPressed: _navigateToCreateGroup,
                child: const Text('Create Group'),
              ),
            ],
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        final group = groupProvider.groups[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: ApiGroupListItem(group: group),
        );
      }, childCount: groupProvider.groups.length),
    );
  }
}

// New widget for API groups
class ApiGroupListItem extends StatelessWidget {
  final dynamic group; // This will be ApiGroup

  const ApiGroupListItem({super.key, required this.group});

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        Navigator.of(context).push(
          CupertinoPageRoute(
            builder: (context) => GroupDetailScreen(groupId: group.id),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark
              ? AppTheme.darkCardBackground
              : AppTheme.lightCardBackground,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: (isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator)
                  .withOpacity(0.5),
              offset: const Offset(0, 1),
              blurRadius: 3,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Group Avatar
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    CupertinoIcons.group,
                    color: AppTheme.primaryBlue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.name,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      if (group.description != null &&
                          group.description!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          group.description!,
                          style: TextStyle(
                            fontSize: 14,
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(
                  CupertinoIcons.chevron_right,
                  color: isDark
                      ? AppTheme.darkSecondaryText
                      : AppTheme.lightSecondaryText,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _buildInfoChip(
                  icon: CupertinoIcons.person_2,
                  text:
                      '${group.members.length} member${group.members.length != 1 ? 's' : ''}',
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  icon: CupertinoIcons.money_dollar,
                  text: group.currency,
                  isDark: isDark,
                ),
                const SizedBox(width: 12),
                _buildInfoChip(
                  icon: CupertinoIcons.tag,
                  text: group.category,
                  isDark: isDark,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String text,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 12,
            color: isDark
                ? AppTheme.darkSecondaryText
                : AppTheme.lightSecondaryText,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              color: isDark
                  ? AppTheme.darkSecondaryText
                  : AppTheme.lightSecondaryText,
            ),
          ),
        ],
      ),
    );
  }
}
