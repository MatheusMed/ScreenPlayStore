import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/labels.dart';
import '../../../app/widgets/shot_thumbnail.dart';
import '../application/project_controller.dart';

class ProcessingScreen extends ConsumerStatefulWidget {
  const ProcessingScreen(this.projectId, {super.key});
  final String projectId;

  @override
  ConsumerState<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends ConsumerState<ProcessingScreen> {
  bool _cancelled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    if (!mounted) return;
    setState(() => _cancelled = false);
    final controller = ref.read(projectProvider(widget.projectId).notifier);
    await controller.ready;
    if (!mounted || ref.read(projectProvider(widget.projectId)).project == null) {
      return;
    }
    await controller.process();
    if (!mounted) return;
    final p = ref.read(projectProvider(widget.projectId)).project;
    if (p != null && p.processed && !_cancelled) {
      context.go('/p/${p.id}/review');
    }
  }

  @override
  Widget build(BuildContext context) => ProjectGate(
    id: widget.projectId,
    builder: (context, state, project, controller) {
      final t = context.l10n;
      final total = project.items.length;
      final done = project.items.where((i) => i.document != null).length;
      return Scaffold(
        appBar: AppBar(
          title: Text(t.processing),
          leading: BackButton(
            onPressed: () {
              controller.cancel();
              context.go('/p/${project.id}/destination');
            },
          ),
        ),
        bottomNavigationBar: BottomActions(
          children: [
            if (state.running)
              OutlinedButton(
                onPressed: () {
                  setState(() => _cancelled = true);
                  controller.cancel();
                },
                child: Text(t.cancel),
              )
            else if (!project.processed)
              FilledButton(onPressed: _start, child: Text(t.resume)),
            if (!state.running && done > 0)
              FilledButton(
                onPressed: () => context.go('/p/${project.id}/review'),
                child: Text(t.seeResults),
              ),
          ],
        ),
        body: PageBody(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  t.progressOf(done, total),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(value: total == 0 ? 0 : done / total),
              const SizedBox(height: 12),
              if (_cancelled) Notice(t.processingCancelled),
              for (final item in project.items)
                Builder(
                  builder: (context) {
                    final stage = item.document != null
                        ? ItemStage.done
                        : item.failed
                        ? ItemStage.failed
                        : state.stages[item.id] ?? ItemStage.waiting;
                    final busy =
                        state.running &&
                        !const {
                          ItemStage.waiting,
                          ItemStage.done,
                          ItemStage.failed,
                        }.contains(stage);
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: SizedBox(
                        width: 48,
                        height: 56,
                        child: Center(
                          child: item.document == null
                              ? SourceThumbnail(item.assetId)
                              : ShotThumbnail(item.document!),
                        ),
                      ),
                      title: Text(
                        item.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(stageText(t, stage)),
                      trailing: busy
                          ? const SizedBox.square(
                              dimension: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : switch (stage) {
                              ItemStage.done => Icon(
                                Icons.check_circle,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              ItemStage.failed => Icon(
                                Icons.error,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              _ => null,
                            },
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
