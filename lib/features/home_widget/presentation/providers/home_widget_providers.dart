import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/home_widget_data_source.dart';
import '../../data/repositories/home_widget_repository_impl.dart';
import '../../domain/repositories/home_widget_repository.dart';
import '../../domain/usecases/update_home_widget.dart';

// --- Dependency wiring (this file is the feature's composition root) -------

final homeWidgetRepositoryProvider = Provider<HomeWidgetRepository>(
  (ref) => const HomeWidgetRepositoryImpl(HomeWidgetDataSource()),
);

final updateHomeWidgetProvider = Provider<UpdateHomeWidget>(
  (ref) => UpdateHomeWidget(ref.watch(homeWidgetRepositoryProvider)),
);
