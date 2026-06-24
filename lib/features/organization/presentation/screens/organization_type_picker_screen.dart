import 'package:flutter/material.dart';

import '../../../../core/animation/motion.dart';
import '../../domain/entities/organization_type.dart';

class OrganizationTypePickerScreen extends StatelessWidget {
  const OrganizationTypePickerScreen({super.key, required this.onTypeSelected});

  final ValueChanged<OrganizationType> onTypeSelected;

  static const List<_OrganizationTypeOption>
  _options = <_OrganizationTypeOption>[
    _OrganizationTypeOption(
      type: OrganizationType.college,
      icon: Icons.account_balance_rounded,
      description: 'Departments, batches, semesters, faculty, and students.',
    ),
    _OrganizationTypeOption(
      type: OrganizationType.tuition,
      icon: Icons.menu_book_rounded,
      description: 'Batches, courses, mentors, and focused learning groups.',
    ),
    _OrganizationTypeOption(
      type: OrganizationType.school,
      icon: Icons.school_rounded,
      description: 'Grades, divisions, teachers, and classroom activity.',
    ),
    _OrganizationTypeOption(
      type: OrganizationType.coaching,
      icon: Icons.emoji_events_rounded,
      description: 'Exam cohorts, study plans, practice groups, and mentors.',
    ),
    _OrganizationTypeOption(
      type: OrganizationType.company,
      icon: Icons.business_center_rounded,
      description: 'Teams, projects, members, updates, and collaboration.',
    ),
    _OrganizationTypeOption(
      type: OrganizationType.community,
      icon: Icons.groups_rounded,
      description: 'Members, announcements, shared groups, and discussions.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(backgroundColor: Colors.transparent, elevation: 0),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool useTwoColumns = constraints.maxWidth >= 720;
            final double horizontalPadding = constraints.maxWidth >= 600
                ? constraints.maxWidth * 0.12
                : 20;

            return FadeSlideIn(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      20,
                      horizontalPadding,
                      24,
                    ),
                    children: <Widget>[
                      const _HeaderBanner(),
                      const SizedBox(height: 28),
                      Text(
                        'Choose your organization',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Podkova',
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pick the workspace that best matches your community.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurface.withValues(alpha: 0.58),
                        ),
                      ),
                      const SizedBox(height: 24),
                      GridView.builder(
                        itemCount: _options.length,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: useTwoColumns ? 2 : 1,
                          mainAxisSpacing: 14,
                          crossAxisSpacing: 14,
                          mainAxisExtent: 116,
                        ),
                        itemBuilder: (BuildContext context, int index) {
                          final _OrganizationTypeOption option =
                              _options[index];
                          return StaggeredListItem(
                            index: index,
                            child: _OrganizationTypeTile(
                              option: option,
                              onTap: () => onTypeSelected(option.type),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Divider(color: colorScheme.outlineVariant),
                      const SizedBox(height: 8),
                      Text(
                        'You can adjust organization details later',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontFamily: 'Podkova',
                          fontSize: 12,
                          color: colorScheme.onSurface.withValues(alpha: 0.50),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _OrganizationTypeTile extends StatelessWidget {
  const _OrganizationTypeTile({required this.option, required this.onTap});

  final _OrganizationTypeOption option;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;

    return PressableScale(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outline.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: <Widget>[
            Icon(option.icon, color: colorScheme.primary, size: 32),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    option.type.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    option.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurface.withValues(alpha: 0.58),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: colorScheme.onSurface.withValues(alpha: 0.38),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeaderBanner extends StatelessWidget {
  const _HeaderBanner();

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 20),
      decoration: BoxDecoration(
        color: colorScheme.primary,
        borderRadius: BorderRadius.circular(20),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        'Class Connect',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: 'Podkova',
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: colorScheme.onPrimary,
          letterSpacing: 0.3,
        ),
      ),
    );
  }
}

class _OrganizationTypeOption {
  const _OrganizationTypeOption({
    required this.type,
    required this.icon,
    required this.description,
  });

  final OrganizationType type;
  final IconData icon;
  final String description;
}
