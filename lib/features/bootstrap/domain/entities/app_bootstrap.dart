import '../../../../core/context/organization_context.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../organization/domain/entities/organization.dart';
import '../../../organization/domain/entities/organization_config.dart';
import '../../../organization/domain/entities/organization_membership.dart';

class AppBootstrap {
  const AppBootstrap({
    required this.user,
    required this.memberships,
    this.availableContexts = const <OrganizationContext>[],
    this.activeOrganization,
    this.activeMembership,
    this.config,
    this.context,
  });

  final AppUser user;
  final Organization? activeOrganization;
  final OrganizationMembership? activeMembership;
  final List<OrganizationMembership> memberships;
  final List<OrganizationContext> availableContexts;
  final OrganizationConfig? config;
  final OrganizationContext? context;

  bool get hasOrganization {
    return availableContexts.isNotEmpty ||
        (activeOrganization != null && activeMembership != null);
  }

  bool get canSwitchOrganization => availableContexts.length > 1;

  AppBootstrap copyWith({
    AppUser? user,
    Organization? activeOrganization,
    OrganizationMembership? activeMembership,
    List<OrganizationMembership>? memberships,
    List<OrganizationContext>? availableContexts,
    OrganizationConfig? config,
    OrganizationContext? context,
  }) {
    return AppBootstrap(
      user: user ?? this.user,
      activeOrganization: activeOrganization ?? this.activeOrganization,
      activeMembership: activeMembership ?? this.activeMembership,
      memberships: memberships ?? this.memberships,
      availableContexts: availableContexts ?? this.availableContexts,
      config: config ?? this.config,
      context: context ?? this.context,
    );
  }
}
