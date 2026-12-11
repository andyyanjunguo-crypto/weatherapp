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
      'current': {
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
      },
      'daily_units': {'time': 'iso8601'},
      'daily': {
        'time': [
          '2026-12-11',
          '2026-12-12',
          '2026-12-13',
          '2026-12-14',
          '2026-12-15',
          '2026-12-16',
          '2026-12-17',
        ],
        'temperature_2m_max': [9.1, 7.6, 6.0, 5.2, 8.8, 10.3, 9.9],
        'temperature_2m_min': [4.2, 2.9, 1.1, -0.4, 3.0, 6.1, 5.5],
        'precipitation_probability_max': [80, 35, 5, 0, 60, 90, null],
        'weather_code': [61, 3, 0, 45, 80, 95, 71],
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
