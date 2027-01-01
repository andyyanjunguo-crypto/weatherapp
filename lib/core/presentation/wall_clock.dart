/// Converts an absolute [time] to wall-clock time at a place [utcOffset]
/// ahead of UTC, as a [DateTime] without a timezone, which is how the app
/// shows times. Falls back to the device's local time when the offset is
/// unknown.
DateTime wallClock(DateTime time, Duration? utcOffset) {
  if (utcOffset == null) return time.toLocal();
  final shifted = time.toUtc().add(utcOffset);
  return DateTime(
    shifted.year,
    shifted.month,
    shifted.day,
    shifted.hour,
    shifted.minute,
  );
}
