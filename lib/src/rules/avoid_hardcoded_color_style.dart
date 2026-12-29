import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../exclusions.dart';

class AvoidHardcodedColorStyle extends AnalysisRule {
  AvoidHardcodedColorStyle()
    : super(name: _code.lowerCaseName, description: _code.problemMessage);

  static const _code = LintCode(
    'avoid_hardcoded_color_style',
    'Color / TextStyle の直接生成や AppColors の参照は禁止です。lib/core/themes/ でテーマ定義し、Theme.of(context) 経由で参照してください。',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addPrefixedIdentifier(this, visitor)
      ..addPropertyAccess(this, visitor)
      ..addMethodInvocation(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;
  final RuleContext context;

  _Visitor(this.rule, this.context);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName == 'Color' || typeName == 'TextStyle') {
      _report(node);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    _checkAppColors(node.prefix, node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    _checkAppColors(node.target, node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    _checkAppColors(node.target, node);
  }

  void _checkAppColors(Expression? target, AstNode node) {
    if (target is SimpleIdentifier && target.name == 'AppColors') {
      _report(node);
    }
  }

  void _report(AstNode node) {
    if (!isExcluded(context, excludeThemes: true)) {
      rule.reportAtNode(node);
    }
  }
}
