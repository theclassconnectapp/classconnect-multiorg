import '../../../../core/errors/failures.dart';
import '../../../organization/domain/entities/invitation.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../entities/member_summary.dart';

class MemberQuery {
  const MemberQuery({this.searchTerm, this.role, this.status});

  final String? searchTerm;
  final OrganizationRole? role;
  final MembershipStatus? status;
}

class InvitationDraft {
  const InvitationDraft({
    required this.organizationId,
    required this.role,
    this.email,
    this.expiresAt,
    this.maxUses,
    this.structureNodeIds = const <String>[],
  });

  final String organizationId;
  final OrganizationRole role;
  final String? email;
  final DateTime? expiresAt;
  final int? maxUses;
  final List<String> structureNodeIds;
}

class InvitationValidation {
  const InvitationValidation({
    required this.organizationId,
    required this.organizationName,
    required this.role,
    required this.canRedeem,
    this.expiresAt,
    this.message,
  });

  final String organizationId;
  final String organizationName;
  final OrganizationRole role;
  final bool canRedeem;
  final DateTime? expiresAt;
  final String? message;
}

class MemberResult<T> {
  const MemberResult._({this.value, this.failure});

  final T? value;
  final Failure? failure;

  bool get isSuccess => failure == null;

  T get requireValue => value as T;

  static MemberResult<T> success<T>(T value) {
    return MemberResult<T>._(value: value);
  }

  static MemberResult<T> failed<T>(Failure failure) {
    return MemberResult<T>._(failure: failure);
  }
}

abstract class MemberRepository {
  Future<MemberResult<List<MemberSummary>>> loadOrganizationMembers({
    required String organizationId,
    MemberQuery query = const MemberQuery(),
  });

  Future<MemberResult<MemberSummary>> loadMember({
    required String organizationId,
    required String membershipId,
  });

  Future<MemberResult<OrganizationMembership>> loadCurrentUserMembership({
    required String organizationId,
    required String userId,
  });

  Future<MemberResult<MemberSummary>> updateMemberRole({
    required String organizationId,
    required String membershipId,
    required OrganizationRole role,
  });

  Future<MemberResult<MemberSummary>> suspendMembership({
    required String organizationId,
    required String membershipId,
  });

  Future<MemberResult<MemberSummary>> reactivateMembership({
    required String organizationId,
    required String membershipId,
  });

  Future<MemberResult<void>> removeMembership({
    required String organizationId,
    required String membershipId,
  });
}

abstract class InvitationRepository {
  Future<MemberResult<InvitationValidation>> validateInvitationCode({
    required String code,
  });

  Future<MemberResult<OrganizationMembership>> acceptInvitation({
    required String userId,
    required String code,
  });

  Future<MemberResult<List<Invitation>>> loadPendingInvitations({
    required String organizationId,
  });

  Future<MemberResult<Invitation>> createInvitation(InvitationDraft draft);

  Future<MemberResult<void>> revokeInvitation({
    required String organizationId,
    required String invitationId,
  });

  Future<MemberResult<Invitation>> regenerateInvitation({
    required String organizationId,
    required String invitationId,
  });
}
