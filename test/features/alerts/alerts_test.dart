import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/network/api_client.dart';
import 'package:weather_app/features/alerts/data/datasources/alerts_remote_data_source.dart';
import 'package:weather_app/features/alerts/data/models/alert_models.dart';
import 'package:weather_app/features/alerts/data/repositories/alerts_repository_impl.dart';
import 'package:weather_app/features/alerts/domain/entities/weather_alert.dart';
import 'package:weather_app/features/alerts/domain/entities/weather_alerts.dart';
import 'package:weather_app/features/alerts/domain/repositories/alerts_repository.dart';
import 'package:weather_app/features/alerts/domain/usecases/get_weather_alerts.dart';

Map<String, dynamic> nwsJson() => {
      'type': 'FeatureCollection',
      'features': [
        {
          'properties': {
            'id': 'urn:oid:1',
            'event': 'Winter Storm Warning',
            'headline': 'Winter Storm Warning until 6 PM',
            'description': 'Heavy snow.',
            'instruction': 'Travel could be very difficult.',
            'severity': 'Severe',
            'onset': '2026-12-11T09:00:00-05:00',
            'ends': '2026-12-11T18:00:00-05:00',
            'expires': '2026-12-11T12:00:00-05:00',
            'senderName': 'NWS Kansas City/Pleasant Hill MO',
          },
        },
      ],
    };

/// A square around Edinburgh, in CAP's "lat,lon lat,lon" form.
const edinburghSquare =
    '55.8,-3.4 55.8,-3.0 56.1,-3.0 56.1,-3.4 55.8,-3.4';

Map<String, dynamic> meteoAlarmJson({
  String status = 'Actual',
  String msgType = 'Alert',
}) =>
    {
      'warnings': [
        {
          'alert': {
            'identifier': 'GB-1',
            'status': status,
            'msgType': msgType,
            'info': [
              {
                'language': 'cy',
                'event': 'Rhybudd melyn am law',
                'severity': 'Moderate',
                'area': [
                  {
                    'areaDesc': 'Lothian',
                    'polygon': [edinburghSquare],
                  },
                ],
              },
              {
                'language': 'en-GB',
                'event': 'Yellow rain warning',
                'headline': 'Heavy rain may cause flooding.',
                'severity': 'Moderate',
                'onset': '2026-12-26T03:00:00+00:00',
                'expires': '2026-12-26T14:00:00+00:00',
                'senderName': 'UK Met Office',
                'area': [
                  {
                    'areaDesc': 'Lothian',
                    'polygon': [edinburghSquare],
                  },
                ],
              },
            ],
          },
        },
      ],
    };

void main() {
  group('parsing', () {
    test('NWS: reads the event, severity and times', () {
      final alert = parseNwsAlerts(nwsJson()).single;
      expect(alert.event, 'Winter Storm Warning');
      expect(alert.severity, AlertSeverity.severe);
      expect(alert.source, 'NWS Kansas City/Pleasant Hill MO');
      expect(alert.onset, DateTime.utc(2026, 12, 11, 14));
      // When the weather ends, not when the message expires.
      expect(alert.expires, DateTime.utc(2026, 12, 11, 23));
    });

    test('Bright Sky: prefers English, and says when outside Germany', () {
      final alerts = parseBrightSkyAlerts({
        'alerts': [
          {
            'id': 1,
            'alert_id': 'abc',
            'event_en': 'frost',
            'event_de': 'FROST',
            'headline_de': 'Amtliche WARNUNG vor FROST',
            'severity': 'minor',
            'onset': '2026-12-11T18:00:00+01:00',
            'expires': '2026-12-12T09:00:00+01:00',
          },
        ],
        'location': {'name': 'Berlin'},
      })!;
      expect(alerts.single.event, 'frost');
      expect(alerts.single.headline, 'Amtliche WARNUNG vor FROST');
      expect(alerts.single.severity, AlertSeverity.minor);
      expect(alerts.single.source, 'Deutscher Wetterdienst');
      expect(parseBrightSkyAlerts({'alerts': [], 'location': null}), isNull);
    });

    test('MeteoAlarm: keeps warnings whose area contains the place', () {
      final inside = parseMeteoAlarmAlerts(
        meteoAlarmJson(),
        latitude: 55.95,
        longitude: -3.19,
      );
      expect(inside.single.event, 'Yellow rain warning', reason: 'English');
      expect(inside.single.source, 'UK Met Office');
      expect(
        parseMeteoAlarmAlerts(meteoAlarmJson(), latitude: 51.5, longitude: -0.1),
        isEmpty,
      );
    });

    test('MeteoAlarm: skips cancellations and tests', () {
      expect(
        parseMeteoAlarmAlerts(
          meteoAlarmJson(msgType: 'Cancel'),
          latitude: 55.95,
          longitude: -3.19,
        ),
        isEmpty,
      );
      expect(
        parseMeteoAlarmAlerts(
          meteoAlarmJson(status: 'Test'),
          latitude: 55.95,
          longitude: -3.19,
        ),
        isEmpty,
      );
    });

    test('polygonContains handles a concave shape', () {
      // An L shape: the notch at the top right is outside.
      const shape = '0,0 0,2 1,2 1,1 2,1 2,0 0,0';
      expect(polygonContains(shape, 0.5, 1.5), isTrue);
      expect(polygonContains(shape, 1.5, 0.5), isTrue);
      expect(polygonContains(shape, 1.5, 1.5), isFalse);
    });
  });

  group('AlertsRepositoryImpl', () {
    late List<Uri> requested;

    AlertsRepositoryImpl repository(
      http.Response Function(Uri url) respond,
    ) {
      requested = [];
      return AlertsRepositoryImpl(
        AlertsRemoteDataSource(
          ApiClient(MockClient((request) async {
            requested.add(request.url);
            return respond(request.url);
          })),
        ),
      );
    }

    http.Response json(Object body, [int status = 200]) =>
        http.Response.bytes(utf8.encode(jsonEncode(body)), status);

    test('is not covered, without any request, far from every service',
        () async {
      final result = await repository((_) => json({}))
          .getAlerts(latitude: -33.9, longitude: 151.2); // Sydney
      expect(result.isCovered, isFalse);
      expect(requested, isEmpty);
    });

    test('asks the NWS in the US, identifying the app', () async {
      final result = await repository((_) => json(nwsJson()))
          .getAlerts(latitude: 39.1, longitude: -94.6);
      expect(result.isCovered, isTrue);
      expect(result.alerts.single.event, 'Winter Storm Warning');
      expect(requested.single.host, 'api.weather.gov');
      expect(requested.single.queryParameters['point'], '39.1000,-94.6000');
    });

    test('treats the NWS turning down a point as not covered', () async {
      final result = await repository((_) => json({'detail': 'no'}, 400))
          .getAlerts(latitude: 45.5, longitude: -73.6); // Montreal
      expect(result.isCovered, isFalse);
    });

    test('uses the UK MeteoAlarm feed in the UK', () async {
      final result = await repository((_) => json(meteoAlarmJson()))
          .getAlerts(latitude: 55.95, longitude: -3.19);
      expect(requested.single.path,
          '/api/v1/warnings/feeds-united-kingdom');
      expect(result.alerts.single.event, 'Yellow rain warning');
    });

    test('fails only when every service that covers the place fails',
        () async {
      await expectLater(
        repository((_) => json({}, 503))
            .getAlerts(latitude: 55.95, longitude: -3.19),
        throwsA(isA<ServerException>()),
      );
    });
  });

  group('GetWeatherAlerts', () {
    final now = DateTime.utc(2026, 12, 11, 12);

    WeatherAlert alert(
      String id,
      AlertSeverity severity, {
      int? endsInHours,
      int startsInHours = 0,
    }) =>
        WeatherAlert(
          id: id,
          event: id,
          severity: severity,
          source: 'Test',
          onset: now.add(Duration(hours: startsInHours)),
          expires:
              endsInHours == null ? null : now.add(Duration(hours: endsInHours)),
        );

    test('drops ended warnings and duplicates, most severe first', () async {
      final result = await GetWeatherAlerts(
        _FixedAlertsRepository([
          alert('minor', AlertSeverity.minor, endsInHours: 5),
          alert('ended', AlertSeverity.extreme, endsInHours: -1),
          alert('severe-later', AlertSeverity.severe, startsInHours: 6),
          alert('severe-soon', AlertSeverity.severe, startsInHours: 1),
          alert('minor', AlertSeverity.minor, endsInHours: 5),
        ]),
        now: () => now,
      )(latitude: 0, longitude: 0);

      expect(result.alerts.map((a) => a.id), [
        'severe-soon',
        'severe-later',
        'minor',
      ]);
    });
  });
}

class _FixedAlertsRepository implements AlertsRepository {
  _FixedAlertsRepository(this.alerts);

  final List<WeatherAlert> alerts;

  @override
  Future<WeatherAlerts> getAlerts({
    required double latitude,
    required double longitude,
  }) async =>
      WeatherAlerts(isCovered: true, alerts: alerts);
}
