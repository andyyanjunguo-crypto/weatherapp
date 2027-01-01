import '../entities/home_widget_content.dart';
import '../repositories/home_widget_repository.dart';

class UpdateHomeWidget {
  const UpdateHomeWidget(this._repository);

  final HomeWidgetRepository _repository;

  Future<void> call(HomeWidgetContent content) => _repository.update(content);
}
