class NotificationSettings {
  final bool milestonesEnabled;
  final bool dailyMoodEnabled;

  NotificationSettings({
    this.milestonesEnabled = true,
    this.dailyMoodEnabled = true,
  });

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
