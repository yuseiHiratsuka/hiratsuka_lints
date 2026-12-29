import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';

void main() {
  test(
    'dart analyze loads all six warnings by default',
    () async {
      final app = Directory.systemTemp.createTempSync('hiratsuka_lints_');
      addTearDown(() => app.deleteSync(recursive: true));

      File('${app.path}/pubspec.yaml').writeAsStringSync('''
name: consumer
environment:
  sdk: ^3.11.0
''');
      File('${app.path}/analysis_options.yaml').writeAsStringSync('''
plugins:
  hiratsuka_lints:
    path: ${jsonEncode(Directory.current.path)}
''');
      File('${app.path}/main.dart').writeAsStringSync(r'''
class Navigator {
  static void pop() {}
}
class Widget {}
class ConsumerWidget {}
class Color {}
class NetworkImage {
  NetworkImage(String url);
}

class Page extends ConsumerWidget {
  Widget build(Object ref) => header();
  Widget header() => Widget();
}

void main() {
  Color();
  print('assets/logo.png');
  NetworkImage('https://example.com/logo.png');
  Navigator.pop();
  // ignore: hiratsuka_lints/avoid_navigator_use
  Navigator.pop();
}
''');

      Future<ProcessResult> dart(List<String> args) => Process.run(
        Platform.resolvedExecutable,
        args,
        workingDirectory: app.path,
      );

      final get = await dart(['pub', 'get', '--offline']);
      expect(get.exitCode, 0, reason: get.stderr);
      final result = await dart(['analyze', '--format=machine']);
      expect(result.exitCode, 2, reason: '${result.stdout}\n${result.stderr}');

      final lines = const LineSplitter().convert(result.stdout as String);
      expect(
        lines.map((line) {
          final fields = line.split('|');
          return (fields.first, fields[2].toLowerCase());
        }),
        unorderedEquals([
          ('WARNING', 'avoid_hardcoded_color_style'),
          ('WARNING', 'unused_consumer_widget'),
          ('WARNING', 'avoid_widget_helper_methods'),
          ('WARNING', 'avoid_hardcoded_asset_path'),
          ('WARNING', 'avoid_navigator_use'),
          ('WARNING', 'prefer_cached_network_image'),
        ]),
      );
    },
    // The first run resolves and compiles the plugin in the analyzer's cache.
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
