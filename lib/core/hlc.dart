/// Hybrid logical clock: wall time plus a counter, so that stamps from one
/// device always increase even if its wall clock steps back.
class Hlc {
  Hlc(this.deviceId, {String? last, int Function()? now})
    : _now = now ?? (() => DateTime.now().millisecondsSinceEpoch) {
    if (last != null) {
      final parts = last.split('-');
      _millis = int.parse(parts[0]);
      _counter = int.parse(parts[1]);
    }
  }

  final String deviceId;
  final int Function() _now;
  int _millis = 0;
  int _counter = 0;

  /// Sortable as text.
  String next() {
    final wall = _now();
    if (wall > _millis) {
      _millis = wall;
      _counter = 0;
    } else {
      _counter++;
    }
    return '${_millis.toString().padLeft(15, '0')}-'
        '${_counter.toString().padLeft(9, '0')}-$deviceId';
  }
}
