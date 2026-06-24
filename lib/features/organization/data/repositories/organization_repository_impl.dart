import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_config.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/organization_role.dart';
import '../../domain/entities/organization_type.dart';
import '../../domain/repositories/organization_repository.dart';
import '../datasources/organization_remote_data_source.dart';
import '../models/organization_config_model.dart';

class OrganizationRepositoryImpl implements OrganizationRepository {
  const OrganizationRepositoryImpl({required this.remoteDataSource});

  final OrganizationRemoteDataSource remoteDataSource;

  @override
  Future<List<OrganizationMembership>> getUserMemberships(String userId) async {
    final models = await remoteDataSource.getUserMemberships(userId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<Organization?> getOrganization(String organizationId) async {
    final model = await remoteDataSource.getOrganization(organizationId);
    return model?.toEntity();
  }

  @override
  Future<OrganizationConfig?> getOrganizationConfig(
    String organizationId,
  ) async {
    final model = await remoteDataSource.getOrganizationConfig(organizationId);
    return model?.toEntity();
  }

  @override
  Future<List<Organization>> getUserOrganizations(String userId) async {
    final models = await remoteDataSource.getUserOrganizations(userId);
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<OrganizationMembership> redeemInvitationCode({
    required String userId,
    required String code,
  }) async {
    final model = await remoteDataSource.redeemInvitationCode(
      userId: userId,
      code: code,
    );
    return model.toEntity();
  }

  @override
  Future<Organization> createOrganization({
    required String name,
    required OrganizationType type,
    required String createdBy,
    String? logoUrl,
    OrganizationRole ownerRole = OrganizationRole.owner,
    OrganizationConfig? config,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) async {
    final model = await remoteDataSource.createOrganization(
      name: name,
      type: type,
      createdBy: createdBy,
      logoUrl: logoUrl,
      ownerRole: ownerRole,
      config: config == null
          ? null
          : OrganizationConfigModel.fromEntity(config),
      metadata: metadata,
    );
    return model.toEntity();
  }

  @override
  Future<OrganizationMembership> switchOrganization({
    required String userId,
    required String organizationId,
  }) async {
    final model = await remoteDataSource.switchOrganization(
      userId: userId,
      organizationId: organizationId,
    );
    return model.toEntity();
  }
}
