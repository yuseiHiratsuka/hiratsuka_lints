import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../exclusions.dart';

class PreferCachedNetworkImage extends AnalysisRule {
  PreferCachedNetworkImage()
    : super(name: _code.lowerCaseName, description: _code.problemMessage);

  static const _code = LintCode(
    'prefer_cached_network_image',
    'Image.network / NetworkImage は使用せず、CachedNetworkImage / CachedNetworkImageProvider を使用してください。',
    correctionMessage:
        'cached_network_image パッケージの CachedNetworkImage（または CachedNetworkImageProvider）に置き換えてください。',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addInstanceCreationExpression(this, _Visitor(this, context));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;
  final RuleContext context;

  _Visitor(this.rule, this.context);

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final constructor = node.constructorName;
    final typeName = constructor.type.name.lexeme;
    if (typeName == 'NetworkImage' ||
        (typeName == 'Image' && constructor.name?.name == 'network')) {
      if (!isExcluded(context)) rule.reportAtNode(node);
    }
  }
}
