import '../../../../core/network/api_client.dart';
import '../../../organization/data/models/invitation_model.dart';
import '../../../organization/data/models/organization_membership_model.dart';
import '../../../organization/domain/entities/organization_role.dart';
import '../../domain/repositories/member_repository.dart';
import '../models/member_summary_model.dart';

abstract class MemberRemoteDataSource {
  Future<List<MemberSummaryModel>> loadOrganizationMembers({
    required String organizationId,
    MemberQuery query = const MemberQuery(),
  });

  Future<MemberSummaryModel> loadMember({
    required String organizationId,
    required String membershipId,
  });

  Future<OrganizationMembershipModel> loadCurrentUserMembership({
    required String organizationId,
    required String userId,
  });
}

abstract class InvitationRemoteDataSource {
  Future<InvitationValidation> validateInvitationCode({required String code});

  Future<OrganizationMembershipModel> acceptInvitation({
    required String userId,
    required String code,
  });

  Future<List<InvitationModel>> loadPendingInvitations({
    required String organizationId,
  });
}

class ApiMemberRemoteDataSource implements MemberRemoteDataSource {
  const ApiMemberRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<MemberSummaryModel>> loadOrganizationMembers({
    required String organizationId,
    MemberQuery query = const MemberQuery(),
  }) async {
    final List<String> queryParts = <String>[
      if (query.searchTerm?.trim().isNotEmpty == true)
        'search=${Uri.encodeQueryComponent(query.searchTerm!.trim())}',
      if (query.role != null) 'role=${query.role!.id}',
      if (query.status != null) 'status=${query.status!.id}',
    ];
    final String suffix = queryParts.isEmpty ? '' : '?${queryParts.join('&')}';
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/members$suffix',
    );
    final Object? rawMembers = response is Map<String, Object?>
        ? response['members']
        : response;
    if (rawMembers is! List) {
      throw const FormatException('Backend returned an invalid members list.');
    }
    return rawMembers
        .whereType<Map>()
        .map((Map item) => MemberSummaryModel.fromJson(_stringKeyMap(item)))
        .toList(growable: false);
  }

  @override
  Future<MemberSummaryModel> loadMember({
    required String organizationId,
    required String membershipId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/members/$membershipId',
    );
    final Object? rawMember = response is Map<String, Object?>
        ? response['member'] ?? response
        : response;
    if (rawMember is! Map) {
      throw const FormatException('Backend returned an invalid member.');
    }
    return MemberSummaryModel.fromJson(_stringKeyMap(rawMember));
  }

  @override
  Future<OrganizationMembershipModel> loadCurrentUserMembership({
    required String organizationId,
    required String userId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/members/current',
    );
    final Object? rawMembership = response is Map<String, Object?>
        ? response['membership'] ?? response
        : response;
    if (rawMembership is! Map) {
      throw const FormatException('Backend returned an invalid membership.');
    }
    return OrganizationMembershipModel.fromJson(_stringKeyMap(rawMembership));
  }
}

class ApiInvitationRemoteDataSource implements InvitationRemoteDataSource {
  const ApiInvitationRemoteDataSource({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<InvitationValidation> validateInvitationCode({
    required String code,
  }) async {
    final Object? response = await _apiClient.post(
      '/invitations/validate',
      body: <String, Object?>{'code': code.trim()},
    );
    if (response is! Map<String, Object?>) {
      throw const FormatException('Backend returned an invalid invitation.');
    }
    return InvitationValidation(
      organizationId: _readString(response['organizationId']),
      organizationName: _readString(
        response['organizationName'],
        fallback: 'Organization',
      ),
      role: OrganizationRole.fromId(_readNullableString(response['role'])),
      canRedeem: _readBool(response['canRedeem'], fallback: false),
      expiresAt: _readNullableDateTime(response['expiresAt']),
      message: _readNullableString(response['message']),
    );
  }

  @override
  Future<OrganizationMembershipModel> acceptInvitation({
    required String userId,
    required String code,
  }) async {
    final Object? response = await _apiClient.post(
      '/invitations/accept',
      body: <String, Object?>{'userId': userId, 'code': code.trim()},
    );
    final Object? rawMembership = response is Map<String, Object?>
        ? response['membership'] ?? response
        : response;
    if (rawMembership is! Map) {
      throw const FormatException('Backend returned an invalid membership.');
    }
    return OrganizationMembershipModel.fromJson(_stringKeyMap(rawMembership));
  }

  @override
  Future<List<InvitationModel>> loadPendingInvitations({
    required String organizationId,
  }) async {
    final Object? response = await _apiClient.get(
      '/organizations/$organizationId/invitations',
    );
    final Object? rawInvitations = response is Map<String, Object?>
        ? response['invitations']
        : response;
    if (rawInvitations is! List) {
      throw const FormatException(
        'Backend returned an invalid invitations list.',
      );
    }
    return rawInvitations
        .whereType<Map>()
        .map((Map item) => InvitationModel.fromJson(_stringKeyMap(item)))
        .toList(growable: false);
  }
}

Map<String, Object?> _stringKeyMap(Map value) {
  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String && value.trim().isNotEmpty ? value.trim() : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

bool _readBool(Object? value, {required bool fallback}) {
  return value is bool ? value : fallback;
}

DateTime? _readNullableDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  if (value is int) {
    final bool seconds = value.abs() < 10000000000;
    return DateTime.fromMillisecondsSinceEpoch(seconds ? value * 1000 : value);
  }
  return null;
}
