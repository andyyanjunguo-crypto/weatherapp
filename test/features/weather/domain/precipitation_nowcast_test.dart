import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/features/weather/domain/entities/precipitation_nowcast.dart';

void main() {
  final now = DateTime(2026, 12, 11, 14, 50);

  /// Steps every 15 minutes from 14:45, with these amounts.
  List<MinutelyPrecipitation> steps(List<double> amounts) => [
        for (final (i, amount) in amounts.indexed)
          MinutelyPrecipitation(
            time: DateTime(2026, 12, 11, 14, 45).add(Duration(minutes: 15 * i)),
            precipitation: amount,
          ),
      ];

  PrecipitationNowcast nowcast(List<double> amounts) =>
      PrecipitationNowcast.from(steps(amounts), now: now);

  test('is unavailable without steps', () {
    expect(nowcast([]), isA<NowcastUnavailable>());
  });

  test('is dry when no step reaches the threshold', () {
    final result = nowcast([0, 0.05, 0, 0, 0, 0, 0, 0]);
    expect(result, isA<NowcastDry>());
    expect(result.steps, hasLength(8));
  });

  test('looks only two hours ahead, from the step in progress', () {
    // Rain at 17:00 starts after 14:50 + 2 h.
    expect(nowcast([0, 0, 0, 0, 0, 0, 0, 0, 0, 1.0]), isA<NowcastDry>());
  });

  test('says when rain starts and stops', () {
    final result = nowcast([0, 0, 0.3, 0.5, 0, 0, 0, 0]);
    expect(
      result,
      isA<NowcastRainExpected>()
          .having((n) => n.startsAt, 'startsAt', DateTime(2026, 12, 11, 15, 15))
          .having((n) => n.stopsAt, 'stopsAt', DateTime(2026, 12, 11, 15, 45)),
    );
  });

  test('says when current rain stops', () {
    final result = nowcast([0.4, 0.2, 0, 0, 0, 0, 0, 0]);
    expect(
      result,
      isA<NowcastRaining>()
          .having((n) => n.stopsAt, 'stopsAt', DateTime(2026, 12, 11, 15, 15)),
    );
  });

  test('has no stop time when rain lasts the whole window', () {
    final result = nowcast([0.4, 0.4, 0.4, 0.4, 0.4, 0.4, 0.4, 0.4]);
    expect(result, isA<NowcastRaining>().having((n) => n.stopsAt, 'stopsAt', isNull));
  });
}
