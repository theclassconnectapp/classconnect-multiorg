import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/organization_terminology.dart';
import '../../../../core/context/organization_context.dart';
import '../../../../core/di/injection_container.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../data/models/group_models.dart';
import '../../domain/repositories/group_repository.dart';
import '../../domain/services/group_permission_resolver.dart';
import 'group_chat_screen.dart';

class GroupsWorkspaceScreen extends StatelessWidget {
  const GroupsWorkspaceScreen({super.key, required this.organizationContext});

  final OrganizationContext organizationContext;

  @override
  Widget build(BuildContext context) {
    final GroupPermissions permissions = const GroupPermissionResolver()
        .resolve(organizationContext);
    final OrganizationTerminology terminology =
        const OrganizationTerminologyResolver().resolve(organizationContext);

    if (!permissions.canViewGroups) {
      return _GroupsStatus(
        icon: Icons.lock_outline_rounded,
        title: 'Access restricted',
        message:
            'Your current role cannot view ${terminology.group.toLowerCase()}s.',
      );
    }

    final GroupRepository repository = sl<GroupRepositoryFactory>()
        .createForOrganization(organizationContext.organizationId);
    final AppUser user = _compatUserFromContext(organizationContext);

    return _GroupsList(
      organizationContext: organizationContext,
      repository: repository,
      user: user,
      permissions: permissions,
      terminology: terminology,
    );
  }
}

class _GroupsList extends StatelessWidget {
  const _GroupsList({
    required this.organizationContext,
    required this.repository,
    required this.user,
    required this.permissions,
    required this.terminology,
  });

  final OrganizationContext organizationContext;
  final GroupRepository repository;
  final AppUser user;
  final GroupPermissions permissions;
  final OrganizationTerminology terminology;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      key: ValueKey<String>('groups-${organizationContext.organizationId}'),
      stream: repository.streamGroupsForUser(user),
      builder:
          (
            BuildContext context,
            AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
          ) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return _GroupsStatus(
                icon: Icons.error_outline_rounded,
                title: 'Could not load groups',
                message: snapshot.error.toString(),
              );
            }

            final List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                snapshot.data?.docs ??
                <QueryDocumentSnapshot<Map<String, dynamic>>>[];

            return CustomScrollView(
              slivers: <Widget>[
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                  sliver: SliverToBoxAdapter(
                    child: _GroupsHeader(
                      count: docs.length,
                      permissions: permissions,
                      terminology: terminology,
                      onCreate: () => _showCreateGroupSheet(context),
                    ),
                  ),
                ),
                if (docs.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _GroupsStatus(
                      icon: Icons.forum_outlined,
                      title: 'No groups yet',
                      message: 'Groups you belong to will appear here.',
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    sliver: SliverList.separated(
                      itemCount: docs.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (BuildContext context, int index) {
                        final QueryDocumentSnapshot<Map<String, dynamic>> doc =
                            docs[index];
                        return _GroupTile(
                          groupId: doc.id,
                          groupData: doc.data(),
                          repository: repository,
                          user: user,
                        );
                      },
                    ),
                  ),
              ],
            );
          },
    );
  }

  Future<void> _showCreateGroupSheet(BuildContext context) async {
    final _GroupDraft? draft = await showModalBottomSheet<_GroupDraft>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const _CreateGroupSheet(),
    );
    if (draft == null || !context.mounted) return;
    try {
      await repository.createGroup(
        name: draft.name,
        description: draft.description,
        createdByUid: user.uid,
        createdByName: user.name,
      );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Group created.')));
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not create group: $error')));
    }
  }
}

class _GroupsHeader extends StatelessWidget {
  const _GroupsHeader({
    required this.count,
    required this.permissions,
    required this.terminology,
    required this.onCreate,
  });

  final int count;
  final GroupPermissions permissions;
  final OrganizationTerminology terminology;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Wrap(
        spacing: 16,
        runSpacing: 12,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Groups',
                style: textTheme.headlineSmall?.copyWith(
                  fontFamily: 'Podkova',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                count == 0
                    ? 'Organization group spaces.'
                    : '$count groups loaded.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
          if (permissions.canCreateGroup)
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: Text('New ${terminology.group}'),
            ),
        ],
      ),
    );
  }
}

class _GroupTile extends StatelessWidget {
  const _GroupTile({
    required this.groupId,
    required this.groupData,
    required this.repository,
    required this.user,
  });

  final String groupId;
  final Map<String, dynamic> groupData;
  final GroupRepository repository;
  final AppUser user;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final GroupModel group = GroupModel.fromMap(groupId, groupData);
    final DateTime? previewTime = (groupData['lastMessageTime'] as Timestamp?)
        ?.toDate();

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => GroupChatScreen(
                groupId: groupId,
                groupData: groupData,
                user: user,
                groupRepository: repository,
              ),
            ),
          );
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colorScheme.outline.withValues(alpha: 0.16),
            ),
          ),
          child: Row(
            children: <Widget>[
              CircleAvatar(
                child: Text(
                  group.name.isEmpty ? '?' : group.name[0].toUpperCase(),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      group.name.isEmpty ? 'Untitled group' : group.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _subtitle(groupData, previewTime),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.64),
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
        ),
      ),
    );
  }

  String _subtitle(Map<String, dynamic> data, DateTime? previewTime) {
    final String message = data['lastMessageText'] as String? ?? '';
    if (message.isNotEmpty) return message;
    if (previewTime != null) {
      return '${previewTime.year}-${previewTime.month.toString().padLeft(2, '0')}-${previewTime.day.toString().padLeft(2, '0')}';
    }
    return data['description'] as String? ?? 'Open group';
  }
}

class _CreateGroupSheet extends StatefulWidget {
  const _CreateGroupSheet();

  @override
  State<_CreateGroupSheet> createState() => _CreateGroupSheetState();
}

class _CreateGroupSheetState extends State<_CreateGroupSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Create group',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Group name'),
              validator: (String? value) {
                final String trimmed = value?.trim() ?? '';
                if (trimmed.isEmpty) return 'Enter a group name.';
                return null;
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _descriptionController,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 18),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                const Spacer(),
                FilledButton.icon(
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Create'),
                  onPressed: _submit,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(
      _GroupDraft(
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
      ),
    );
  }
}

class _GroupDraft {
  const _GroupDraft({required this.name, required this.description});

  final String name;
  final String description;
}

class _GroupsStatus extends StatelessWidget {
  const _GroupsStatus({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: 52, color: colorScheme.primary),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurface.withValues(alpha: 0.66),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

AppUser _compatUserFromContext(OrganizationContext context) {
  return AppUser(
    uid: context.userId,
    name: context.membership.displayName ?? context.organization.name,
    email: '',
    role: _legacyRoleFor(context.role),
    photoUrl: context.membership.photoUrl,
  );
}

UserRole _legacyRoleFor(OrganizationRole role) {
  return switch (role) {
    OrganizationRole.owner ||
    OrganizationRole.admin ||
    OrganizationRole.hod => UserRole.hod,
    OrganizationRole.advisor => UserRole.advisor,
    OrganizationRole.teacher ||
    OrganizationRole.subjectTeacher => UserRole.subjectTeacher,
    OrganizationRole.student || OrganizationRole.member => UserRole.student,
  };
}
