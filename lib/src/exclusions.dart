import 'package:analyzer/analysis_rule/rule_context.dart';

/// Check the file being visited, since a library can include generated parts.
bool isExcluded(RuleContext context, {bool excludeThemes = false}) {
  final file = (context.currentUnit ?? context.definingUnit).file;
  final root = context.package?.root;
  final path = root == null
      ? file.path
      : file.provider.pathContext.relative(file.path, from: root.path);
  final normalized = '/${path.replaceAll(r'\', '/')}';
  return normalized.contains('/test/') ||
      normalized.contains('/lib/gen/') ||
      normalized.endsWith('.g.dart') ||
      normalized.endsWith('.freezed.dart') ||
      (excludeThemes && normalized.contains('/lib/core/themes/'));
}
