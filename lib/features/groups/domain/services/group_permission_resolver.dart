import '../../../../core/context/organization_context.dart';

class GroupPermissions {
  const GroupPermissions({
    required this.canViewGroups,
    required this.canCreateGroup,
    required this.canDeleteGroup,
    required this.canManageGroup,
    required this.canSendMessage,
    required this.canUploadMedia,
    required this.canManageGroupMembers,
    required this.canPinMessage,
    required this.canRestrictMessaging,
  });

  final bool canViewGroups;
  final bool canCreateGroup;
  final bool canDeleteGroup;
  final bool canManageGroup;
  final bool canSendMessage;
  final bool canUploadMedia;
  final bool canManageGroupMembers;
  final bool canPinMessage;
  final bool canRestrictMessaging;
}

class GroupPermissionResolver {
  const GroupPermissionResolver();

  GroupPermissions resolve(OrganizationContext context) {
    final bool canView =
        context.features.groupsEnabled &&
        context.membership.canAccess &&
        (context.role.isStaff ||
            context.role.isAdmin ||
            context.role.isStudent);
    final bool canManage =
        canView && (context.role.isStaff || context.role.isAdmin);

    return GroupPermissions(
      canViewGroups: canView,
      canCreateGroup: canManage,
      canDeleteGroup: canManage,
      canManageGroup: canManage,
      canSendMessage: canView,
      canUploadMedia: canView,
      canManageGroupMembers: canManage,
      canPinMessage: canManage,
      canRestrictMessaging: canManage,
    );
  }
}
