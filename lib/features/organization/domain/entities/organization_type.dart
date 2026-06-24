enum OrganizationType {
  college('college', 'College'),
  tuition('tuition', 'Tuition Centre'),
  school('school', 'School'),
  coaching('coaching', 'Coaching Institute'),
  company('company', 'Company'),
  community('community', 'Community'),
  other('other', 'Other');

  const OrganizationType(this.id, this.label);

  final String id;
  final String label;

  static OrganizationType fromId(String? id) {
    return OrganizationType.values.firstWhere(
      (OrganizationType type) => type.id == id,
      orElse: () => OrganizationType.other,
    );
  }
}
