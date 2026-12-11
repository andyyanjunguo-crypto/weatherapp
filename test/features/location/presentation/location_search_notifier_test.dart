import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/features/location/domain/entities/location.dart';
import 'package:weather_app/features/location/presentation/providers/location_providers.dart';

import '../../../helpers/fakes.dart';

void main() {
  const debounce = Duration(milliseconds: 400);
  late FakeLocationRepository repo;

  /// Runs [body] in fake time with a container whose search provider is kept
  /// alive for the whole test.
  void runFake(void Function(FakeAsync async, ProviderContainer c) body) {
    fakeAsync((async) {
      final container = ProviderContainer(
        overrides: [
          locationRepositoryProvider.overrideWithValue(repo),
          searchDebounceProvider.overrideWithValue(debounce),
        ],
        retry: (_, _) => null,
      );
      final sub = container.listen(locationSearchProvider, (_, _) {});
      body(async, container);
      sub.close();
      container.dispose();
      async.flushTimers();
    });
  }

  LocationSearchNotifier notifier(ProviderContainer c) =>
      c.read(locationSearchProvider.notifier);
  AsyncValue<List<Location>> state(ProviderContainer c) =>
      c.read(locationSearchProvider);

  setUp(() => repo = FakeLocationRepository(results: [paris]));

  test('starts empty', () {
    runFake((async, c) => expect(state(c), const AsyncData<List<Location>>([])));
  });

  test('waits for the debounce period before searching', () {
    runFake((async, c) {
      notifier(c).onQueryChanged('Paris');

      async.elapse(debounce - const Duration(milliseconds: 1));
      expect(repo.queries, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(repo.queries, ['Paris']);
      expect(state(c).value, [paris]);
    });
  });

  test('sends only the last query when typing quickly', () {
    runFake((async, c) {
      for (final q in ['Par', 'Pari', 'Paris']) {
        notifier(c).onQueryChanged(q);
        async.elapse(const Duration(milliseconds: 150));
      }
      async.elapse(debounce);

      expect(repo.queries, ['Paris']);
    });
  });

  test('never searches below 3 characters and clears results', () {
    runFake((async, c) {
      notifier(c).onQueryChanged('Paris');
      async.elapse(debounce);
      expect(state(c).value, [paris]);

      notifier(c).onQueryChanged('Pa');
      async.elapse(debounce * 2);

      expect(repo.queries, ['Paris']);
      expect(state(c).value, isEmpty);
    });
  });

  test('cancels a pending search when the query becomes too short', () {
    runFake((async, c) {
      notifier(c).onQueryChanged('Paris');
      async.elapse(const Duration(milliseconds: 100));
      notifier(c).onQueryChanged('P');
      async.elapse(debounce * 2);

      expect(repo.queries, isEmpty);
    });
  });

  test('shows loading while the request is in flight', () {
    runFake((async, c) {
      final response = Completer<List<Location>>();
      repo.pending.add(response);

      notifier(c).onQueryChanged('Paris');
      async.elapse(debounce);
      expect(state(c), isA<AsyncLoading<List<Location>>>());

      response.complete([paris]);
      async.flushMicrotasks();
      expect(state(c).value, [paris]);
    });
  });

  test('ignores a stale response that arrives after a newer one', () {
    runFake((async, c) {
      final slow = Completer<List<Location>>();
      final fast = Completer<List<Location>>();
      repo.pending.addAll([slow, fast]);

      notifier(c).onQueryChanged('Lon');
      async.elapse(debounce);
      notifier(c).onQueryChanged('Paris');
      async.elapse(debounce);

      fast.complete([paris]);
      async.flushMicrotasks();
      slow.complete([Location.london]);
      async.flushMicrotasks();

      expect(repo.queries, ['Lon', 'Paris']);
      expect(state(c).value, [paris]);
    });
  });

  test('exposes failures as AsyncError', () {
    runFake((async, c) {
      repo.error = const NetworkException('offline');
      notifier(c).onQueryChanged('Paris');
      async.elapse(debounce);

      expect(
        state(c),
        isA<AsyncError<List<Location>>>()
            .having((s) => s.error, 'error', isA<NetworkException>()),
      );
    });
  });

  test('selectedLocationProvider defaults to London and can be changed', () {
    final container = ProviderContainer.test();
    expect(container.read(selectedLocationProvider), Location.london);

    container.read(selectedLocationProvider.notifier).select(paris);
    expect(container.read(selectedLocationProvider), paris);
  });
}
