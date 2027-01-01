import '../entities/home_widget_content.dart';

abstract interface class HomeWidgetRepository {
  /// Best effort: never throws, for example when no widget is installed.
  Future<void> update(HomeWidgetContent content);
}
