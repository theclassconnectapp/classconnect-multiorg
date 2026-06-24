class FeatureConfig {
  const FeatureConfig({
    this.groupsEnabled = true,
    this.aiEnabled = false,
    this.mediaEnabled = true,
    this.announcementsEnabled = true,
    this.attendanceEnabled = false,
    this.structureEnabled = true,
    this.organizationSwitchingEnabled = false,
  });

  final bool groupsEnabled;
  final bool aiEnabled;
  final bool mediaEnabled;
  final bool announcementsEnabled;
  final bool attendanceEnabled;
  final bool structureEnabled;
  final bool organizationSwitchingEnabled;

  static const FeatureConfig allEnabled = FeatureConfig(
    groupsEnabled: true,
    aiEnabled: true,
    mediaEnabled: true,
    announcementsEnabled: true,
    attendanceEnabled: true,
    structureEnabled: true,
    organizationSwitchingEnabled: true,
  );

  static const FeatureConfig minimal = FeatureConfig(
    groupsEnabled: false,
    aiEnabled: false,
    mediaEnabled: false,
    announcementsEnabled: true,
    attendanceEnabled: false,
    structureEnabled: false,
    organizationSwitchingEnabled: false,
  );

  FeatureConfig copyWith({
    bool? groupsEnabled,
    bool? aiEnabled,
    bool? mediaEnabled,
    bool? announcementsEnabled,
    bool? attendanceEnabled,
    bool? structureEnabled,
    bool? organizationSwitchingEnabled,
  }) {
    return FeatureConfig(
      groupsEnabled: groupsEnabled ?? this.groupsEnabled,
      aiEnabled: aiEnabled ?? this.aiEnabled,
      mediaEnabled: mediaEnabled ?? this.mediaEnabled,
      announcementsEnabled: announcementsEnabled ?? this.announcementsEnabled,
      attendanceEnabled: attendanceEnabled ?? this.attendanceEnabled,
      structureEnabled: structureEnabled ?? this.structureEnabled,
      organizationSwitchingEnabled:
          organizationSwitchingEnabled ?? this.organizationSwitchingEnabled,
    );
  }
}
