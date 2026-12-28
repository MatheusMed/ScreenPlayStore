import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/gen/app_localizations.dart';
import 'providers.dart';
import 'router.dart';
import 'theme.dart';

class ScreenPlayStoreApp extends ConsumerStatefulWidget {
  const ScreenPlayStoreApp({super.key});

  @override
  ConsumerState<ScreenPlayStoreApp> createState() => _ScreenPlayStoreAppState();
}

class _ScreenPlayStoreAppState extends ConsumerState<ScreenPlayStoreApp> {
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
