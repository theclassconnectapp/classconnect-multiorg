import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';

class MemberSummary {
  const MemberSummary({
    required this.userId,
    required this.membershipId,
    required this.organizationId,
    required this.displayName,
    required this.role,
    required this.status,
    required this.joinedAt,
    this.photoUrl,
    this.email,
    this.structureNodeIds = const <String>[],
    this.structureNodeLabels = const <String>[],
    this.metadata = const <String, Object?>{},
  });

  final String userId;
  final String membershipId;
  final String organizationId;
  final String displayName;
  final String? photoUrl;
  final String? email;
  final OrganizationRole role;
  final MembershipStatus status;
  final DateTime joinedAt;
  final List<String> structureNodeIds;
  final List<String> structureNodeLabels;
  final Map<String, Object?> metadata;

  bool get isActive => status == MembershipStatus.active;

  String get searchableText {
    return <String>[
      displayName,
      email ?? '',
      role.label,
      status.label,
      ...structureNodeLabels,
    ].join(' ').toLowerCase();
  }
}
