import '../../domain/entities/organization_role.dart';
import '../../domain/entities/organization_type.dart';
import '../models/organization_config_model.dart';
import '../models/organization_membership_model.dart';
import '../models/organization_model.dart';

abstract class OrganizationRemoteDataSource {
  Future<List<OrganizationMembershipModel>> getUserMemberships(String userId);

  Future<OrganizationModel?> getOrganization(String organizationId);

  Future<OrganizationConfigModel?> getOrganizationConfig(String organizationId);

  Future<List<OrganizationModel>> getUserOrganizations(String userId);

  Future<OrganizationMembershipModel> redeemInvitationCode({
    required String userId,
    required String code,
  });

  Future<OrganizationModel> createOrganization({
    required String name,
    required OrganizationType type,
    required String createdBy,
    String? logoUrl,
    OrganizationRole ownerRole = OrganizationRole.owner,
    OrganizationConfigModel? config,
    Map<String, Object?> metadata = const <String, Object?>{},
  });

  Future<OrganizationMembershipModel> switchOrganization({
    required String userId,
    required String organizationId,
  });
}
