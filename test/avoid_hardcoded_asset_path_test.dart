import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/avoid_hardcoded_asset_path.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidHardcodedAssetPathTest);
  });
}

@reflectiveTest
class AvoidHardcodedAssetPathTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidHardcodedAssetPath();
    super.setUp();
  }

  Future<void> test_assetLiteralsAndConstants() async {
    await assertDiagnostics(
      r'''
const paths = [
  'assets/images/foo.png',
  'assets/icons/bar.svg',
  'assets/fonts/noto.ttf',
  'assets/images/tutorial_slides/slide1.webp',
];
class Constants {
  static const logo = 'assets/images/logo.png';
}
''',
      [lint(18, 23), lint(45, 22), lint(71, 23), lint(98, 43), lint(186, 24)],
    );
  }

  Future<void> test_otherStringsAndInterpolatedPaths() async {
    await assertNoDiagnostics(r'''
const paths = [
  'foo.png',
  'images/foo.png',
  'https://example.com/assets/foo.png',
  '/assets/foo.png',
  'assets/',
  'assets/images',
  'assets/images/',
  'hello',
  '',
];
String pathFor(String name) => 'assets/images/$name.png';
''');
  }
}
