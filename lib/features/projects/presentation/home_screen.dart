import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/router.dart';
import '../../../app/widgets/common.dart';
import '../domain/project_repository.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  Future<void> _open(BuildContext context, WidgetRef ref, String id) async {
    final p = await ref.read(projectRepositoryProvider).load(id);
    if (!context.mounted) return;
    context.go(
      resumeLocation(
        id,
        processed: p?.processed ?? false,
        count: p?.items.length ?? 0,
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    ProjectSummary p,
  ) async {
    final t = context.l10n;
    final ok = await confirm(
      context,
      title: t.deleteProject,
      body: t.deleteProjectConfirm(p.name),
      action: t.delete,
    );
    if (ok) await ref.read(projectRepositoryProvider).delete(p.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.l10n;
    final projects = ref.watch(projectListProvider);
    final create = FilledButton.icon(
      onPressed: () => context.go('/new'),
      icon: const Icon(Icons.add),
      label: Text(t.newProject),
    );
    final list = projects.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.appTitle),
        actions: [
          IconButton(
            tooltip: t.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.go('/settings'),
          ),
        ],
      ),
      body: projects.hasError
          ? Message(
              icon: Icons.error_outline,
              text: t.loadFailed,
              action: FilledButton(
                onPressed: () => ref.invalidate(projectListProvider),
                child: Text(t.retry),
              ),
            )
          : list == null
          ? const Center(child: CircularProgressIndicator())
          : list.isEmpty
          ? Message(
              icon: Icons.add_photo_alternate_outlined,
              title: t.homeEmptyTitle,
              text: t.homeEmptyBody,
              action: create,
            )
          : PageBody(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          t.projects,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      create,
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (kIsWeb) Notice(t.webStorageNote),
                  for (final p in list)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                      title: Text(p.name),
                      subtitle: Text(
                        '${t.imagesCount(p.count)} · '
                        '${DateFormat.yMMMd(t.localeName).add_Hm().format(p.updatedAt)}',
                      ),
                      onTap: () => _open(context, ref, p.id),
                      trailing: IconButton(
                        tooltip: t.deleteProject,
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _delete(context, ref, p),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
