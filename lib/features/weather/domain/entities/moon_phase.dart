/// The eight named phases of the moon, in order.
enum MoonPhase {
  newMoon('New moon'),
  waxingCrescent('Waxing crescent'),
  firstQuarter('First quarter'),
  waxingGibbous('Waxing gibbous'),
  fullMoon('Full moon'),
  waningGibbous('Waning gibbous'),
  lastQuarter('Last quarter'),
  waningCrescent('Waning crescent');

  const MoonPhase(this.description);

  final String description;

  /// Average length of a lunar cycle, in days.
  static const _cycleDays = 29.530588853;

  /// A known new moon.
  static final _reference = DateTime.utc(2000, 1, 6, 18, 14);

  /// The phase around noon on [date]. Assumes a cycle of average length, so it
  /// can be off by up to about half a day.
  static MoonPhase on(DateTime date) {
    final noon = DateTime.utc(date.year, date.month, date.day, 12);
    final days = noon.difference(_reference).inMinutes / Duration.minutesPerDay;
    final position = (days % _cycleDays) / _cycleDays;
    return values[(position * values.length).round() % values.length];
  }
}
