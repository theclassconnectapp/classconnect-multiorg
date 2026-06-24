import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../../organization/domain/entities/invitation.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/entities/member_summary.dart';
import '../../domain/repositories/member_repository.dart';
import '../datasources/member_remote_data_source.dart';

class MemberRepositoryImpl implements MemberRepository {
  const MemberRepositoryImpl({required MemberRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final MemberRemoteDataSource _remoteDataSource;

  @override
  Future<MemberResult<List<MemberSummary>>> loadOrganizationMembers({
    required String organizationId,
    MemberQuery query = const MemberQuery(),
  }) async {
    try {
      final List<MemberSummary> members = await _remoteDataSource
          .loadOrganizationMembers(
            organizationId: organizationId,
            query: query,
          );
      return MemberResult.success(members);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<MemberSummary>> loadMember({
    required String organizationId,
    required String membershipId,
  }) async {
    try {
      final MemberSummary member = await _remoteDataSource.loadMember(
        organizationId: organizationId,
        membershipId: membershipId,
      );
      return MemberResult.success(member);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<OrganizationMembership>> loadCurrentUserMembership({
    required String organizationId,
    required String userId,
  }) async {
    try {
      final OrganizationMembership membership = await _remoteDataSource
          .loadCurrentUserMembership(
            organizationId: organizationId,
            userId: userId,
          );
      return MemberResult.success(membership);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<MemberSummary>> updateMemberRole({
    required String organizationId,
    required String membershipId,
    required OrganizationRole role,
  }) {
    return Future<MemberResult<MemberSummary>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Changing member roles is unavailable until the FastAPI member endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<MemberResult<MemberSummary>> suspendMembership({
    required String organizationId,
    required String membershipId,
  }) {
    return Future<MemberResult<MemberSummary>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Suspending members is unavailable until the FastAPI member endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<MemberResult<MemberSummary>> reactivateMembership({
    required String organizationId,
    required String membershipId,
  }) {
    return Future<MemberResult<MemberSummary>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Reactivating members is unavailable until the FastAPI member endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<MemberResult<void>> removeMembership({
    required String organizationId,
    required String membershipId,
  }) {
    return Future<MemberResult<void>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Removing members is unavailable until the FastAPI member endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }
}

class InvitationRepositoryImpl implements InvitationRepository {
  const InvitationRepositoryImpl({
    required InvitationRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final InvitationRemoteDataSource _remoteDataSource;

  @override
  Future<MemberResult<InvitationValidation>> validateInvitationCode({
    required String code,
  }) async {
    try {
      final InvitationValidation validation = await _remoteDataSource
          .validateInvitationCode(code: code);
      return MemberResult.success(validation);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<OrganizationMembership>> acceptInvitation({
    required String userId,
    required String code,
  }) async {
    try {
      final OrganizationMembership membership = await _remoteDataSource
          .acceptInvitation(userId: userId, code: code);
      return MemberResult.success(membership);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<List<Invitation>>> loadPendingInvitations({
    required String organizationId,
  }) async {
    try {
      final List<Invitation> invitations = await _remoteDataSource
          .loadPendingInvitations(organizationId: organizationId);
      return MemberResult.success(invitations);
    } catch (error) {
      return MemberResult.failed(_failureFromError(error));
    }
  }

  @override
  Future<MemberResult<Invitation>> createInvitation(InvitationDraft draft) {
    return Future<MemberResult<Invitation>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Creating invitations is unavailable until the FastAPI invitation endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<MemberResult<void>> revokeInvitation({
    required String organizationId,
    required String invitationId,
  }) {
    return Future<MemberResult<void>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Revoking invitations is unavailable until the FastAPI invitation endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<MemberResult<Invitation>> regenerateInvitation({
    required String organizationId,
    required String invitationId,
  }) {
    return Future<MemberResult<Invitation>>.value(
      MemberResult.failed(
        const ServerFailure(
          'Regenerating invitations is unavailable until the FastAPI invitation endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }
}

Failure _failureFromError(Object error) {
  if (error is ApiException) {
    return ServerFailure(error.message, code: error.statusCode);
  }
  if (error is FormatException) {
    return ServerFailure(error.message);
  }
  return ServerFailure(error.toString());
}
