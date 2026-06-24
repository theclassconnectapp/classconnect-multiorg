import 'package:flutter/material.dart';

import '../../../../core/animation/motion.dart';
import '../../../../core/context/organization_context.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/organization_type.dart';

class OrganizationSelectorScreen extends StatefulWidget {
  const OrganizationSelectorScreen({
    super.key,
    required this.contexts,
    required this.onSelected,
    this.activeContext,
    this.title = 'Choose organization',
  });

  final List<OrganizationContext> contexts;
  final OrganizationContext? activeContext;
  final Future<void> Function(OrganizationContext context) onSelected;
  final String title;

  @override
  State<OrganizationSelectorScreen> createState() =>
      _OrganizationSelectorScreenState();
}

class _OrganizationSelectorScreenState
    extends State<OrganizationSelectorScreen> {
  String? _selectingMembershipId;

  Future<void> _select(OrganizationContext context) async {
    if (_selectingMembershipId != null) {
      return;
    }

    setState(() => _selectingMembershipId = context.membership.id);
    try {
      await widget.onSelected(context);
    } finally {
      if (mounted) {
        setState(() => _selectingMembershipId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: widget.contexts.isEmpty
            ? const _EmptySelectorState()
            : CustomScrollView(
                slivers: <Widget>[
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                    sliver: SliverToBoxAdapter(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 720),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              widget.title,
                              style: textTheme.headlineSmall?.copyWith(
                                fontFamily: 'Podkova',
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Select the membership you want to use for this workspace.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurface.withValues(
                                  alpha: 0.66,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    sliver: SliverList.separated(
                      itemCount: widget.contexts.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (BuildContext context, int index) {
                        final OrganizationContext option =
                            widget.contexts[index];
                        final bool isActive =
                            widget.activeContext?.membership.id ==
                            option.membership.id;
                        final bool isSelecting =
                            _selectingMembershipId == option.membership.id;

                        return StaggeredListItem(
                          index: index,
                          child: _OrganizationMembershipCard(
                            contextOption: option,
                            isActive: isActive,
                            isSelecting: isSelecting,
                            isDisabled: _selectingMembershipId != null,
                            onTap: () => _select(option),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _OrganizationMembershipCard extends StatelessWidget {
  const _OrganizationMembershipCard({
    required this.contextOption,
    required this.isActive,
    required this.isSelecting,
    required this.isDisabled,
    required this.onTap,
  });

  final OrganizationContext contextOption;
  final bool isActive;
  final bool isSelecting;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;
    final OrganizationMembership membership = contextOption.membership;

    return PressableScale(
      onTap: isDisabled ? null : onTap,
      child: Card(
        elevation: isActive ? 3 : 1,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: isActive
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.18),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              _OrganizationAvatar(contextOption: contextOption),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      contextOption.organization.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: <Widget>[
                        _MetaChip(label: contextOption.organization.type.label),
                        _MetaChip(label: membership.role.label),
                        if (membership.status != MembershipStatus.active)
                          _MetaChip(label: membership.status.label),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              if (isSelecting)
                const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (isActive)
                Icon(
                  Icons.check_circle_rounded,
                  color: colorScheme.primary,
                  size: 24,
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: colorScheme.onSurface.withValues(alpha: 0.42),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrganizationAvatar extends StatelessWidget {
  const _OrganizationAvatar({required this.contextOption});

  final OrganizationContext contextOption;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final String? logoUrl = contextOption.organization.logoUrl;

    return CircleAvatar(
      radius: 24,
      backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
      foregroundColor: colorScheme.primary,
      backgroundImage: logoUrl == null ? null : NetworkImage(logoUrl),
      child: logoUrl == null
          ? Icon(_iconForType(contextOption.organization.type), size: 24)
          : null,
    );
  }

  IconData _iconForType(OrganizationType type) {
    return switch (type) {
      OrganizationType.college => Icons.account_balance_rounded,
      OrganizationType.tuition ||
      OrganizationType.coaching => Icons.auto_stories_rounded,
      OrganizationType.school => Icons.school_rounded,
      OrganizationType.company => Icons.business_rounded,
      OrganizationType.community => Icons.diversity_3_rounded,
      OrganizationType.other => Icons.apartment_rounded,
    };
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: colorScheme.onSurface.withValues(alpha: 0.72),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptySelectorState extends StatelessWidget {
  const _EmptySelectorState();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.domain_disabled_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No organizations available',
                textAlign: TextAlign.center,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Your memberships are pending, inactive, or unavailable.',
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurface.withValues(alpha: 0.66),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
