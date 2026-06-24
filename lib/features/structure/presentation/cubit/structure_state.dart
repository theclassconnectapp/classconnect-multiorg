import '../../../../core/context/organization_context.dart';
import '../../domain/entities/structure_node.dart';

enum StructureStatus {
  initial,
  loading,
  ready,
  empty,
  failure,
  loadingChildren,
  mutating,
}

class StructureState {
  const StructureState({
    this.status = StructureStatus.initial,
    this.organizationContext,
    this.nodes = const <StructureNode>[],
    this.path = const <StructureNode>[],
    this.message,
    this.mutationMessage,
  });

  final StructureStatus status;
  final OrganizationContext? organizationContext;
  final List<StructureNode> nodes;
  final List<StructureNode> path;
  final String? message;
  final String? mutationMessage;

  StructureNode? get parent => path.isEmpty ? null : path.last;

  String? get organizationId => organizationContext?.organizationId;

  bool get isBusy {
    return status == StructureStatus.loading ||
        status == StructureStatus.loadingChildren ||
        status == StructureStatus.mutating;
  }

  StructureState copyWith({
    StructureStatus? status,
    OrganizationContext? organizationContext,
    List<StructureNode>? nodes,
    List<StructureNode>? path,
    String? message,
    String? mutationMessage,
    bool clearMessage = false,
    bool clearMutationMessage = false,
  }) {
    return StructureState(
      status: status ?? this.status,
      organizationContext: organizationContext ?? this.organizationContext,
      nodes: nodes ?? this.nodes,
      path: path ?? this.path,
      message: clearMessage ? null : message ?? this.message,
      mutationMessage: clearMutationMessage
          ? null
          : mutationMessage ?? this.mutationMessage,
    );
  }

  static const StructureState initial = StructureState();
}
