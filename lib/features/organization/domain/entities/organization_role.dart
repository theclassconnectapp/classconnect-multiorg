enum OrganizationRole {
  owner('owner', 'Owner'),
  admin('admin', 'Admin'),
  hod('hod', 'HOD'),
  advisor('advisor', 'Advisor'),
  teacher('teacher', 'Teacher'),
  subjectTeacher('subjectTeacher', 'Subject Teacher'),
  student('student', 'Student'),
  member('member', 'Member');

  const OrganizationRole(this.id, this.label);

  final String id;
  final String label;

  bool get isOwner => this == OrganizationRole.owner;

  bool get isAdmin => this == OrganizationRole.admin || isOwner;

  bool get isStaff {
    return switch (this) {
      OrganizationRole.owner ||
      OrganizationRole.admin ||
      OrganizationRole.hod ||
      OrganizationRole.advisor ||
      OrganizationRole.teacher ||
      OrganizationRole.subjectTeacher => true,
      OrganizationRole.student || OrganizationRole.member => false,
    };
  }

  bool get isStudent => this == OrganizationRole.student;

  static OrganizationRole fromId(String? id) {
    return OrganizationRole.values.firstWhere(
      (OrganizationRole role) => role.id == id,
      orElse: () => OrganizationRole.member,
    );
  }
}
