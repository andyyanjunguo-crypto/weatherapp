/// Rain or snow expected in one 15-minute step.
class MinutelyPrecipitation {
  const MinutelyPrecipitation({required this.time, required this.precipitation});

  /// The start of the step, as wall-clock time in the forecast's timezone.
  final DateTime time;

  /// mm in the 15 minutes after [time].
  final double precipitation;
}

/// A short-range answer to "will it rain soon?", from 15-minute steps.
sealed class PrecipitationNowcast {
  const PrecipitationNowcast();

  /// How far ahead the nowcast looks.
  static const window = Duration(hours: 2);

  /// Below this a step counts as dry: 0.1 mm in 15 minutes is the lightest
  /// drizzle anyone would notice.
  static const wetThreshold = 0.1;

  /// Looks at the steps from the one in progress at [now] up to [window]
  /// ahead.
  factory PrecipitationNowcast.from(
    List<MinutelyPrecipitation> steps, {
    required DateTime now,
  }) {
    final end = now.add(window);
    final upcoming = [
      for (final step in steps)
        // The step in progress started up to 15 minutes ago.
        if (step.time.isAfter(now.subtract(const Duration(minutes: 15))) &&
            step.time.isBefore(end))
          step,
    ];
    if (upcoming.isEmpty) return const NowcastUnavailable();

    bool isWet(MinutelyPrecipitation step) =>
        step.precipitation >= wetThreshold;

    final firstWet = upcoming.indexWhere(isWet);
    if (firstWet == -1) return NowcastDry(steps: upcoming);

    final afterRain = upcoming.indexWhere((s) => !isWet(s), firstWet);
    final stopsAt = afterRain == -1 ? null : upcoming[afterRain].time;
    if (firstWet == 0) {
      return NowcastRaining(steps: upcoming, stopsAt: stopsAt);
    }
    return NowcastRainExpected(
      steps: upcoming,
      startsAt: upcoming[firstWet].time,
      stopsAt: stopsAt,
    );
  }

  /// The steps the answer is based on, for a chart. Empty when unavailable.
  List<MinutelyPrecipitation> get steps;
}

/// The forecast has no 15-minute data, for example a saved copy.
class NowcastUnavailable extends PrecipitationNowcast {
  const NowcastUnavailable();

  @override
  List<MinutelyPrecipitation> get steps => const [];
}

/// No rain or snow in the window.
class NowcastDry extends PrecipitationNowcast {
  const NowcastDry({required this.steps});

  @override
  final List<MinutelyPrecipitation> steps;
}

/// Raining or snowing now.
class NowcastRaining extends PrecipitationNowcast {
  const NowcastRaining({required this.steps, this.stopsAt});

  @override
  final List<MinutelyPrecipitation> steps;

  /// When it should stop, or null if it carries on beyond the window.
  final DateTime? stopsAt;
}

/// Dry now, with rain or snow on the way.
class NowcastRainExpected extends PrecipitationNowcast {
  const NowcastRainExpected({
    required this.steps,
    required this.startsAt,
    this.stopsAt,
  });

  @override
  final List<MinutelyPrecipitation> steps;
  final DateTime startsAt;

  /// When it should stop again, or null if it carries on beyond the window.
  final DateTime? stopsAt;
}
