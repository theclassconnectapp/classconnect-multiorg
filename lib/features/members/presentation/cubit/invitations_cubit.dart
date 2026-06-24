import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/context/organization_context.dart';
import '../../../organization/domain/entities/invitation.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../domain/repositories/member_repository.dart';
import 'invitations_state.dart';

class InvitationsCubit extends Cubit<InvitationsState> {
  InvitationsCubit({required InvitationRepository repository})
    : _repository = repository,
      super(InvitationsState.initial);

  final InvitationRepository _repository;
  int _requestSerial = 0;
  bool _submitting = false;

  Future<void> bindContext(OrganizationContext context) async {
    if (state.organizationId != context.organizationId) {
      _requestSerial++;
      emit(
        InvitationsState(
          status: InvitationsStatus.loading,
          organizationContext: context,
        ),
      );
      await loadPending();
      return;
    }
    emit(state.copyWith(organizationContext: context));
  }

  Future<void> loadPending() async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(state.copyWith(status: InvitationsStatus.loading, clearMessage: true));
    final MemberResult<List<Invitation>> result = await _repository
        .loadPendingInvitations(organizationId: context.organizationId);
    if (requestId != _requestSerial ||
        state.organizationId != context.organizationId) {
      return;
    }
    if (!result.isSuccess) {
      emit(
        state.copyWith(
          status: InvitationsStatus.failure,
          invitations: const <Invitation>[],
          message: result.failure?.message ?? 'Unable to load invitations.',
        ),
      );
      return;
    }
    final List<Invitation> invitations =
        result.requireValue.where((Invitation item) => item.isActive).toList()
          ..sort((Invitation a, Invitation b) {
            return b.createdAt.compareTo(a.createdAt);
          });
    emit(
      state.copyWith(
        status: invitations.isEmpty
            ? InvitationsStatus.empty
            : InvitationsStatus.ready,
        invitations: invitations,
        clearMessage: true,
      ),
    );
  }

  Future<bool> createInvitation(InvitationDraft draft) async {
    if (_submitting) return false;
    _submitting = true;
    emit(
      state.copyWith(
        status: InvitationsStatus.mutating,
        clearMessage: true,
        clearCreatedInvitation: true,
      ),
    );
    final MemberResult<Invitation> result = await _repository.createInvitation(
      draft,
    );
    _submitting = false;
    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: InvitationsStatus.ready,
          createdInvitation: result.requireValue,
        ),
      );
      await loadPending();
      return true;
    }
    emit(
      state.copyWith(
        status: state.invitations.isEmpty
            ? InvitationsStatus.empty
            : InvitationsStatus.ready,
        message: result.failure?.message ?? 'Unable to create invitation.',
      ),
    );
    return false;
  }

  Future<bool> revoke(Invitation invitation) async {
    if (_submitting) return false;
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return false;
    _submitting = true;
    emit(
      state.copyWith(status: InvitationsStatus.mutating, clearMessage: true),
    );
    final MemberResult<void> result = await _repository.revokeInvitation(
      organizationId: context.organizationId,
      invitationId: invitation.id,
    );
    _submitting = false;
    if (result.isSuccess) {
      await loadPending();
      return true;
    }
    emit(
      state.copyWith(
        status: state.invitations.isEmpty
            ? InvitationsStatus.empty
            : InvitationsStatus.ready,
        message: result.failure?.message ?? 'Unable to revoke invitation.',
      ),
    );
    return false;
  }

  Future<bool> validateInvitationCode(String code) async {
    if (_submitting) return false;
    _submitting = true;
    emit(
      state.copyWith(
        status: InvitationsStatus.validating,
        clearValidation: true,
        clearMessage: true,
      ),
    );
    final MemberResult<InvitationValidation> result = await _repository
        .validateInvitationCode(code: code);
    _submitting = false;
    if (result.isSuccess) {
      emit(
        state.copyWith(
          status: InvitationsStatus.validated,
          validation: result.requireValue,
        ),
      );
      return result.requireValue.canRedeem;
    }
    emit(
      state.copyWith(
        status: InvitationsStatus.failure,
        message: result.failure?.message ?? 'Unable to validate invitation.',
      ),
    );
    return false;
  }

  Future<bool> acceptInvitation({
    required String userId,
    required String code,
  }) async {
    if (_submitting) return false;
    _submitting = true;
    emit(
      state.copyWith(status: InvitationsStatus.mutating, clearMessage: true),
    );
    final MemberResult<OrganizationMembership> result = await _repository
        .acceptInvitation(userId: userId, code: code);
    _submitting = false;
    if (result.isSuccess) {
      return true;
    }
    emit(
      state.copyWith(
        status: InvitationsStatus.failure,
        message: result.failure?.message ?? 'Unable to accept invitation.',
      ),
    );
    return false;
  }

  void clear() {
    _requestSerial++;
    emit(InvitationsState.initial);
  }
}
