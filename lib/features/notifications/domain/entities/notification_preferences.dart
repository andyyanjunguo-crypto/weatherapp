/// Which weather notifications the user wants.
class NotificationPreferences {
  const NotificationPreferences({
    this.dailySummary = false,
    this.summaryHour = 7,
    this.rainAlerts = false,
  });

  /// A morning message with the day's forecast.
  final bool dailySummary;

  /// From this hour (0–23, the place's local time) the summary may be sent.
  final int summaryHour;

  /// A heads-up shortly before rain or snow starts.
  final bool rainAlerts;

  bool get anyEnabled => dailySummary || rainAlerts;

  NotificationPreferences copyWith({
    bool? dailySummary,
    int? summaryHour,
    bool? rainAlerts,
  }) =>
      NotificationPreferences(
        dailySummary: dailySummary ?? this.dailySummary,
        summaryHour: summaryHour ?? this.summaryHour,
        rainAlerts: rainAlerts ?? this.rainAlerts,
      );

  @override
  bool operator ==(Object other) =>
      other is NotificationPreferences &&
      other.dailySummary == dailySummary &&
      other.summaryHour == summaryHour &&
      other.rainAlerts == rainAlerts;

  @override
  int get hashCode => Object.hash(dailySummary, summaryHour, rainAlerts);
}

/// What has already been sent, so nothing is sent twice.
class NotificationHistory {
  const NotificationHistory({this.lastSummaryDay, this.lastRainAlert});

  /// The date (wall-clock, place's time) of the last daily summary.
  final DateTime? lastSummaryDay;

  /// When (wall-clock, place's time) the last rain alert was sent.
  final DateTime? lastRainAlert;
}
