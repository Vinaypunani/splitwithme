import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state_provider.dart';
import '../../theme/app_theme.dart';
import '../../widgets/group_list_item.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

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
            heroTag: 'groups_nav',
            backgroundColor: isDark
                ? AppTheme.darkCardBackground
                : AppTheme.lightCardBackground,
            largeTitle: const Text('Groups'),
            trailing: CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () {
                HapticFeedback.lightImpact();
                _showCreateGroupDialog(context);
              },
              child: const Icon(
                CupertinoIcons.add,
                color: AppTheme.primaryBlue,
              ),
            ),
          ),

          Consumer<AppStateProvider>(
            builder: (context, appState, child) {
              final groups = appState.groups;

              if (groups.isEmpty) {
                return SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      children: [
                        Icon(
                          CupertinoIcons.group,
                          size: 60,
                          color: isDark
                              ? AppTheme.darkTertiaryText
                              : AppTheme.lightTertiaryText,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No groups yet',
                          style: AppTheme.headline.copyWith(
                            color: isDark
                                ? AppTheme.darkSecondaryText
                                : AppTheme.lightSecondaryText,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Create a group to start splitting expenses with friends',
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

              return SliverPadding(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 20.0,
                  bottom: 110.0,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final group = groups[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index == groups.length - 1 ? 0 : 12.0,
                      ),
                      child: GroupListItem(group: group),
                    );
                  }, childCount: groups.length),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showCreateGroupDialog(BuildContext context) {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();

    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Create Group'),
        content: Column(
          children: [
            const SizedBox(height: 16),
            CupertinoTextField(
              controller: nameController,
              placeholder: 'Group name',
              textCapitalization: TextCapitalization.words,
            ),
            const SizedBox(height: 12),
            CupertinoTextField(
              controller: descriptionController,
              placeholder: 'Description (optional)',
              textCapitalization: TextCapitalization.sentences,
            ),
          ],
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () {
              nameController.dispose();
              descriptionController.dispose();
              Navigator.of(context).pop();
            },
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              if (nameController.text.isNotEmpty) {
                final appState = context.read<AppStateProvider>();
                final newGroup = Group(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: nameController.text,
                  description: descriptionController.text.isNotEmpty
                      ? descriptionController.text
                      : null,
                  members: [appState.currentUser?.id ?? '1'],
                  createdAt: DateTime.now(),
                );
                appState.addGroup(newGroup);
              }
              nameController.dispose();
              descriptionController.dispose();
              Navigator.of(context).pop();
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }
}
