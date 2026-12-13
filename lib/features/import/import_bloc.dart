import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../data/data_repository.dart';
import '../../data/spreadsheet/workbook.dart';
import '../../data/spreadsheet/workbook_parser.dart';

part 'import_bloc.freezed.dart';

@freezed
sealed class ImportEvent with _$ImportEvent {
  const factory ImportEvent.filePicked(String name, Uint8List bytes) =
      FilePicked;
  const factory ImportEvent.kindChanged(
    int sheet,
    int column,
    ColumnKind kind,
  ) = KindChanged;
  const factory ImportEvent.keyChanged(int sheet, int? column) = KeyChanged;
  const factory ImportEvent.confirmed() = Confirmed;

  /// Choose the file's value for these conflicts, or keep the edit.
  const factory ImportEvent.conflictsChosen(
    Set<String> ids, {
    required bool useFile,
  }) = ConflictsChosen;
}

@freezed
sealed class ImportState with _$ImportState {
  const factory ImportState.working(String message) = ImportWorking;
  const factory ImportState.review(ParsedWorkbook workbook) = ImportReview;
  const factory ImportState.conflicts(
    ParsedWorkbook workbook,
    List<Conflict> conflicts,
    Set<String> useFile,
  ) = ImportConflicts;
  const factory ImportState.done(String message) = ImportDone;
  const factory ImportState.failure(String message) = ImportFailure;
}

/// Imports a new dataset, or updates [datasetId] when it is given.
class ImportBloc extends Bloc<ImportEvent, ImportState> {
  ImportBloc(this.repository, {this.datasetId})
    : super(const ImportState.working('Reading the file…')) {
    on<FilePicked>(_onFilePicked);
    on<KindChanged>((event, emit) {
      _editSheet(emit, event.sheet, (sheet) {
        final columns = [...sheet.columns];
        columns[event.column] = columns[event.column].copyWith(
          kind: event.kind,
        );
        final updated = sheet.copyWith(columns: columns);
        // A new kind changes normalization, which can make the key ambiguous.
        final key = updated.keyColumn;
        return key != null && !canBeKey(updated, key)
            ? updated.copyWith(keyColumn: null)
            : updated;
      });
    });
    on<KeyChanged>(
      (event, emit) => _editSheet(
        emit,
        event.sheet,
        (sheet) => sheet.copyWith(keyColumn: event.column),
      ),
    );
    on<Confirmed>(_onConfirmed);
    on<ConflictsChosen>((event, emit) {
      final current = state;
      if (current is! ImportConflicts) return;
      emit(
        current.copyWith(
          useFile: event.useFile
              ? {...current.useFile, ...event.ids}
              : current.useFile.difference(event.ids),
        ),
      );
    });
  }

  final DataRepository repository;
  final String? datasetId;

  Future<void> _onFilePicked(
    FilePicked event,
    Emitter<ImportState> emit,
  ) async {
    try {
      final workbook = await compute(parseWorkbook, (event.name, event.bytes));
      final id = datasetId;
      if (id == null) {
        emit(ImportState.review(workbook));
      } else {
        emit(const ImportState.working('Comparing…'));
        final conflicts = await repository.findConflicts(id, workbook);
        if (conflicts.isEmpty) {
          await _update(emit, id, workbook, const {});
        } else {
          emit(ImportState.conflicts(workbook, conflicts, const {}));
        }
      }
    } catch (e) {
      emit(ImportState.failure('$e'));
    }
  }

  void _editSheet(
    Emitter<ImportState> emit,
    int index,
    ParsedSheet Function(ParsedSheet) edit,
  ) {
    final current = state;
    if (current is! ImportReview) return;
    final sheets = [...current.workbook.sheets];
    sheets[index] = edit(sheets[index]);
    emit(ImportState.review(current.workbook.copyWith(sheets: sheets)));
  }

  Future<void> _update(
    Emitter<ImportState> emit,
    String id,
    ParsedWorkbook workbook,
    Set<String> useFile,
  ) async {
    emit(const ImportState.working('Updating…'));
    final summary = await repository.updateDataset(
      id,
      workbook,
      useFile: useFile,
    );
    emit(ImportState.done(summary.toString()));
  }

  Future<void> _onConfirmed(Confirmed event, Emitter<ImportState> emit) async {
    final current = state;
    if (current is ImportConflicts) {
      try {
        await _update(emit, datasetId!, current.workbook, current.useFile);
      } catch (e) {
        emit(ImportState.failure('Could not update: $e'));
      }
      return;
    }
    if (current is! ImportReview) return;
    final workbook = current.workbook;
    emit(const ImportState.working('Saving…'));
    try {
      final name = workbook.fileName.replaceFirst(RegExp(r'\.[^.]*$'), '');
      await repository.importWorkbook(workbook, name);
      final rows = [
        for (final sheet in workbook.sheets)
          '${sheet.name}: ${sheet.rows.length} rows',
      ];
      emit(ImportState.done(rows.join('\n')));
    } catch (e) {
      emit(ImportState.failure('Could not save: $e'));
    }
  }
}
