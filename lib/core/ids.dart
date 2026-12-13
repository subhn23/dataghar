import 'dart:math';

final _random = Random.secure();

/// Random 128-bit id, so rows created on different devices never collide.
String newId() => _hex(16);

/// Column ids are repeated in every row, so they are shorter. They only need
/// to be unique within one sheet.
String newColumnId() => _hex(6);

String _hex(int bytes) => List.generate(
  bytes,
  (_) => _random.nextInt(256).toRadixString(16).padLeft(2, '0'),
).join();
