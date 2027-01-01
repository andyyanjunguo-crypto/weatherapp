import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:weather_app/core/storage/storage_providers.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/notifications/domain/entities/notification_preferences.dart';
import 'package:weather_app/features/notifications/domain/entities/planned_notification.dart';
import 'package:weather_app/features/notifications/domain/repositories/notification_delivery_repository.dart';
import 'package:weather_app/features/notifications/domain/usecases/plan_notifications.dart';
import 'package:weather_app/features/notifications/presentation/notification_text.dart';
import 'package:weather_app/features/notifications/presentation/providers/notification_providers.dart';
import 'package:weather_app/features/settings/domain/entities/unit_preferences.dart';
import 'package:weather_app/features/weather/domain/entities/precipitation_nowcast.dart';
import 'package:weather_app/features/weather/domain/entities/weather_forecast.dart';

import '../../helpers/fakes.dart';

/// The sample forecast at 14:45, with rain from [rainFrom] steps (15 min
/// each) ahead, if given.
WeatherForecast forecastAt({
  int hour = 14,
  int? rainFrom,
  bool isStale = false,
}) {
  final base = sampleForecast(isStale: isStale);
  final now = DateTime(2026, 12, 11, hour, 45);
  final current = base.current;
  return WeatherForecast(
    timezone: base.timezone,
    timezoneAbbreviation: base.timezoneAbbreviation,
    current: CurrentWeather(
      time: now,
      temperature: current.temperature,
      apparentTemperature: current.apparentTemperature,
      relativeHumidity: current.relativeHumidity,
      precipitation: current.precipitation,
      windSpeed: current.windSpeed,
      windDirection: current.windDirection,
      isDay: current.isDay,
      condition: current.condition,
    ),
    daily: base.daily,
    hourly: base.hourly,
    isStale: isStale,
    minutely: [
      for (var i = 0; i < 8; i++)
        MinutelyPrecipitation(
          time: now.add(Duration(minutes: 15 * i)),
          precipitation: rainFrom != null && i >= rainFrom ? 0.6 : 0,
        ),
    ],
  );
}

void main() {
  const plan = PlanNotifications();
  const both = NotificationPreferences(
    dailySummary: true,
    summaryHour: 7,
    rainAlerts: true,
  );

  group('PlanNotifications', () {
    test('sends nothing when everything is off', () {
      expect(
        plan(
          preferences: const NotificationPreferences(),
          history: const NotificationHistory(),
          forecast: forecastAt(hour: 7, rainFrom: 1),
        ),
        isEmpty,
      );
    });

    test('sends the summary once, from the chosen hour', () {
      List<PlannedNotification> at(int hour, {DateTime? sentOn}) => plan(
            preferences: both.copyWith(rainAlerts: false),
            history: NotificationHistory(lastSummaryDay: sentOn),
            forecast: forecastAt(hour: hour),
          );
      expect(at(6), isEmpty, reason: 'too early');
      expect(at(7).single, isA<DailySummaryNotification>());
      expect(at(8, sentOn: DateTime(2026, 12, 11)), isEmpty, reason: 'sent');
      expect(at(8, sentOn: DateTime(2026, 12, 10)), hasLength(1));
      expect(at(14), isEmpty, reason: 'no longer a morning message');
    });

    test('warns about rain due within the hour, but not too often', () {
      List<PlannedNotification> withRain(int from, {DateTime? lastAlert}) =>
          plan(
            preferences: both.copyWith(dailySummary: false),
            history: NotificationHistory(lastRainAlert: lastAlert),
            forecast: forecastAt(rainFrom: from),
          );
      expect(
        withRain(2).single,
        isA<RainAlertNotification>().having(
          (n) => n.startsAt,
          'startsAt',
          DateTime(2026, 12, 11, 15, 15),
        ),
      );
      expect(withRain(5), isEmpty, reason: 'more than an hour away');
      expect(
        withRain(2, lastAlert: DateTime(2026, 12, 11, 13)),
        isEmpty,
        reason: 'alerted under 3 hours ago',
      );
      expect(withRain(2, lastAlert: DateTime(2026, 12, 11, 11)), hasLength(1));
    });

    test('says nothing from an old saved forecast', () {
      expect(
        plan(
          preferences: both,
          history: const NotificationHistory(),
          forecast: forecastAt(hour: 7, rainFrom: 1, isStale: true),
        ),
        isEmpty,
      );
    });
  });

  test('notificationText words each notification in the user\'s units', () {
    final forecast = forecastAt();
    const units = UnitPreferences(temperature: TemperatureUnit.fahrenheit);
    final summary = notificationText(
      DailySummaryNotification(forecast.daily.first, forecast.current),
      location: Location.london,
      units: units,
    );
    expect(summary.title, 'London: Overcast');
    expect(summary.body, 'High 48° · low 37° · now 47°');

    final rain = notificationText(
      RainAlertNotification(
        startsAt: DateTime(2026, 12, 11, 15, 15),
        stopsAt: DateTime(2026, 12, 11, 16),
      ),
      location: Location.london,
      units: const UnitPreferences(),
    );
    expect(rain.title, 'Rain starting around 15:15');
    expect(rain.body, 'In London, until about 16:00.');
  });

  group('notificationPreferencesProvider', () {
    late _FakeDelivery delivery;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      delivery = _FakeDelivery();
    });

    Future<ProviderContainer> launch() async => ProviderContainer.test(
          overrides: [
            sharedPreferencesProvider
                .overrideWithValue(await SharedPreferences.getInstance()),
            notificationDeliveryRepositoryProvider.overrideWithValue(delivery),
          ],
        );

    test('asks permission, saves and turns background checks on', () async {
      final c = await launch();
      final ok = await c
          .read(notificationPreferencesProvider.notifier)
          .set(const NotificationPreferences(rainAlerts: true));

      expect(ok, isTrue);
      expect(delivery.permissionRequests, 1);
      expect(delivery.backgroundChecks, [true]);
      expect(
        (await launch()).read(notificationPreferencesProvider).rainAlerts,
        isTrue,
      );
    });

    test('changes nothing when permission is refused', () async {
      delivery.allow = false;
      final c = await launch();
      final ok = await c
          .read(notificationPreferencesProvider.notifier)
          .set(const NotificationPreferences(dailySummary: true));

      expect(ok, isFalse);
      expect(c.read(notificationPreferencesProvider).dailySummary, isFalse);
      expect(delivery.backgroundChecks, isEmpty);
    });

    test('turns background checks off when everything is off', () async {
      final c = await launch();
      final notifier = c.read(notificationPreferencesProvider.notifier);
      await notifier.set(const NotificationPreferences(rainAlerts: true));
      await notifier.set(const NotificationPreferences());

      expect(delivery.backgroundChecks, [true, false]);
      expect(delivery.permissionRequests, 1, reason: 'only when turning on');
    });
  });
}

class _FakeDelivery implements NotificationDeliveryRepository {
  bool allow = true;
  int permissionRequests = 0;
  final backgroundChecks = <bool>[];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allow;
  }

  @override
  Future<void> setBackgroundChecks({required bool enabled}) async =>
      backgroundChecks.add(enabled);

  @override
  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {}
}
