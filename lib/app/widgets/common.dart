import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/projects/application/project_controller.dart';
import '../../features/projects/domain/project.dart';
import '../../features/specs/domain/store_validator.dart';
import '../app.dart';
import '../providers.dart';
import 'labels.dart';

/// Conteúdo centralizado, com largura confortável em telas grandes.
class PageBody extends StatelessWidget {
  const PageBody({required this.child, this.maxWidth = 640, super.key});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: BoxConstraints(maxWidth: maxWidth),
      child: child,
    ),
  );
}

/// Barra inferior com a ação principal da etapa.
class BottomActions extends StatelessWidget {
  const BottomActions({required this.children, this.maxWidth = 640, super.key});
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surfaceContainer,
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Align(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              spacing: 12,
              overflowSpacing: 8,
              overflowAlignment: OverflowBarAlignment.end,
              children: children,
            ),
          ),
        ),
      ),
    ),
  );
}

class Message extends StatelessWidget {
  const Message({
    required this.icon,
    required this.text,
    this.title,
    this.action,
    super.key,
  });

  final IconData icon;
  final String? title;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: Icon(icon, size: 48, color: theme.colorScheme.primary),
              ),
              const SizedBox(height: 16),
              if (title case final t?) ...[
                Text(
                  t,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
              Text(text, textAlign: TextAlign.center),
              if (action case final a?) ...[const SizedBox(height: 24), a],
            ],
          ),
        ),
      ),
    );
  }
}

/// Faixa informativa com ícone.
class Notice extends StatelessWidget {
  const Notice(this.text, {this.error = false, this.trailing, super.key});
  final String text;
  final bool error;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final fg = error ? c.onErrorContainer : c.onSecondaryContainer;
    return Semantics(
      liveRegion: error,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: error ? c.errorContainer : c.secondaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                error ? Icons.error_outline : Icons.info_outline,
                size: 20,
                color: fg,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(text, style: TextStyle(color: fg))),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

class IssueList extends StatelessWidget {
  const IssueList(this.issues, {super.key});
  final List<StoreIssue> issues;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final c = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final i in issues)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  i.isError ? Icons.error : Icons.warning_amber_rounded,
                  size: 18,
                  color: i.isError ? c.error : c.onSurfaceVariant,
                ),
                const SizedBox(width: 8),
                Expanded(child: Text(issueText(t, i))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Espera o projeto carregar e trata projeto inexistente.
class ProjectGate extends ConsumerWidget {
  const ProjectGate({required this.id, required this.builder, super.key});

  final String id;
  final Widget Function(
    BuildContext context,
    ProjectState state,
    Project project,
    ProjectController controller,
  )
  builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(projectProvider(id).select((s) => s.saveFailed), (_, failed) {
      if (failed) showMessage(context, context.l10n.saveFailed);
    });
    final state = ref.watch(projectProvider(id));
    final project = state.project;
    if (state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (project == null) {
      return Scaffold(
        body: Message(
          icon: Icons.folder_off_outlined,
          text: context.l10n.projectMissing,
          action: FilledButton(
            onPressed: () => context.go('/'),
            child: Text(context.l10n.goHome),
          ),
        ),
      );
    }
    return builder(
      context,
      state,
      project,
      ref.read(projectProvider(id).notifier),
    );
  }
}

void showMessage(BuildContext context, String text) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));

/// Pergunta simples. Devolve verdadeiro só quando o usuário confirma.
Future<bool> confirm(
  BuildContext context, {
  required String body,
  required String action,
  String? title,
  String? cancel,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: title == null ? null : Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(cancel ?? c.l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
