import '../../domain/entities/invitation.dart';
import '../../domain/entities/organization_role.dart';

class InvitationModel extends Invitation {
  const InvitationModel({
    required super.id,
    required super.organizationId,
    required super.code,
    required super.role,
    required super.createdBy,
    required super.createdAt,
    super.expiresAt,
    super.maxUses,
    super.usedCount,
    super.isActive,
  });

  factory InvitationModel.fromEntity(Invitation entity) {
    return InvitationModel(
      id: entity.id,
      organizationId: entity.organizationId,
      code: entity.code,
      role: entity.role,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
      expiresAt: entity.expiresAt,
      maxUses: entity.maxUses,
      usedCount: entity.usedCount,
      isActive: entity.isActive,
    );
  }

  factory InvitationModel.fromJson(Map<String, Object?> json) {
    return InvitationModel(
      id: _readString(json['id']),
      organizationId: _readString(json['organizationId']),
      code: _readString(json['code']),
      role: OrganizationRole.fromId(_readNullableString(json['role'])),
      createdBy: _readString(json['createdBy']),
      createdAt: _readDateTime(json['createdAt']),
      expiresAt: _readNullableDateTime(json['expiresAt']),
      maxUses: _readNullableInt(json['maxUses']),
      usedCount: _readInt(json['usedCount']),
      isActive: _readBool(json['isActive'], fallback: true),
    );
  }

  Invitation toEntity() {
    return Invitation(
      id: id,
      organizationId: organizationId,
      code: code,
      role: role,
      createdBy: createdBy,
      createdAt: createdAt,
      expiresAt: expiresAt,
      maxUses: maxUses,
      usedCount: usedCount,
      isActive: isActive,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'organizationId': organizationId,
      'code': code,
      'role': role.id,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'expiresAt': expiresAt?.toIso8601String(),
      'maxUses': maxUses,
      'usedCount': usedCount,
      'isActive': isActive,
    };
  }
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.isNotEmpty ? value : null;
}

bool _readBool(Object? value, {required bool fallback}) {
  return value is bool ? value : fallback;
}

int _readInt(Object? value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return fallback;
}

int? _readNullableInt(Object? value) {
  if (value is int) {
    return value;
  }
  if (value is num) {
    return value.toInt();
  }
  return null;
}

DateTime _readDateTime(Object? value) {
  return _readNullableDateTime(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
}

DateTime? _readNullableDateTime(Object? value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value);
  }
  if (value is int) {
    final bool looksLikeSeconds = value.abs() < 10000000000;
    return DateTime.fromMillisecondsSinceEpoch(
      looksLikeSeconds ? value * 1000 : value,
    );
  }
  return null;
}
