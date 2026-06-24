import 'organization_role.dart';

enum MembershipStatus {
  active('active', 'Active'),
  invited('invited', 'Invited'),
  pending('pending', 'Pending'),
  blocked('blocked', 'Blocked'),
  suspended('suspended', 'Suspended'),
  inactive('inactive', 'Inactive'),
  left('left', 'Left'),
  removed('removed', 'Removed'),
  unknown('unknown', 'Unknown');

  const MembershipStatus(this.id, this.label);

  final String id;
  final String label;

  static MembershipStatus fromId(String? id) {
    final String normalized = id?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'active' => active,
      'invited' => invited,
      'pending' => pending,
      'blocked' => blocked,
      'suspended' => suspended,
      'inactive' => inactive,
      'left' => left,
      'removed' => removed,
      _ => unknown,
    };
  }
}

class OrganizationMembership {
  const OrganizationMembership({
    required this.id,
    required this.userId,
    required this.organizationId,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.displayName,
    this.photoUrl,
    this.invitationId,
    this.structureNodeIds = const <String>[],
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final String userId;
  final String organizationId;
  final OrganizationRole role;
  final MembershipStatus status;
  final DateTime joinedAt;
  final String? displayName;
  final String? photoUrl;
  final String? invitationId;
  final List<String> structureNodeIds;
  final Map<String, Object?> metadata;

  bool get isActive => status == MembershipStatus.active;

  bool get canAccess => isActive;

  OrganizationMembership copyWith({
    String? id,
    String? userId,
    String? organizationId,
    OrganizationRole? role,
    MembershipStatus? status,
    DateTime? joinedAt,
    String? displayName,
    String? photoUrl,
    String? invitationId,
    List<String>? structureNodeIds,
    Map<String, Object?>? metadata,
  }) {
    return OrganizationMembership(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      organizationId: organizationId ?? this.organizationId,
      role: role ?? this.role,
      status: status ?? this.status,
      joinedAt: joinedAt ?? this.joinedAt,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      invitationId: invitationId ?? this.invitationId,
      structureNodeIds: structureNodeIds ?? this.structureNodeIds,
      metadata: metadata ?? this.metadata,
    );
  }
}
