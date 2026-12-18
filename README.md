# Weather

A Flutter weather app for iOS and Android, built on
[Open-Meteo](https://open-meteo.com/), which needs no API key.

- Current conditions, with today's high and low and a comparison with
  yesterday
- 24-hour forecast, and a 7-day forecast with a detail page for each day
- Sunrise and sunset, UV index, pressure, visibility, dew point, moon phase,
  and air quality
- Clothing advice that looks 12 hours ahead for rain and snow
- Device location, city search, and saved cities. The last one shown is
  remembered.
- Offline fallback: the last forecast for the 10 most recent places, for up to
  24 hours
- Settings for °C/°F, km/h or mph, 12/24-hour time, and the timezone (default:
  the location's **local time**), saved on the device.

## Getting started

```sh
flutter pub get
flutter run          # pick an iOS simulator or Android emulator
flutter test
flutter analyze
```

## Structure

The app uses Clean Architecture, organised feature-first (`weather`,
`location`, `settings`), with Riverpod for state and dependency injection.
See [ARCHITECTURE.md](ARCHITECTURE.md) for the layering rules, naming, error
handling and testing conventions.

Weather data comes from [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
