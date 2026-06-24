import '../../features/organization/domain/entities/organization.dart';
import '../../features/organization/domain/entities/organization_config.dart';
import '../../features/organization/domain/entities/organization_membership.dart';
import '../../features/organization/domain/entities/organization_role.dart';
import '../config/feature_config.dart';
import '../config/terminology.dart';

class OrganizationContext {
  const OrganizationContext({
    required this.organization,
    required this.membership,
    required this.config,
  });

  final Organization organization;
  final OrganizationMembership membership;
  final OrganizationConfig config;

  String get organizationId => organization.id;

  String get userId => membership.userId;

  OrganizationRole get role => membership.role;

  Terminology get terminology => config.terminology;

  FeatureConfig get features => config.featureConfig;

  bool get isOwner => role.isOwner;

  bool get isAdmin => role.isAdmin;

  bool get isStaff => role.isStaff;

  bool get isStudent => role.isStudent;

  bool get canSwitchOrganization => features.organizationSwitchingEnabled;

  OrganizationContext copyWith({
    Organization? organization,
    OrganizationMembership? membership,
    OrganizationConfig? config,
  }) {
    return OrganizationContext(
      organization: organization ?? this.organization,
      membership: membership ?? this.membership,
      config: config ?? this.config,
    );
  }
}
