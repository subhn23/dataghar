import 'package:freezed_annotation/freezed_annotation.dart';

part 'workbook.freezed.dart';

enum ColumnKind { text, code, number, date, boolean }

@freezed
abstract class ParsedColumn with _$ParsedColumn {
  const factory ParsedColumn({required String name, required ColumnKind kind}) =
      _ParsedColumn;
}

@freezed
abstract class ParsedSheet with _$ParsedSheet {
  const factory ParsedSheet({
    required String name,
    required List<ParsedColumn> columns,

    /// One list per data row, as long as [columns]. Values are String, num,
    /// bool or null; dates are ISO 8601 strings.
    required List<List<Object?>> rows,
    int? keyColumn,
  }) = _ParsedSheet;
}

@freezed
abstract class ParsedWorkbook with _$ParsedWorkbook {
  const factory ParsedWorkbook({
    required String fileName,
    required List<ParsedSheet> sheets,
  }) = _ParsedWorkbook;
}
