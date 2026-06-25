import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/context/active_organization_cubit.dart';
import '../../../../core/context/active_organization_state.dart';
import '../../../../core/context/organization_context.dart';
import '../../../groups/presentation/screens/groups_workspace_screen.dart';
import '../../../members/presentation/screens/members_screen.dart';
import '../../../organization/presentation/screens/organization_selector_screen.dart';
import '../../../structure/presentation/screens/structure_browser_screen.dart';
import '../../domain/entities/navigation_item.dart';
import '../../domain/entities/workspace_layout.dart';
import '../../domain/entities/workspace_section.dart';
import '../../domain/services/workspace_navigation_resolver.dart';

class WorkspaceScreen extends StatefulWidget {
  const WorkspaceScreen({super.key});

  @override
  State<WorkspaceScreen> createState() => _WorkspaceScreenState();
}

class _WorkspaceScreenState extends State<WorkspaceScreen> {
  static const WorkspaceNavigationResolver _resolver =
      WorkspaceNavigationResolver();

  String _selectedNavigationId = WorkspaceNavigationIds.home;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ActiveOrganizationCubit, ActiveOrganizationState>(
      builder: (BuildContext context, ActiveOrganizationState state) {
        if (state is ActiveOrganizationLoading ||
            state is ActiveOrganizationInitial) {
          return const _WorkspaceLoadingView();
        }

        if (state is ActiveOrganizationFailure) {
          return _WorkspaceStatusView(
            icon: Icons.error_outline_rounded,
            title: 'Workspace unavailable',
            message: state.message,
          );
        }

        if (state is ActiveOrganizationUnavailable) {
          return _WorkspaceStatusView(
            icon: Icons.lock_outline_rounded,
            title: 'Membership unavailable',
            message: state.message,
          );
        }

        if (state is! ActiveOrganizationReady) {
          return const _WorkspaceStatusView(
            icon: Icons.domain_disabled_rounded,
            title: 'Choose an organization',
            message: 'Select an active membership to open your workspace.',
          );
        }

        final WorkspaceLayout layout = _resolver.resolve(state.context);
        if (layout.navigationItems.isEmpty) {
          return const _WorkspaceStatusView(
            icon: Icons.tune_rounded,
            title: 'Configuration unavailable',
            message: 'This organization has no enabled workspace sections.',
          );
        }

        final WorkspaceSection selectedSection = _selectedSection(layout);

        return _WorkspaceShell(
          organizationContext: state.context,
          availableContexts: state.availableContexts,
          layout: layout,
          selectedSection: selectedSection,
          selectedNavigationId: selectedSection.id,
          onNavigationSelected: (String id) {
            setState(() => _selectedNavigationId = id);
          },
          onSwitchOrganization: () => _openSwitcher(state),
        );
      },
    );
  }

  WorkspaceSection _selectedSection(WorkspaceLayout layout) {
    return layout.sections.firstWhere(
      (WorkspaceSection section) => section.id == _selectedNavigationId,
      orElse: () => layout.sections.first,
    );
  }

  Future<void> _openSwitcher(ActiveOrganizationReady state) async {
    if (state.availableContexts.length < 2) {
      return;
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (BuildContext routeContext) {
          return OrganizationSelectorScreen(
            contexts: state.availableContexts,
            activeContext: state.context,
            title: 'Switch organization',
            onSelected: (OrganizationContext selectedContext) async {
              await context.read<ActiveOrganizationCubit>().switchContext(
                selectedContext,
                availableContexts: state.availableContexts,
              );
              if (routeContext.mounted) {
                Navigator.of(routeContext).pop();
              }
            },
          );
        },
      ),
    );
  }
}

class _WorkspaceShell extends StatelessWidget {
  const _WorkspaceShell({
    required this.organizationContext,
    required this.availableContexts,
    required this.layout,
    required this.selectedSection,
    required this.selectedNavigationId,
    required this.onNavigationSelected,
    required this.onSwitchOrganization,
  });

  final OrganizationContext organizationContext;
  final List<OrganizationContext> availableContexts;
  final WorkspaceLayout layout;
  final WorkspaceSection selectedSection;
  final String selectedNavigationId;
  final ValueChanged<String> onNavigationSelected;
  final VoidCallback onSwitchOrganization;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool canSwitch = availableContexts.length > 1;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              organizationContext.organization.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              organizationContext.membership.role.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: colorScheme.onPrimary.withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Switch organization',
            onPressed: canSwitch ? onSwitchOrganization : null,
            icon: const Icon(Icons.swap_horiz_rounded),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 760;
            if (wide) {
              return Row(
                children: <Widget>[
                  _WorkspaceSideNavigation(
                    items: layout.navigationItems,
                    selectedId: selectedNavigationId,
                    onSelected: onNavigationSelected,
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: _WorkspaceContent(
                      organizationContext: organizationContext,
                      selectedSection: selectedSection,
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: <Widget>[
                Expanded(
                  child: _WorkspaceContent(
                    organizationContext: organizationContext,
                    selectedSection: selectedSection,
                  ),
                ),
                _WorkspaceBottomNavigation(
                  items: layout.navigationItems,
                  selectedId: selectedNavigationId,
                  onSelected: onNavigationSelected,
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WorkspaceSideNavigation extends StatelessWidget {
  const _WorkspaceSideNavigation({
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });

  final List<NavigationItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return SizedBox(
      width: 240,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(height: 4),
        itemBuilder: (BuildContext context, int index) {
          final NavigationItem item = items[index];
          final bool selected = item.id == selectedId;

          return Material(
            color: selected
                ? colorScheme.primary.withValues(alpha: 0.12)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => onSelected(item.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
                child: Row(
                  children: <Widget>[
                    Icon(
                      _iconForName(item.iconName),
                      color: selected
                          ? colorScheme.primary
                          : colorScheme.onSurface.withValues(alpha: 0.64),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        item.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: selected
                              ? colorScheme.primary
                              : colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WorkspaceBottomNavigation extends StatelessWidget {
  const _WorkspaceBottomNavigation({
    required this.items,
    required this.selectedId,
    required this.onSelected,
  });

  final List<NavigationItem> items;
  final String selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final List<NavigationItem> visibleItems = items.take(5).toList();

    return NavigationBar(
      selectedIndex: visibleItems
          .indexWhere((NavigationItem item) => item.id == selectedId)
          .clamp(0, visibleItems.length - 1),
      onDestinationSelected: (int index) => onSelected(visibleItems[index].id),
      destinations: visibleItems.map((NavigationItem item) {
        return NavigationDestination(
          icon: Icon(_iconForName(item.iconName)),
          label: item.label,
        );
      }).toList(),
    );
  }
}

class _WorkspaceContent extends StatelessWidget {
  const _WorkspaceContent({
    required this.organizationContext,
    required this.selectedSection,
  });

  final OrganizationContext organizationContext;
  final WorkspaceSection selectedSection;

  @override
  Widget build(BuildContext context) {
    if (selectedSection.id == WorkspaceNavigationIds.structure) {
      return StructureBrowserScreen(organizationContext: organizationContext);
    }
    if (selectedSection.id == WorkspaceNavigationIds.groups) {
      return GroupsWorkspaceScreen(organizationContext: organizationContext);
    }
    if (selectedSection.id == WorkspaceNavigationIds.members) {
      return MembersScreen(organizationContext: organizationContext);
    }

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 920),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: colorScheme.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: colorScheme.outline.withValues(alpha: 0.16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    selectedSection.title,
                    style: textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Podkova',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    selectedSection.description,
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.66),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _ContextPill(
                        icon: Icons.domain_rounded,
                        label: organizationContext.organization.type.label,
                      ),
                      _ContextPill(
                        icon: Icons.badge_rounded,
                        label: organizationContext.membership.role.label,
                      ),
                      _ContextPill(
                        icon: Icons.verified_user_rounded,
                        label: organizationContext.membership.status.label,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _WorkspaceStatusPanel(section: selectedSection),
          ],
        ),
      ),
    );
  }
}

class _WorkspaceStatusPanel extends StatelessWidget {
  const _WorkspaceStatusPanel({required this.section});

  final WorkspaceSection section;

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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            _iconForName(section.navigationItem.iconName),
            color: colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Ready for ${section.title.toLowerCase()}',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'No live items yet for this section.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withValues(alpha: 0.66),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContextPill extends StatelessWidget {
  const _ContextPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _WorkspaceLoadingView extends StatelessWidget {
  const _WorkspaceLoadingView();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              CircularProgressIndicator(),
              SizedBox(height: 16),
              Text('Opening workspace...'),
            ],
          ),
        ),
      ),
    );
  }
}

class _WorkspaceStatusView extends StatelessWidget {
  const _WorkspaceStatusView({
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
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Icon(icon, size: 56, color: colorScheme.primary),
                  const SizedBox(height: 16),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

IconData _iconForName(String iconName) {
  return switch (iconName) {
    'home' => Icons.home_rounded,
    'groups' => Icons.groups_rounded,
    'announcements' => Icons.campaign_rounded,
    'media' => Icons.perm_media_rounded,
    'attendance' => Icons.fact_check_rounded,
    'ai' => Icons.auto_awesome_rounded,
    'members' => Icons.badge_rounded,
    'structure' => Icons.account_tree_rounded,
    'settings' => Icons.settings_rounded,
    _ => Icons.apps_rounded,
  };
}
