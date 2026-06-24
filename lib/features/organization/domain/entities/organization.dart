import 'organization_type.dart';

class Organization {
  const Organization({
    required this.id,
    required this.name,
    required this.type,
    required this.createdBy,
    required this.createdAt,
    this.logoUrl,
    this.isActive = true,
    this.metadata = const <String, Object?>{},
  });

  final String id;
  final String name;
  final OrganizationType type;
  final String? logoUrl;
  final String createdBy;
  final DateTime createdAt;
  final bool isActive;
  final Map<String, Object?> metadata;

  bool get isCollege => type == OrganizationType.college;

  bool get isTuition => type == OrganizationType.tuition;

  bool get isSchool => type == OrganizationType.school;

  Organization copyWith({
    String? id,
    String? name,
    OrganizationType? type,
    String? logoUrl,
    String? createdBy,
    DateTime? createdAt,
    bool? isActive,
    Map<String, Object?>? metadata,
  }) {
    return Organization(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      logoUrl: logoUrl ?? this.logoUrl,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      metadata: metadata ?? this.metadata,
    );
  }
}
