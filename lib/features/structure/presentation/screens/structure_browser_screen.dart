import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/organization_terminology.dart';
import '../../../../core/context/active_organization_cubit.dart';
import '../../../../core/context/active_organization_state.dart';
import '../../../../core/context/organization_context.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/animation/motion.dart';
import '../../domain/entities/structure_node.dart';
import '../../domain/repositories/structure_repository.dart';
import '../../domain/services/structure_permission_resolver.dart';
import '../cubit/structure_cubit.dart';
import '../cubit/structure_state.dart';
import 'structure_node_screen.dart';

class StructureBrowserScreen extends StatelessWidget {
  const StructureBrowserScreen({super.key, required this.organizationContext});

  final OrganizationContext organizationContext;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<StructureCubit>(
      create: (_) =>
          StructureCubit(repository: sl<StructureRepository>())
            ..bindContext(organizationContext),
      child: _StructureBrowserView(initialContext: organizationContext),
    );
  }
}

class _StructureBrowserView extends StatelessWidget {
  const _StructureBrowserView({required this.initialContext});

  final OrganizationContext initialContext;

  @override
  Widget build(BuildContext context) {
    return BlocListener<ActiveOrganizationCubit, ActiveOrganizationState>(
      listener: (BuildContext context, ActiveOrganizationState activeState) {
        final StructureCubit cubit = context.read<StructureCubit>();
        if (activeState is ActiveOrganizationReady) {
          cubit.bindContext(activeState.context);
        } else {
          cubit.clear();
        }
      },
      child: BlocBuilder<StructureCubit, StructureState>(
        builder: (BuildContext context, StructureState state) {
          final OrganizationContext orgContext =
              state.organizationContext ?? initialContext;
          final OrganizationTerminology terminology =
              const OrganizationTerminologyResolver().resolve(orgContext);
          final StructurePermissions permissions =
              const StructurePermissionResolver().resolve(orgContext);

          if (!orgContext.features.structureEnabled) {
            return _StructureStatus(
              icon: Icons.account_tree_outlined,
              title: '${terminology.structureHeading} unavailable',
              message: 'Structure is not enabled for this organization.',
            );
          }

          if (!permissions.canViewStructure) {
            return _StructureStatus(
              icon: Icons.lock_outline_rounded,
              title: 'Access restricted',
              message:
                  'Your current role cannot view ${terminology.structureHeading.toLowerCase()}.',
            );
          }

          return _StructureScaffold(
            state: state,
            terminology: terminology,
            permissions: permissions,
          );
        },
      ),
    );
  }
}

class _StructureScaffold extends StatelessWidget {
  const _StructureScaffold({
    required this.state,
    required this.terminology,
    required this.permissions,
  });

  final StructureState state;
  final OrganizationTerminology terminology;
  final StructurePermissions permissions;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<StructureCubit>().refresh(),
      child: CustomScrollView(
        slivers: <Widget>[
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            sliver: SliverToBoxAdapter(
              child: _StructureHeader(
                state: state,
                terminology: terminology,
                permissions: permissions,
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _Breadcrumbs(path: state.path, terminology: terminology),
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
    if (state.status == StructureStatus.loading ||
        state.status == StructureStatus.initial) {
      return const SliverFillRemaining(
        hasScrollBody: false,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (state.status == StructureStatus.failure) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _StructureStatus(
          icon: Icons.error_outline_rounded,
          title: 'Could not load structure',
          message: state.message ?? 'Try again in a moment.',
          action: FilledButton.icon(
            onPressed: () => context.read<StructureCubit>().refresh(),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Retry'),
          ),
        ),
      );
    }

    if (state.status == StructureStatus.empty) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: _StructureStatus(
          icon: Icons.account_tree_outlined,
          title: 'No ${terminology.childLabelForParent(state.parent)} yet',
          message:
              'Create the first ${terminology.childLabelForParent(state.parent).toLowerCase()} when your backend endpoint is ready.',
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: SliverList.separated(
        itemCount: state.nodes.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (BuildContext context, int index) {
          final StructureNode node = state.nodes[index];
          return StaggeredListItem(
            index: index,
            child: _StructureNodeTile(
              node: node,
              terminology: terminology,
              permissions: permissions,
            ),
          );
        },
      ),
    );
  }
}

class _StructureHeader extends StatelessWidget {
  const _StructureHeader({
    required this.state,
    required this.terminology,
    required this.permissions,
  });

  final StructureState state;
  final OrganizationTerminology terminology;
  final StructurePermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String nextLabel = terminology.childLabelForParent(state.parent);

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
        crossAxisAlignment: WrapCrossAlignment.center,
        alignment: WrapAlignment.spaceBetween,
        children: <Widget>[
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  terminology.structureHeading,
                  style: textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Podkova',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  state.parent == null
                      ? 'Browse ${terminology.organization.toLowerCase()} hierarchy.'
                      : 'Browsing inside ${state.parent!.title}.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.66),
                  ),
                ),
              ],
            ),
          ),
          if (permissions.canCreateStructureNode)
            FilledButton.icon(
              icon: const Icon(Icons.add_rounded),
              label: Text('New $nextLabel'),
              onPressed: state.isBusy
                  ? null
                  : () => showStructureNodeForm(
                      context: context,
                      terminology: terminology,
                      permissions: permissions,
                      parentNode: state.parent,
                    ),
            ),
        ],
      ),
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.path, required this.terminology});

  final List<StructureNode> path;
  final OrganizationTerminology terminology;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          ActionChip(
            avatar: const Icon(Icons.home_rounded, size: 18),
            label: Text(terminology.structureHeading),
            onPressed: () => context.read<StructureCubit>().goToPathIndex(-1),
          ),
          for (int index = 0; index < path.length; index++) ...<Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: colorScheme.onSurface.withValues(alpha: 0.54),
              ),
            ),
            ActionChip(
              label: Text(path[index].title),
              onPressed: () =>
                  context.read<StructureCubit>().goToPathIndex(index),
            ),
          ],
        ],
      ),
    );
  }
}

class _StructureNodeTile extends StatelessWidget {
  const _StructureNodeTile({
    required this.node,
    required this.terminology,
    required this.permissions,
  });

  final StructureNode node;
  final OrganizationTerminology terminology;
  final StructurePermissions permissions;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final String typeLabel = terminology.labelForNodeType(node.type);

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => context.read<StructureCubit>().openNode(node),
        onLongPress: () => _openDetails(context),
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
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.account_tree_rounded,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      node.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      node.description?.trim().isNotEmpty == true
                          ? node.description!
                          : typeLabel,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.64),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        _MiniPill(label: typeLabel),
                        if (node.childCount != null)
                          _MiniPill(label: '${node.childCount} children'),
                        if (node.memberCount != null)
                          _MiniPill(
                            label:
                                '${node.memberCount} ${terminology.membersHeading}',
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Details',
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => _openDetails(context),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: colorScheme.onSurface.withValues(alpha: 0.54),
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
        builder: (_) => BlocProvider<StructureCubit>.value(
          value: context.read<StructureCubit>(),
          child: StructureNodeScreen(
            node: node,
            terminology: terminology,
            permissions: permissions,
          ),
        ),
      ),
    );
  }
}

class _MiniPill extends StatelessWidget {
  const _MiniPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.72),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StructureStatus extends StatelessWidget {
  const _StructureStatus({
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
