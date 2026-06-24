import '../../../../core/config/feature_config.dart';
import '../../../../core/config/terminology.dart';
import '../../domain/entities/organization_config.dart';
import '../../domain/entities/organization_role.dart';

class OrganizationConfigModel extends OrganizationConfig {
  const OrganizationConfigModel({
    required super.organizationId,
    required super.featureConfig,
    required super.terminology,
    super.allowMemberInvites,
    super.requireInviteCode,
    super.defaultRole,
    super.metadata,
  });

  factory OrganizationConfigModel.fromEntity(OrganizationConfig entity) {
    return OrganizationConfigModel(
      organizationId: entity.organizationId,
      featureConfig: entity.featureConfig,
      terminology: entity.terminology,
      allowMemberInvites: entity.allowMemberInvites,
      requireInviteCode: entity.requireInviteCode,
      defaultRole: entity.defaultRole,
      metadata: entity.metadata,
    );
  }

  factory OrganizationConfigModel.fromJson(Map<String, Object?> json) {
    return OrganizationConfigModel(
      organizationId: _readString(json['organizationId']),
      featureConfig: _readFeatureConfig(json['featureConfig']),
      terminology: _readTerminology(json['terminology']),
      allowMemberInvites: _readBool(
        json['allowMemberInvites'],
        fallback: false,
      ),
      requireInviteCode: _readBool(json['requireInviteCode'], fallback: true),
      defaultRole: OrganizationRole.fromId(
        _readNullableString(json['defaultRole']),
      ),
      metadata: _readMap(json['metadata']),
    );
  }

  OrganizationConfig toEntity() {
    return OrganizationConfig(
      organizationId: organizationId,
      featureConfig: featureConfig,
      terminology: terminology,
      allowMemberInvites: allowMemberInvites,
      requireInviteCode: requireInviteCode,
      defaultRole: defaultRole,
      metadata: metadata,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'organizationId': organizationId,
      'featureConfig': _featureConfigToJson(featureConfig),
      'terminology': _terminologyToJson(terminology),
      'allowMemberInvites': allowMemberInvites,
      'requireInviteCode': requireInviteCode,
      'defaultRole': defaultRole.id,
      'metadata': metadata,
    };
  }
}

FeatureConfig _readFeatureConfig(Object? value) {
  if (value is! Map) {
    return const FeatureConfig();
  }

  return FeatureConfig(
    groupsEnabled: _readBool(value['groupsEnabled'], fallback: true),
    aiEnabled: _readBool(value['aiEnabled'], fallback: false),
    mediaEnabled: _readBool(value['mediaEnabled'], fallback: true),
    announcementsEnabled: _readBool(
      value['announcementsEnabled'],
      fallback: true,
    ),
    attendanceEnabled: _readBool(value['attendanceEnabled'], fallback: false),
    structureEnabled: _readBool(value['structureEnabled'], fallback: true),
    organizationSwitchingEnabled: _readBool(
      value['organizationSwitchingEnabled'],
      fallback: false,
    ),
  );
}

Map<String, Object?> _featureConfigToJson(FeatureConfig config) {
  return <String, Object?>{
    'groupsEnabled': config.groupsEnabled,
    'aiEnabled': config.aiEnabled,
    'mediaEnabled': config.mediaEnabled,
    'announcementsEnabled': config.announcementsEnabled,
    'attendanceEnabled': config.attendanceEnabled,
    'structureEnabled': config.structureEnabled,
    'organizationSwitchingEnabled': config.organizationSwitchingEnabled,
  };
}

Terminology _readTerminology(Object? value) {
  if (value is! Map) {
    return Terminology.generic;
  }

  return Terminology(
    organizationLabel: _readString(
      value['organizationLabel'],
      fallback: Terminology.generic.organizationLabel,
    ),
    memberLabel: _readString(
      value['memberLabel'],
      fallback: Terminology.generic.memberLabel,
    ),
    teacherLabel: _readString(
      value['teacherLabel'],
      fallback: Terminology.generic.teacherLabel,
    ),
    adminLabel: _readString(
      value['adminLabel'],
      fallback: Terminology.generic.adminLabel,
    ),
    groupLabel: _readString(
      value['groupLabel'],
      fallback: Terminology.generic.groupLabel,
    ),
    structureLabel: _readString(
      value['structureLabel'],
      fallback: Terminology.generic.structureLabel,
    ),
    departmentLabel: _readString(
      value['departmentLabel'],
      fallback: Terminology.generic.departmentLabel,
    ),
    batchLabel: _readString(
      value['batchLabel'],
      fallback: Terminology.generic.batchLabel,
    ),
    subjectLabel: _readString(
      value['subjectLabel'],
      fallback: Terminology.generic.subjectLabel,
    ),
  );
}

Map<String, Object?> _terminologyToJson(Terminology terminology) {
  return <String, Object?>{
    'organizationLabel': terminology.organizationLabel,
    'memberLabel': terminology.memberLabel,
    'teacherLabel': terminology.teacherLabel,
    'adminLabel': terminology.adminLabel,
    'groupLabel': terminology.groupLabel,
    'structureLabel': terminology.structureLabel,
    'departmentLabel': terminology.departmentLabel,
    'batchLabel': terminology.batchLabel,
    'subjectLabel': terminology.subjectLabel,
  };
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
}

bool _readBool(Object? value, {required bool fallback}) {
  return value is bool ? value : fallback;
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }

  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}
