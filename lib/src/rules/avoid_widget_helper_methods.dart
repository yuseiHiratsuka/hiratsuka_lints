import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../exclusions.dart';

class AvoidWidgetHelperMethods extends AnalysisRule {
  AvoidWidgetHelperMethods()
    : super(name: _code.lowerCaseName, description: _code.problemMessage);

  static const _code = LintCode(
    'avoid_widget_helper_methods',
    'Widget を返すヘルパーメソッドではなく、独立した Widget クラスに切り出してください。',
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
      ..addClassDeclaration(this, visitor)
      ..addFunctionDeclaration(this, visitor);
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;
  final RuleContext context;

  _Visitor(this.rule, this.context);

  static const _widgetSuperclasses = {
    'StatelessWidget',
    'StatefulWidget',
    'HookWidget',
    'ConsumerWidget',
    'HookConsumerWidget',
    'State',
    'ConsumerState',
  };

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superName = node.extendsClause?.superclass.name.lexeme;
    if (!_widgetSuperclasses.contains(superName) || isExcluded(context)) return;

    for (final member in node.body.members.whereType<MethodDeclaration>()) {
      if (member.isStatic || member.isGetter || member.isSetter) continue;
      final name = member.name.lexeme;
      if (name == 'build' || name == 'createState') continue;

      if (_returnsWidget(member.returnType)) {
        rule.reportAtToken(member.name);
      }
    }
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    if (node.parent is! CompilationUnit || node.isGetter || node.isSetter) {
      return;
    }
    if (_returnsWidget(node.returnType) && !isExcluded(context)) {
      rule.reportAtToken(node.name);
    }
  }

  static const _collectionTypes = {'List', 'Iterable', 'Set'};

  bool _returnsWidget(TypeAnnotation? returnType) {
    if (returnType is! NamedType) return false;
    final name = returnType.name.lexeme;
    if (name == 'Widget' || name == 'PreferredSizeWidget') return true;

    // List<Widget> / Iterable<Widget> などのコレクションも対象にする
    if (_collectionTypes.contains(name)) {
      final args = returnType.typeArguments?.arguments;
      if (args != null && args.length == 1) {
        return _returnsWidget(args.first);
      }
    }
    return false;
  }
}
