import '../../../../core/config/organization_terminology.dart';
import '../../../../core/context/organization_context.dart';
import '../../../groups/domain/services/group_permission_resolver.dart';
import '../../../members/domain/services/member_permission_resolver.dart';
import '../../../structure/domain/services/structure_permission_resolver.dart';
import '../entities/navigation_item.dart';
import '../entities/workspace_layout.dart';
import '../entities/workspace_section.dart';

class WorkspaceNavigationResolver {
  const WorkspaceNavigationResolver();

  static const StructurePermissionResolver _structurePermissions =
      StructurePermissionResolver();
  static const MemberPermissionResolver _memberPermissions =
      MemberPermissionResolver();
  static const GroupPermissionResolver _groupPermissions =
      GroupPermissionResolver();
  static const OrganizationTerminologyResolver _terminology =
      OrganizationTerminologyResolver();

  WorkspaceLayout resolve(OrganizationContext context) {
    final List<NavigationItem> items = <NavigationItem>[
      const NavigationItem(
        id: WorkspaceNavigationIds.home,
        label: 'Home',
        iconName: 'home',
      ),
      if (_groupPermissions.resolve(context).canViewGroups)
        const NavigationItem(
          id: WorkspaceNavigationIds.groups,
          label: 'Groups',
          iconName: 'groups',
        ),
      if (context.features.announcementsEnabled)
        const NavigationItem(
          id: WorkspaceNavigationIds.announcements,
          label: 'Announcements',
          iconName: 'announcements',
        ),
      if (context.features.mediaEnabled)
        const NavigationItem(
          id: WorkspaceNavigationIds.media,
          label: 'Media',
          iconName: 'media',
        ),
      if (context.features.attendanceEnabled)
        const NavigationItem(
          id: WorkspaceNavigationIds.attendance,
          label: 'Attendance',
          iconName: 'attendance',
        ),
      if (context.features.aiEnabled)
        const NavigationItem(
          id: WorkspaceNavigationIds.ai,
          label: 'AI',
          iconName: 'ai',
        ),
      if (_memberPermissions.resolve(context).canViewMembers)
        NavigationItem(
          id: WorkspaceNavigationIds.members,
          label: _terminology.resolve(context).membersHeading,
          iconName: 'members',
        ),
      if (_structurePermissions.resolve(context).canViewStructure)
        NavigationItem(
          id: WorkspaceNavigationIds.structure,
          label: _terminology.resolve(context).structureHeading,
          iconName: 'structure',
        ),
      if (context.role.isAdmin)
        const NavigationItem(
          id: WorkspaceNavigationIds.settings,
          label: 'Settings',
          iconName: 'settings',
        ),
    ];

    return WorkspaceLayout(
      navigationItems: items,
      sections: items.map(_sectionForItem).toList(growable: false),
    );
  }

  WorkspaceSection _sectionForItem(NavigationItem item) {
    return WorkspaceSection(
      id: item.id,
      title: item.label,
      description: switch (item.id) {
        WorkspaceNavigationIds.home => 'Workspace overview',
        WorkspaceNavigationIds.groups => 'Class and collaboration spaces',
        WorkspaceNavigationIds.announcements => 'Organization updates',
        WorkspaceNavigationIds.media => 'Shared files and media',
        WorkspaceNavigationIds.attendance => 'Attendance workflows',
        WorkspaceNavigationIds.ai => 'AI assistant tools',
        WorkspaceNavigationIds.members => 'People and roles',
        WorkspaceNavigationIds.structure => 'Organization structure',
        WorkspaceNavigationIds.settings => 'Workspace administration',
        _ => item.label,
      },
      navigationItem: item,
    );
  }
}

class WorkspaceNavigationIds {
  const WorkspaceNavigationIds._();

  static const String home = 'home';
  static const String groups = 'groups';
  static const String announcements = 'announcements';
  static const String media = 'media';
  static const String attendance = 'attendance';
  static const String ai = 'ai';
  static const String members = 'members';
  static const String structure = 'structure';
  static const String settings = 'settings';
}
