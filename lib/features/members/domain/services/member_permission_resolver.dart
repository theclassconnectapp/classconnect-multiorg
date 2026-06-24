import '../../../../core/context/organization_context.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../entities/member_summary.dart';

class MemberPermissions {
  const MemberPermissions({
    required this.canViewMembers,
    required this.canSearchMembers,
    required this.canInviteMembers,
    required this.canManageMembers,
    required this.canChangeMemberRole,
    required this.canSuspendMembers,
    required this.canRemoveMembers,
    required this.canViewPendingInvitations,
    required this.canRevokeInvitations,
  });

  final bool canViewMembers;
  final bool canSearchMembers;
  final bool canInviteMembers;
  final bool canManageMembers;
  final bool canChangeMemberRole;
  final bool canSuspendMembers;
  final bool canRemoveMembers;
  final bool canViewPendingInvitations;
  final bool canRevokeInvitations;

  bool canChangeRoleFor(MemberSummary member, OrganizationContext context) {
    return canChangeMemberRole &&
        member.userId != context.userId &&
        member.role != OrganizationRole.owner;
  }

  bool canSuspend(MemberSummary member, OrganizationContext context) {
    return canSuspendMembers &&
        member.userId != context.userId &&
        member.role != OrganizationRole.owner;
  }

  bool canRemove(MemberSummary member, OrganizationContext context) {
    return canRemoveMembers &&
        member.userId != context.userId &&
        member.role != OrganizationRole.owner;
  }
}

class MemberPermissionResolver {
  const MemberPermissionResolver();

  MemberPermissions resolve(OrganizationContext context) {
    final bool canView =
        context.membership.canAccess &&
        (context.role.isStaff || context.role.isAdmin);
    final bool canManage = canView && context.role.isAdmin;

    return MemberPermissions(
      canViewMembers: canView,
      canSearchMembers: canView,
      canInviteMembers: canManage,
      canManageMembers: canManage,
      canChangeMemberRole: canManage,
      canSuspendMembers: canManage,
      canRemoveMembers: canManage && context.role == OrganizationRole.owner,
      canViewPendingInvitations: canManage,
      canRevokeInvitations: canManage,
    );
  }
}
