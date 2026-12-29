import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/avoid_widget_helper_methods.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(AvoidWidgetHelperMethodsTest);
  });
}

@reflectiveTest
class AvoidWidgetHelperMethodsTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = AvoidWidgetHelperMethods();
    super.setUp();
  }

  Future<void> test_privateAndPublicMethods() async {
    await assertDiagnostics(
      r'''
class Widget {}
class PreferredSizeWidget extends Widget {}
class StatelessWidget {}
class ConsumerWidget {}

class Page extends StatelessWidget {
  Widget _header() => Widget();
  PreferredSizeWidget appBar() => PreferredSizeWidget();
  Widget build() => _header();
}

class Panel extends ConsumerWidget {
  Widget section() => Widget();
}
''',
      [lint(156, 7), lint(201, 6), lint(316, 7)],
    );
  }

  Future<void> test_widgetCollectionsInState() async {
    await assertDiagnostics(
      r'''
class Widget {}
class State<T> {}
class PageState extends State<int> {
  List<Widget> tiles() => [];
  Iterable<Widget> sections() => [];
  Set<List<Widget>> groups() => {};
}
''',
      [lint(86, 5), lint(120, 8), lint(158, 6)],
    );
  }

  Future<void> test_topLevelHelpers() async {
    await assertDiagnostics(
      r'''
class Widget {}
class PreferredSizeWidget extends Widget {}
Widget _tile() => Widget();
Widget item() => _tile();
PreferredSizeWidget bar() => PreferredSizeWidget();
List<Widget> rows() => [];
''',
      [lint(67, 5), lint(95, 4), lint(134, 3), lint(179, 4)],
    );
  }

  Future<void> test_allowedMembersAndOtherClasses() async {
    await assertNoDiagnostics(r'''
class Widget {}
class StatelessWidget {}
class StatefulWidget {}

class Page extends StatelessWidget {
  Widget build() => child;
  Widget get child => Widget();
  static Widget builder() => Widget();
  List<String> labels() => [];
  String title() => 'title';
  int count() => 0;
  void update() {}
}

class Panel extends StatefulWidget {
  Widget createState() => Widget();
}

class Factory {
  Widget item() => Widget();
}
''');
  }

  Future<void> test_localFunctionsAndTopLevelExemptions() async {
    await assertNoDiagnostics(r'''
class Widget {}
Widget get tile => Widget();
String label() => 'label';
void render() {
  Widget nested() => Widget();
  nested();
}
''');
  }

  Future<void> test_helpersUnderTestDirectory() async {
    final path = '$testPackageTestPath/page_test.dart';
    newFile(path, r'''
class Widget {}
class StatelessWidget {}
class Page extends StatelessWidget {
  Widget item() => Widget();
}
Widget tile() => Widget();
''');
    await assertNoDiagnosticsInFile(path);
  }
}
