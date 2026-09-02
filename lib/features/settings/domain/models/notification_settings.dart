class NotificationSettings {
  final bool milestonesEnabled;

  NotificationSettings({
    this.milestonesEnabled = true,
  });

  NotificationSettings copyWith({
    bool? milestonesEnabled,
  }) {
    return NotificationSettings(
      milestonesEnabled: milestonesEnabled ?? this.milestonesEnabled,
    );
  }
}
