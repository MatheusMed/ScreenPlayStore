import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/shot_thumbnail.dart';
import '../../imaging/application/image_import.dart';
import '../../specs/domain/store_validator.dart';
import '../application/project_controller.dart';
import '../domain/project.dart';

bool get _canDrop =>
    kIsWeb ||
    const {
      TargetPlatform.windows,
      TargetPlatform.macOS,
      TargetPlatform.linux,
    }.contains(defaultTargetPlatform);

class ImagesScreen extends ConsumerStatefulWidget {
  const ImagesScreen(this.projectId, {super.key});
  final String projectId;

  @override
  ConsumerState<ImagesScreen> createState() => _ImagesScreenState();
}

class _ImagesScreenState extends ConsumerState<ImagesScreen> {
  final _rejected = <RejectedFile>[];
  bool _dragging = false;

  Future<void> _import(List<IncomingFile> files) async {
    if (files.isEmpty) return;
    final bad = await ref
        .read(projectProvider(widget.projectId).notifier)
        .importFiles(files);
    if (mounted) setState(() => _rejected.addAll(bad));
  }

  Future<void> _pick() async {
    try {
      await _import(await ref.read(fileGatewayProvider).pickImages());
    } on Object {
      if (mounted) showMessage(context, context.l10n.imageLoadFailed);
    }
  }

  @override
  Widget build(BuildContext context) => ProjectGate(
    id: widget.projectId,
    builder: (context, state, project, controller) {
      final t = context.l10n;
      final issues = project.items.isEmpty
          ? const <StoreIssue>[]
          : validateCount(project.items.length, project.format);
      final blocked = issues.any((i) => i.isError);
      final body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.importing) const LinearProgressIndicator(),
          for (final r in _rejected)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Notice(
                switch (r.error) {
                  ImportError.unsupported => t.rejectedUnsupported(r.name),
                  ImportError.corrupted => t.rejectedCorrupted(r.name),
                  ImportError.tooSmall => t.rejectedTooSmall(r.name),
                },
                error: true,
                trailing: IconButton(
                  tooltip: t.dismiss,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () => setState(() => _rejected.remove(r)),
                ),
              ),
            ),
          Expanded(
            child: project.items.isEmpty
                ? Message(
                    icon: Icons.collections_outlined,
                    text: _canDrop ? t.imagesEmptyDrop : t.imagesEmpty,
                    action: FilledButton.icon(
                      onPressed: state.importing ? null : _pick,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                      label: Text(t.addImages),
                    ),
                  )
                : _List(project, controller, issues),
          ),
        ],
      );
      return Scaffold(
        appBar: AppBar(
          title: Text(t.images),
          leading: BackButton(onPressed: () => context.go('/')),
          actions: [
            IconButton(
              tooltip: t.appData,
              icon: const Icon(Icons.edit_note),
              onPressed: () => context.go('/p/${project.id}/info'),
            ),
          ],
        ),
        bottomNavigationBar: project.items.isEmpty
            ? null
            : BottomActions(
                children: [
                  OutlinedButton.icon(
                    onPressed: state.importing ? null : _pick,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: Text(t.addImages),
                  ),
                  FilledButton(
                    onPressed: state.importing || blocked
                        ? null
                        : () => context.go('/p/${project.id}/destination'),
                    child: Text(t.continueLabel),
                  ),
                ],
              ),
        body: !_canDrop
            ? body
            : DropTarget(
                onDragEntered: (_) => setState(() => _dragging = true),
                onDragExited: (_) => setState(() => _dragging = false),
                onDragDone: (d) {
                  setState(() => _dragging = false);
                  _import([
                    for (final f in d.files) IncomingFile(f.name, f.readAsBytes),
                  ]);
                },
                child: Stack(
                  children: [
                    Positioned.fill(child: body),
                    if (_dragging)
                      Positioned.fill(
                        child: IgnorePointer(
                          child: ColoredBox(
                            color: Theme.of(
                              context,
                            ).colorScheme.primaryContainer.withAlpha(230),
                            child: Message(
                              icon: Icons.file_download_outlined,
                              text: t.dropHere,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
      );
    },
  );
}

class _List extends StatelessWidget {
  const _List(this.project, this.controller, this.issues);
  final Project project;
  final ProjectController controller;
  final List<StoreIssue> issues;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final items = project.items;
    return PageBody(
      child: ReorderableListView.builder(
        padding: const EdgeInsets.all(16),
        buildDefaultDragHandles: false,
        header: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IssueList(issues),
            if (items.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(t.reorderHint),
              ),
          ],
        ),
        itemCount: items.length,
        onReorderItem: controller.reorder,
        itemBuilder: (context, i) {
          final item = items[i];
          return ListTile(
            key: ValueKey(item.id),
            contentPadding: EdgeInsets.zero,
            leading: SizedBox(
              width: 48,
              height: 56,
              child: SourceThumbnail(item.assetId),
            ),
            title: Text(
              '${i + 1}. ${item.fileName}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(t.sizePx(item.width, item.height)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Alternativa ao arraste para teclado e leitores de tela.
                PopupMenuButton<int>(
                  tooltip: t.moreOptions,
                  onSelected: (to) => controller.reorder(i, to),
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: i - 1,
                      enabled: i > 0,
                      child: Text(t.moveUp),
                    ),
                    PopupMenuItem(
                      value: i + 1,
                      enabled: i < items.length - 1,
                      child: Text(t.moveDown),
                    ),
                  ],
                ),
                IconButton(
                  tooltip: t.removeImage,
                  icon: const Icon(Icons.close),
                  onPressed: () => controller.remove(item.id),
                ),
                ReorderableDragStartListener(
                  index: i,
                  child: const Padding(
                    padding: EdgeInsets.all(8),
                    child: Icon(Icons.drag_handle),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
