import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/labels.dart';
import '../../../app/widgets/shot_thumbnail.dart';
import '../../projects/domain/project.dart';
import '../application/export_controller.dart';
import '../domain/file_gateway.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen(this.projectId, {super.key});
  final String projectId;

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  bool _delivering = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await ref.read(projectProvider(widget.projectId).notifier).ready;
      if (mounted && ref.read(projectProvider(widget.projectId)).project != null) {
        await ref.read(exportProvider(widget.projectId).notifier).start();
      }
    });
  }

  Future<void> _deliver(DeliveryKind kind) async {
    setState(() => _delivering = true);
    final t = context.l10n;
    String? message;
    try {
      final ok = await ref
          .read(exportProvider(widget.projectId).notifier)
          .deliver(kind);
      if (ok) message = t.delivered;
    } on DeliveryFailed {
      message = t.deliverFailed;
    }
    if (!mounted) return;
    setState(() => _delivering = false);
    if (message != null) showMessage(context, message);
  }

  @override
  Widget build(BuildContext context) => ProjectGate(
    id: widget.projectId,
    builder: (context, _, project, _) {
      final t = context.l10n;
      final state = ref.watch(exportProvider(widget.projectId));
      final ready =
          state.files.isNotEmpty &&
          state.entries.every(
            (e) =>
                e.status == EntryStatus.done || e.status == EntryStatus.failed,
          );
      final kinds = ref.watch(fileGatewayProvider).deliveries;
      return Scaffold(
        appBar: AppBar(title: Text(t.exportTitle)),
        bottomNavigationBar: BottomActions(
          children: [
            for (final (n, k) in kinds.reversed.indexed)
              if (n == kinds.length - 1)
                FilledButton.icon(
                  onPressed: ready && !_delivering ? () => _deliver(k) : null,
                  icon: Icon(_icon(k)),
                  label: Text(_label(context, k)),
                )
              else
                OutlinedButton.icon(
                  onPressed: ready && !_delivering ? () => _deliver(k) : null,
                  icon: Icon(_icon(k)),
                  label: Text(_label(context, k)),
                ),
          ],
        ),
        body: PageBody(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (state.blocking.isNotEmpty) IssueList(state.blocking),
              if (state.running) ...[
                Text(t.exportValidating),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value:
                      state.entries
                          .where((e) => e.status.index >= EntryStatus.done.index)
                          .length /
                      state.entries.length,
                ),
              ] else if (state.complete)
                Notice(t.exportAllValid)
              else if (ready)
                Notice(t.exportSomeFailed, error: true),
              const SizedBox(height: 8),
              for (final e in state.entries)
                _Entry(project: project, entry: e, enabled: !state.running),
              if (_delivering) const LinearProgressIndicator(),
            ],
          ),
        ),
      );
    },
  );

  IconData _icon(DeliveryKind k) => switch (k) {
    DeliveryKind.folder => Icons.folder_outlined,
    DeliveryKind.zip => Icons.folder_zip_outlined,
    DeliveryKind.each => Icons.file_download_outlined,
    DeliveryKind.gallery => Icons.photo_library_outlined,
    DeliveryKind.share => Icons.share_outlined,
  };

  String _label(BuildContext context, DeliveryKind k) {
    final t = context.l10n;
    return switch (k) {
      DeliveryKind.folder => t.deliverFolder,
      DeliveryKind.zip => kIsWeb ? t.deliverZip : t.deliverZipDesktop,
      DeliveryKind.each => t.deliverEach,
      DeliveryKind.gallery => t.deliverGallery,
      DeliveryKind.share => t.deliverShare,
    };
  }
}

class _Entry extends ConsumerWidget {
  const _Entry({
    required this.project,
    required this.entry,
    required this.enabled,
  });
  final Project project;
  final ExportEntry entry;
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.l10n;
    final c = Theme.of(context).colorScheme;
    final doc = project.item(entry.itemId)?.document;
    final controller = ref.read(exportProvider(project.id).notifier);
    final file = entry.file;
    final text = switch (entry.status) {
      EntryStatus.waiting => t.exportWaiting,
      EntryStatus.working => t.exportWorking,
      EntryStatus.done => t.fileSize(
        NumberFormat(
          '0.0#',
          t.localeName,
        ).format(file!.bytes.length / (1024 * 1024)),
      ),
      EntryStatus.failed =>
        entry.issues.isEmpty
            ? t.exportUnexpected
            : entry.issues.map((i) => issueText(t, i)).join('\n'),
    };
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox(
        width: 48,
        height: 56,
        child: doc == null ? null : Center(child: ShotThumbnail(doc)),
      ),
      title: Text(file?.name ?? '${entry.index + 1}'),
      subtitle: Text(text),
      trailing: switch (entry.status) {
        EntryStatus.waiting => null,
        EntryStatus.working => const SizedBox.square(
          dimension: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
        EntryStatus.done => Icon(Icons.check_circle, color: c.primary),
        EntryStatus.failed => TextButton(
          onPressed: !enabled
              ? null
              : () => controller.retry(
                  entry.itemId,
                  jpeg: entry.jpegWouldHelp,
                ),
          child: Text(entry.jpegWouldHelp ? t.exportAsJpeg : t.retry),
        ),
      },
    );
  }
}
