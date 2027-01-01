# Architecture

This app follows **Clean Architecture**, organised **feature-first**. Riverpod
handles state management and dependency injection, and `package:http` handles
networking. These rules are binding. `test/architecture_test.dart` enforces
the dependency rules, so breaking one fails CI.

## Folder layout

```
lib/
  main.dart                 # Bootstraps SharedPreferences, ProviderScope
  app.dart                  # MaterialApp, theme
  core/                     # Shared code that is not a feature
    error/                  # AppException hierarchy (pure Dart)
    network/                # ApiClient (http → JSON + error mapping), providers
    storage/                # sharedPreferencesProvider
    presentation/           # Shared widgets (ErrorView), userMessageFor()
  features/
    <feature>/
      domain/
        entities/           # Immutable business objects
        repositories/       # Abstract interfaces (contracts)
        usecases/           # One class per operation, callable via call()
      data/
        datasources/        # Talk to the outside world (HTTP, prefs)
        models/             # JSON ⇄ model, model → entity
        repositories/       # *RepositoryImpl implements the domain interface
      presentation/
        providers/          # DI wiring + Notifiers (feature composition root)
        screens/            # Full pages
        widgets/            # Feature-specific widgets
test/                       # Mirrors lib/; helpers/ holds fakes and fixtures
```

Features: `weather` (current conditions, hourly, 7-day and 16-day forecasts,
the 2-hour rain nowcast, air quality and pollen), `location` (city search,
saved and reordered cities, device position and the selected city),
`settings` (timezone and units), `radar` (the weather map: radar images and
gridded forecasts), `alerts` (official weather warnings), `notifications`
(daily forecast and rain alerts) and `home_widget` (the home-screen widget).

`lib/background/background_refresh.dart` is the entry point the OS calls for
background refreshes. Riverpod isn't running there, so, like `main.dart`, it
sits outside `features/` and builds the repositories it needs itself.

## Layers and dependency direction

```
presentation  ──▶  domain  ◀──  data
      │                           ▲
      └──── (providers only) ─────┘
```

| Layer | May import | Must not import |
|---|---|---|
| **domain** | its own feature's `domain/`, `core/error/`, the Dart SDK | Flutter, Riverpod, `http`, `shared_preferences`, `geolocator`, `geocoding`, `data/`, `presentation/` |
| **data** | its own feature's `domain/` and `data/`, `core/` (not `core/presentation`), `http`, `shared_preferences`, `geolocator`, `geocoding` | `presentation/`, Flutter UI |
| **presentation** | its own feature's `domain/`, `core/`, Flutter, Riverpod | `data/` (**except** files in `presentation/providers/`) |
| **core** | Dart SDK, packages | anything under `features/` |

Rules:

1. **Dependencies point inward.** Domain is pure Dart and knows nothing about
   frameworks, JSON or storage.
2. **The repository interface lives in domain, and its implementation lives
   in data.** Use cases depend on the interface only.
3. **`presentation/providers/*_providers.dart` is each feature's composition
   root.** It is the only presentation file allowed to import `data/`, and
   only so it can construct the data sources and repositories. Screens and
   widgets never touch `data/`.
4. **Cross-feature access:** a feature may import another feature's `domain/`
   and `presentation/` (its state providers or screens for navigation). It
   never imports another feature's `data/`. For example, `weather` watches
   `selectedLocationProvider` (location) and `timezoneProvider` (settings).
5. **Entities are not JSON.** Only `data/models` know field names like
   `temperature_2m`, and models convert to entities with `toEntity()`.

## Riverpod conventions

- All DI goes through `Provider`s, typed as the **abstract** type
  (`Provider<WeatherRepository>`), so tests can swap them with
  `overrideWithValue`.
- Wiring chain per feature: `apiClientProvider` → `xRemoteDataSourceProvider`
  → `xRepositoryProvider` → `xUseCaseProvider` → `xNotifierProvider`.
- State uses `Notifier` and `AsyncNotifier` (no legacy `StateProvider` or
  `ChangeNotifier`). Async state is exposed as `AsyncValue<T>` and rendered
  with `.when` or a `switch`.
- Derived state *watches* its inputs. For example, `weatherForecastProvider`
  watches the selected location and timezone and refetches when either
  changes. Don't push updates by hand.
- Use `ref.watch` in `build`, and `ref.read` in callbacks and methods.
- Screen-scoped state uses `.autoDispose` (for example,
  `locationSearchProvider`).
- Platform singletons that need async setup (`SharedPreferences`) are created
  in `main()` and injected with `ProviderScope.overrides`.
- Riverpod's automatic retry is disabled (`retry: (_, _) => null`). Errors
  show immediately with a Retry button.

## Naming

| Thing | Convention | Example |
|---|---|---|
| Files | `snake_case.dart`, one public type per file | `weather_repository_impl.dart` |
| Entity | Plain noun | `WeatherForecast`, `Location` |
| Repository interface / impl | `XRepository` / `XRepositoryImpl` | `WeatherRepository` |
| Data source | `XRemoteDataSource` / `XLocalDataSource` | `GeocodingRemoteDataSource` |
| Model (DTO) | `XModel` / `XResponseModel` | `ForecastResponseModel` |
| Use case | Verb phrase, callable class | `GetWeatherForecast`, `SearchLocations` |
| Notifier | `XNotifier` | `TimezoneNotifier` |
| Provider | `lowerCamelCase` + `Provider` | `weatherForecastProvider` |
| Screen / widget | `XScreen` / descriptive noun | `WeatherScreen`, `CurrentWeatherCard` |
| Tests | Mirror the lib path, `_test.dart` suffix | `test/features/weather/data/…` |

## Error handling

All runtime failures are expressed as the **sealed** `AppException`
(`lib/core/error/app_exception.dart`):

| Subtype | Raised when |
|---|---|
| `NetworkException` | No connection, DNS failure, `ClientException`, timeout |
| `ServerException(statusCode)` | Non-2xx response (message = Open-Meteo `reason`) |
| `ParseException` | Invalid JSON, wrong shape, missing field, bad date |
| `StorageException` | `SharedPreferences` write failed |
| `DeviceLocationException(reason)` | Location services off, permission denied, or no position fix |

Rules:

1. **Data is the translation boundary.** `ApiClient` and the data sources
   catch low-level errors (`ClientException`, `TimeoutException`,
   `FormatException`, `TypeError` from bad casts, using `parseOrThrow`) and
   rethrow an `AppException`, with the original error in `cause`. Nothing
   else leaves the data layer.
2. **Domain and presentation never catch `http`/`dart:io` types.** They only
   ever see `AppException`.
3. **Don't return null or sentinel values for failure.** Throw. Riverpod's
   `AsyncValue` turns the throw into `AsyncError`.
4. **Show errors with `userMessageFor(error)`**, an exhaustive `switch` over
   the sealed type. Adding a subtype is a compile error until the UI handles
   it.
5. **Programming errors are not `AppException`s.** An invalid argument, like
   an unsupported timezone, throws `ArgumentError`, and a bug should crash
   loudly in debug.

6. **Caches are best effort.** `WeatherLocalDataSource` never throws.
   `WeatherRepositoryImpl` falls back to it when a download fails and marks the
   result `isStale`, which the UI must show. If nothing usable is saved, the
   original exception is rethrown.

## Units and times

- Entities always hold metric values and wall-clock times in the forecast's
  timezone. Convert only for display, with the functions in
  `weather_formatters.dart` and the user's `UnitPreferences`.
- The timezone also decides which hours belong to which day, so the default is
  the location's own (`auto`).

## Testing

`flutter test` must be green before every commit.

| Layer | What to test | How |
|---|---|---|
| core | `ApiClient` status, JSON, and timeout mapping | `MockClient` from `package:http/testing.dart` |
| domain | Use case rules (such as the 3-character search minimum), WMO code mapping | Hand-written fakes of repository interfaces (`test/helpers/fakes.dart`) |
| data | Exact request URL and parameters, JSON → entity, malformed JSON → `ParseException` | `MockClient` + JSON fixtures (`test/helpers/fixtures.dart`) |
| data (local) | Persistence round-trip | `SharedPreferences.setMockInitialValues` |
| presentation (state) | Notifier behaviour: debounce, stale responses, refetch on dependency change | `ProviderContainer.test(overrides: …)`, `fake_async` for timers |
| presentation (UI) | Key flows end to end with fake repositories | `testWidgets` + `ProviderScope(overrides: …)` |
| architecture | The import rules above | `test/architecture_test.dart` |

Guidelines:

- Prefer **fakes over mocks**: implement the domain interface in a few lines.
  No mocking library is needed.
- Override at the **repository** level in presentation tests, so the real use
  cases and notifiers run.
- Tests never hit the real network.
- Control time with `fake_async`. Never use `sleep` or real delays.
- Every bug fix comes with a test that fails without it.
