class Terminology {
  const Terminology({
    required this.organizationLabel,
    required this.memberLabel,
    required this.teacherLabel,
    required this.adminLabel,
    required this.groupLabel,
    required this.structureLabel,
    required this.departmentLabel,
    required this.batchLabel,
    required this.subjectLabel,
  });

  final String organizationLabel;
  final String memberLabel;
  final String teacherLabel;
  final String adminLabel;
  final String groupLabel;
  final String structureLabel;
  final String departmentLabel;
  final String batchLabel;
  final String subjectLabel;

  static const Terminology college = Terminology(
    organizationLabel: 'College',
    memberLabel: 'Student',
    teacherLabel: 'Faculty',
    adminLabel: 'Admin',
    groupLabel: 'Division',
    structureLabel: 'Department',
    departmentLabel: 'Department',
    batchLabel: 'Semester',
    subjectLabel: 'Subject',
  );

  static const Terminology tuition = Terminology(
    organizationLabel: 'Tuition Centre',
    memberLabel: 'Learner',
    teacherLabel: 'Tutor',
    adminLabel: 'Admin',
    groupLabel: 'Batch',
    structureLabel: 'Course',
    departmentLabel: 'Course',
    batchLabel: 'Batch',
    subjectLabel: 'Subject',
  );

  static const Terminology school = Terminology(
    organizationLabel: 'School',
    memberLabel: 'Student',
    teacherLabel: 'Teacher',
    adminLabel: 'Admin',
    groupLabel: 'Division',
    structureLabel: 'Grade',
    departmentLabel: 'Grade',
    batchLabel: 'Division',
    subjectLabel: 'Subject',
  );

  static const Terminology company = Terminology(
    organizationLabel: 'Company',
    memberLabel: 'Employee',
    teacherLabel: 'Manager',
    adminLabel: 'Admin',
    groupLabel: 'Team',
    structureLabel: 'Department',
    departmentLabel: 'Department',
    batchLabel: 'Team',
    subjectLabel: 'Topic',
  );

  static const Terminology community = Terminology(
    organizationLabel: 'Community',
    memberLabel: 'Member',
    teacherLabel: 'Moderator',
    adminLabel: 'Admin',
    groupLabel: 'Channel',
    structureLabel: 'Group',
    departmentLabel: 'Group',
    batchLabel: 'Channel',
    subjectLabel: 'Topic',
  );

  static const Terminology generic = Terminology(
    organizationLabel: 'Organization',
    memberLabel: 'Member',
    teacherLabel: 'Teacher',
    adminLabel: 'Admin',
    groupLabel: 'Group',
    structureLabel: 'Structure',
    departmentLabel: 'Department',
    batchLabel: 'Batch',
    subjectLabel: 'Subject',
  );

  Terminology copyWith({
    String? organizationLabel,
    String? memberLabel,
    String? teacherLabel,
    String? adminLabel,
    String? groupLabel,
    String? structureLabel,
    String? departmentLabel,
    String? batchLabel,
    String? subjectLabel,
  }) {
    return Terminology(
      organizationLabel: organizationLabel ?? this.organizationLabel,
      memberLabel: memberLabel ?? this.memberLabel,
      teacherLabel: teacherLabel ?? this.teacherLabel,
      adminLabel: adminLabel ?? this.adminLabel,
      groupLabel: groupLabel ?? this.groupLabel,
      structureLabel: structureLabel ?? this.structureLabel,
      departmentLabel: departmentLabel ?? this.departmentLabel,
      batchLabel: batchLabel ?? this.batchLabel,
      subjectLabel: subjectLabel ?? this.subjectLabel,
    );
  }
}
