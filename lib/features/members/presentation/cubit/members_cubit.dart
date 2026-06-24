import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/context/organization_context.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/entities/member_summary.dart';
import '../../domain/repositories/member_repository.dart';
import 'members_state.dart';

class MembersCubit extends Cubit<MembersState> {
  MembersCubit({required MemberRepository repository})
    : _repository = repository,
      super(MembersState.initial);

  final MemberRepository _repository;
  int _requestSerial = 0;
  bool _mutationInProgress = false;

  Future<void> bindContext(OrganizationContext context) async {
    if (state.organizationId != context.organizationId) {
      _requestSerial++;
      emit(
        MembersState(
          status: MembersStatus.loading,
          organizationContext: context,
        ),
      );
      await loadMembers();
      return;
    }

    emit(state.copyWith(organizationContext: context));
    if (state.status == MembersStatus.initial) {
      await loadMembers();
    }
  }

  Future<void> loadMembers() async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(
      state.copyWith(
        status: MembersStatus.loading,
        members: const <MemberSummary>[],
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    await _loadWithRequest(context: context, requestId: requestId);
  }

  Future<void> refresh() async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(state.copyWith(status: MembersStatus.refreshing, clearMessage: true));
    await _loadWithRequest(context: context, requestId: requestId);
  }

  Future<void> search(String value) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(
      state.copyWith(
        status: MembersStatus.searching,
        searchTerm: value,
        clearMessage: true,
      ),
    );
    await _loadWithRequest(context: context, requestId: requestId);
  }

  Future<void> filterByRole(OrganizationRole? role) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(
      state.copyWith(
        status: MembersStatus.searching,
        roleFilter: role,
        clearRoleFilter: role == null,
        clearMessage: true,
      ),
    );
    await _loadWithRequest(context: context, requestId: requestId);
  }

  Future<void> filterByStatus(MembershipStatus? status) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;
    final int requestId = ++_requestSerial;
    emit(
      state.copyWith(
        status: MembersStatus.searching,
        statusFilter: status,
        clearStatusFilter: status == null,
        clearMessage: true,
      ),
    );
    await _loadWithRequest(context: context, requestId: requestId);
  }

  Future<bool> updateRole(MemberSummary member, OrganizationRole role) {
    return _mutate(
      (OrganizationContext context) => _repository.updateMemberRole(
        organizationId: context.organizationId,
        membershipId: member.membershipId,
        role: role,
      ),
      fallback: 'Unable to change member role.',
    );
  }

  Future<bool> suspend(MemberSummary member) {
    return _mutate(
      (OrganizationContext context) => _repository.suspendMembership(
        organizationId: context.organizationId,
        membershipId: member.membershipId,
      ),
      fallback: 'Unable to suspend member.',
    );
  }

  Future<bool> reactivate(MemberSummary member) {
    return _mutate(
      (OrganizationContext context) => _repository.reactivateMembership(
        organizationId: context.organizationId,
        membershipId: member.membershipId,
      ),
      fallback: 'Unable to reactivate member.',
    );
  }

  Future<bool> remove(MemberSummary member) async {
    if (_mutationInProgress) return false;
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return false;
    _mutationInProgress = true;
    emit(
      state.copyWith(
        status: MembersStatus.mutating,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    final MemberResult<void> result = await _repository.removeMembership(
      organizationId: context.organizationId,
      membershipId: member.membershipId,
    );
    _mutationInProgress = false;
    if (result.isSuccess) {
      await refresh();
      return true;
    }
    emit(
      state.copyWith(
        status: state.members.isEmpty
            ? MembersStatus.empty
            : MembersStatus.ready,
        mutationMessage: result.failure?.message ?? 'Unable to remove member.',
      ),
    );
    return false;
  }

  void clear() {
    _requestSerial++;
    emit(MembersState.initial);
  }

  Future<void> _loadWithRequest({
    required OrganizationContext context,
    required int requestId,
  }) async {
    final MemberResult<List<MemberSummary>> result = await _repository
        .loadOrganizationMembers(
          organizationId: context.organizationId,
          query: MemberQuery(
            searchTerm: state.searchTerm,
            role: state.roleFilter,
            status: state.statusFilter,
          ),
        );
    if (requestId != _requestSerial ||
        state.organizationId != context.organizationId) {
      return;
    }
    if (!result.isSuccess) {
      emit(
        state.copyWith(
          status: MembersStatus.failure,
          members: const <MemberSummary>[],
          message: result.failure?.message ?? 'Unable to load members.',
        ),
      );
      return;
    }

    final List<MemberSummary> members =
        List<MemberSummary>.from(result.requireValue)
          ..sort((MemberSummary a, MemberSummary b) {
            return a.displayName.toLowerCase().compareTo(
              b.displayName.toLowerCase(),
            );
          });
    emit(
      state.copyWith(
        status: members.isEmpty ? MembersStatus.empty : MembersStatus.ready,
        members: members,
        clearMessage: true,
      ),
    );
  }

  Future<bool> _mutate(
    Future<MemberResult<MemberSummary>> Function(OrganizationContext context)
    operation, {
    required String fallback,
  }) async {
    if (_mutationInProgress) return false;
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return false;
    _mutationInProgress = true;
    emit(
      state.copyWith(
        status: MembersStatus.mutating,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    final MemberResult<MemberSummary> result = await operation(context);
    _mutationInProgress = false;
    if (result.isSuccess) {
      await refresh();
      return true;
    }
    emit(
      state.copyWith(
        status: state.members.isEmpty
            ? MembersStatus.empty
            : MembersStatus.ready,
        mutationMessage: result.failure?.message ?? fallback,
      ),
    );
    return false;
  }
}
