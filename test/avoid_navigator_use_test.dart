import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/avoid_navigator_use.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidNavigatorUseTest);
  });
}

@reflectiveTest
class AvoidNavigatorUseTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidNavigatorUse();
    super.setUp();
    newFile('$testPackageLibPath/navigator.dart', r'''
class Navigator {
  static State of(Object context) => State();
  static State? maybeOf(Object context) => null;
  static void push(Object context, String route) {}
  static void pop(Object context) {}
  static void pushNamed(Object context, String route) {}
  static const defaultRouteName = '/';
}

class State {
  void pop() {}
}
''');
  }

  Future<void> test_directAccess() async {
    await assertDiagnostics(
      r'''
import 'navigator.dart';

void demo(Object context) {
  Navigator.of(context).pop();
  Navigator.maybeOf(context)?.pop();
  Navigator.push(context, 'route');
  Navigator.pop(context);
  Navigator.pushNamed(context, '/foo');
}
const name = Navigator.defaultRouteName;
''',
      [
        lint(56, 21),
        lint(87, 26),
        lint(124, 32),
        lint(160, 22),
        lint(186, 36),
        lint(239, 26),
      ],
    );
  }

  Future<void> test_otherReceivers() async {
    await assertNoDiagnostics(r'''
class Router {
  static const defaultRouteName = '/';
  static void of(Object context) {}
}
void demo(dynamic context) {
  Router.of(context);
  context.push(Router.defaultRouteName);
  context.pop();
}
''');
  }

  Future<void> test_excludedFiles() async {
    for (final path in [
      '$testPackageLibPath/gen/routes.dart',
      '$testPackageLibPath/routes.g.dart',
      '$testPackageLibPath/routes.freezed.dart',
      '$testPackageTestPath/routes_test.dart',
    ]) {
      newFile(path, r'''
class Navigator {
  static void pop() {}
}
void demo() => Navigator.pop();
''');
      await assertNoDiagnosticsInFile(path);
    }
  }

  Future<void> test_generatedPartOfRegularLibrary() async {
    final library = '$testPackageLibPath/routes.dart';
    final part = '$testPackageLibPath/routes.g.dart';
    newFile(library, r'''
import 'navigator.dart';
part 'routes.g.dart';

void pop(Object context) => Navigator.pop(context);
''');
    newFile(part, r'''
part of 'routes.dart';
void generatedPop(Object context) => Navigator.pop(context);
''');
    await assertDiagnosticsInUnits([
      (library, [lint(76, 22)]),
      (part, []),
    ]);
  }
}
