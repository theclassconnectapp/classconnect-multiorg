import '../../../../core/context/organization_context.dart';
import '../../../auth/domain/entities/app_user.dart';
import '../../../auth/domain/repositories/user_repository.dart';
import '../../../organization/domain/entities/organization.dart';
import '../../../organization/domain/entities/organization_config.dart';
import '../../../organization/domain/entities/organization_membership.dart';
import '../../../organization/domain/repositories/organization_repository.dart';
import '../../domain/entities/app_bootstrap.dart';
import '../../domain/repositories/bootstrap_repository.dart';

class BootstrapRepositoryImpl implements BootstrapRepository {
  const BootstrapRepositoryImpl({
    required this.userRepository,
    required this.organizationRepository,
  });

  final UserRepository userRepository;
  final OrganizationRepository organizationRepository;

  @override
  Future<AppBootstrap> loadBootstrap(String userId) async {
    final AppUser? user = await userRepository.getUser(userId);
    if (user == null) {
      throw StateError('User profile not found for $userId');
    }

    final List<OrganizationMembership> memberships =
        await organizationRepository.getUserMemberships(userId);
    final List<OrganizationContext> availableContexts =
        await _loadAvailableContexts(memberships);

    final OrganizationContext? singleContext = availableContexts.length == 1
        ? availableContexts.first
        : null;

    return AppBootstrap(
      user: user,
      activeOrganization: singleContext?.organization,
      activeMembership: singleContext?.membership,
      memberships: memberships,
      availableContexts: availableContexts,
      config: singleContext?.config,
      context: singleContext,
    );
  }

  Future<List<OrganizationContext>> _loadAvailableContexts(
    List<OrganizationMembership> memberships,
  ) async {
    final List<OrganizationMembership> activeMemberships = memberships
        .where((OrganizationMembership membership) => membership.canAccess)
        .toList(growable: false);

    final List<OrganizationContext?> contexts = await Future.wait(
      activeMemberships.map(_loadContextForMembership),
    );

    return contexts.whereType<OrganizationContext>().toList(growable: false);
  }

  Future<OrganizationContext?> _loadContextForMembership(
    OrganizationMembership membership,
  ) async {
    if (membership.organizationId.isEmpty) {
      return null;
    }

    final Organization? organization = await organizationRepository
        .getOrganization(membership.organizationId);
    if (organization == null || !organization.isActive) {
      return null;
    }

    final OrganizationConfig? config = await organizationRepository
        .getOrganizationConfig(organization.id);
    if (config == null || config.organizationId != organization.id) {
      return null;
    }

    return OrganizationContext(
      organization: organization,
      membership: membership,
      config: config,
    );
  }
}
