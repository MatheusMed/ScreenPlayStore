import 'shot_document.dart';

/// Leva o estilo de [from] para [to] sem mexer em textos, prints ou posições.
ShotDocument applyStyle(ShotDocument from, ShotDocument to) {
  final fromText = from.texts.firstOrNull;
  final fromShot = from.screenshots.firstOrNull;
  final fromHighlight = from.layers.whereType<HighlightLayer>().firstOrNull;

  final slice = switch (to.background) {
    GradientBackground(:final slice) => slice,
    PatternBackground(:final slice) => slice,
    _ => 0,
  };
  final background = switch (from.background) {
    final GradientBackground b => b.copyWith(slice: slice < b.slices ? slice : 0),
    final PatternBackground b => b.copyWith(slice: slice < b.slices ? slice : 0),
    final b => b,
  };
  return to.copyWith(
    background: background,
    layers: [
      for (final l in to.layers)
        switch (l) {
          final TextLayer t when fromText != null => t.copyWith(
            fontFamily: fromText.fontFamily,
            weight: fromText.weight,
            color: fromText.color,
            emphasisColor: fromText.emphasisColor,
            letterSpacing: fromText.letterSpacing,
            lineHeight: fromText.lineHeight,
            shadow: fromText.shadow,
          ),
          final ScreenshotLayer s when fromShot != null => s.copyWith(
            // Molduras de aparelhos diferentes não são trocadas entre si.
            frame:
                (s.sourceWidth > s.sourceHeight) ==
                    (fromShot.sourceWidth > fromShot.sourceHeight)
                ? fromShot.frame
                : s.frame,
            frameColor: fromShot.frameColor,
            cornerRadius: fromShot.cornerRadius,
            shadow: fromShot.shadow,
          ),
          final HighlightLayer h when fromHighlight != null => h.copyWith(
            effect: fromHighlight.effect,
            intensity: fromHighlight.intensity,
            color: fromHighlight.color,
          ),
          _ => l,
        },
    ],
  );
}
