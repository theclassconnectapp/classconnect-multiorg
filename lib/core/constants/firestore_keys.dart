class FirestoreCollections {
  FirestoreCollections._();

  // Legacy collections used by the current college-first app flow.
  static const String colleges = 'colleges';
  static const String users = 'users';
  static const String groups = 'groups';
  static const String members = 'members';
  static const String messages = 'messages';
  static const String files = 'files';
  static const String states = 'states';

  // MultiOrg collections. These are additive and do not replace legacy keys.
  static const String organizations = 'organizations';
  static const String structure = 'structure';
  static const String media = 'media';
  static const String ai = 'ai';
  static const String invitations = 'invitations';
  static const String config = 'config';
}

class FirestorePaths {
  FirestorePaths._();

  static String organization(String organizationId) {
    return '${FirestoreCollections.organizations}/${_id(organizationId)}';
  }

  static String organizationConfig(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.config}/main';
  }

  static String organizationMembers(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.members}';
  }

  static String organizationMember({
    required String organizationId,
    required String userId,
  }) {
    return '${organizationMembers(organizationId)}/${_id(userId)}';
  }

  static String organizationGroups(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.groups}';
  }

  static String organizationGroup({
    required String organizationId,
    required String groupId,
  }) {
    return '${organizationGroups(organizationId)}/${_id(groupId)}';
  }

  static String organizationStructure(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.structure}';
  }

  static String organizationStructureNode({
    required String organizationId,
    required String nodeId,
  }) {
    return '${organizationStructure(organizationId)}/${_id(nodeId)}';
  }

  static String organizationMedia(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.media}';
  }

  static String organizationMediaItem({
    required String organizationId,
    required String mediaId,
  }) {
    return '${organizationMedia(organizationId)}/${_id(mediaId)}';
  }

  static String organizationAi(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.ai}';
  }

  static String organizationAiItem({
    required String organizationId,
    required String itemId,
  }) {
    return '${organizationAi(organizationId)}/${_id(itemId)}';
  }

  static String organizationInvitations(String organizationId) {
    return '${organization(organizationId)}/${FirestoreCollections.invitations}';
  }

  static String organizationInvitation({
    required String organizationId,
    required String invitationId,
  }) {
    return '${organizationInvitations(organizationId)}/${_id(invitationId)}';
  }

  static String user(String userId) {
    return '${FirestoreCollections.users}/${_id(userId)}';
  }

  static String userOrganizations(String userId) {
    return '${user(userId)}/${FirestoreCollections.organizations}';
  }

  static String userOrganization({
    required String userId,
    required String organizationId,
  }) {
    return '${userOrganizations(userId)}/${_id(organizationId)}';
  }

  static String _id(String value) {
    final String trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, 'value', 'Firestore path id is empty');
    }
    return trimmed;
  }
}
