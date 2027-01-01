import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:home_widget/home_widget.dart';

import '../../domain/entities/home_widget_content.dart';

/// Shares the latest weather with the native home-screen widgets.
class HomeWidgetDataSource {
  const HomeWidgetDataSource();

  /// Shared with the iOS widget extension. Both targets need this App Group.
  static const iOSAppGroup = 'group.com.example.weatherApp';
  static const iOSWidgetKind = 'WeatherWidget';
  static const androidProvider = 'com.example.weather_app.WeatherWidgetProvider';

  Future<void> save(HomeWidgetContent content) async {
    try {
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        await HomeWidget.setAppGroupId(iOSAppGroup);
      }
      await Future.wait([
        HomeWidget.saveWidgetData<String>('location', content.location),
        HomeWidget.saveWidgetData<String>('temperature', content.temperature),
        HomeWidget.saveWidgetData<String>('condition', content.condition),
        HomeWidget.saveWidgetData<String>('highLow', content.highLow),
        HomeWidget.saveWidgetData<String>('updated', content.updated),
        HomeWidget.saveWidgetData<String>('symbol', content.symbol),
      ]);
      await HomeWidget.updateWidget(
        iOSName: iOSWidgetKind,
        qualifiedAndroidName: androidProvider,
      );
    } on PlatformException {
      // Best effort: the app works the same without a widget.
    } on MissingPluginException {
      // Best effort, as above.
    }
  }
}
