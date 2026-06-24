import '../../../../core/context/organization_context.dart';

class StructurePermissions {
  const StructurePermissions({
    required this.canViewStructure,
    required this.canManageStructure,
    required this.canCreateStructureNode,
    required this.canEditStructureNode,
    required this.canArchiveStructureNode,
  });

  final bool canViewStructure;
  final bool canManageStructure;
  final bool canCreateStructureNode;
  final bool canEditStructureNode;
  final bool canArchiveStructureNode;
}

class StructurePermissionResolver {
  const StructurePermissionResolver();

  StructurePermissions resolve(OrganizationContext context) {
    final bool canView =
        context.features.structureEnabled &&
        context.membership.canAccess &&
        (context.role.isStaff || context.role.isAdmin);
    final bool canManage = canView && context.role.isAdmin;

    return StructurePermissions(
      canViewStructure: canView,
      canManageStructure: canManage,
      canCreateStructureNode: canManage,
      canEditStructureNode: canManage,
      canArchiveStructureNode: canManage,
    );
  }
}
