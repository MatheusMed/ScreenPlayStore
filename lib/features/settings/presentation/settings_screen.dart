import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/providers.dart';
import '../../../app/widgets/common.dart';
import '../../specs/domain/play_store_specs.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _key = TextEditingController();
  late final TextEditingController _backend;

  @override
  void initState() {
    super.initState();
    _backend = TextEditingController(
      text: ref.read(settingsProvider).backendUrl,
    );
  }

  @override
  void dispose() {
    _key.dispose();
    _backend.dispose();
    super.dispose();
  }

  Future<void> _guard(Future<void> Function() write) async {
    try {
      await write();
    } on Object {
      if (mounted) showMessage(context, context.l10n.saveFailed);
    }
  }

  Future<void> _toggle(bool on) async {
    final t = context.l10n;
    if (on &&
        !await confirm(
          context,
          title: t.cloudConsentTitle,
          body: t.cloudConsentBody,
          action: t.cloudAccept,
        )) {
      return;
    }
    await _guard(() => ref.read(settingsProvider.notifier).setCloud(enabled: on));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final s = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(t.settings)),
      body: PageBody(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            DropdownButtonFormField<String?>(
              key: ValueKey(s.language),
              initialValue: s.language,
              decoration: InputDecoration(labelText: t.appLanguage),
              items: [
                DropdownMenuItem(child: Text(t.languageSystem)),
                DropdownMenuItem(value: 'pt', child: Text(t.portuguese)),
                DropdownMenuItem(value: 'en', child: Text(t.english)),
              ],
              onChanged: (v) => _guard(() => controller.setLanguage(v)),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(t.cloudTitle),
              subtitle: Text(t.cloudBody),
              value: s.cloudEnabled,
              onChanged: _toggle,
            ),
            if (s.cloudEnabled && kIsWeb)
              TextField(
                controller: _backend,
                keyboardType: TextInputType.url,
                decoration: InputDecoration(
                  labelText: t.backendUrl,
                  helperText: t.backendHelp,
                  hintText: '/api/phrases',
                ),
                onSubmitted: (v) => _guard(() => controller.setBackend(v)),
                onTapOutside: (_) =>
                    _guard(() => controller.setBackend(_backend.text)),
              ),
            if (s.cloudEnabled && !kIsWeb)
              if (s.apiKey != null)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.key),
                  title: Text(t.apiKeySaved),
                  trailing: TextButton(
                    onPressed: () => _guard(() => controller.setApiKey(null)),
                    child: Text(t.apiKeyRemove),
                  ),
                )
              else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _key,
                        obscureText: true,
                        autocorrect: false,
                        enableSuggestions: false,
                        decoration: InputDecoration(
                          labelText: t.apiKey,
                          helperText: t.apiKeyHelp,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    FilledButton(
                      onPressed: () => _guard(() async {
                        await controller.setApiKey(_key.text);
                        _key.clear();
                      }),
                      child: Text(t.save),
                    ),
                  ],
                ),
            const SizedBox(height: 24),
            Text(
              t.specsChecked(
                DateFormat.yMMMd(
                  t.localeName,
                ).format(DateTime.parse(playStoreSpecsCheckedOn)),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () =>
                    showLicensePage(context: context, applicationName: t.appTitle),
                child: Text(t.licenses),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
