# Weather

A Flutter weather app for iOS and Android, built on
[Open-Meteo](https://open-meteo.com/), which needs no API key.

- Current conditions: temperature, feels-like, humidity, wind, and
  precipitation
- 7-day forecast
- City search, debounced, starting from 3 characters
- Timezone setting (default **Europe/London**), saved on the device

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
