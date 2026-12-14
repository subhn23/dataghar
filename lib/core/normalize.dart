import '../data/spreadsheet/workbook.dart';

final _whitespace = RegExp(r'\s+');

/// Cleaned copy of a cell, used for keys and matching. The original is stored
/// untouched.
String normalize(Object? value, ColumnKind kind) {
  if (value == null) return '';
  final text = displayValue(value).trim().toUpperCase();
  return text.replaceAll(_whitespace, kind == ColumnKind.code ? '' : ' ');
}

/// How a stored value is shown: whole doubles lose their `.0`.
String displayValue(Object? value) {
  if (value == null) return '';
  if (value is double && value.isFinite && value == value.truncateToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toString();
}
