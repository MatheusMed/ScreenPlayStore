import 'package:material_ui/material_ui.dart';

const _seed = Color(0xff0b6e5f);

ThemeData appTheme(Brightness brightness) {
  final scheme = ColorScheme.fromSeed(seedColor: _seed, brightness: brightness);
  final base = ThemeData(colorScheme: scheme, fontFamily: 'Barlow');
  TextStyle? heading(TextStyle? s) =>
      s?.copyWith(fontFamily: 'Poppins', fontWeight: FontWeight.w600);
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: heading(base.textTheme.headlineMedium),
      headlineSmall: heading(base.textTheme.headlineSmall),
      titleLarge: heading(base.textTheme.titleLarge),
      titleMedium: heading(base.textTheme.titleMedium),
    ),
    inputDecorationTheme: const InputDecorationThemeData(
      border: OutlineInputBorder(),
      isDense: true,
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
    ),
  );
}
