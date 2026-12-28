import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/labels.dart';
import '../../../app/widgets/shot_thumbnail.dart';
import '../../specs/domain/store_validator.dart';
import '../application/project_controller.dart';
import '../domain/item_review.dart';
import '../domain/project.dart';

/// Marca do Hero compartilhada entre a grade e o editor.
String shotHeroTag(String itemId) => 'shot-$itemId';

class ReviewScreen extends ConsumerWidget {
  const ReviewScreen(this.projectId, {super.key});
  final String projectId;

  Future<void> _regenerateAll(
    BuildContext context,
    Project p,
    ProjectController controller,
  ) async {
    final t = context.l10n;
    final edited = p.items.where((i) => i.edited).length;
    if (edited == 0) return controller.regenerateAll();
    final keep = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(t.regenerateAll),
        content: Text(t.regenerateAllConfirm(edited)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(t.replaceAll),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(t.keepEdited),
          ),
        ],
      ),
    );
    if (keep != null) await controller.regenerateAll(keepEdited: keep);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProjectGate(
    id: projectId,
    builder: (context, state, project, controller) {
      final t = context.l10n;
      final measurer = ref.watch(textMeasurerProvider);
      final reviews = [
        for (final i in project.items)
          i.document == null
              ? const <StoreIssue>[]
              : reviewDocument(i.document!, i, measurer),
      ];
      final ready = [
        for (final (n, i) in project.items.indexed)
          if (statusOf(i, reviews[n]) == ItemStatus.ready) i,
      ].length;
      final setIssues = validateCount(project.items.length, project.format);
      final blocked =
          state.running ||
          project.items.isEmpty ||
          setIssues.any((i) => i.isError);
      return Scaffold(
        appBar: AppBar(
          title: Text(t.review),
          leading: BackButton(
            onPressed: () => context.go('/p/${project.id}/images'),
          ),
          actions: [
            if (project.mode == ComposeMode.automatic)
              IconButton(
                tooltip: t.regenerateAll,
                icon: const Icon(Icons.autorenew),
                onPressed: state.running
                    ? null
                    : () => _regenerateAll(context, project, controller),
              ),
          ],
        ),
        bottomNavigationBar: BottomActions(
          maxWidth: 1200,
          children: [
            FilledButton.icon(
              onPressed: blocked
                  ? null
                  : () => context.go('/p/${project.id}/review/export'),
              icon: const Icon(Icons.file_download_outlined),
              label: Text(t.export),
            ),
          ],
        ),
        body: PageBody(
          maxWidth: 1200,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${t.reviewSummary(ready, project.items.length)} · '
                        '${formatText(t, project.format)}',
                      ),
                      const SizedBox(height: 4),
                      IssueList(setIssues),
                    ],
                  ),
                ),
              ),
              SliverLayoutBuilder(
                builder: (context, c) {
                  const pad = 16.0, gap = 16.0, footer = 56.0;
                  final width = c.crossAxisExtent - pad * 2;
                  final target = project.format.isPortrait ? 210.0 : 340.0;
                  final columns = (width / target).ceil().clamp(1, 6);
                  final cell = (width - gap * (columns - 1)) / columns;
                  return SliverPadding(
                    padding: const EdgeInsets.all(pad),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columns,
                        crossAxisSpacing: gap,
                        mainAxisSpacing: gap,
                        mainAxisExtent: cell / project.format.aspect + footer,
                      ),
                      itemCount: project.items.length,
                      itemBuilder: (_, i) => _Card(
                        key: ValueKey(project.items[i].id),
                        project: project,
                        index: i,
                        issues: reviews[i],
                        busy: state.running,
                        controller: controller,
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

enum _Action { edit, regenerate, warnings }

class _Card extends StatelessWidget {
  const _Card({
    required this.project,
    required this.index,
    required this.issues,
    required this.busy,
    required this.controller,
    super.key,
  });

  final Project project;
  final int index;
  final List<StoreIssue> issues;
  final bool busy;
  final ProjectController controller;

  ShotItem get item => project.items[index];

  void _edit(BuildContext context) =>
      context.go('/p/${project.id}/review/edit/${item.id}');

  Future<void> _regenerate(BuildContext context) async {
    final t = context.l10n;
    if (item.edited &&
        !await confirm(
          context,
          body: t.regenerateConfirm,
          action: t.replace,
        )) {
      return;
    }
    await controller.regenerate(item.id);
  }

  void _warnings(BuildContext context) => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(c.l10n.viewWarnings),
      content: SizedBox(
        width: 360,
        child: SingleChildScrollView(child: IssueList(issues)),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c),
          child: Text(c.l10n.close),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(c);
            _edit(context);
          },
          child: Text(c.l10n.edit),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final doc = item.document;
    final (icon, label, color) = statusLook(
      context,
      t,
      statusOf(item, issues),
      issues.length,
    );
    return RepaintBoundary(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: doc == null
                ? ColoredBox(
                    color: theme.colorScheme.surfaceContainerHighest,
                    child: Center(
                      child: OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => controller.process(retryFailed: true),
                        child: Text(t.retry),
                      ),
                    ),
                  )
                : Semantics(
                    button: true,
                    label: t.editImage(index + 1),
                    child: Material(
                      clipBehavior: Clip.antiAlias,
                      borderRadius: BorderRadius.circular(8),
                      color: theme.colorScheme.surfaceContainerHighest,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Hero(
                            tag: shotHeroTag(item.id),
                            child: ShotThumbnail(doc),
                          ),
                          Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              key: ValueKey('open-${item.id}'),
                              onTap: () => _edit(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
          ),
          SizedBox(
            height: 56,
            child: Row(
              children: [
                Icon(icon, size: 18, color: color),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${index + 1} · $label',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (doc != null)
                  PopupMenuButton<_Action>(
                    tooltip: t.moreOptions,
                    onSelected: (a) => switch (a) {
                      _Action.edit => _edit(context),
                      _Action.regenerate => _regenerate(context),
                      _Action.warnings => _warnings(context),
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(value: _Action.edit, child: Text(t.edit)),
                      if (project.mode == ComposeMode.automatic)
                        PopupMenuItem(
                          value: _Action.regenerate,
                          enabled: !busy,
                          child: Text(t.regenerate),
                        ),
                      if (issues.isNotEmpty)
                        PopupMenuItem(
                          value: _Action.warnings,
                          child: Text(t.viewWarnings),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
