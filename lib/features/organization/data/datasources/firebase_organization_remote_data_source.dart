import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/config/organization_defaults.dart';
import '../../../../core/constants/firestore_keys.dart';
import '../../domain/entities/organization_membership.dart';
import '../../domain/entities/organization_role.dart';
import '../../domain/entities/organization_type.dart';
import '../models/invitation_model.dart';
import '../models/organization_config_model.dart';
import '../models/organization_membership_model.dart';
import '../models/organization_model.dart';
import 'organization_remote_data_source.dart';

class FirebaseOrganizationRemoteDataSource
    implements OrganizationRemoteDataSource {
  FirebaseOrganizationRemoteDataSource({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  @override
  Future<List<OrganizationMembershipModel>> getUserMemberships(
    String userId,
  ) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collectionGroup(FirestoreCollections.members)
        .where('userId', isEqualTo: userId)
        .get();

    return snapshot.docs.map(_membershipFromDoc).toList();
  }

  @override
  Future<OrganizationModel?> getOrganization(String organizationId) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _doc(
      FirestorePaths.organization(organizationId),
    ).get();

    if (!snapshot.exists) {
      return null;
    }
    return OrganizationModel.fromJson(_dataWithId(snapshot));
  }

  @override
  Future<OrganizationConfigModel?> getOrganizationConfig(
    String organizationId,
  ) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _doc(
      FirestorePaths.organizationConfig(organizationId),
    ).get();

    if (!snapshot.exists) {
      return null;
    }
    return OrganizationConfigModel.fromJson(<String, Object?>{
      ..._dataWithId(snapshot),
      'organizationId': organizationId,
    });
  }

  @override
  Future<List<OrganizationModel>> getUserOrganizations(String userId) async {
    final List<OrganizationMembershipModel> memberships =
        await getUserMemberships(userId);
    final List<OrganizationModel?> organizations = await Future.wait(
      memberships.map(
        (OrganizationMembershipModel membership) =>
            getOrganization(membership.organizationId),
      ),
    );

    return organizations.whereType<OrganizationModel>().toList();
  }

  @override
  Future<OrganizationMembershipModel> redeemInvitationCode({
    required String userId,
    required String code,
  }) async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await _firestore
        .collectionGroup(FirestoreCollections.invitations)
        .where('code', isEqualTo: code.trim())
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      throw StateError('Invitation code not found');
    }

    final QueryDocumentSnapshot<Map<String, dynamic>> invitationDoc =
        snapshot.docs.first;
    final InvitationModel invitation = _invitationFromDoc(invitationDoc);
    if (!invitation.canRedeem) {
      throw StateError('Invitation code is not available');
    }

    final OrganizationMembershipModel membership = OrganizationMembershipModel(
      id: userId,
      userId: userId,
      organizationId: invitation.organizationId,
      role: invitation.role,
      status: MembershipStatus.active,
      joinedAt: DateTime.now(),
    );

    await _firestore.runTransaction((Transaction transaction) async {
      final DocumentSnapshot<Map<String, dynamic>> freshInvitation =
          await transaction.get(invitationDoc.reference);
      final InvitationModel freshModel = _invitationFromDoc(freshInvitation);
      if (!freshModel.canRedeem) {
        throw StateError('Invitation code is not available');
      }

      transaction.set(
        _doc(
          FirestorePaths.organizationMember(
            organizationId: freshModel.organizationId,
            userId: userId,
          ),
        ),
        membership.toJson(),
        SetOptions(merge: true),
      );
      transaction.update(invitationDoc.reference, <String, Object?>{
        'usedCount': freshModel.usedCount + 1,
      });
    });

    return membership;
  }

  @override
  Future<OrganizationModel> createOrganization({
    required String name,
    required OrganizationType type,
    required String createdBy,
    String? logoUrl,
    OrganizationRole ownerRole = OrganizationRole.owner,
    OrganizationConfigModel? config,
    Map<String, Object?> metadata = const <String, Object?>{},
  }) async {
    final DocumentReference<Map<String, dynamic>> organizationRef = _firestore
        .collection(FirestoreCollections.organizations)
        .doc();
    final String organizationId = organizationRef.id;
    final DateTime now = DateTime.now();

    final OrganizationModel organization = OrganizationModel(
      id: organizationId,
      name: name,
      type: type,
      logoUrl: logoUrl,
      createdBy: createdBy,
      createdAt: now,
      metadata: metadata,
    );
    final OrganizationConfigModel organizationConfig =
        config ??
        OrganizationConfigModel.fromEntity(
          OrganizationDefaults.configForType(type, organizationId),
        );
    final OrganizationMembershipModel ownerMembership =
        OrganizationMembershipModel(
          id: createdBy,
          userId: createdBy,
          organizationId: organizationId,
          role: ownerRole,
          status: MembershipStatus.active,
          joinedAt: now,
        );

    final WriteBatch batch = _firestore.batch();
    batch.set(
      _doc(FirestorePaths.organization(organizationId)),
      organization.toJson(),
    );
    batch.set(
      _doc(FirestorePaths.organizationConfig(organizationId)),
      organizationConfig.toJson(),
    );
    batch.set(
      _doc(
        FirestorePaths.organizationMember(
          organizationId: organizationId,
          userId: createdBy,
        ),
      ),
      ownerMembership.toJson(),
    );
    await batch.commit();

    return organization;
  }

  @override
  Future<OrganizationMembershipModel> switchOrganization({
    required String userId,
    required String organizationId,
  }) async {
    final DocumentSnapshot<Map<String, dynamic>> snapshot = await _doc(
      FirestorePaths.organizationMember(
        organizationId: organizationId,
        userId: userId,
      ),
    ).get();

    if (!snapshot.exists) {
      throw StateError('Membership not found');
    }
    final OrganizationMembershipModel membership = _membershipFromDoc(snapshot);
    if (!membership.canAccess) {
      throw StateError('Membership is not active');
    }
    return membership;
  }

  DocumentReference<Map<String, dynamic>> _doc(String path) {
    return _firestore.doc(path);
  }

  OrganizationMembershipModel _membershipFromDoc(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final String organizationId =
        _organizationIdFromSubcollectionDoc(snapshot) ??
        _readString(snapshot.data()?['organizationId']);
    return OrganizationMembershipModel.fromJson(<String, Object?>{
      ..._dataWithId(snapshot),
      'organizationId': organizationId,
    });
  }

  InvitationModel _invitationFromDoc(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final String organizationId =
        _organizationIdFromSubcollectionDoc(snapshot) ??
        _readString(snapshot.data()?['organizationId']);
    return InvitationModel.fromJson(<String, Object?>{
      ..._dataWithId(snapshot),
      'organizationId': organizationId,
    });
  }

  Map<String, Object?> _dataWithId(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return <String, Object?>{...?snapshot.data(), 'id': snapshot.id};
  }

  String? _organizationIdFromSubcollectionDoc(
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    return snapshot.reference.parent.parent?.id;
  }

  String _readString(Object? value) {
    return value is String ? value : '';
  }
}
