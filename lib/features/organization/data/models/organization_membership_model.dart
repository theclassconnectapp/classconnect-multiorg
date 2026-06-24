import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/organization_role.dart';

class OrganizationMembershipModel extends OrganizationMembership {
  const OrganizationMembershipModel({
    required super.id,
    required super.userId,
    required super.organizationId,
    required super.role,
    required super.status,
    required super.joinedAt,
    super.displayName,
    super.photoUrl,
    super.invitationId,
    super.structureNodeIds,
    super.metadata,
  });

  factory OrganizationMembershipModel.fromEntity(
    OrganizationMembership entity,
  ) {
    return OrganizationMembershipModel(
      id: entity.id,
      userId: entity.userId,
      organizationId: entity.organizationId,
      role: entity.role,
      status: entity.status,
      joinedAt: entity.joinedAt,
      displayName: entity.displayName,
      photoUrl: entity.photoUrl,
      invitationId: entity.invitationId,
      structureNodeIds: entity.structureNodeIds,
      metadata: entity.metadata,
    );
  }

  factory OrganizationMembershipModel.fromJson(Map<String, Object?> json) {
    return OrganizationMembershipModel(
      id: _readString(json['id']),
      userId: _readString(json['userId']),
      organizationId: _readString(json['organizationId']),
      role: OrganizationRole.fromId(_readNullableString(json['role'])),
      status: MembershipStatus.fromId(_readNullableString(json['status'])),
      joinedAt: _readDateTime(json['joinedAt']),
      displayName: _readNullableString(json['displayName']),
      photoUrl: _readNullableString(json['photoUrl']),
      invitationId: _readNullableString(json['invitationId']),
      structureNodeIds: _readStringList(json['structureNodeIds']),
      metadata: _readMap(json['metadata']),
    );
  }

  OrganizationMembership toEntity() {
    return OrganizationMembership(
      id: id,
      userId: userId,
      organizationId: organizationId,
      role: role,
      status: status,
      joinedAt: joinedAt,
      displayName: displayName,
      photoUrl: photoUrl,
      invitationId: invitationId,
      structureNodeIds: structureNodeIds,
      metadata: metadata,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'userId': userId,
      'organizationId': organizationId,
      'role': role.id,
      'status': status.id,
      'joinedAt': joinedAt.toIso8601String(),
      'displayName': displayName,
      'photoUrl': photoUrl,
      'invitationId': invitationId,
      'structureNodeIds': structureNodeIds,
      'metadata': metadata,
    };
  }
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
}

DateTime _readDateTime(Object? value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  if (value is int) {
    final bool looksLikeSeconds = value.abs() < 10000000000;
    return DateTime.fromMillisecondsSinceEpoch(
      looksLikeSeconds ? value * 1000 : value,
    );
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }

  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}

List<String> _readStringList(Object? value) {
  if (value is! List) {
    return const <String>[];
  }
  return value
      .whereType<String>()
      .where((String item) => item.trim().isNotEmpty)
      .toList(growable: false);
}
