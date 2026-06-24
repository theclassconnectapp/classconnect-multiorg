import '../../features/organization/domain/entities/organization_config.dart';
import '../../features/organization/domain/entities/organization_role.dart';
import '../../features/organization/domain/entities/organization_type.dart';
import 'feature_config.dart';
import 'terminology.dart';

class OrganizationDefaults {
  const OrganizationDefaults._();

  static OrganizationConfig configForType(
    OrganizationType type,
    String organizationId,
  ) {
    return OrganizationConfig(
      organizationId: organizationId,
      featureConfig: featuresForType(type),
      terminology: terminologyForType(type),
      allowMemberInvites: type == OrganizationType.community,
      requireInviteCode: true,
      defaultRole: type == OrganizationType.company
          ? OrganizationRole.member
          : OrganizationRole.student,
    );
  }

  static Terminology terminologyForType(OrganizationType type) {
    return switch (type) {
      OrganizationType.college => Terminology.college,
      OrganizationType.tuition ||
      OrganizationType.coaching => Terminology.tuition,
      OrganizationType.school => Terminology.school,
      OrganizationType.company => Terminology.company,
      OrganizationType.community => Terminology.community,
      OrganizationType.other => Terminology.generic,
    };
  }

  static FeatureConfig featuresForType(OrganizationType type) {
    return switch (type) {
      OrganizationType.college => const FeatureConfig(
        groupsEnabled: true,
        aiEnabled: true,
        mediaEnabled: true,
        announcementsEnabled: true,
        attendanceEnabled: true,
        structureEnabled: true,
        organizationSwitchingEnabled: true,
      ),
      OrganizationType.tuition ||
      OrganizationType.coaching => const FeatureConfig(
        groupsEnabled: true,
        aiEnabled: true,
        mediaEnabled: true,
        announcementsEnabled: true,
        attendanceEnabled: true,
        structureEnabled: true,
        organizationSwitchingEnabled: true,
      ),
      OrganizationType.school => const FeatureConfig(
        groupsEnabled: true,
        aiEnabled: false,
        mediaEnabled: true,
        announcementsEnabled: true,
        attendanceEnabled: true,
        structureEnabled: true,
        organizationSwitchingEnabled: true,
      ),
      OrganizationType.company => const FeatureConfig(
        groupsEnabled: true,
        aiEnabled: false,
        mediaEnabled: true,
        announcementsEnabled: true,
        attendanceEnabled: false,
        structureEnabled: true,
        organizationSwitchingEnabled: true,
      ),
      OrganizationType.community ||
      OrganizationType.other => FeatureConfig.minimal.copyWith(
        groupsEnabled: true,
        mediaEnabled: true,
        organizationSwitchingEnabled: true,
      ),
    };
  }
}
