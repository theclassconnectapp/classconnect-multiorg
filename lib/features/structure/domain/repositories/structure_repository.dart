import '../../../../core/errors/failures.dart';
import '../entities/structure_node.dart';

class StructureNodeDraft {
  const StructureNodeDraft({
    required this.organizationId,
    required this.type,
    required this.name,
    this.parentId,
    this.displayName,
    this.description,
    this.order = 0,
    this.metadata = const <String, Object?>{},
  });

  final String organizationId;
  final String? parentId;
  final StructureNodeType type;
  final String name;
  final String? displayName;
  final String? description;
  final int order;
  final Map<String, Object?> metadata;
}

class StructureNodeUpdate {
  const StructureNodeUpdate({
    this.name,
    this.displayName,
    this.description,
    this.order,
    this.isActive,
    this.metadata,
  });

  final String? name;
  final String? displayName;
  final String? description;
  final int? order;
  final bool? isActive;
  final Map<String, Object?>? metadata;
}

class StructureResult<T> {
  const StructureResult._({this.value, this.failure});

  final T? value;
  final Failure? failure;

  bool get isSuccess => failure == null;

  T get requireValue => value as T;

  static StructureResult<T> success<T>(T value) {
    return StructureResult<T>._(value: value);
  }

  static StructureResult<T> failed<T>(Failure failure) {
    return StructureResult<T>._(failure: failure);
  }
}

abstract class StructureRepository {
  Future<StructureResult<List<StructureNode>>> loadRootNodes({
    required String organizationId,
  });

  Future<StructureResult<List<StructureNode>>> loadChildNodes({
    required String organizationId,
    required String parentId,
  });

  Future<StructureResult<StructureNode>> loadNode({
    required String organizationId,
    required String nodeId,
  });

  Future<StructureResult<StructureNode>> createNode(StructureNodeDraft draft);

  Future<StructureResult<StructureNode>> updateNode({
    required String organizationId,
    required String nodeId,
    required StructureNodeUpdate update,
  });

  Future<StructureResult<void>> archiveNode({
    required String organizationId,
    required String nodeId,
  });
}
