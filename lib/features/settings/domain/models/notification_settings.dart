class NotificationSettings {
  final bool motivationEnabled;
  final bool milestonesEnabled;
  final bool careRemindersEnabled;
  final bool systemUpdatesEnabled;

  NotificationSettings({
    this.motivationEnabled = true,
    this.milestonesEnabled = true,
    this.careRemindersEnabled = true,
    this.systemUpdatesEnabled = false,
  });

  NotificationSettings copyWith({
    bool? motivationEnabled,
    bool? milestonesEnabled,
    bool? careRemindersEnabled,
    bool? systemUpdatesEnabled,
  }) {
    return NotificationSettings(
      motivationEnabled: motivationEnabled ?? this.motivationEnabled,
      milestonesEnabled: milestonesEnabled ?? this.milestonesEnabled,
      careRemindersEnabled: careRemindersEnabled ?? this.careRemindersEnabled,
      systemUpdatesEnabled: systemUpdatesEnabled ?? this.systemUpdatesEnabled,
    );
  }
}
