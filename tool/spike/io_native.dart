import 'dart:io';

String get role => Platform.environment['SPIKE_ROLE']!;
String get _dir => Platform.environment['SPIKE_DIR']!;

void log(String text) => stdout.writeln('SPIKE $text');

Future<void> publish(String name, String code) async {
  File('$_dir/$name.tmp').writeAsStringSync(code);
  File('$_dir/$name.tmp').renameSync('$_dir/$name');
}

Future<String> receive(String name) async {
  final file = File('$_dir/$name');
  while (!file.existsSync()) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  return file.readAsStringSync();
}

Future<void> finish() async => exit(0);
