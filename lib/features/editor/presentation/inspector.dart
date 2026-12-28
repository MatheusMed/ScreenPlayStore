import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../../app/widgets/color_field.dart';
import '../../../app/widgets/common.dart';
import '../../../core/color_math.dart';
import '../../../core/geometry.dart';
import '../../../core/ids.dart';
import '../../analysis/domain/screen_analysis.dart';
import '../../document/domain/shot_document.dart';
import '../application/editor_controller.dart';
import '../domain/layer_edit.dart';

const editorFonts = {
  'Poppins': [400, 500, 600, 700, 800],
  'Barlow': [400, 500, 600, 700, 800],
  'Kanit': [400, 500, 600, 700, 800],
  'Lato': [400, 700, 900],
  'DMSerifDisplay': [400],
};

/// Peso disponível mais próximo na nova fonte.
int nearestWeight(String font, int weight) => editorFonts[font]!.reduce(
  (a, b) => (b - weight).abs() < (a - weight).abs() ? b : a,
);

/// Troca de tipo de fundo aproveitando as cores atuais.
int mainColorOf(ShotBackground b) => switch (b) {
  SolidBackground(:final color) => color,
  GradientBackground(:final colors) => colors.firstOrNull ?? 0xffffffff,
  PatternBackground(:final color) => color,
  ImageBackground() => 0xff202024,
};

/// Painel de propriedades da seleção atual.
class Inspector extends StatelessWidget {
  const Inspector({
    required this.controller,
    required this.analysis,
    required this.onReplaceImage,
    required this.onBackgroundImage,
    this.scroll,
    super.key,
  });

  final EditorController controller;
  final ScreenAnalysis? analysis;
  final void Function(ScreenshotLayer layer) onReplaceImage;
  final VoidCallback onBackgroundImage;
  final ScrollController? scroll;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([controller.live, controller.selected]),
    builder: (context, _) {
      final t = context.l10n;
      final layer = controller.selectedLayer;
      return ListView(
        controller: scroll,
        padding: const EdgeInsets.all(16),
        children: [
          ValueListenableBuilder(
            valueListenable: controller.issues,
            builder: (_, issues, _) => IssueList(issues),
          ),
          if (controller.selected.value == EditorController.backgroundId)
            _BackgroundPanel(controller, onBackgroundImage)
          else if (layer == null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(t.noSelection),
            )
          else ...[
            // A chave recria os campos ao trocar de camada.
            KeyedSubtree(
              key: ValueKey(layer.id),
              child: switch (layer) {
                final ScreenshotLayer s => _ScreenshotPanel(
                  controller,
                  s,
                  analysis,
                  onReplaceImage,
                ),
                final TextLayer x => _TextPanel(controller, x),
                final HighlightLayer h => _HighlightPanel(controller, h),
                final ShapeLayer s => _ShapePanel(controller, s),
                final BlurLayer b => _Slider(
                  label: t.intensity,
                  value: b.intensity,
                  controller: controller,
                  onChanged: (v) => b.copyWith(intensity: v),
                ),
              },
            ),
            _PositionPanel(controller, layer, key: ValueKey('pos-${layer.id}')),
          ],
          _LayersPanel(controller),
        ],
      );
    },
  );
}

class _Title extends StatelessWidget {
  const _Title(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 6),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

/// Controle deslizante: prévia contínua e um único passo ao soltar.
class _Slider extends StatelessWidget {
  const _Slider({
    required this.label,
    required this.value,
    required this.controller,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final double value, min, max;
  final EditorController controller;
  final ShotLayer Function(double v) onChanged;

  @override
  Widget build(BuildContext context) => _RawSlider(
    label: label,
    value: value,
    min: min,
    max: max,
    onChanged: (v) => controller.previewLayer(onChanged(v)),
    onEnd: controller.commit,
  );
}

class _RawSlider extends StatelessWidget {
  const _RawSlider({
    required this.label,
    required this.value,
    required this.onChanged,
    required this.onEnd,
    this.min = 0,
    this.max = 1,
  });

  final String label;
  final double value, min, max;
  final ValueChanged<double> onChanged;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Row(
      children: [
        SizedBox(width: 112, child: Text(label)),
        Expanded(
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            onChanged: onChanged,
            onChangeEnd: (_) => onEnd(),
          ),
        ),
      ],
    ),
  );
}

class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.values,
    required this.value,
    required this.label,
    required this.onChanged,
  });

  final List<T> values;
  final T value;
  final String Function(T v) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      for (final v in values)
        ChoiceChip(
          label: Text(label(v)),
          selected: v == value,
          onSelected: (_) => onChanged(v),
        ),
    ],
  );
}

/// Campo numérico confirmado com Enter ou ao sair.
class _Number extends StatefulWidget {
  const _Number(this.label, this.value, this.onSubmit);
  final String label;
  final double value;
  final ValueChanged<double> onSubmit;

  @override
  State<_Number> createState() => _NumberState();
}

class _NumberState extends State<_Number> {
  late final _text = TextEditingController(text: _format(widget.value));
  final _focus = FocusNode();

  static String _format(double v) {
    final s = v.toStringAsFixed(1);
    return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
  }

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) _submit();
    });
  }

  @override
  void didUpdateWidget(_Number old) {
    super.didUpdateWidget(old);
    if (!_focus.hasFocus) _text.text = _format(widget.value);
  }

  void _submit() {
    final v = double.tryParse(_text.text.replaceAll(',', '.'));
    if (v == null || !v.isFinite) {
      _text.text = _format(widget.value);
    } else if (_format(v) != _format(widget.value)) {
      widget.onSubmit(v);
    }
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _text,
    focusNode: _focus,
    keyboardType: const TextInputType.numberWithOptions(
      decimal: true,
      signed: true,
    ),
    inputFormatters: [
      FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]')),
    ],
    decoration: InputDecoration(labelText: widget.label),
    onSubmitted: (_) => _submit(),
  );
}

class _ScreenshotPanel extends StatelessWidget {
  const _ScreenshotPanel(this.c, this.s, this.analysis, this.onReplace);
  final EditorController c;
  final ScreenshotLayer s;
  final ScreenAnalysis? analysis;
  final void Function(ScreenshotLayer) onReplace;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final a = analysis;
    final shadow = s.shadow;
    NRect crop({double? l, double? top, double? r, double? b}) {
      // Sempre sobra pelo menos 10% do print em cada direção.
      final left = l ?? s.crop.x, up = top ?? s.crop.y;
      final right = r ?? s.crop.right, bottom = b ?? s.crop.bottom;
      return NRect.ltrb(
        l == null ? left : left.clamp(0.0, right - 0.1),
        top == null ? up : up.clamp(0.0, bottom - 0.1),
        r == null ? right : right.clamp(left + 0.1, 1.0),
        b == null ? bottom : bottom.clamp(up + 0.1, 1.0),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: () => onReplace(s),
            icon: const Icon(Icons.image_outlined),
            label: Text(t.replaceImage),
          ),
        ),
        _Title(t.frame),
        _Choices(
          values: FrameKind.values,
          value: s.frame,
          label: (f) => switch (f) {
            FrameKind.none => t.frameNone,
            FrameKind.phone => t.framePhone,
            FrameKind.tablet => t.frameTablet,
            FrameKind.laptop => t.frameLaptop,
          },
          onChanged: (f) => c.applyLayer(s.copyWith(frame: f)),
        ),
        if (s.frame != FrameKind.none)
          ColorButton(
            label: t.frameColor,
            color: s.frameColor,
            onChanged: (v) => c.applyLayer(s.copyWith(frameColor: v!)),
          ),
        _Slider(
          label: t.corners,
          value: s.cornerRadius,
          max: 0.2,
          controller: c,
          onChanged: (v) => s.copyWith(cornerRadius: v),
        ),
        _Slider(
          label: t.shadow,
          value: shadow?.blur ?? 0,
          max: 0.12,
          controller: c,
          onChanged: (v) => s.copyWith(
            shadow: v < 0.002
                ? null
                : (shadow ?? const ShadowSpec()).copyWith(
                    blur: v,
                    dy: v * 0.35,
                  ),
          ),
        ),
        _Title(t.crop),
        for (final (label, value, build) in [
          (t.cropLeft, s.crop.x, (double v) => crop(l: v)),
          (t.cropTop, s.crop.y, (double v) => crop(top: v)),
          (t.cropRight, 1 - s.crop.right, (double v) => crop(r: 1 - v)),
          (t.cropBottom, 1 - s.crop.bottom, (double v) => crop(b: 1 - v)),
        ])
          _Slider(
            label: label,
            value: value,
            max: 0.9,
            controller: c,
            onChanged: (v) => s.copyWith(crop: build(v)),
          ),
        if (s.crop != NRect.full)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: () => c.applyLayer(s.copyWith(crop: NRect.full)),
              child: Text(t.cropReset),
            ),
          ),
        if (s.sourceHeight > s.sourceWidth)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.cleanBar),
            value: s.statusBar != null,
            onChanged: (on) {
              final color = a?.statusBarColor ?? 0xffffffff;
              c.applyLayer(
                s.copyWith(
                  statusBar: !on
                      ? null
                      : CleanStatusBar(
                          height: a != null && a.statusBar > 0
                              ? a.statusBar
                              : 0.035,
                          background: color,
                          foreground: relativeLuminance(color) > 0.3
                              ? 0xff111111
                              : 0xffffffff,
                        ),
                ),
              );
            },
          ),
        if (a != null && a.sensitive.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              onPressed: () => c.apply(
                a.sensitive.fold(
                  c.document,
                  (d, spot) =>
                      d.layers.any(
                        (l) =>
                            l is BlurLayer &&
                            l.targetId == s.id &&
                            l.region.contains(spot.rect, 0.01),
                      )
                      ? d
                      : d.addLayer(
                          BlurLayer(
                            id: newId(),
                            targetId: s.id,
                            region: spot.rect,
                          ),
                        ),
                ),
              ),
              icon: const Icon(Icons.blur_on),
              label: Text(t.blurSensitive),
            ),
          ),
      ],
    );
  }
}

class _TextPanel extends StatefulWidget {
  const _TextPanel(this.c, this.layer);
  final EditorController c;
  final TextLayer layer;

  @override
  State<_TextPanel> createState() => _TextPanelState();
}

class _TextPanelState extends State<_TextPanel> {
  late final _text = TextEditingController(text: widget.layer.text);
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() {
      if (!_focus.hasFocus) widget.c.commit();
    });
  }

  @override
  void didUpdateWidget(_TextPanel old) {
    super.didUpdateWidget(old);
    // Acompanha desfazer, frases sugeridas e a edição sobre a imagem.
    if (_text.text != widget.layer.text) _text.text = widget.layer.text;
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final c = widget.c, l = widget.layer;
    final words = {
      for (final w in l.text.split(RegExp(r'\s+')))
        if (w.replaceAll(RegExp(r'[^\p{L}\p{N}-]', unicode: true), '')
            case final clean when clean.isNotEmpty)
          clean,
    }.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('text-content'),
          controller: _text,
          focusNode: _focus,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(labelText: t.textContent),
          onChanged: (s) => c.previewLayer(l.copyWith(text: s)),
        ),
        if (l.suggestions.isNotEmpty) ...[
          _Title(t.suggestions),
          for (final s in l.suggestions)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(s),
              selected: s == l.text,
              trailing: s == l.text ? const Icon(Icons.check, size: 18) : null,
              onTap: () => c.applyLayer(l.copyWith(text: s)),
            ),
        ],
        _Title(t.font),
        _Choices(
          values: editorFonts.keys.toList(),
          value: l.fontFamily,
          label: (f) => f == 'DMSerifDisplay' ? 'DM Serif' : f,
          onChanged: (f) => c.applyLayer(
            l.copyWith(fontFamily: f, weight: nearestWeight(f, l.weight)),
          ),
        ),
        _Title(t.weight),
        _Choices(
          values: editorFonts[l.fontFamily] ?? const [400, 700],
          value: l.weight,
          label: (w) => '$w',
          onChanged: (w) => c.applyLayer(l.copyWith(weight: w)),
        ),
        _Title(t.alignment),
        _Choices(
          values: TextAlignment.values,
          value: l.align,
          label: (a) => switch (a) {
            TextAlignment.left => t.alignLeft,
            TextAlignment.center => t.alignCenter,
            TextAlignment.right => t.alignRight,
          },
          onChanged: (a) => c.applyLayer(l.copyWith(align: a)),
        ),
        _Slider(
          label: t.size,
          value: l.fontSize,
          min: 0.015,
          max: 0.2,
          controller: c,
          onChanged: (v) => l.copyWith(fontSize: v),
        ),
        _Slider(
          label: t.letterSpacing,
          value: l.letterSpacing,
          min: -0.005,
          max: 0.03,
          controller: c,
          onChanged: (v) => l.copyWith(letterSpacing: v),
        ),
        _Slider(
          label: t.lineHeight,
          value: l.lineHeight,
          min: 0.8,
          max: 2,
          controller: c,
          onChanged: (v) => l.copyWith(lineHeight: v),
        ),
        _Slider(
          label: t.shadow,
          value: l.shadow?.blur ?? 0,
          max: 0.04,
          controller: c,
          onChanged: (v) => l.copyWith(
            shadow: v < 0.001
                ? null
                : (l.shadow ?? const ShadowSpec()).copyWith(
                    blur: v,
                    dy: v * 0.25,
                  ),
          ),
        ),
        ColorButton(
          label: t.color,
          color: l.color,
          onChanged: (v) => c.applyLayer(l.copyWith(color: v!)),
        ),
        _Title(t.emphasisWord),
        _Choices<String?>(
          values: [null, ...words],
          value: words.contains(l.emphasis) ? l.emphasis : null,
          label: (w) => w ?? t.none,
          onChanged: (w) => c.applyLayer(l.copyWith(emphasis: w)),
        ),
        if (l.emphasis != null)
          ColorButton(
            label: t.emphasisColor,
            color: l.emphasisColor,
            onChanged: (v) => c.applyLayer(l.copyWith(emphasisColor: v!)),
          ),
      ],
    );
  }
}

class _HighlightPanel extends StatelessWidget {
  const _HighlightPanel(this.c, this.h);
  final EditorController c;
  final HighlightLayer h;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(t.effect),
        _Choices(
          values: HighlightEffect.values,
          value: h.effect,
          label: (e) => switch (e) {
            HighlightEffect.zoom => t.effectZoom,
            HighlightEffect.outline => t.effectOutline,
            HighlightEffect.shadow => t.effectShadow,
            HighlightEffect.glow => t.effectGlow,
            HighlightEffect.dim => t.effectDim,
          },
          onChanged: (e) => c.applyLayer(h.copyWith(effect: e)),
        ),
        _Slider(
          label: t.intensity,
          value: h.intensity,
          controller: c,
          onChanged: (v) => h.copyWith(intensity: v),
        ),
        if (h.effect != HighlightEffect.dim &&
            h.effect != HighlightEffect.shadow)
          ColorButton(
            label: t.color,
            color: h.color,
            onChanged: (v) => c.applyLayer(h.copyWith(color: v!)),
          ),
      ],
    );
  }
}

class _ShapePanel extends StatefulWidget {
  const _ShapePanel(this.c, this.s);
  final EditorController c;
  final ShapeLayer s;

  @override
  State<_ShapePanel> createState() => _ShapePanelState();
}

class _ShapePanelState extends State<_ShapePanel> {
  late final _label = TextEditingController(text: widget.s.label);

  @override
  void didUpdateWidget(_ShapePanel old) {
    super.didUpdateWidget(old);
    if (_label.text != widget.s.label) _label.text = widget.s.label;
  }

  @override
  void dispose() {
    _label.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final c = widget.c, s = widget.s;
    final line = s.kind == ShapeKind.line || s.kind == ShapeKind.arrow;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (s.kind == ShapeKind.badge) ...[
          TextField(
            controller: _label,
            maxLength: 24,
            decoration: InputDecoration(labelText: t.badgeLabel),
            onChanged: (v) => c.previewLayer(s.copyWith(label: v)),
            onEditingComplete: c.commit,
            onTapOutside: (_) {
              c.commit();
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
          ColorButton(
            label: t.labelColor,
            color: s.labelColor,
            onChanged: (v) => c.applyLayer(s.copyWith(labelColor: v!)),
          ),
        ],
        ColorButton(
          label: t.color,
          color: s.color,
          onChanged: (v) => c.applyLayer(
            s.copyWith(color: withAlpha(v!, alphaOf(s.color) / 255)),
          ),
        ),
        _Slider(
          label: t.opacity,
          value: alphaOf(s.color) / 255,
          min: 0.05,
          controller: c,
          onChanged: (v) => s.copyWith(color: withAlpha(s.color, v)),
        ),
        if (!line)
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.filled),
            value: s.filled,
            onChanged: (v) => c.applyLayer(s.copyWith(filled: v)),
          ),
        if (line || !s.filled)
          _Slider(
            label: t.stroke,
            value: s.strokeWidth,
            min: 0.002,
            max: 0.04,
            controller: c,
            onChanged: (v) => s.copyWith(strokeWidth: v),
          ),
      ],
    );
  }
}

class _PositionPanel extends StatelessWidget {
  const _PositionPanel(this.c, this.layer, {super.key});
  final EditorController c;
  final ShotLayer layer;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final edit = c.edit;
    final frame = edit.frameOf(layer);
    if (frame == null) return const SizedBox.shrink();
    final w = edit.w, h = edit.h;
    final b = frame.bounds;
    final locked = layer.locked;
    final fields = <Widget>[
      _Number(t.posX, b.cx / w * 100, (v) {
        c.applyLayer(c.edit.moved(layer, v / 100 * w - b.cx, 0));
      }),
      _Number(t.posY, b.cy / h * 100, (v) {
        c.applyLayer(c.edit.moved(layer, 0, v / 100 * h - b.cy));
      }),
      ...switch (layer) {
        final ScreenshotLayer s => [
          _Number(
            t.widthPct,
            s.width * 100,
            (v) => c.applyLayer(s.copyWith(width: (v / 100).clamp(0.08, 3.0))),
          ),
        ],
        final TextLayer x => [
          _Number(t.widthPct, x.rect.w * 100, (v) {
            final n = (v / 100).clamp(0.05, 1.5);
            c.applyLayer(
              x.copyWith(
                rect: NRect(x.rect.cx - n / 2, x.rect.y, n, x.rect.h),
              ),
            );
          }),
        ],
        final ShapeLayer s => [
          _Number(
            t.widthPct,
            s.rect.w * 100,
            (v) => c.applyLayer(
              s.copyWith(
                rect: NRect.centered(
                  s.rect.cx,
                  s.rect.cy,
                  (v / 100).clamp(0.01, 2.0),
                  s.rect.h,
                ),
              ),
            ),
          ),
          _Number(
            t.heightPct,
            s.rect.h * 100,
            (v) => c.applyLayer(
              s.copyWith(
                rect: NRect.centered(
                  s.rect.cx,
                  s.rect.cy,
                  s.rect.w,
                  (v / 100).clamp(0.005, 2.0),
                ),
              ),
            ),
          ),
        ],
        _ => const <Widget>[],
      },
      if (LayerEditor.canRotate(layer))
        _Number(
          t.rotation,
          frame.degrees,
          (v) => c.applyLayer(LayerEditor.rotated(layer, v)),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(t.position),
        IgnorePointer(
          ignoring: locked,
          child: Opacity(
            opacity: locked ? 0.5 : 1,
            child: Column(
              children: [
                for (var i = 0; i < fields.length; i += 2)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(child: fields[i]),
                        const SizedBox(width: 12),
                        Expanded(
                          child: i + 1 < fields.length
                              ? fields[i + 1]
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
        Wrap(
          children: [
            IconButton(
              tooltip: t.centerH,
              icon: const Icon(Icons.align_horizontal_center),
              onPressed: locked
                  ? null
                  : () => c.applyLayer(edit.centered(layer, horizontal: true)),
            ),
            IconButton(
              tooltip: t.centerV,
              icon: const Icon(Icons.align_vertical_center),
              onPressed: locked
                  ? null
                  : () => c.applyLayer(edit.centered(layer, horizontal: false)),
            ),
            IconButton(
              tooltip: t.bringForward,
              icon: const Icon(Icons.flip_to_front),
              onPressed: () => c.apply(c.document.moveLayer(layer.id, 1)),
            ),
            IconButton(
              tooltip: t.sendBackward,
              icon: const Icon(Icons.flip_to_back),
              onPressed: () => c.apply(c.document.moveLayer(layer.id, -1)),
            ),
            IconButton(
              tooltip: t.duplicate,
              icon: const Icon(Icons.copy_outlined),
              onPressed: c.duplicateSelected,
            ),
            IconButton(
              tooltip: t.delete,
              icon: const Icon(Icons.delete_outline),
              onPressed: locked ? null : c.deleteSelected,
            ),
          ],
        ),
      ],
    );
  }
}

class _BackgroundPanel extends StatelessWidget {
  const _BackgroundPanel(this.c, this.onImage);
  final EditorController c;
  final VoidCallback onImage;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final b = c.document.background;
    void set(ShotBackground next) =>
        c.apply(c.document.copyWith(background: next));
    void show(ShotBackground next) =>
        c.preview(c.document.copyWith(background: next));
    final main = mainColorOf(b);
    final kinds = [t.bgSolid, t.bgGradient, t.bgPattern, t.bgImage];
    final current = switch (b) {
      SolidBackground() => 0,
      GradientBackground() => 1,
      PatternBackground() => 2,
      ImageBackground() => 3,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(t.background),
        _Choices(
          values: const [0, 1, 2, 3],
          value: current,
          label: (i) => kinds[i],
          onChanged: (i) {
            if (i == current) return;
            switch (i) {
              case 0:
                set(ShotBackground.solid(color: main));
              case 1:
                set(
                  ShotBackground.gradient(
                    colors: [main, lerpArgb(opaque(main), 0xff000000, 0.35)],
                  ),
                );
              case 2:
                set(
                  ShotBackground.pattern(
                    kind: PatternKind.dots,
                    color: main,
                    foreground: relativeLuminance(main) > 0.4
                        ? 0x22000000
                        : 0x22ffffff,
                  ),
                );
              case 3:
                onImage();
            }
          },
        ),
        ...switch (b) {
          SolidBackground(:final color) => [
            ColorButton(
              label: t.color,
              color: color,
              onChanged: (v) => set(ShotBackground.solid(color: v!)),
            ),
          ],
          final GradientBackground g => [
            for (var i = 0; i < g.colors.length; i++)
              ColorButton(
                label: t.colorN(i + 1),
                color: g.colors[i],
                onChanged: (v) => set(
                  g.copyWith(
                    colors: [
                      for (var k = 0; k < g.colors.length; k++)
                        k == i ? v! : g.colors[k],
                    ],
                  ),
                ),
              ),
            _RawSlider(
              label: t.angle,
              value: g.angle,
              max: 360,
              onChanged: (v) => show(g.copyWith(angle: v)),
              onEnd: c.commit,
            ),
          ],
          final PatternBackground p => [
            const SizedBox(height: 8),
            _Choices(
              values: PatternKind.values,
              value: p.kind,
              label: (k) => switch (k) {
                PatternKind.dots => t.patternDots,
                PatternKind.grid => t.patternGrid,
                PatternKind.diagonal => t.patternDiagonal,
                PatternKind.circles => t.patternCircles,
                PatternKind.waves => t.patternWaves,
              },
              onChanged: (k) => set(p.copyWith(kind: k)),
            ),
            ColorButton(
              label: t.color,
              color: p.color,
              onChanged: (v) => set(p.copyWith(color: v!)),
            ),
            ColorButton(
              label: t.patternColor,
              color: p.foreground,
              onChanged: (v) => set(
                p.copyWith(
                  foreground: withAlpha(v!, alphaOf(p.foreground) / 255),
                ),
              ),
            ),
            _RawSlider(
              label: t.opacity,
              value: alphaOf(p.foreground) / 255,
              onChanged: (v) =>
                  show(p.copyWith(foreground: withAlpha(p.foreground, v))),
              onEnd: c.commit,
            ),
            _RawSlider(
              label: t.patternScale,
              value: p.scale,
              min: 0.03,
              max: 0.25,
              onChanged: (v) => show(p.copyWith(scale: v)),
              onEnd: c.commit,
            ),
          ],
          final ImageBackground i => [
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: onImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(t.chooseImage),
              ),
            ),
            _RawSlider(
              label: t.blurAmount,
              value: i.blur,
              onChanged: (v) => show(i.copyWith(blur: v)),
              onEnd: c.commit,
            ),
            _RawSlider(
              label: t.darken,
              value: i.dim,
              onChanged: (v) => show(i.copyWith(dim: v)),
              onEnd: c.commit,
            ),
          ],
        },
      ],
    );
  }
}

String layerName(BuildContext context, ShotLayer l) {
  final t = context.l10n;
  return switch (l) {
    ScreenshotLayer() => t.layerScreenshot,
    TextLayer(:final text) => text.trim().isEmpty ? t.layerText : text,
    HighlightLayer() => t.layerHighlight,
    BlurLayer() => t.layerBlur,
    ShapeLayer(:final kind) => shapeName(context, kind),
  };
}

String shapeName(BuildContext context, ShapeKind k) {
  final t = context.l10n;
  return switch (k) {
    ShapeKind.rectangle => t.shapeRectangle,
    ShapeKind.ellipse => t.shapeEllipse,
    ShapeKind.line => t.shapeLine,
    ShapeKind.arrow => t.shapeArrow,
    ShapeKind.badge => t.shapeBadge,
  };
}

class _LayersPanel extends StatelessWidget {
  const _LayersPanel(this.c);
  final EditorController c;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Title(t.layers),
        for (final l in c.document.layers.reversed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            selected: l.id == c.selected.value,
            title: Text(
              layerName(context, l),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            onTap: () => c.selected.value = l.id,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: l.visible ? t.hide : t.show,
                  icon: Icon(
                    l.visible
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                  ),
                  onPressed: () => c.toggleVisible(l),
                ),
                IconButton(
                  tooltip: l.locked ? t.unlock : t.lock,
                  icon: Icon(
                    l.locked ? Icons.lock_outline : Icons.lock_open_outlined,
                    size: 20,
                  ),
                  onPressed: () => c.toggleLock(l),
                ),
              ],
            ),
          ),
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          selected: c.selected.value == EditorController.backgroundId,
          title: Text(t.background),
          onTap: () => c.selected.value = EditorController.backgroundId,
        ),
      ],
    );
  }
}
