import '../../../../core/config/feature_config.dart';
import '../../../../core/config/terminology.dart';
import 'organization_role.dart';

class OrganizationConfig {
  const OrganizationConfig({
    required this.organizationId,
    required this.featureConfig,
    required this.terminology,
    this.allowMemberInvites = false,
    this.requireInviteCode = true,
    this.defaultRole = OrganizationRole.member,
    this.metadata = const <String, Object?>{},
  });

  final String organizationId;
  final FeatureConfig featureConfig;
  final Terminology terminology;
  final bool allowMemberInvites;
  final bool requireInviteCode;
  final OrganizationRole defaultRole;
  final Map<String, Object?> metadata;

  OrganizationConfig copyWith({
    String? organizationId,
    FeatureConfig? featureConfig,
    Terminology? terminology,
    bool? allowMemberInvites,
    bool? requireInviteCode,
    OrganizationRole? defaultRole,
    Map<String, Object?>? metadata,
  }) {
    return OrganizationConfig(
      organizationId: organizationId ?? this.organizationId,
      featureConfig: featureConfig ?? this.featureConfig,
      terminology: terminology ?? this.terminology,
      allowMemberInvites: allowMemberInvites ?? this.allowMemberInvites,
      requireInviteCode: requireInviteCode ?? this.requireInviteCode,
      defaultRole: defaultRole ?? this.defaultRole,
      metadata: metadata ?? this.metadata,
    );
  }
}
