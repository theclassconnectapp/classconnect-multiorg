import '../../../../core/context/organization_context.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/entities/user_role.dart';
import '../../../college/domain/entities/user_scope.dart';
import '../../../organization/data/models/organization_config_model.dart';
import '../../../organization/data/models/organization_membership_model.dart';
import '../../../organization/data/models/organization_model.dart';
import '../../../organization/domain/entities/organization.dart';
import '../../../organization/domain/entities/organization_config.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../domain/entities/app_bootstrap.dart';

class AppBootstrapModel extends AppBootstrap {
  const AppBootstrapModel({
    required super.user,
    required super.memberships,
    super.availableContexts,
    super.activeOrganization,
    super.activeMembership,
    super.config,
    super.context,
  });

  factory AppBootstrapModel.fromEntity(AppBootstrap entity) {
    return AppBootstrapModel(
      user: entity.user,
      activeOrganization: entity.activeOrganization,
      activeMembership: entity.activeMembership,
      memberships: entity.memberships,
      availableContexts: entity.availableContexts,
      config: entity.config,
      context: entity.context,
    );
  }

  factory AppBootstrapModel.fromJson(Map<String, Object?> json) {
    final AppUser user = _readAppUser(json['user']);
    final Organization? activeOrganization = _readOrganization(
      json['activeOrganization'],
    );
    final OrganizationMembership? activeMembership = _readMembership(
      json['activeMembership'],
    );
    final OrganizationConfig? config = _readConfig(json['config']);
    final List<OrganizationMembership> memberships = _readMemberships(
      json['memberships'],
    );
    final OrganizationContext? context =
        activeOrganization != null && activeMembership != null && config != null
        ? OrganizationContext(
            organization: activeOrganization,
            membership: activeMembership,
            config: config,
          )
        : null;

    return AppBootstrapModel(
      user: user,
      activeOrganization: activeOrganization,
      activeMembership: activeMembership,
      memberships: memberships,
      availableContexts: context == null
          ? const <OrganizationContext>[]
          : <OrganizationContext>[context],
      config: config,
      context: context,
    );
  }

  AppBootstrap toEntity() {
    return AppBootstrap(
      user: user,
      activeOrganization: activeOrganization,
      activeMembership: activeMembership,
      memberships: memberships,
      availableContexts: availableContexts,
      config: config,
      context: context,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'user': _appUserToJson(user),
      'activeOrganization': activeOrganization == null
          ? null
          : OrganizationModel.fromEntity(activeOrganization!).toJson(),
      'activeMembership': activeMembership == null
          ? null
          : OrganizationMembershipModel.fromEntity(activeMembership!).toJson(),
      'memberships': memberships
          .map(
            (OrganizationMembership membership) =>
                OrganizationMembershipModel.fromEntity(membership).toJson(),
          )
          .toList(),
      'config': config == null
          ? null
          : OrganizationConfigModel.fromEntity(config!).toJson(),
    };
  }
}

AppUser _readAppUser(Object? value) {
  final Map<String, Object?> json = _readMap(value);
  return AppUser(
    uid: _readString(json['uid']),
    name: _readString(json['name']),
    email: _readString(json['email']),
    role: UserRole.fromId(
      _readString(json['role'], fallback: UserRole.student.id),
    ),
    dept: _readNullableString(json['dept']),
    batch: _readNullableString(json['batch']),
    collegeId: _readNullableString(json['collegeId']),
    departmentId: _readNullableString(json['departmentId']),
    batchId: _readNullableString(json['batchId']),
    deptName: _readNullableString(json['deptName']),
    batchLabel: _readNullableString(json['batchLabel']),
    staffScopes: _readStaffScopes(json['staffScopes']),
    photoUrl: _readNullableString(json['photoUrl']),
  );
}

Map<String, Object?> _appUserToJson(AppUser user) {
  return <String, Object?>{
    'uid': user.uid,
    'name': user.name,
    'email': user.email,
    'role': user.role.id,
    'dept': user.dept,
    'batch': user.batch,
    'collegeId': user.collegeId,
    'departmentId': user.departmentId,
    'batchId': user.batchId,
    'deptName': user.deptName,
    'batchLabel': user.batchLabel,
    'staffScopes': user.staffScopes?.map(_userScopeToJson).toList(),
    'photoUrl': user.photoUrl,
  };
}

Organization? _readOrganization(Object? value) {
  if (value is! Map) {
    return null;
  }
  return OrganizationModel.fromJson(_readMap(value)).toEntity();
}

OrganizationMembership? _readMembership(Object? value) {
  if (value is! Map) {
    return null;
  }
  return OrganizationMembershipModel.fromJson(_readMap(value)).toEntity();
}

OrganizationConfig? _readConfig(Object? value) {
  if (value is! Map) {
    return null;
  }
  return OrganizationConfigModel.fromJson(_readMap(value)).toEntity();
}

List<OrganizationMembership> _readMemberships(Object? value) {
  if (value is! Iterable) {
    return const <OrganizationMembership>[];
  }

  return value.whereType<Map>().map((Map<dynamic, dynamic> item) {
    return OrganizationMembershipModel.fromJson(_readMap(item)).toEntity();
  }).toList();
}

List<UserScope>? _readStaffScopes(Object? value) {
  if (value is! Iterable) {
    return null;
  }

  final List<UserScope> scopes = value
      .whereType<Map>()
      .map((Map<dynamic, dynamic> item) => _readUserScope(_readMap(item)))
      .whereType<UserScope>()
      .toList();

  return scopes.isEmpty ? null : scopes;
}

UserScope? _readUserScope(Map<String, Object?> json) {
  final String collegeId = _readString(json['collegeId']);
  final String departmentId = _readString(json['departmentId']);
  if (collegeId.isEmpty || departmentId.isEmpty) {
    return null;
  }

  return UserScope(
    id: _readNullableString(json['id']),
    collegeId: collegeId,
    departmentId: departmentId,
    batchId: _readNullableString(json['batchId']),
    role: UserRole.fromId(
      _readString(json['role'], fallback: UserRole.student.id),
    ),
  );
}

Map<String, Object?> _userScopeToJson(UserScope scope) {
  return <String, Object?>{
    'id': scope.id,
    'collegeId': scope.collegeId,
    'departmentId': scope.departmentId,
    'batchId': scope.batchId,
    'role': scope.role.id,
  };
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }

  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}
