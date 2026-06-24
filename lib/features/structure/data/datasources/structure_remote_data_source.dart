import '../../../../core/network/api_client.dart';
import '../models/structure_node_model.dart';

abstract class StructureRemoteDataSource {
  Future<List<StructureNodeModel>> loadRootNodes({
    required String organizationId,
  });

  Future<List<StructureNodeModel>> loadChildNodes({
    required String organizationId,
    required String parentId,
  });

  Future<StructureNodeModel> loadNode({
    required String organizationId,
    required String nodeId,
  });
}

class ApiStructureRemoteDataSource implements StructureRemoteDataSource {
  const ApiStructureRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<StructureNodeModel>> loadRootNodes({
    required String organizationId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/structure/nodes',
    );
    return _readNodeList(response);
  }

  @override
  Future<List<StructureNodeModel>> loadChildNodes({
    required String organizationId,
    required String parentId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/structure/nodes?parentId=$parentId',
    );
    return _readNodeList(response);
  }

  @override
  Future<StructureNodeModel> loadNode({
    required String organizationId,
    required String nodeId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/structure/nodes/$nodeId',
    );
    if (response is Map<String, Object?>) {
      final Object? node = response['node'];
      if (node is Map<String, Object?>) {
        return StructureNodeModel.fromJson(node);
      }
      return StructureNodeModel.fromJson(response);
    }
    throw const FormatException('Backend returned an invalid structure node.');
  }

  List<StructureNodeModel> _readNodeList(Object? response) {
    final Object? rawNodes = response is Map<String, Object?>
        ? response['nodes']
        : response;
    if (rawNodes is! List) {
      throw const FormatException('Backend returned an invalid node list.');
    }

    return rawNodes
        .whereType<Map>()
        .map((Map item) {
          return StructureNodeModel.fromJson(
            item.map(
              (Object? key, Object? value) => MapEntry(key.toString(), value),
            ),
          );
        })
        .toList(growable: false);
  }
}
