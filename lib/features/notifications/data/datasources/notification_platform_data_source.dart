import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:workmanager/workmanager.dart';

/// The background refresh's ID. On iOS it must match the one registered in
/// `AppDelegate.swift` and listed in `Info.plist`.
const backgroundRefreshTask = 'com.example.weatherApp.refresh';

/// Wraps the local-notifications and background-work plugins.
class NotificationPlatformDataSource {
  NotificationPlatformDataSource({
    FlutterLocalNotificationsPlugin? notifications,
    Workmanager? workmanager,
  })  : _notifications = notifications ?? FlutterLocalNotificationsPlugin(),
        _workmanager = workmanager ?? Workmanager();

  final FlutterLocalNotificationsPlugin _notifications;
  final Workmanager _workmanager;
  bool _initialized = false;

  static const _channel = AndroidNotificationDetails(
    'weather',
    'Weather',
    channelDescription: 'Daily forecasts and rain alerts',
  );

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _notifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        // Permission is asked for only when the user turns a notification on.
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );
    _initialized = true;
  }

  Future<bool> requestPermission() async {
    try {
      await _ensureInitialized();
      final granted = switch (defaultTargetPlatform) {
        TargetPlatform.android => await _notifications
            .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin>()
            ?.requestNotificationsPermission(),
        TargetPlatform.iOS => await _notifications
            .resolvePlatformSpecificImplementation<
                IOSFlutterLocalNotificationsPlugin>()
            ?.requestPermissions(alert: true, sound: true),
        _ => false,
      };
      return granted ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> show({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      await _ensureInitialized();
      await _notifications.show(
        id: id,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: _channel,
          iOS: DarwinNotificationDetails(),
        ),
      );
    } on PlatformException {
      // Best effort.
    } on MissingPluginException {
      // Best effort.
    }
  }

  Future<void> setBackgroundChecks({required bool enabled}) async {
    try {
      if (enabled) {
        await _workmanager.registerPeriodicTask(
          backgroundRefreshTask,
          backgroundRefreshTask,
          // The OS treats this as a hint, and may run it less often.
          frequency: const Duration(minutes: 30),
          constraints: Constraints(networkType: NetworkType.connected),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.update,
        );
      } else {
        await _workmanager.cancelByUniqueName(backgroundRefreshTask);
      }
    } on PlatformException {
      // Best effort.
    } on MissingPluginException {
      // Best effort.
    }
  }
}
