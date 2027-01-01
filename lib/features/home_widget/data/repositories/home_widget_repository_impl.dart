import '../../domain/entities/home_widget_content.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../datasources/home_widget_data_source.dart';

class HomeWidgetRepositoryImpl implements HomeWidgetRepository {
  const HomeWidgetRepositoryImpl(this._dataSource);

  final HomeWidgetDataSource _dataSource;

  @override
  Future<void> update(HomeWidgetContent content) => _dataSource.save(content);
}
