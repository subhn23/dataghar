import 'dart:convert';
import 'dart:typed_data';

import 'package:csv_plus/csv_plus.dart';
import 'package:excel_plus/excel_plus.dart';

import '../../core/normalize.dart';
import 'workbook.dart';

const maxFileBytes = 20 * 1024 * 1024;
const supportedExtensions = ['xlsx', 'xlsm', 'xls', 'csv'];

class WorkbookException implements Exception {
  const WorkbookException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Reads a spreadsheet file. Top-level so it can run through `compute`.
ParsedWorkbook parseWorkbook((String, Uint8List) file) {
  final (fileName, bytes) = file;
  final extension = fileName.split('.').last.toLowerCase();
  if (!supportedExtensions.contains(extension)) {
    throw WorkbookException('.$extension files are not supported yet.');
  }
  if (bytes.length > maxFileBytes) {
    throw const WorkbookException('The file is larger than 20 MB.');
  }
  final sheets = <ParsedSheet>[];
  try {
    if (extension == 'csv') {
      final name = fileName.substring(0, fileName.length - 4);
      final sheet = _toSheet(name, CsvCodec().decodeStrings(_text(bytes)));
      if (sheet != null) sheets.add(sheet);
    } else {
      final excel = Excel.decodeBytes(bytes);
      for (final entry in excel.tables.entries) {
        final sheet = _toSheet(entry.key, [
          for (final row in entry.value.rows)
            [for (final cell in row) _value(cell?.value)],
        ]);
        if (sheet != null) sheets.add(sheet);
      }
    }
  } catch (e) {
    throw WorkbookException('Could not read $fileName: $e');
  }
  if (sheets.isEmpty) {
    throw WorkbookException('$fileName has no data.');
  }
  return ParsedWorkbook(fileName: fileName, sheets: sheets);
}

String _text(Uint8List bytes) {
  String text;
  try {
    text = utf8.decode(bytes);
  } on FormatException {
    text = latin1.decode(bytes);
  }
  return text.startsWith('\uFEFF') ? text.substring(1) : text;
}

Object? _value(CellValue? value) => switch (value) {
  null => null,
  TextCellValue v => v.value.toString(),
  IntCellValue v => v.value,
  DoubleCellValue v => v.value,
  BoolCellValue v => v.value,
  DateCellValue v => _date(v.year, v.month, v.day),
  DateTimeCellValue v =>
    '${_date(v.year, v.month, v.day)}T${_time(v.hour, v.minute, v.second)}',
  TimeCellValue v => _time(v.hour, v.minute, v.second),
  FormulaCellValue v => v.cachedValue ?? '=${v.formula}',
  CellErrorValue v => v.toString(),
};

String _two(int n) => n.toString().padLeft(2, '0');
String _date(int y, int m, int d) => '$y-${_two(m)}-${_two(d)}';
String _time(int h, int m, int s) => '${_two(h)}:${_two(m)}:${_two(s)}';

bool _blank(Object? v) => v == null || (v is String && v.trim().isEmpty);

/// The first non-empty row holds the column names.
ParsedSheet? _toSheet(String name, List<List<Object?>> grid) {
  final filled = grid.where((row) => !row.every(_blank)).toList();
  if (filled.isEmpty) return null;
  final header = filled.first;
  final data = filled.skip(1).toList();

  // Keep a column if it has a name or any value.
  var width = 0;
  for (final row in filled) {
    if (row.length > width) width = row.length;
  }
  // An empty string (from CSV) is stored the same way as a missing cell.
  Object? at(List<Object?> row, int i) =>
      i < row.length && row[i] != '' ? row[i] : null;
  final kept = [
    for (var i = 0; i < width; i++)
      if (filled.any((row) => !_blank(at(row, i)))) i,
  ];

  final used = <String>{};
  final names = <String>[];
  for (final i in kept) {
    final raw = displayValue(at(header, i)).trim();
    final base = raw.isEmpty ? 'Column ${i + 1}' : raw;
    var unique = base;
    for (var n = 2; !used.add(unique.toLowerCase()); n++) {
      unique = '$base ($n)';
    }
    names.add(unique);
  }

  final rows = [
    for (final row in data) [for (final i in kept) at(row, i)],
  ];
  final columns = [
    for (var c = 0; c < kept.length; c++)
      ParsedColumn(name: names[c], kind: _guessKind(rows.map((r) => r[c]))),
  ];
  final sheet = ParsedSheet(name: name, columns: columns, rows: rows);
  return sheet.copyWith(keyColumn: _guessKey(sheet));
}

final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}(T[\d:]+)?$');
final _plainNumber = RegExp(r'^-?(0|[1-9]\d*)(\.\d+)?$');
final _codeChars = RegExp(r'^[A-Za-z0-9 /_-]{2,30}$');
final _letter = RegExp('[A-Za-z]');
final _digit = RegExp(r'\d');

ColumnKind _guessKind(Iterable<Object?> column) {
  final values = column.where((v) => !_blank(v)).toList();
  if (values.isEmpty) return ColumnKind.text;
  bool all(bool Function(Object) test) => values.every((v) => test(v!));
  if (all((v) => v is bool)) return ColumnKind.boolean;
  if (all(
    (v) => v is num || (v is String && _plainNumber.hasMatch(v.trim())),
  )) {
    return ColumnKind.number;
  }
  if (all((v) => v is String && _isoDate.hasMatch(v))) return ColumnKind.date;
  if (all(
    (v) =>
        v is String &&
        _codeChars.hasMatch(v.trim()) &&
        _letter.hasMatch(v) &&
        _digit.hasMatch(v),
  )) {
    return ColumnKind.code;
  }
  return ColumnKind.text;
}

/// Columns that can identify a row: every value present and different.
bool canBeKey(ParsedSheet sheet, int column) {
  final seen = <String>{};
  final kind = sheet.columns[column].kind;
  return sheet.rows.isNotEmpty &&
      sheet.rows.every((row) {
        final key = normalize(row[column], kind);
        return key.isNotEmpty && seen.add(key);
      });
}

/// Only a code column is suggested: a serial number is unique too, but it
/// shifts when rows are added, so the user has to choose that deliberately.
int? _guessKey(ParsedSheet sheet) {
  for (var c = 0; c < sheet.columns.length; c++) {
    if (sheet.columns[c].kind == ColumnKind.code && canBeKey(sheet, c)) {
      return c;
    }
  }
  return null;
}
