import 'organization_role.dart';

class Invitation {
  const Invitation({
    required this.id,
    required this.organizationId,
    required this.code,
    required this.role,
    required this.createdBy,
    required this.createdAt,
    this.expiresAt,
    this.maxUses,
    this.usedCount = 0,
    this.isActive = true,
  });

  final String id;
  final String organizationId;
  final String code;
  final OrganizationRole role;
  final String createdBy;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final int? maxUses;
  final int usedCount;
  final bool isActive;

  bool get isExpired {
    final DateTime? expiry = expiresAt;
    return expiry != null && !DateTime.now().isBefore(expiry);
  }

  bool get hasUsesLeft {
    final int? limit = maxUses;
    return limit == null || usedCount < limit;
  }

  bool get canRedeem => isActive && !isExpired && hasUsesLeft;

  Invitation copyWith({
    String? id,
    String? organizationId,
    String? code,
    OrganizationRole? role,
    String? createdBy,
    DateTime? createdAt,
    DateTime? expiresAt,
    int? maxUses,
    int? usedCount,
    bool? isActive,
  }) {
    return Invitation(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      code: code ?? this.code,
      role: role ?? this.role,
      createdBy: createdBy ?? this.createdBy,
      createdAt: createdAt ?? this.createdAt,
      expiresAt: expiresAt ?? this.expiresAt,
      maxUses: maxUses ?? this.maxUses,
      usedCount: usedCount ?? this.usedCount,
      isActive: isActive ?? this.isActive,
    );
  }
}
