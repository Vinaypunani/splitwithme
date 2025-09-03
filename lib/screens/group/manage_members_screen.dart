import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Colors;
import 'package:provider/provider.dart';
import '../../providers/group_provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/api_models.dart';
import '../../theme/app_theme.dart';

class ManageMembersScreen extends StatefulWidget {
  final ApiGroup group;

  const ManageMembersScreen({super.key, required this.group});

  @override
  State<ManageMembersScreen> createState() => _ManageMembersScreenState();
}

class _ManageMembersScreenState extends State<ManageMembersScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<ApiUser> _allUsers = [];
  List<ApiUser> _filteredUsers = [];
  bool _isLoadingUsers = false;
  bool _showAddMember = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterUsers);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoadingUsers = true;
    });

    try {
      final response = await ApiService.getAllUsers(limit: 100);
      if (response.success && response.data != null) {
        setState(() {
          _allUsers = response.data!.where((user) {
            // Exclude users who are already members
            return !widget.group.members.any(
              (member) => member.user.id == user.id,
            );
          }).toList();
          _filteredUsers = _allUsers;
        });
      }
    } catch (e) {
      _showError('Failed to load users: $e');
    } finally {
      setState(() {
        _isLoadingUsers = false;
      });
    }
  }

  void _filterUsers() {
    final query = _searchController.text.toLowerCase().trim();
    setState(() {
      if (query.isEmpty) {
        _filteredUsers = _allUsers;
      } else {
        _filteredUsers = _allUsers
            .where(
              (user) =>
                  user.name.toLowerCase().contains(query) ||
                  user.email.toLowerCase().contains(query),
            )
            .toList();
      }
    });
  }

  void _showAddMemberPanel() {
    setState(() {
      _showAddMember = true;
    });
    _loadUsers();
  }

  void _hideAddMemberPanel() {
    setState(() {
      _showAddMember = false;
      _searchController.clear();
    });
  }

  Future<void> _addMember(ApiUser user, {String role = 'member'}) async {
    final success = await context.read<GroupProvider>().addMember(
      widget.group.id,
      user.id,
      role: role,
    );

    if (success) {
      _showSuccess('${user.name} added to group');
      _hideAddMemberPanel();
      // Refresh the group data
      await context.read<GroupProvider>().loadGroup(widget.group.id);
      // Remove the user from available users list
      setState(() {
        _allUsers.removeWhere((u) => u.id == user.id);
        _filteredUsers.removeWhere((u) => u.id == user.id);
      });
    } else {
      final errorMessage = context.read<GroupProvider>().errorMessage;
      _showError(errorMessage ?? 'Failed to add member');
    }
  }

  Future<void> _removeMember(GroupMember member) async {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser == null) return;

    // Don't allow removing the last admin
    final adminCount = widget.group.members
        .where((m) => m.role == 'admin')
        .length;
    if (member.role == 'admin' && adminCount <= 1) {
      _showError(
        'Cannot remove the last admin. Please assign another admin first.',
      );
      return;
    }

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Remove Member'),
        content: Text(
          'Are you sure you want to remove ${member.user.name} from this group?',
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

              final success = await context.read<GroupProvider>().removeMember(
                widget.group.id,
                member.user.id,
              );

              if (success) {
                _showSuccess('${member.user.name} removed from group');
                // Refresh the group data
                await context.read<GroupProvider>().loadGroup(widget.group.id);
              } else {
                final errorMessage = context.read<GroupProvider>().errorMessage;
                _showError(errorMessage ?? 'Failed to remove member');
              }
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }

  Future<void> _changeRole(GroupMember member) async {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser == null) return;

    // Don't allow changing role of the last admin
    final adminCount = widget.group.members
        .where((m) => m.role == 'admin')
        .length;
    if (member.role == 'admin' && adminCount <= 1) {
      _showError(
        'Cannot change role of the last admin. Please assign another admin first.',
      );
      return;
    }

    final newRole = member.role == 'admin' ? 'member' : 'admin';

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Change Role'),
        content: Text(
          'Change ${member.user.name}\'s role to ${newRole.toUpperCase()}?',
        ),
        actions: [
          CupertinoDialogAction(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            onPressed: () async {
              Navigator.of(context).pop();

              // For now, we'll need to implement updateMemberRole in GroupProvider
              // This is a placeholder
              _showError(
                'Role change functionality will be implemented in the next update',
              );
            },
            child: const Text('Change'),
          ),
        ],
      ),
    );
  }

  void _showMemberOptions(GroupMember member) {
    final currentUser = context.read<AuthProvider>().user;
    if (currentUser == null) return;

    final isCurrentUserAdmin = widget.group.members.any(
      (m) => m.user.id == currentUser.id && m.role == 'admin',
    );

    if (!isCurrentUserAdmin) return;

    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(member.user.name),
        message: Text('Current role: ${member.role.toUpperCase()}'),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.of(context).pop();
              _changeRole(member);
            },
            child: Text(member.role == 'admin' ? 'Make Member' : 'Make Admin'),
          ),
          if (member.user.id != currentUser.id) // Can't remove yourself
            CupertinoActionSheetAction(
              isDestructiveAction: true,
              onPressed: () {
                Navigator.of(context).pop();
                _removeMember(member);
              },
              child: const Text('Remove from Group'),
            ),
        ],
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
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

  @override
  Widget build(BuildContext context) {
    final brightness = CupertinoTheme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final currentUser = context.watch<AuthProvider>().user;

    final isCurrentUserAdmin =
        currentUser != null &&
        widget.group.members.any(
          (m) => m.user.id == currentUser.id && m.role == 'admin',
        );

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Manage Members'),
        leading: CupertinoButton(
          padding: EdgeInsets.zero,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Done'),
        ),
        trailing: isCurrentUserAdmin
            ? CupertinoButton(
                padding: EdgeInsets.zero,
                onPressed: _showAddMember
                    ? _hideAddMemberPanel
                    : _showAddMemberPanel,
                child: Icon(
                  _showAddMember ? CupertinoIcons.xmark : CupertinoIcons.add,
                ),
              )
            : null,
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Group Info
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppTheme.primaryBlue.withOpacity(0.8),
                    AppTheme.primaryBlue.withOpacity(0.6),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      CupertinoIcons.group,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.group.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          '${widget.group.members.length} members',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.white.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Add Member Panel
            if (_showAddMember) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkCardBackground
                      : AppTheme.lightCardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Add New Member',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark
                            ? AppTheme.darkPrimaryText
                            : AppTheme.lightPrimaryText,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CupertinoTextField(
                      controller: _searchController,
                      placeholder: 'Search users...',
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppTheme.darkBackground
                            : AppTheme.lightBackground,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefix: const Padding(
                        padding: EdgeInsets.only(left: 8),
                        child: Icon(CupertinoIcons.search, size: 18),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      constraints: const BoxConstraints(maxHeight: 200),
                      child: _isLoadingUsers
                          ? const Center(child: CupertinoActivityIndicator())
                          : _filteredUsers.isEmpty
                          ? Center(
                              child: Text(
                                'No users found',
                                style: TextStyle(
                                  color: isDark
                                      ? AppTheme.darkSecondaryText
                                      : AppTheme.lightSecondaryText,
                                ),
                              ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _filteredUsers.length,
                              itemBuilder: (context, index) {
                                final user = _filteredUsers[index];
                                return _buildUserItem(user, isDark);
                              },
                            ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Members List
            Expanded(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppTheme.darkCardBackground
                      : AppTheme.lightCardBackground,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Current Members',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        itemCount: widget.group.members.length,
                        itemBuilder: (context, index) {
                          final member = widget.group.members[index];
                          return _buildMemberItem(
                            member,
                            isDark,
                            isCurrentUserAdmin,
                            currentUser,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUserItem(ApiUser user, bool isDark) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: () => _addMember(user),
      child: Container(
        padding: const EdgeInsets.all(12),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkBackground : AppTheme.lightBackground,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue.withOpacity(0.2),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Center(
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : '?',
                  style: TextStyle(
                    color: AppTheme.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: isDark
                          ? AppTheme.darkPrimaryText
                          : AppTheme.lightPrimaryText,
                    ),
                  ),
                  Text(
                    user.email,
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
            Icon(
              CupertinoIcons.add_circled,
              color: AppTheme.primaryGreen,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMemberItem(
    GroupMember member,
    bool isDark,
    bool isCurrentUserAdmin,
    ApiUser? currentUser,
  ) {
    final isCurrentUser = currentUser?.id == member.user.id;

    return CupertinoButton(
      padding: EdgeInsets.zero,
      onPressed: isCurrentUserAdmin && !isCurrentUser
          ? () => _showMemberOptions(member)
          : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isDark ? AppTheme.darkSeparator : AppTheme.lightSeparator,
              width: 0.5,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: member.role == 'admin'
                    ? AppTheme.primaryBlue.withOpacity(0.2)
                    : AppTheme.primaryGreen.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Center(
                child: Text(
                  member.user.name.isNotEmpty
                      ? member.user.name[0].toUpperCase()
                      : '?',
                  style: TextStyle(
                    color: member.role == 'admin'
                        ? AppTheme.primaryBlue
                        : AppTheme.primaryGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        member.user.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? AppTheme.darkPrimaryText
                              : AppTheme.lightPrimaryText,
                        ),
                      ),
                      if (isCurrentUser) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'You',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryBlue,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  Text(
                    member.user.email,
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: member.role == 'admin'
                        ? AppTheme.primaryBlue.withOpacity(0.1)
                        : AppTheme.primaryGreen.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    member.role.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: member.role == 'admin'
                          ? AppTheme.primaryBlue
                          : AppTheme.primaryGreen,
                    ),
                  ),
                ),
                if (isCurrentUserAdmin && !isCurrentUser)
                  const SizedBox(height: 4),
                if (isCurrentUserAdmin && !isCurrentUser)
                  Icon(
                    CupertinoIcons.ellipsis,
                    color: isDark
                        ? AppTheme.darkSecondaryText
                        : AppTheme.lightSecondaryText,
                    size: 16,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
