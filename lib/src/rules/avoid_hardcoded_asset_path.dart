import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../exclusions.dart';

class AvoidHardcodedAssetPath extends AnalysisRule {
  AvoidHardcodedAssetPath()
    : super(name: _code.lowerCaseName, description: _code.problemMessage);

  static const _code = LintCode(
    'avoid_hardcoded_asset_path',
    'asset パスを文字列でハードコードしないでください。lib/gen/assets.gen.dart の Assets クラス経由で参照してください。',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addSimpleStringLiteral(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;
  final RuleContext context;

  _Visitor(this.rule, this.context);

  static final _assetPattern = RegExp(r'^assets/.+\.[a-zA-Z0-9]+$');

  @override
  void visitSimpleStringLiteral(SimpleStringLiteral node) {
    if (_assetPattern.hasMatch(node.value) && !isExcluded(context)) {
      rule.reportAtNode(node);
    }
  }
}
