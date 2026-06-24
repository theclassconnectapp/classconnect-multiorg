import '../../../../core/errors/failures.dart';
import '../../../../core/network/api_exception.dart';
import '../../domain/entities/structure_node.dart';
import '../../domain/repositories/structure_repository.dart';
import '../datasources/structure_remote_data_source.dart';

class StructureRepositoryImpl implements StructureRepository {
  const StructureRepositoryImpl({
    required StructureRemoteDataSource remoteDataSource,
  }) : _remoteDataSource = remoteDataSource;

  final StructureRemoteDataSource _remoteDataSource;

  @override
  Future<StructureResult<List<StructureNode>>> loadRootNodes({
    required String organizationId,
  }) async {
    try {
      final List<StructureNode> nodes = await _remoteDataSource.loadRootNodes(
        organizationId: organizationId,
      );
      return StructureResult.success(nodes);
    } on ApiException catch (error) {
      return StructureResult.failed(
        ServerFailure(error.message, code: error.statusCode),
      );
    } on FormatException catch (error) {
      return StructureResult.failed(ServerFailure(error.message));
    } catch (error) {
      return StructureResult.failed(ServerFailure(error.toString()));
    }
  }

  @override
  Future<StructureResult<List<StructureNode>>> loadChildNodes({
    required String organizationId,
    required String parentId,
  }) async {
    try {
      final List<StructureNode> nodes = await _remoteDataSource.loadChildNodes(
        organizationId: organizationId,
        parentId: parentId,
      );
      return StructureResult.success(nodes);
    } on ApiException catch (error) {
      return StructureResult.failed(
        ServerFailure(error.message, code: error.statusCode),
      );
    } on FormatException catch (error) {
      return StructureResult.failed(ServerFailure(error.message));
    } catch (error) {
      return StructureResult.failed(ServerFailure(error.toString()));
    }
  }

  @override
  Future<StructureResult<StructureNode>> loadNode({
    required String organizationId,
    required String nodeId,
  }) async {
    try {
      final StructureNode node = await _remoteDataSource.loadNode(
        organizationId: organizationId,
        nodeId: nodeId,
      );
      return StructureResult.success(node);
    } on ApiException catch (error) {
      return StructureResult.failed(
        ServerFailure(error.message, code: error.statusCode),
      );
    } on FormatException catch (error) {
      return StructureResult.failed(ServerFailure(error.message));
    } catch (error) {
      return StructureResult.failed(ServerFailure(error.toString()));
    }
  }

  @override
  Future<StructureResult<StructureNode>> createNode(StructureNodeDraft draft) {
    return Future<StructureResult<StructureNode>>.value(
      StructureResult.failed(
        const ServerFailure(
          'Creating structure nodes is unavailable until the FastAPI structure endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<StructureResult<StructureNode>> updateNode({
    required String organizationId,
    required String nodeId,
    required StructureNodeUpdate update,
  }) {
    return Future<StructureResult<StructureNode>>.value(
      StructureResult.failed(
        const ServerFailure(
          'Editing structure nodes is unavailable until the FastAPI structure endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }

  @override
  Future<StructureResult<void>> archiveNode({
    required String organizationId,
    required String nodeId,
  }) {
    return Future<StructureResult<void>>.value(
      StructureResult.failed(
        const ServerFailure(
          'Archiving structure nodes is unavailable until the FastAPI structure endpoint is implemented.',
          code: 501,
        ),
      ),
    );
  }
}
