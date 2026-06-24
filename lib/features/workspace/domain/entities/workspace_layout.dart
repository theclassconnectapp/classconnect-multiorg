import 'navigation_item.dart';
import 'workspace_section.dart';

class WorkspaceLayout {
  const WorkspaceLayout({
    required this.navigationItems,
    required this.sections,
  });

  final List<NavigationItem> navigationItems;
  final List<WorkspaceSection> sections;
}
