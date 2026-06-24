import 'navigation_item.dart';
import 'workspace_action.dart';

class WorkspaceSection {
  const WorkspaceSection({
    required this.id,
    required this.title,
    required this.description,
    required this.navigationItem,
    this.actions = const <WorkspaceAction>[],
  });

  final String id;
  final String title;
  final String description;
  final NavigationItem navigationItem;
  final List<WorkspaceAction> actions;
}
