import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/dashboard/dashboard.dart';
import '../../data/data_repository.dart';
import '../../data/db/database.dart';

part 'dashboard_cubit.freezed.dart';

@freezed
abstract class DashboardState with _$DashboardState {
  const factory DashboardState({
    required DashboardConfig config,

    /// One result per widget in [config].
    required List<WidgetResult> results,
    required Map<String, SheetData> data,
  }) = _DashboardState;
}

/// One dashboard; null while loading.
class DashboardCubit extends Cubit<DashboardState?> {
  DashboardCubit(this.repository, this.dashboard) : super(null) {
    load();
  }

  final DataRepository repository;
  final Dashboard dashboard;

  Future<void> load() async {
    try {
      final config = DashboardConfig.fromJson(
        jsonDecode(dashboard.configJson) as Map<String, dynamic>,
      );
      final data = await repository.sheetData(dashboard.datasetId);
      if (!isClosed) _show(config, data);
    } catch (e, stack) {
      addError(e, stack);
    }
  }

  void _show(DashboardConfig config, Map<String, SheetData> data) => emit(
    DashboardState(
      config: config,
      data: data,
      results: [
        for (final spec in config.widgets) evaluate(spec, data[spec.sheet]),
      ],
    ),
  );

  Future<void> _change(List<WidgetSpec> Function(List<WidgetSpec>) edit) async {
    final current = state;
    if (current == null) return;
    final config = current.config.copyWith(
      widgets: edit([...current.config.widgets]),
    );
    _show(config, current.data);
    await repository.saveDashboard(dashboard.id, config);
  }

  /// Adds a widget, or replaces the one at [index].
  Future<void> put(WidgetSpec spec, {int? index}) => _change(
    (widgets) => index == null ? [...widgets, spec] : (widgets..[index] = spec),
  );

  Future<void> remove(int index) =>
      _change((widgets) => widgets..removeAt(index));

  Future<void> move(int index, int by) => _change((widgets) {
    final to = (index + by).clamp(0, widgets.length - 1);
    widgets.insert(to, widgets.removeAt(index));
    return widgets;
  });
}
