import 'package:flutter_test/flutter_test.dart';
import 'package:weather_app/core/error/app_exception.dart';
import 'package:weather_app/core/presentation/error_view.dart';

void main() {
  group('userMessageFor', () {
    test('has a specific message for every AppException subtype', () {
      expect(userMessageFor(const NetworkException('x')),
          contains('No connection'));
      expect(userMessageFor(const ServerException('x', statusCode: 503)),
          contains('503'));
      expect(userMessageFor(const ParseException('x')),
          contains('unexpected data'));
      expect(userMessageFor(const StorageException('x')),
          contains('Could not save'));
      for (final (reason, text) in [
        (DeviceLocationFailure.servicesDisabled, 'turned off'),
        (DeviceLocationFailure.permissionDenied, 'Allow it'),
        (DeviceLocationFailure.unavailable, 'Could not find your location'),
      ]) {
        expect(userMessageFor(DeviceLocationException('x', reason)),
            contains(text));
      }
    });

    test('falls back to a generic message for other errors', () {
      expect(userMessageFor(StateError('x')), 'Something went wrong. Please try again.');
    });
  });
}
