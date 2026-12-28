import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/color_field.dart';
import '../../../app/widgets/common.dart';
import '../../../app/widgets/labels.dart';
import '../../../core/ids.dart';
import '../domain/project.dart';

/// Dados do app: cria um projeto ou edita os dados de um existente.
class AppInfoScreen extends ConsumerWidget {
  const AppInfoScreen({this.projectId, super.key});
  final String? projectId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = projectId;
    if (id == null) {
      return _Form(
        onSubmit: (app) async {
          final p = Project(id: newId(), app: app, updatedAt: DateTime.now());
          await ref.read(projectRepositoryProvider).save(p);
          return p.id;
        },
      );
    }
    return ProjectGate(
      id: id,
      builder: (_, _, project, controller) => _Form(
        initial: project.app,
        onSubmit: (app) async {
          controller.updateApp(app);
          return id;
        },
      ),
    );
  }
}

class _Form extends StatefulWidget {
  const _Form({required this.onSubmit, this.initial});
  final AppInfo? initial;
  final Future<String> Function(AppInfo app) onSubmit;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _description = TextEditingController(
    text: widget.initial?.description,
  );
  late AppCategory? _category = widget.initial?.category;
  late PhraseLanguage? _language = widget.initial?.language;
  late int? _color = widget.initial?.brandColor;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_key.currentState!.validate()) return;
    setState(() => _busy = true);
    try {
      final id = await widget.onSubmit(
        AppInfo(
          name: _name.text.trim(),
          description: _description.text.trim(),
          category: _category,
          // Sem escolha, as frases seguem o idioma da interface.
          language: _language ??
              (context.l10n.localeName.startsWith('en')
                  ? PhraseLanguage.en
                  : PhraseLanguage.pt),
          brandColor: _color,
        ),
      );
      if (mounted) context.go('/p/$id/images');
    } on Object {
      if (mounted) showMessage(context, context.l10n.saveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.appData)),
      bottomNavigationBar: BottomActions(
        children: [
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: Text(t.continueLabel),
          ),
        ],
      ),
      body: PageBody(
        child: Form(
          key: _key,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(t.appDataHint),
              const SizedBox(height: 20),
              TextFormField(
                controller: _name,
                autofocus: widget.initial == null,
                maxLength: 30,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: t.appName),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? t.appNameRequired : null,
                onFieldSubmitted: (_) => _submit(),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _description,
                maxLength: 80,
                decoration: InputDecoration(labelText: t.shortDescription),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<AppCategory?>(
                initialValue: _category,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.category),
                items: [
                  DropdownMenuItem(child: Text(t.notInformed)),
                  for (final c in AppCategory.values)
                    DropdownMenuItem(value: c, child: Text(categoryText(t, c))),
                ],
                onChanged: (v) => _category = v,
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<PhraseLanguage?>(
                initialValue: _language,
                isExpanded: true,
                decoration: InputDecoration(labelText: t.phraseLanguage),
                items: [
                  DropdownMenuItem(child: Text(t.languageSystem)),
                  DropdownMenuItem(
                    value: PhraseLanguage.pt,
                    child: Text(t.portuguese),
                  ),
                  DropdownMenuItem(
                    value: PhraseLanguage.en,
                    child: Text(t.english),
                  ),
                ],
                onChanged: (v) => _language = v,
              ),
              const SizedBox(height: 12),
              ColorButton(
                label: t.brandColor,
                color: _color,
                nullable: true,
                onChanged: (c) => setState(() => _color = c),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
