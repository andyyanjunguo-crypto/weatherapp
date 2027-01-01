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
- Settings for °C/°F, km/h or mph, mm or inches, hPa/inHg/mmHg, 12/24-hour
  time, and the timezone (default: the location's **local time**), saved on
  the device.
- Rain in the next two hours, in 15-minute steps ("Rain from around 15:15 to
  15:45")
- Radar map: the last hour of radar ([RainViewer](https://www.rainviewer.com/api.html)),
  then six hours of forecast rain, temperature or cloud, on an
  [OpenStreetMap](https://www.openstreetmap.org/copyright) base map. Tap it for
  a full-screen map you can move and zoom.
- Charts of temperature, chance of rain and wind for each hour, and wind gusts
  and direction
- A 16-day forecast
- Swipe between saved cities, and drag them into any order
- Official weather warnings in the US ([NWS](https://www.weather.gov/documentation/services-web-api)),
  Germany (DWD, via [Bright Sky](https://brightsky.dev/)) and, through
  [MeteoAlarm](https://meteoalarm.org/), the UK, Norway, Sweden, Iceland,
  Estonia, Latvia, Slovenia and Ukraine
- Pollen levels (Europe only, where Open-Meteo has pollen data)
- Optional notifications: a daily morning forecast and rain alerts. They rely
  on background checks, which the phone may delay.
- A home-screen widget on Android. On iOS the widget's code is ready, but its
  extension has to be added in Xcode once: see
  [ios/WeatherWidget/README.md](ios/WeatherWidget/README.md).

Every data source is free and needs no API key. The public OpenStreetMap and
RainViewer servers are meant for light, non-commercial use: a published app
with many users should move to a paid or self-hosted tile service.

## Getting started

```sh
flutter pub get
flutter run          # pick an iOS simulator or Android emulator
flutter test
flutter analyze
```

## Structure

The app uses Clean Architecture, organised feature-first (`weather`,
`location`, `settings`, `radar`, `alerts`, `notifications`, `home_widget`), with Riverpod for state and dependency injection.
See [ARCHITECTURE.md](ARCHITECTURE.md) for the layering rules, naming, error
handling and testing conventions.

Weather data comes from [Open-Meteo](https://open-meteo.com/) (CC BY 4.0).
