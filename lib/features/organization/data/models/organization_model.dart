import '../../domain/entities/organization.dart';
import '../../domain/entities/organization_type.dart';

class OrganizationModel extends Organization {
  const OrganizationModel({
    required super.id,
    required super.name,
    required super.type,
    required super.createdBy,
    required super.createdAt,
    super.logoUrl,
    super.isActive,
    super.metadata,
  });

  factory OrganizationModel.fromEntity(Organization entity) {
    return OrganizationModel(
      id: entity.id,
      name: entity.name,
      type: entity.type,
      logoUrl: entity.logoUrl,
      createdBy: entity.createdBy,
      createdAt: entity.createdAt,
      isActive: entity.isActive,
      metadata: entity.metadata,
    );
  }

  factory OrganizationModel.fromJson(Map<String, Object?> json) {
    return OrganizationModel(
      id: _readString(json['id']),
      name: _readString(json['name']),
      type: OrganizationType.fromId(_readNullableString(json['type'])),
      logoUrl: _readNullableString(json['logoUrl']),
      createdBy: _readString(json['createdBy']),
      createdAt: _readDateTime(json['createdAt']),
      isActive: _readBool(json['isActive'], fallback: true),
      metadata: _readMap(json['metadata']),
    );
  }

  Organization toEntity() {
    return Organization(
      id: id,
      name: name,
      type: type,
      logoUrl: logoUrl,
      createdBy: createdBy,
      createdAt: createdAt,
      isActive: isActive,
      metadata: metadata,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'name': name,
      'type': type.id,
      'logoUrl': logoUrl,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'isActive': isActive,
      'metadata': metadata,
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

DateTime _readDateTime(Object? value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String) {
    return DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0);
  }
  if (value is int) {
    final bool looksLikeSeconds = value.abs() < 10000000000;
    return DateTime.fromMillisecondsSinceEpoch(
      looksLikeSeconds ? value * 1000 : value,
    );
  }
  return DateTime.fromMillisecondsSinceEpoch(0);
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) {
    return const <String, Object?>{};
  }

  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}
