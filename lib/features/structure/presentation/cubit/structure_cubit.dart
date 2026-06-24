import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/context/organization_context.dart';
import '../../domain/entities/structure_node.dart';
import '../../domain/repositories/structure_repository.dart';
import 'structure_state.dart';

class StructureCubit extends Cubit<StructureState> {
  StructureCubit({required StructureRepository repository})
    : _repository = repository,
      super(StructureState.initial);

  final StructureRepository _repository;

  Future<void> bindContext(OrganizationContext context) async {
    if (state.organizationId != context.organizationId) {
      emit(
        StructureState(
          status: StructureStatus.loading,
          organizationContext: context,
        ),
      );
      await loadRootNodes();
      return;
    }

    emit(state.copyWith(organizationContext: context));
    if (state.status == StructureStatus.initial) {
      await loadRootNodes();
    }
  }

  Future<void> loadRootNodes() async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;

    emit(
      state.copyWith(
        status: StructureStatus.loading,
        nodes: const <StructureNode>[],
        path: const <StructureNode>[],
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );

    final StructureResult<List<StructureNode>> result = await _repository
        .loadRootNodes(organizationId: context.organizationId);
    _emitNodeResult(result, path: const <StructureNode>[]);
  }

  Future<void> refresh() async {
    if (state.parent == null) {
      await loadRootNodes();
      return;
    }
    await openNode(state.parent!);
  }

  Future<void> openNode(StructureNode node) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;

    final List<StructureNode> path = <StructureNode>[...state.path, node];
    emit(
      state.copyWith(
        status: StructureStatus.loadingChildren,
        path: path,
        nodes: node.children,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );

    final StructureResult<List<StructureNode>> result = await _repository
        .loadChildNodes(
          organizationId: context.organizationId,
          parentId: node.id,
        );
    _emitNodeResult(result, path: path);
  }

  Future<void> goToPathIndex(int index) async {
    if (index < 0) {
      await loadRootNodes();
      return;
    }
    if (index >= state.path.length) return;

    final List<StructureNode> targetPath = state.path.take(index + 1).toList();
    final StructureNode parent = targetPath.last;
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return;

    emit(
      state.copyWith(
        status: StructureStatus.loadingChildren,
        path: targetPath,
        nodes: const <StructureNode>[],
        clearMessage: true,
      ),
    );

    final StructureResult<List<StructureNode>> result = await _repository
        .loadChildNodes(
          organizationId: context.organizationId,
          parentId: parent.id,
        );
    _emitNodeResult(result, path: targetPath);
  }

  Future<bool> createNode(StructureNodeDraft draft) async {
    emit(
      state.copyWith(
        status: StructureStatus.mutating,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    final StructureResult<StructureNode> result = await _repository.createNode(
      draft,
    );
    if (result.isSuccess) {
      await refresh();
      return true;
    }
    emit(
      state.copyWith(
        status: state.nodes.isEmpty
            ? StructureStatus.empty
            : StructureStatus.ready,
        mutationMessage: result.failure?.message ?? 'Unable to create node.',
      ),
    );
    return false;
  }

  Future<bool> updateNode({
    required String nodeId,
    required StructureNodeUpdate update,
  }) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return false;

    emit(
      state.copyWith(
        status: StructureStatus.mutating,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    final StructureResult<StructureNode> result = await _repository.updateNode(
      organizationId: context.organizationId,
      nodeId: nodeId,
      update: update,
    );
    if (result.isSuccess) {
      await refresh();
      return true;
    }
    emit(
      state.copyWith(
        status: state.nodes.isEmpty
            ? StructureStatus.empty
            : StructureStatus.ready,
        mutationMessage: result.failure?.message ?? 'Unable to update node.',
      ),
    );
    return false;
  }

  Future<bool> archiveNode(String nodeId) async {
    final OrganizationContext? context = state.organizationContext;
    if (context == null) return false;

    emit(
      state.copyWith(
        status: StructureStatus.mutating,
        clearMessage: true,
        clearMutationMessage: true,
      ),
    );
    final StructureResult<void> result = await _repository.archiveNode(
      organizationId: context.organizationId,
      nodeId: nodeId,
    );
    if (result.isSuccess) {
      await refresh();
      return true;
    }
    emit(
      state.copyWith(
        status: state.nodes.isEmpty
            ? StructureStatus.empty
            : StructureStatus.ready,
        mutationMessage: result.failure?.message ?? 'Unable to archive node.',
      ),
    );
    return false;
  }

  void clear() {
    emit(StructureState.initial);
  }

  void _emitNodeResult(
    StructureResult<List<StructureNode>> result, {
    required List<StructureNode> path,
  }) {
    if (!result.isSuccess) {
      emit(
        state.copyWith(
          status: StructureStatus.failure,
          nodes: const <StructureNode>[],
          path: path,
          message: result.failure?.message ?? 'Unable to load structure.',
        ),
      );
      return;
    }

    final List<StructureNode> nodes =
        List<StructureNode>.from(result.requireValue)
          ..sort((StructureNode a, StructureNode b) {
            final int orderComparison = a.order.compareTo(b.order);
            if (orderComparison != 0) return orderComparison;
            return a.title.toLowerCase().compareTo(b.title.toLowerCase());
          });

    emit(
      state.copyWith(
        status: nodes.isEmpty ? StructureStatus.empty : StructureStatus.ready,
        nodes: nodes,
        path: path,
        clearMessage: true,
      ),
    );
  }
}
