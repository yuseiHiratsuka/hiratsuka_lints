import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/avoid_hardcoded_color_style.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidHardcodedColorStyleTest);
  });
}

@reflectiveTest
class AvoidHardcodedColorStyleTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidHardcodedColorStyle();
    super.setUp();
  }

  Future<void> test_directAndConstConstructors() async {
    await assertDiagnostics(
      r'''
class Color {
  const Color(int value);
}
class TextStyle {
  const TextStyle({double? fontSize});
}
void build() {
  Color(0xFF000000);
  const Color(0xFFFFFFFF);
  TextStyle(fontSize: 14);
  const TextStyle();
}
class Styles {
  static const background = Color(0xFFEEEEEE);
  static const title = TextStyle(fontSize: 20);
}
''',
      [
        lint(118, 17),
        lint(139, 23),
        lint(166, 23),
        lint(193, 17),
        lint(257, 17),
        lint(299, 23),
      ],
    );
  }

  Future<void> test_appColorsFieldAndMethod() async {
    await assertDiagnostics(
      r'''
class AppColors {
  static const primary = 0;
  static int resolve() => primary;
}
class Page {
  static const background = AppColors.primary;
}
int color() => AppColors.resolve();
''',
      [lint(124, 17), lint(160, 19)],
    );
  }

  Future<void> test_otherConstructorsAndReceivers() async {
    await assertNoDiagnostics(r'''
class Key {
  Key(String name);
}
class Refs {
  static const name = 'key';
  static int resolve() => 1;
}
final key = Key(Refs.name);
final value = Refs.resolve();
''');
  }

  Future<void> test_themeDefinitions() async {
    final path = '$testPackageLibPath/core/themes/colors.dart';
    newFile(path, r'''
class Color {
  const Color(int value);
}
class AppColors {
  static const primary = Color(0xFF000000);
}
const background = AppColors.primary;
''');
    await assertNoDiagnosticsInFile(path);
  }
}
