class StructureNodeType {
  const StructureNodeType(this.id);

  final String id;

  static const StructureNodeType department = StructureNodeType('department');
  static const StructureNodeType level = StructureNodeType('level');
  static const StructureNodeType group = StructureNodeType('group');
  static const StructureNodeType channel = StructureNodeType('channel');
  static const StructureNodeType custom = StructureNodeType('custom');

  factory StructureNodeType.fromId(String? id) {
    final String normalized = id?.trim().toLowerCase() ?? '';
    return switch (normalized) {
      'department' => department,
      'level' || 'semester' || 'grade' || 'course' => level,
      'group' || 'division' || 'batch' || 'team' => group,
      'channel' => channel,
      _ => normalized.isEmpty ? custom : StructureNodeType(normalized),
    };
  }

  bool get isRootLevel => id == department.id;

  bool get isLevel => id == level.id;

  bool get isGroup => id == group.id;

  bool get isCustom => id == custom.id;

  @override
  bool operator ==(Object other) {
    return other is StructureNodeType && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => id;
}

class StructureNode {
  const StructureNode({
    required this.id,
    required this.organizationId,
    required this.type,
    required this.name,
    this.parentId,
    this.displayName,
    this.description,
    this.order = 0,
    this.isActive = true,
    this.childCount,
    this.memberCount,
    this.groupCount,
    this.metadata = const <String, Object?>{},
    this.children = const <StructureNode>[],
  });

  final String id;
  final String organizationId;
  final String? parentId;
  final StructureNodeType type;
  final String name;
  final String? displayName;
  final String? description;
  final int order;
  final bool isActive;
  final int? childCount;
  final int? memberCount;
  final int? groupCount;
  final Map<String, Object?> metadata;
  final List<StructureNode> children;

  String get title => displayName?.trim().isNotEmpty == true
      ? displayName!.trim()
      : name.trim();

  bool get hasKnownChildren => childCount != null && childCount! > 0;

  StructureNode copyWith({
    String? id,
    String? organizationId,
    String? parentId,
    StructureNodeType? type,
    String? name,
    String? displayName,
    String? description,
    int? order,
    bool? isActive,
    int? childCount,
    int? memberCount,
    int? groupCount,
    Map<String, Object?>? metadata,
    List<StructureNode>? children,
  }) {
    return StructureNode(
      id: id ?? this.id,
      organizationId: organizationId ?? this.organizationId,
      parentId: parentId ?? this.parentId,
      type: type ?? this.type,
      name: name ?? this.name,
      displayName: displayName ?? this.displayName,
      description: description ?? this.description,
      order: order ?? this.order,
      isActive: isActive ?? this.isActive,
      childCount: childCount ?? this.childCount,
      memberCount: memberCount ?? this.memberCount,
      groupCount: groupCount ?? this.groupCount,
      metadata: metadata ?? this.metadata,
      children: children ?? this.children,
    );
  }
}
