class NotificationSettings {
  final bool milestonesEnabled;
  final bool dailyMoodEnabled;

  NotificationSettings({
    this.milestonesEnabled = true,
    this.dailyMoodEnabled = true,
  });

  bool get isEnabled => milestonesEnabled || dailyMoodEnabled;

  NotificationSettings copyWith({
    bool? milestonesEnabled,
    bool? dailyMoodEnabled,
  }) {
    return NotificationSettings(
      milestonesEnabled: milestonesEnabled ?? this.milestonesEnabled,
      dailyMoodEnabled: dailyMoodEnabled ?? this.dailyMoodEnabled,
    );
  }
}
