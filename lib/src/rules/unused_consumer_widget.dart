import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

class UnusedConsumerWidget extends AnalysisRule {
  UnusedConsumerWidget()
    : super(name: _code.lowerCaseName, description: _code.problemMessage);

  static const _code = LintCode(
    'unused_consumer_widget',
    'ref / hook を使っていないのに HookConsumerWidget / ConsumerWidget を継承しています。',
    correctionMessage:
        'StatelessWidget / HookWidget / ConsumerWidget のいずれか適切なものに変更してください。',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => _code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addClassDeclaration(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  _Visitor(this.rule);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final superName = node.extendsClause?.superclass.name.lexeme;
    final isHookConsumer = superName == 'HookConsumerWidget';
    if (!isHookConsumer && superName != 'ConsumerWidget') return;

    for (final member in node.body.members.whereType<MethodDeclaration>()) {
      if (member.name.lexeme != 'build') continue;

      final usage = _UsageVisitor();
      member.body.accept(usage);
      if (!usage.refUsed && !(isHookConsumer && usage.hookUsed)) {
        rule.reportAtToken(node.namePart.typeName);
      }
      return;
    }
  }
}

class _UsageVisitor extends RecursiveAstVisitor<void> {
  bool refUsed = false;
  bool hookUsed = false;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.name == 'ref') refUsed = true;
    super.visitSimpleIdentifier(node);
  }

  @override
  void visitMethodInvocation(MethodInvocation node) {
    final name = node.methodName.name;
    if (_isHookName(name)) hookUsed = true;
    super.visitMethodInvocation(node);
  }

  bool _isHookName(String name) {
    if (name.length <= 3) return false;
    if (!name.startsWith('use')) return false;
    final fourth = name.codeUnitAt(3);
    return fourth >= 0x41 && fourth <= 0x5A; // 'A'..'Z'
  }
}
