import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:hiratsuka_lints/src/rules/prefer_cached_network_image.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(PreferCachedNetworkImageTest);
  });
}

@reflectiveTest
class PreferCachedNetworkImageTest extends AnalysisRuleTest {
  @override
  void setUp() {
    rule = PreferCachedNetworkImage();
    super.setUp();
  }

  Future<void> test_networkConstructors() async {
    await assertDiagnostics(
      r'''
class Image {
  Image.network(String url);
}
class NetworkImage {
  NetworkImage(String url);
}
void load(String url) {
  Image.network(url);
  NetworkImage(url);
  NetworkImage.new(url);
}
''',
      [
        lint(122, 18, correctionContains: 'CachedNetworkImage'),
        lint(144, 17, correctionContains: 'CachedNetworkImageProvider'),
        lint(165, 21),
      ],
    );
  }

  Future<void> test_cachedImagesAndAssets() async {
    await assertNoDiagnostics(r'''
class Image {
  Image.asset(String path);
}
class AssetImage {
  AssetImage(String path);
}
class CachedNetworkImage {
  CachedNetworkImage({required String imageUrl});
}
class CachedNetworkImageProvider {
  CachedNetworkImageProvider(String url);
}
void load(String url) {
  CachedNetworkImage(imageUrl: url);
  CachedNetworkImageProvider(url);
  Image.asset('logo.png');
  AssetImage('logo.png');
}
''');
  }
}
