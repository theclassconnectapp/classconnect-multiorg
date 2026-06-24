import '../entities/organization.dart';
import '../entities/organization_config.dart';
import '../entities/organization_membership.dart';
import '../entities/organization_role.dart';
import '../entities/organization_type.dart';

abstract class OrganizationRepository {
  Future<List<OrganizationMembership>> getUserMemberships(String userId);

  Future<Organization?> getOrganization(String organizationId);

  Future<OrganizationConfig?> getOrganizationConfig(String organizationId);

  Future<List<Organization>> getUserOrganizations(String userId);

  Future<OrganizationMembership> redeemInvitationCode({
    required String userId,
    required String code,
  });

  Future<Organization> createOrganization({
    required String name,
    required OrganizationType type,
    required String createdBy,
    String? logoUrl,
    OrganizationRole ownerRole = OrganizationRole.owner,
    OrganizationConfig? config,
    Map<String, Object?> metadata = const <String, Object?>{},
  });

  Future<OrganizationMembership> switchOrganization({
    required String userId,
    required String organizationId,
  });
}
