import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/unused_consumer_widget.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(UnusedConsumerWidgetTest);
  });
}

@reflectiveTest
class UnusedConsumerWidgetTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = UnusedConsumerWidget();
    super.setUp();
  }

  Future<void> test_unusedRefAndHooks() async {
    await assertDiagnostics(
      r'''
class ConsumerWidget {}
class HookConsumerWidget {}
class Page extends ConsumerWidget {
  int build(dynamic ref) => 0;
}
class Panel extends HookConsumerWidget {
  int build(dynamic ref) {
    return 0;
  }
}
''',
      [lint(58, 4), lint(127, 5)],
    );
  }

  Future<void> test_hookOnConsumerAndLowercaseUsePrefix() async {
    await assertDiagnostics(
      r'''
class ConsumerWidget {}
class HookConsumerWidget {}
int useState(int value) => value;
int user() => 0;

class Page extends ConsumerWidget {
  int build(dynamic ref) => useState(0);
}
class Panel extends HookConsumerWidget {
  int build(dynamic ref) => user();
}
''',
      [lint(110, 4), lint(189, 5)],
    );
  }

  Future<void> test_readOrWatch() async {
    await assertNoDiagnostics(r'''
class ConsumerWidget {}
class Reader extends ConsumerWidget {
  int build(dynamic ref) => ref.read('a');
}
class Watcher extends ConsumerWidget {
  int build(dynamic ref) {
    return ref.watch('b');
  }
}
''');
  }

  Future<void> test_hookConsumerWithHookOrRefOrBoth() async {
    await assertNoDiagnostics(r'''
class HookConsumerWidget {}
int useState(int value) => value;

class HooksOnly extends HookConsumerWidget {
  int build(dynamic ref) => useState(0);
}
class RefOnly extends HookConsumerWidget {
  int build(dynamic ref) => ref.watch('a');
}
class Both extends HookConsumerWidget {
  int build(dynamic ref) {
    final value = useState(0);
    return ref.watch(value);
  }
}
''');
  }

  Future<void> test_otherWidgetClassesAndMissingBuild() async {
    await assertNoDiagnostics(r'''
class ConsumerWidget {}
class StatelessWidget {}
class HookWidget {}
class Base extends ConsumerWidget {}
class Page extends StatelessWidget {
  int build() => 0;
}
class Panel extends HookWidget {
  int build() => 0;
}
''');
  }

  Future<void> test_appliesUnderTestDirectory() async {
    final path = '$testPackageTestPath/page_test.dart';
    newFile(path, r'''
class ConsumerWidget {}
class Page extends ConsumerWidget {
  int build(dynamic ref) => 0;
}
''');
    await assertDiagnosticsInFile(path, [lint(30, 4)]);
  }
}
