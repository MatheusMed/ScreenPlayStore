import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/labels.dart';
import '../../specs/domain/play_store_specs.dart';
import '../application/project_controller.dart';
import '../domain/project.dart';

class DestinationScreen extends ConsumerStatefulWidget {
  const DestinationScreen(this.projectId, {super.key});
  final String projectId;

  @override
  ConsumerState<DestinationScreen> createState() => _DestinationScreenState();
}

class _DestinationScreenState extends ConsumerState<DestinationScreen> {
  StoreFormat? _format;
  ComposeMode? _mode;

  Future<void> _submit(Project p, ProjectController controller) async {
    final format = _format ?? p.format, mode = _mode ?? p.mode;
    final changed = format != p.format || mode != p.mode;
    if (changed && p.items.any((i) => i.document != null)) {
      final t = context.l10n;
      if (!await confirm(
        context,
        body: t.changeDiscards,
        action: t.continueLabel,
      )) {
        return;
      }
      if (!mounted) return;
    }
    controller.configure(format, mode);
    context.go('/p/${p.id}/processing');
  }

  @override
  Widget build(BuildContext context) => ProjectGate(
    id: widget.projectId,
    builder: (context, _, project, controller) {
      final t = context.l10n;
      final format = _format ?? project.format;
      final heading = Theme.of(context).textTheme.titleMedium;
      return Scaffold(
        appBar: AppBar(
          title: Text(t.destination),
          leading: BackButton(
            onPressed: () => context.go('/p/${project.id}/images'),
          ),
        ),
        bottomNavigationBar: BottomActions(
          children: [
            FilledButton.icon(
              onPressed: project.items.isEmpty
                  ? null
                  : () => _submit(project, controller),
              icon: const Icon(Icons.auto_awesome_outlined),
              label: Text(t.generate),
            ),
          ],
        ),
        body: PageBody(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(t.mode, style: heading),
              RadioGroup<ComposeMode>(
                groupValue: _mode ?? project.mode,
                onChanged: (m) => setState(() => _mode = m),
                child: Column(
                  children: [
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      value: ComposeMode.automatic,
                      title: Text(t.modeAutomatic),
                      subtitle: Text(t.modeAutomaticBody),
                    ),
                    RadioListTile(
                      contentPadding: EdgeInsets.zero,
                      value: ComposeMode.manual,
                      title: Text(t.modeManual),
                      subtitle: Text(t.modeManualBody),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text(t.storeFormat, style: heading),
              RadioGroup<StoreFormat>(
                groupValue: format,
                onChanged: (f) => setState(() => _format = f),
                child: Column(
                  children: [
                    for (final f in StoreFormat.values)
                      RadioListTile(
                        contentPadding: EdgeInsets.zero,
                        value: f,
                        title: Text(formatText(t, f)),
                        subtitle: Text(t.sizePx(f.width, f.height)),
                      ),
                  ],
                ),
              ),
              if (format.device.isLargeScreen) Notice(t.largeScreenNote),
            ],
          ),
        ),
      );
    },
  );
}
