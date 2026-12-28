import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class VitrineShotApp extends ConsumerStatefulWidget {
  const VitrineShotApp({super.key});

  @override
  ConsumerState<VitrineShotApp> createState() => _VitrineShotAppState();
}

class _VitrineShotAppState extends ConsumerState<VitrineShotApp> {
  final _router = createRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return MaterialApp.router(
      onGenerateTitle: (c) => c.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: appTheme(Brightness.light),
      darkTheme: appTheme(Brightness.dark),
      locale: language == null ? null : Locale(language),
      // O português vem primeiro e é o padrão para idiomas não traduzidos.
      supportedLocales: const [Locale('pt'), Locale('en')],
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      routerConfig: _router,
    );
  }
}

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
