import '../../../../core/context/organization_context.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/entities/member_summary.dart';

enum MembersStatus {
  initial,
  loading,
  ready,
  empty,
  refreshing,
  searching,
  failure,
  mutating,
}

class MembersState {
  const MembersState({
    this.status = MembersStatus.initial,
    this.organizationContext,
    this.members = const <MemberSummary>[],
    this.searchTerm = '',
    this.roleFilter,
    this.statusFilter,
    this.message,
    this.mutationMessage,
  });

  final MembersStatus status;
  final OrganizationContext? organizationContext;
  final List<MemberSummary> members;
  final String searchTerm;
  final OrganizationRole? roleFilter;
  final MembershipStatus? statusFilter;
  final String? message;
  final String? mutationMessage;

  String? get organizationId => organizationContext?.organizationId;

  bool get isBusy {
    return status == MembersStatus.loading ||
        status == MembersStatus.refreshing ||
        status == MembersStatus.searching ||
        status == MembersStatus.mutating;
  }

  MembersState copyWith({
    MembersStatus? status,
    OrganizationContext? organizationContext,
    List<MemberSummary>? members,
    String? searchTerm,
    OrganizationRole? roleFilter,
    MembershipStatus? statusFilter,
    String? message,
    String? mutationMessage,
    bool clearRoleFilter = false,
    bool clearStatusFilter = false,
    bool clearMessage = false,
    bool clearMutationMessage = false,
  }) {
    return MembersState(
      status: status ?? this.status,
      organizationContext: organizationContext ?? this.organizationContext,
      members: members ?? this.members,
      searchTerm: searchTerm ?? this.searchTerm,
      roleFilter: clearRoleFilter ? null : roleFilter ?? this.roleFilter,
      statusFilter: clearStatusFilter
          ? null
          : statusFilter ?? this.statusFilter,
      message: clearMessage ? null : message ?? this.message,
      mutationMessage: clearMutationMessage
          ? null
          : mutationMessage ?? this.mutationMessage,
    );
  }

  static const MembersState initial = MembersState();
}
