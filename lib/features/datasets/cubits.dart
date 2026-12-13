import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/data_repository.dart';
import '../../data/db/database.dart';

/// The list of imported datasets; null while loading.
class DatasetsCubit extends Cubit<List<Dataset>?> {
  DatasetsCubit(DataRepository repository) : super(null) {
    _subscription = repository.watchDatasets().listen(emit, onError: addError);
  }

  late final StreamSubscription<List<Dataset>> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
