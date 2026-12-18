import 'package:material_ui/material_ui.dart';

import '../error/app_exception.dart';

/// Maps any error to a message suitable for end users. The `switch` is
/// exhaustive over the sealed [AppException] hierarchy.
String userMessageFor(Object error) {
  if (error is! AppException) return 'Something went wrong. Please try again.';
  return switch (error) {
    NetworkException() =>
      'No connection. Check your internet and try again.',
    ServerException(:final statusCode) =>
      'The weather service is unavailable (${statusCode ?? 'unknown'}).',
    ParseException() => 'Received unexpected data from the weather service.',
    StorageException() => 'Could not save your settings on this device.',
    DeviceLocationException(:final reason) => switch (reason) {
      DeviceLocationFailure.servicesDisabled =>
        'Location is turned off. Turn it on in your device settings.',
      DeviceLocationFailure.permissionDenied =>
        'Location access is off for this app. Allow it in your device '
            'settings, or search for a city.',
      DeviceLocationFailure.unavailable =>
        'Could not find your location. Please try again.',
    },
  };
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, this.onRetry});

  final Object error;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cloud_off,
              size: 48,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(userMessageFor(error), textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
