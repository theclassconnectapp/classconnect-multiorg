import '../../domain/entities/structure_node.dart';

class StructureNodeModel extends StructureNode {
  const StructureNodeModel({
    required super.id,
    required super.organizationId,
    required super.type,
    required super.name,
    super.parentId,
    super.displayName,
    super.description,
    super.order,
    super.isActive,
    super.childCount,
    super.memberCount,
    super.groupCount,
    super.metadata,
    super.children,
  });

  factory StructureNodeModel.fromEntity(StructureNode node) {
    return StructureNodeModel(
      id: node.id,
      organizationId: node.organizationId,
      parentId: node.parentId,
      type: node.type,
      name: node.name,
      displayName: node.displayName,
      description: node.description,
      order: node.order,
      isActive: node.isActive,
      childCount: node.childCount,
      memberCount: node.memberCount,
      groupCount: node.groupCount,
      metadata: node.metadata,
      children: node.children,
    );
  }

  factory StructureNodeModel.fromJson(Map<String, Object?> json) {
    return StructureNodeModel(
      id: _readString(json['id']),
      organizationId: _readString(json['organizationId']),
      parentId: _readNullableString(json['parentId']),
      type: StructureNodeType.fromId(_readNullableString(json['type'])),
      name: _readString(json['name']),
      displayName: _readNullableString(json['displayName']),
      description: _readNullableString(json['description']),
      order: _readInt(json['order']),
      isActive: _readBool(json['isActive'], fallback: true),
      childCount: _readNullableInt(json['childCount']),
      memberCount: _readNullableInt(json['memberCount']),
      groupCount: _readNullableInt(json['groupCount']),
      metadata: _readMap(json['metadata']),
      children: _readChildren(json['children']),
    );
  }

  StructureNode toEntity() {
    return StructureNode(
      id: id,
      organizationId: organizationId,
      parentId: parentId,
      type: type,
      name: name,
      displayName: displayName,
      description: description,
      order: order,
      isActive: isActive,
      childCount: childCount,
      memberCount: memberCount,
      groupCount: groupCount,
      metadata: metadata,
      children: children,
    );
  }

  Map<String, Object?> toJson() {
    return <String, Object?>{
      'id': id,
      'organizationId': organizationId,
      'parentId': parentId,
      'type': type.id,
      'name': name,
      'displayName': displayName,
      'description': description,
      'order': order,
      'isActive': isActive,
      'childCount': childCount,
      'memberCount': memberCount,
      'groupCount': groupCount,
      'metadata': metadata,
      'children': children
          .map(
            (StructureNode child) =>
                StructureNodeModel.fromEntity(child).toJson(),
          )
          .toList(growable: false),
    };
  }
}

String _readString(Object? value, {String fallback = ''}) {
  return value is String ? value : fallback;
}

String? _readNullableString(Object? value) {
  return value is String && value.trim().isNotEmpty ? value.trim() : null;
}

int _readInt(Object? value, {int fallback = 0}) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return fallback;
}

int? _readNullableInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return null;
}

bool _readBool(Object? value, {required bool fallback}) {
  return value is bool ? value : fallback;
}

Map<String, Object?> _readMap(Object? value) {
  if (value is! Map) return const <String, Object?>{};
  return value.map(
    (Object? key, Object? value) => MapEntry(key.toString(), value),
  );
}

List<StructureNode> _readChildren(Object? value) {
  if (value is! List) return const <StructureNode>[];
  return value
      .whereType<Map>()
      .map((Map item) {
        return StructureNodeModel.fromJson(
          item.map(
            (Object? key, Object? value) => MapEntry(key.toString(), value),
          ),
        ).toEntity();
      })
      .toList(growable: false);
}
