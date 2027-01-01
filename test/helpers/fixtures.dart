/// Trimmed copies of real Open-Meteo responses.
library;

Map<String, dynamic> forecastJson({String timezone = 'Europe/London'}) => {
      'latitude': 51.5,
      'longitude': -0.120000124,
      'generationtime_ms': 0.1,
      'utc_offset_seconds': 0,
      'timezone': timezone,
      'timezone_abbreviation': 'GMT',
      'elevation': 23.0,
      'current_units': {
        'time': 'iso8601',
        'interval': 'seconds',
        'temperature_2m': '°C',
      },
      'current': <String, dynamic>{
        'time': '2026-12-11T14:45',
        'interval': 900,
        'temperature_2m': 8.4,
        'relative_humidity_2m': 81,
        'apparent_temperature': 5.9,
        'is_day': 1,
        'precipitation': 0.2,
        'weather_code': 61,
        'wind_speed_10m': 14.8,
        'wind_direction_10m': 225,
        'pressure_msl': 1020.7,
        'visibility': 10620.0,
        'dew_point_2m': 5.7,
        'uv_index': 0.4,
        'wind_gusts_10m': 31.3,
      },
      // Starts at the current 15-minute step.
      'minutely_15': {
        'time': [
          for (var i = 0; i < 12; i++)
            '2026-12-11T${(14 + (45 + i * 15) ~/ 60).toString().padLeft(2, '0')}'
                ':${((45 + i * 15) % 60).toString().padLeft(2, '0')}',
        ],
        // Dry for 30 minutes, then rain for 45, then dry again.
        'precipitation': [0, 0.02, 0.3, 0.5, 0.2, 0, 0, 0, 0, 0, 0, null],
      },
      // Starts yesterday, like the rest of the response.
      'hourly': {
        'time': [
          for (var day = 10; day <= 17; day++)
            for (var hour = 0; hour < 24; hour++)
              '2026-12-${day}T${hour.toString().padLeft(2, '0')}:00',
        ],
        'temperature_2m': [for (var i = 0; i < 192; i++) i / 10],
        'precipitation_probability': [
          for (var i = 0; i < 191; i++) i % 100,
          null,
        ],
        'weather_code': [for (var i = 0; i < 192; i++) 3],
        'is_day': [
          for (var i = 0; i < 192; i++) i % 24 >= 8 && i % 24 < 16 ? 1 : 0,
        ],
        'precipitation': [for (var i = 0; i < 192; i++) i % 3 / 10],
        'wind_speed_10m': [for (var i = 0; i < 192; i++) 10 + i % 10],
        'wind_direction_10m': [for (var i = 0; i < 191; i++) i * 15 % 360, null],
        'wind_gusts_10m': [for (var i = 0; i < 192; i++) 20 + i % 10],
      },
      'daily_units': {'time': 'iso8601'},
      'daily': {
        'time': [
          '2026-12-10',
          '2026-12-11',
          '2026-12-12',
          '2026-12-13',
          '2026-12-14',
          '2026-12-15',
          '2026-12-16',
          '2026-12-17',
        ],
        'temperature_2m_max': [7.2, 9.1, 7.6, 6.0, 5.2, 8.8, 10.3, 9.9],
        'temperature_2m_min': [3.3, 4.2, 2.9, 1.1, -0.4, 3.0, 6.1, 5.5],
        'precipitation_probability_max': [20, 80, 35, 5, 0, 60, 90, null],
        'weather_code': [3, 61, 3, 0, 45, 80, 95, 71],
        'sunrise': [
          for (var day = 10; day <= 17; day++) '2026-12-${day}T07:58',
        ],
        'sunset': [
          for (var day = 10; day <= 17; day++) '2026-12-${day}T15:51',
        ],
        'uv_index_max': [0.5, 0.6, 0.5, 0.4, 0.5, 0.5, 0.6, null],
        'precipitation_sum': [0.0, 4.2, 1.0, 0.0, 0.0, 3.1, 8.4, 0.2],
        'wind_speed_10m_max': [12, 21.5, 14, 9, 8, 19, 33, 20],
        'wind_gusts_10m_max': [25, 44.6, 30, 18, 15, 40, 61, null],
        'wind_direction_10m_dominant': [200, 225, 250, 270, 0, 180, 190, 210],
      },
    };

Map<String, dynamic> geocodingJson() => {
      'results': [
        {
          'id': 2643743,
          'name': 'London',
          'latitude': 51.50853,
          'longitude': -0.12574,
          'country_code': 'GB',
          'admin1': 'England',
          'country': 'United Kingdom',
          'timezone': 'Europe/London',
        },
        {
          'id': 6058560,
          'name': 'London',
          'latitude': 42.98339,
          'longitude': -81.23304,
          'country_code': 'CA',
          'admin1': 'Ontario',
          'country': 'Canada',
          'timezone': 'America/Toronto',
        },
      ],
      'generationtime_ms': 0.5,
    };

Map<String, dynamic> airQualityJson() => {
      'current': <String, dynamic>{
        'time': '2026-12-11T14:00',
        'interval': 3600,
        'european_aqi': 24,
        'pm2_5': 6.5,
        'pm10': 9.1,
        'ozone': 51.0,
        'nitrogen_dioxide': 18.2,
      },
    };
