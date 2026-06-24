import '../../features/organization/domain/entities/organization_type.dart';
import '../../features/structure/domain/entities/structure_node.dart';
import '../context/organization_context.dart';
import 'organization_defaults.dart';
import 'terminology.dart';

class OrganizationTerminology {
  const OrganizationTerminology({
    required this.organization,
    required this.member,
    required this.learner,
    required this.instructor,
    required this.administrator,
    required this.department,
    required this.level,
    required this.group,
    required this.structureHeading,
    required this.membersHeading,
  });

  final String organization;
  final String member;
  final String learner;
  final String instructor;
  final String administrator;
  final String department;
  final String level;
  final String group;
  final String structureHeading;
  final String membersHeading;

  String labelForNodeType(StructureNodeType type) {
    if (type == StructureNodeType.department) return department;
    if (type == StructureNodeType.level) return level;
    if (type == StructureNodeType.group) return group;
    if (type == StructureNodeType.channel) return group;
    return _titleCase(type.id);
  }

  String childLabelForParent(StructureNode? parent) {
    if (parent == null) return department;
    if (parent.type == StructureNodeType.department) return level;
    if (parent.type == StructureNodeType.level) return group;
    return group;
  }

  StructureNodeType childTypeForParent(StructureNode? parent) {
    if (parent == null) return StructureNodeType.department;
    if (parent.type == StructureNodeType.department) {
      return StructureNodeType.level;
    }
    if (parent.type == StructureNodeType.level) return StructureNodeType.group;
    return StructureNodeType.group;
  }

  static String _titleCase(String value) {
    final String normalized = value.replaceAll('_', ' ').replaceAll('-', ' ');
    if (normalized.isEmpty) return 'Item';
    return normalized
        .split(' ')
        .where((String part) => part.isNotEmpty)
        .map((String part) {
          return part[0].toUpperCase() + part.substring(1).toLowerCase();
        })
        .join(' ');
  }
}

class OrganizationTerminologyResolver {
  const OrganizationTerminologyResolver();

  OrganizationTerminology resolve(OrganizationContext context) {
    final Terminology defaults = OrganizationDefaults.terminologyForType(
      context.organization.type,
    );
    final Terminology custom = context.config.terminology;
    final _DefaultLabels labels = _defaultsForType(context.organization.type);

    return OrganizationTerminology(
      organization: _pick(
        custom.organizationLabel,
        defaults.organizationLabel,
        labels.organization,
        genericValue: Terminology.generic.organizationLabel,
      ),
      member: _pick(
        custom.memberLabel,
        defaults.memberLabel,
        labels.member,
        genericValue: Terminology.generic.memberLabel,
      ),
      learner: _pick(
        custom.memberLabel,
        defaults.memberLabel,
        labels.learner,
        genericValue: Terminology.generic.memberLabel,
      ),
      instructor: _pick(
        custom.teacherLabel,
        defaults.teacherLabel,
        labels.instructor,
        genericValue: Terminology.generic.teacherLabel,
      ),
      administrator: _pick(
        custom.adminLabel,
        defaults.adminLabel,
        labels.administrator,
        genericValue: Terminology.generic.adminLabel,
      ),
      department: _pick(
        custom.departmentLabel,
        defaults.departmentLabel,
        labels.department,
        genericValue: Terminology.generic.departmentLabel,
      ),
      level: _levelLabel(custom, defaults, labels),
      group: _groupLabel(custom, defaults, labels),
      structureHeading: _pick(
        custom.structureLabel,
        defaults.structureLabel,
        labels.structureHeading,
        genericValue: Terminology.generic.structureLabel,
      ),
      membersHeading:
          '${_pick(custom.memberLabel, defaults.memberLabel, labels.member, genericValue: Terminology.generic.memberLabel)}s',
    );
  }

  String _levelLabel(
    Terminology custom,
    Terminology defaults,
    _DefaultLabels labels,
  ) {
    final String customBatch = custom.batchLabel.trim();
    if (customBatch.isNotEmpty &&
        customBatch != Terminology.generic.batchLabel) {
      return customBatch;
    }
    return _pick(
      defaults.batchLabel,
      Terminology.generic.batchLabel,
      labels.level,
    );
  }

  String _groupLabel(
    Terminology custom,
    Terminology defaults,
    _DefaultLabels labels,
  ) {
    final String customGroup = custom.groupLabel.trim();
    if (customGroup.isNotEmpty &&
        customGroup != Terminology.generic.groupLabel) {
      return customGroup;
    }
    return _pick(
      defaults.groupLabel,
      Terminology.generic.groupLabel,
      labels.group,
    );
  }

  String _pick(
    String custom,
    String fallback,
    String safeFallback, {
    String? genericValue,
  }) {
    final String trimmedCustom = custom.trim();
    final String trimmedFallback = fallback.trim();
    if (trimmedCustom.isNotEmpty &&
        (genericValue == null ||
            trimmedCustom != genericValue ||
            trimmedFallback == genericValue)) {
      return trimmedCustom;
    }
    if (trimmedFallback.isNotEmpty) return trimmedFallback;
    return safeFallback;
  }

  _DefaultLabels _defaultsForType(OrganizationType type) {
    return switch (type) {
      OrganizationType.college => const _DefaultLabels(
        organization: 'College',
        member: 'Student',
        learner: 'Student',
        instructor: 'Teacher',
        administrator: 'Administrator',
        department: 'Department',
        level: 'Semester',
        group: 'Division',
        structureHeading: 'Structure',
      ),
      OrganizationType.school => const _DefaultLabels(
        organization: 'School',
        member: 'Student',
        learner: 'Student',
        instructor: 'Teacher',
        administrator: 'Administrator',
        department: 'Grade',
        level: 'Grade',
        group: 'Division',
        structureHeading: 'Structure',
      ),
      OrganizationType.tuition => const _DefaultLabels(
        organization: 'Tuition Centre',
        member: 'Learner',
        learner: 'Learner',
        instructor: 'Tutor',
        administrator: 'Administrator',
        department: 'Course',
        level: 'Course',
        group: 'Batch',
        structureHeading: 'Structure',
      ),
      OrganizationType.coaching => const _DefaultLabels(
        organization: 'Coaching Institute',
        member: 'Learner',
        learner: 'Learner',
        instructor: 'Tutor',
        administrator: 'Administrator',
        department: 'Course',
        level: 'Course',
        group: 'Batch',
        structureHeading: 'Structure',
      ),
      OrganizationType.company => const _DefaultLabels(
        organization: 'Company',
        member: 'Employee',
        learner: 'Employee',
        instructor: 'Manager',
        administrator: 'Administrator',
        department: 'Department',
        level: 'Department',
        group: 'Team',
        structureHeading: 'Structure',
      ),
      OrganizationType.community => const _DefaultLabels(
        organization: 'Community',
        member: 'Member',
        learner: 'Member',
        instructor: 'Moderator',
        administrator: 'Administrator',
        department: 'Group',
        level: 'Group',
        group: 'Channel',
        structureHeading: 'Structure',
      ),
      OrganizationType.other => const _DefaultLabels(
        organization: 'Organization',
        member: 'Member',
        learner: 'Member',
        instructor: 'Instructor',
        administrator: 'Administrator',
        department: 'Area',
        level: 'Level',
        group: 'Group',
        structureHeading: 'Structure',
      ),
    };
  }
}

class _DefaultLabels {
  const _DefaultLabels({
    required this.organization,
    required this.member,
    required this.learner,
    required this.instructor,
    required this.administrator,
    required this.department,
    required this.level,
    required this.group,
    required this.structureHeading,
  });

  final String organization;
  final String member;
  final String learner;
  final String instructor;
  final String administrator;
  final String department;
  final String level;
  final String group;
  final String structureHeading;
}
