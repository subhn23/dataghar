import 'dart:js_interop';
import 'dart:js_interop_unsafe';

String get role => Uri.base.queryParameters['role']!;

// The console is the only channel out of the page for the test runner.
// ignore: avoid_print
void log(String text) => print('SPIKE $text');

Future<void> publish(String name, String code) async => log('$name $code');

/// The runner sets `window.spikeIn` to the other side's code.
Future<String> receive(String name) async {
  while (true) {
    final value = globalContext.getProperty<JSString?>('spikeIn'.toJS);
    if (value != null) return value.toDart;
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
}

Future<void> finish() async {}
