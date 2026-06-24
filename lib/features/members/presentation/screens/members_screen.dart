import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/organization_terminology.dart';
import '../../../../core/context/active_organization_cubit.dart';
import '../../../../core/context/active_organization_state.dart';
import '../../../../core/context/organization_context.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/animation/motion.dart';
import '../../../../shared/widgets/user_avatar.dart';
import '../../../organization/domain/entities/invitation.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/entities/member_summary.dart';
import '../../domain/repositories/member_repository.dart';
import '../../domain/services/member_permission_resolver.dart';
import '../cubit/invitations_cubit.dart';
import '../cubit/invitations_state.dart';
import '../cubit/members_cubit.dart';
import '../cubit/members_state.dart';

class MembersScreen extends StatelessWidget {
  const MembersScreen({super.key, required this.organizationContext});

  final OrganizationContext organizationContext;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: <BlocProvider<dynamic>>[
        BlocProvider<MembersCubit>(
          create: (_) =>
              MembersCubit(repository: sl<MemberRepository>())
                ..bindContext(organizationContext),
        ),
        BlocProvider<InvitationsCubit>(
          create: (_) =>
              InvitationsCubit(repository: sl<InvitationRepository>())
                ..bindContext(organizationContext),
        ),
      ],
      child: _MembersView(initialContext: organizationContext),
    );
  }
}

class _MembersView extends StatelessWidget {
  const _MembersView({required this.initialContext});

  final OrganizationContext initialContext;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ActiveOrganizationCubit, ActiveOrganizationState>(
      listener: (BuildContext context, ActiveOrganizationState activeState) {
        final MembersCubit membersCubit = context.read<MembersCubit>();
        final InvitationsCubit invitationsCubit = context
            .read<InvitationsCubit>();
        if (activeState is ActiveOrganizationReady) {
          membersCubit.bindContext(activeState.context);
          invitationsCubit.bindContext(activeState.context);
        } else {
          membersCubit.clear();
          invitationsCubit.clear();
        }
      },
      child: BlocConsumer<MembersCubit, MembersState>(
        listenWhen: (MembersState previous, MembersState current) {
          return previous.mutationMessage != current.mutationMessage &&
              current.mutationMessage != null;
        },
        listener: (BuildContext context, MembersState state) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.mutationMessage!)));
        },
        builder: (BuildContext context, MembersState state) {
          final OrganizationContext orgContext =
              state.organizationContext ?? initialContext;
          final OrganizationTerminology terminology =
              const OrganizationTerminologyResolver().resolve(orgContext);
          final MemberPermissions permissions = const MemberPermissionResolver()
              .resolve(orgContext);

          if (!permissions.canViewMembers) {
            return _MembersStatus(
              icon: Icons.lock_outline_rounded,
              title: 'Access restricted',
              message:
                  'Your current role cannot view ${terminology.membersHeading.toLowerCase()}.',
            );
          }

          return _MembersScaffold(
            state: state,
            organizationContext: orgContext,
            terminology: terminology,
            permissions: permissions,
          );
        },
      ),
    );
  }
}

class _MembersScaffold extends StatelessWidget {
  const _MembersScaffold({
    required this.state,
    required this.organizationContext,
    required this.terminology,
    required this.permissions,
  });

  final MembersState state;
  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<MembersCubit>().refresh(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _MembersHeader(
                state: state,
                organizationContext: organizationContext,
                terminology: terminology,
                permissions: permissions,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _MembersFilters(state: state, permissions: permissions),
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 12)),
          _buildBody(context),
          const SliverToBoxAdapter(child: SizedBox(height: 20)),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (state.status == MembersStatus.loading ||
        state.status == MembersStatus.initial) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.status == MembersStatus.failure) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _MembersStatus(
          icon: Icons.error_outline_rounded,
          title: 'Could not load ${terminology.membersHeading.toLowerCase()}',
          message: state.message ?? 'Try again in a moment.',
          action: FilledButton.icon(
            onPressed: () => context.read<MembersCubit>().refresh(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
      );
    }

    if (state.status == MembersStatus.empty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _MembersStatus(
          icon: Icons.groups_2_outlined,
          title: 'No ${terminology.membersHeading.toLowerCase()} found',
          message: state.searchTerm.isEmpty
              ? 'Members will appear here after the backend returns memberships.'
              : 'Try a different search or clear the filters.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: state.members.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final MemberSummary member = state.members[index];
          return StaggeredListItem(
            index: index,
            child: _MemberTile(
              member: member,
              organizationContext: organizationContext,
              terminology: terminology,
              permissions: permissions,
            ),
          );
        },
      ),
    );
  }
}

class _MembersHeader extends StatelessWidget {
  const _MembersHeader({
    required this.state,
    required this.organizationContext,
    required this.terminology,
    required this.permissions,
  });

  final MembersState state;
  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final int count = state.members.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Wrap(
        spacing: 14,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  terminology.membersHeading,
                  style: textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Podkova',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  count == 0
                      ? 'Manage organization memberships.'
                      : '$count ${terminology.membersHeading.toLowerCase()} loaded.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.66),
                  ),
                ),
              ],
            ),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              if (permissions.canViewPendingInvitations)
                OutlinedButton.icon(
                  icon: const Icon(Icons.mail_outline_rounded),
                  label: const Text('Invitations'),
                  onPressed: () => _openInvitations(context),
                ),
              if (permissions.canInviteMembers)
                FilledButton.icon(
                  icon: const Icon(Icons.person_add_alt_1_rounded),
                  label: Text('Invite ${terminology.member}'),
                  onPressed: () => _showInviteSheet(context),
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _openInvitations(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<InvitationsCubit>.value(
          value: context.read<InvitationsCubit>(),
          child: _PendingInvitationsScreen(
            organizationContext: organizationContext,
            permissions: permissions,
          ),
        ),
      ),
    );
  }

  void _showInviteSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => BlocProvider<InvitationsCubit>.value(
        value: context.read<InvitationsCubit>(),
        child: _InviteMemberSheet(
          organizationContext: organizationContext,
          terminology: terminology,
        ),
      ),
    );
  }
}

class _MembersFilters extends StatefulWidget {
  const _MembersFilters({required this.state, required this.permissions});

  final MembersState state;
  final MemberPermissions permissions;

  @override
  State<_MembersFilters> createState() => _MembersFiltersState();
}

class _MembersFiltersState extends State<_MembersFilters> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.state.searchTerm);
  }

  @override
  void didUpdateWidget(covariant _MembersFilters oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.state.searchTerm != _controller.text) {
      _controller.text = widget.state.searchTerm;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.permissions.canSearchMembers) {
      return const SizedBox.shrink();
    }

    return Column(
      children: <Widget>[
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search_rounded),
            labelText: 'Search members',
            suffixIcon: _controller.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () {
                      _controller.clear();
                      context.read<MembersCubit>().search('');
                    },
                  ),
          ),
          onSubmitted: (String value) {
            context.read<MembersCubit>().search(value.trim());
          },
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: <Widget>[
              _FilterChipButton(
                label: 'All roles',
                selected: widget.state.roleFilter == null,
                onSelected: () =>
                    context.read<MembersCubit>().filterByRole(null),
              ),
              for (final OrganizationRole role in _manageableRoles)
                _FilterChipButton(
                  label: role.label,
                  selected: widget.state.roleFilter == role,
                  onSelected: () =>
                      context.read<MembersCubit>().filterByRole(role),
                ),
              const SizedBox(width: 8),
              _FilterChipButton(
                label: 'All statuses',
                selected: widget.state.statusFilter == null,
                onSelected: () =>
                    context.read<MembersCubit>().filterByStatus(null),
              ),
              for (final MembershipStatus status in _visibleStatuses)
                _FilterChipButton(
                  label: status.label,
                  selected: widget.state.statusFilter == status,
                  onSelected: () =>
                      context.read<MembersCubit>().filterByStatus(status),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FilterChipButton extends StatelessWidget {
  const _FilterChipButton({
    required this.label,
    required this.selected,
    required this.onSelected,
  });

  final String label;
  final bool selected;
  final VoidCallback onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onSelected(),
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.organizationContext,
    required this.terminology,
    required this.permissions,
  });

  final MemberSummary member;
  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _openDetails(context),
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
              UserAvatar(
                name: member.displayName,
                photoUrl: member.photoUrl,
                radius: 24,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      member.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      <String>[
                        _roleLabel(member.role, terminology),
                        member.status.label,
                        if (member.structureNodeLabels.isNotEmpty)
                          member.structureNodeLabels.join(', '),
                      ].join(' • '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.64),
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Member details',
                icon: const Icon(Icons.chevron_right_rounded),
                onPressed: () => _openDetails(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openDetails(BuildContext context) {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider<MembersCubit>.value(
          value: context.read<MembersCubit>(),
          child: _MemberDetailScreen(
            member: member,
            organizationContext: organizationContext,
            terminology: terminology,
            permissions: permissions,
          ),
        ),
      ),
    );
  }
}

class _MemberDetailScreen extends StatelessWidget {
  const _MemberDetailScreen({
    required this.member,
    required this.organizationContext,
    required this.terminology,
    required this.permissions,
  });

  final MemberSummary member;
  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(member.displayName)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                children: <Widget>[
                  UserAvatar(
                    name: member.displayName,
                    photoUrl: member.photoUrl,
                    radius: 42,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    member.displayName,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(_roleLabel(member.role, terminology)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _InfoRow(label: 'Status', value: member.status.label),
            _InfoRow(label: 'Joined', value: _formatDate(member.joinedAt)),
            if (member.email != null)
              _InfoRow(label: 'Email', value: member.email!),
            if (member.structureNodeLabels.isNotEmpty)
              _InfoRow(
                label: terminology.structureHeading,
                value: member.structureNodeLabels.join(', '),
              ),
            const SizedBox(height: 18),
            _MemberActions(
              member: member,
              organizationContext: organizationContext,
              terminology: terminology,
              permissions: permissions,
            ),
          ],
        ),
      ),
    );
  }
}

class _MemberActions extends StatelessWidget {
  const _MemberActions({
    required this.member,
    required this.organizationContext,
    required this.terminology,
    required this.permissions,
  });

  final MemberSummary member;
  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        if (permissions.canChangeRoleFor(member, organizationContext))
          OutlinedButton.icon(
            icon: const Icon(Icons.admin_panel_settings_outlined),
            label: const Text('Change role'),
            onPressed: () => _showRoleSheet(context),
          ),
        if (member.status == MembershipStatus.active &&
            permissions.canSuspend(member, organizationContext))
          OutlinedButton.icon(
            icon: const Icon(Icons.pause_circle_outline_rounded),
            label: const Text('Suspend'),
            onPressed: () => _confirm(
              context,
              'Suspend member',
              'Suspend',
              () => context.read<MembersCubit>().suspend(member),
            ),
          ),
        if (member.status == MembershipStatus.suspended &&
            permissions.canSuspend(member, organizationContext))
          OutlinedButton.icon(
            icon: const Icon(Icons.play_circle_outline_rounded),
            label: const Text('Reactivate'),
            onPressed: () => _confirm(
              context,
              'Reactivate member',
              'Reactivate',
              () => context.read<MembersCubit>().reactivate(member),
            ),
          ),
        if (permissions.canRemove(member, organizationContext))
          OutlinedButton.icon(
            icon: const Icon(Icons.person_remove_outlined),
            label: const Text('Remove'),
            onPressed: () => _confirm(
              context,
              'Remove member',
              'Remove',
              () => context.read<MembersCubit>().remove(member),
            ),
          ),
      ],
    );
  }

  Future<void> _showRoleSheet(BuildContext context) async {
    final OrganizationRole? selected =
        await showModalBottomSheet<OrganizationRole>(
          context: context,
          builder: (BuildContext sheetContext) {
            return SafeArea(
              child: ListView(
                shrinkWrap: true,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Change role',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final OrganizationRole role in _manageableRoles)
                    ListTile(
                      leading: Icon(
                        role == member.role
                            ? Icons.check_circle_rounded
                            : Icons.circle_outlined,
                      ),
                      title: Text(_roleLabel(role, terminology)),
                      onTap: role == member.role
                          ? null
                          : () => Navigator.of(sheetContext).pop(role),
                    ),
                ],
              ),
            );
          },
        );
    if (selected == null || !context.mounted) return;
    await _confirm(
      context,
      'Change role',
      'Change role',
      () => context.read<MembersCubit>().updateRole(member, selected),
      message:
          'Change ${member.displayName} to ${_roleLabel(selected, terminology)}?',
    );
  }

  Future<void> _confirm(
    BuildContext context,
    String title,
    String action,
    Future<bool> Function() submit, {
    String? message,
  }) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: Text(title),
          content: Text(message ?? '$action ${member.displayName}?'),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: Text(action),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await submit();
    }
  }
}

class _InviteMemberSheet extends StatefulWidget {
  const _InviteMemberSheet({
    required this.organizationContext,
    required this.terminology,
  });

  final OrganizationContext organizationContext;
  final OrganizationTerminology terminology;

  @override
  State<_InviteMemberSheet> createState() => _InviteMemberSheetState();
}

class _InviteMemberSheetState extends State<_InviteMemberSheet> {
  final TextEditingController _emailController = TextEditingController();
  OrganizationRole _role = OrganizationRole.member;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<InvitationsCubit, InvitationsState>(
      listener: (BuildContext context, InvitationsState state) {
        if (state.message != null) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message!)));
        }
      },
      builder: (BuildContext context, InvitationsState state) {
        final bool saving = state.status == InvitationsStatus.mutating;
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 18,
            bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Invite ${widget.terminology.member}',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<OrganizationRole>(
                initialValue: _role,
                items: _manageableRoles.map((OrganizationRole role) {
                  return DropdownMenuItem<OrganizationRole>(
                    value: role,
                    child: Text(_roleLabel(role, widget.terminology)),
                  );
                }).toList(),
                onChanged: saving
                    ? null
                    : (OrganizationRole? value) {
                        if (value != null) setState(() => _role = value);
                      },
                decoration: const InputDecoration(labelText: 'Assigned role'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _emailController,
                enabled: !saving,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email (optional)',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: <Widget>[
                  TextButton(
                    onPressed: saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    icon: saving
                        ? const SizedBox.square(
                            dimension: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded),
                    label: const Text('Create invite'),
                    onPressed: saving ? null : _submit,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _submit() async {
    final String email = _emailController.text.trim();
    final bool success = await context
        .read<InvitationsCubit>()
        .createInvitation(
          InvitationDraft(
            organizationId: widget.organizationContext.organizationId,
            role: _role,
            email: email.isEmpty ? null : email,
          ),
        );
    if (success && mounted) Navigator.of(context).pop();
  }
}

class _PendingInvitationsScreen extends StatelessWidget {
  const _PendingInvitationsScreen({
    required this.organizationContext,
    required this.permissions,
  });

  final OrganizationContext organizationContext;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pending invitations')),
      body: SafeArea(
        child: BlocConsumer<InvitationsCubit, InvitationsState>(
          listenWhen: (InvitationsState previous, InvitationsState current) {
            return previous.message != current.message &&
                current.message != null;
          },
          listener: (BuildContext context, InvitationsState state) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message!)));
          },
          builder: (BuildContext context, InvitationsState state) {
            if (state.status == InvitationsStatus.loading ||
                state.status == InvitationsStatus.initial) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == InvitationsStatus.failure) {
              return _MembersStatus(
                icon: Icons.error_outline_rounded,
                title: 'Could not load invitations',
                message: state.message ?? 'Try again in a moment.',
                action: FilledButton.icon(
                  onPressed: () =>
                      context.read<InvitationsCubit>().loadPending(),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Retry'),
                ),
              );
            }
            if (state.invitations.isEmpty) {
              return const _MembersStatus(
                icon: Icons.mail_outline_rounded,
                title: 'No pending invitations',
                message: 'Created invitations will appear here.',
              );
            }
            return RefreshIndicator(
              onRefresh: () => context.read<InvitationsCubit>().loadPending(),
              child: ListView.separated(
                padding: const EdgeInsets.all(20),
                itemCount: state.invitations.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (BuildContext context, int index) {
                  final Invitation invitation = state.invitations[index];
                  return _InvitationTile(
                    invitation: invitation,
                    permissions: permissions,
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _InvitationTile extends StatelessWidget {
  const _InvitationTile({required this.invitation, required this.permissions});

  final Invitation invitation;
  final MemberPermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: <Widget>[
          const Icon(Icons.mark_email_unread_outlined),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  _maskedCode(invitation.code),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  <String>[
                    invitation.role.label,
                    invitation.canRedeem ? 'Active' : 'Unavailable',
                    if (invitation.expiresAt != null)
                      'Expires ${_formatDate(invitation.expiresAt!)}',
                    if (invitation.maxUses != null)
                      '${invitation.usedCount}/${invitation.maxUses} used',
                  ].join(' • '),
                ),
              ],
            ),
          ),
          if (permissions.canRevokeInvitations)
            IconButton(
              tooltip: 'Revoke invitation',
              icon: const Icon(Icons.cancel_outlined),
              onPressed: () =>
                  context.read<InvitationsCubit>().revoke(invitation),
            ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.16)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

class _MembersStatus extends StatelessWidget {
  const _MembersStatus({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 52, color: colorScheme.primary),
              const SizedBox(height: 14),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.66),
                ),
              ),
              if (action != null) ...<Widget>[
                const SizedBox(height: 18),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

const List<OrganizationRole> _manageableRoles = <OrganizationRole>[
  OrganizationRole.admin,
  OrganizationRole.hod,
  OrganizationRole.advisor,
  OrganizationRole.teacher,
  OrganizationRole.subjectTeacher,
  OrganizationRole.student,
  OrganizationRole.member,
];

const List<MembershipStatus> _visibleStatuses = <MembershipStatus>[
  MembershipStatus.active,
  MembershipStatus.invited,
  MembershipStatus.pending,
  MembershipStatus.suspended,
  MembershipStatus.inactive,
  MembershipStatus.removed,
];

String _roleLabel(OrganizationRole role, OrganizationTerminology terminology) {
  return switch (role) {
    OrganizationRole.owner => 'Owner',
    OrganizationRole.admin => terminology.administrator,
    OrganizationRole.hod ||
    OrganizationRole.advisor ||
    OrganizationRole.teacher ||
    OrganizationRole.subjectTeacher => terminology.instructor,
    OrganizationRole.student || OrganizationRole.member => terminology.member,
  };
}

String _formatDate(DateTime value) {
  if (value.millisecondsSinceEpoch == 0) return 'Unavailable';
  return '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

String _maskedCode(String code) {
  if (code.length <= 4) return '••••';
  return '${code.substring(0, 2)}••••${code.substring(code.length - 2)}';
}
