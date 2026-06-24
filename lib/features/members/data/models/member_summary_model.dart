import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/entities/member_summary.dart';

class MemberSummaryModel extends MemberSummary {
  const MemberSummaryModel({
    required super.userId,
    required super.membershipId,
    required super.organizationId,
    required super.displayName,
    required super.role,
    required super.status,
    required super.joinedAt,
    super.photoUrl,
    super.email,
    super.structureNodeIds,
    super.structureNodeLabels,
    super.metadata,
  });

  factory MemberSummaryModel.fromJson(Map<String, Object?> json) {
    return MemberSummaryModel(
      userId: _readString(json['userId']),
      membershipId: _readString(
        json['membershipId'],
        fallback: _readString(json['id']),
      ),
      organizationId: _readString(json['organizationId']),
      displayName: _readString(json['displayName'], fallback: 'Member'),
      photoUrl: _readNullableString(json['photoUrl']),
      email: _readNullableString(json['email']),
      role: OrganizationRole.fromId(_readNullableString(json['role'])),
      status: MembershipStatus.fromId(_readNullableString(json['status'])),
      joinedAt: _readDateTime(json['joinedAt']),
      structureNodeIds: _readStringList(json['structureNodeIds']),
      structureNodeLabels: _readStringList(json['structureNodeLabels']),
      metadata: _readMap(json['metadata']),
    );
  }

  MemberSummary toEntity() {
    return MemberSummary(
      userId: userId,
      membershipId: membershipId,
      organizationId: organizationId,
      displayName: displayName,
      photoUrl: photoUrl,
      email: email,
      role: role,
      status: status,
      joinedAt: joinedAt,
      structureNodeIds: structureNodeIds,
      structureNodeLabels: structureNodeLabels,
      metadata: metadata,
    );
  }
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

DateTime _readDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  if (value is int) {
    final bool seconds = value.abs() < 10000000000;
    return DateTime.fromMillisecondsSinceEpoch(seconds ? value * 1000 : value);
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

List<String> _readStringList(Object? value) {
  if (value is! List) return const <String>[];
  return value
      .whereType<String>()
      .where((String item) => item.trim().isNotEmpty)
      .toList(growable: false);
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) return const <String, Object?>{};
  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}
