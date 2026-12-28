import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app.dart';
import '../../document/domain/shot_document.dart';
import '../../render/paint_shot.dart';
import '../../render/shot_assets.dart';
import '../application/editor_controller.dart';
import '../domain/layer_edit.dart';

/// Zoom e deslocamento da visualização.
class ViewTransform {
  const ViewTransform([this.scale = 1, this.offset = Offset.zero]);
  final double scale;
  final Offset offset;
}

class EditorCanvas extends StatefulWidget {
  const EditorCanvas({
    required this.controller,
    required this.assets,
    required this.view,
    required this.heroTag,
    required this.shuttle,
    this.comparing,
    super.key,
  });

  final EditorController controller;
  final ShotAssets assets;
  final ValueNotifier<ViewTransform> view;
  final String heroTag;

  /// Imagem usada durante a animação de abrir e fechar.
  final WidgetBuilder shuttle;

  /// Documento gerado, mostrado enquanto o usuário compara.
  final ShotDocument? comparing;

  @override
  State<EditorCanvas> createState() => _EditorCanvasState();
}

enum _Grab { none, pan, move, resize, rotate }

class _EditorCanvasState extends State<EditorCanvas> {
  static const _handle = 14.0, _rotateGap = 34.0;

  _Grab _grab = _Grab.none;
  int _corner = 2;
  ShotLayer? _grabbed;
  Offset _startImage = Offset.zero;
  ViewTransform _startView = const ViewTransform();
  Offset _startFocal = Offset.zero;

  /// Onde o dedo encostou. O gesto só é reconhecido alguns pixels depois, já
  /// fora da alça que a pessoa quis pegar.
  Offset? _down;
  String? _editingText;

  EditorController get c => widget.controller;
  double get _w => c.document.format.width.toDouble();

  /// Tamanho da imagem com zoom 1, centralizada na área disponível.
  Rect _base(Size area) {
    final fit = applyBoxFit(
      BoxFit.contain,
      Size(_w, c.document.format.height.toDouble()),
      Size(math.max(1, area.width - 48), math.max(1, area.height - 56)),
    ).destination;
    return Alignment.center.inscribe(fit, Offset.zero & area);
  }

  Offset _toImage(Offset p, Rect base) {
    final v = widget.view.value;
    return (p - base.topLeft - v.offset) / v.scale * (_w / base.width);
  }

  Offset _toView(double x, double y, Rect base) {
    final v = widget.view.value;
    return Offset(x, y) * (base.width / _w) * v.scale + v.offset + base.topLeft;
  }

  List<Offset> _corners(LayerFrame f, Rect base) => [
    for (final (x, y) in [
      (f.rect.x, f.rect.y),
      (f.rect.right, f.rect.y),
      (f.rect.right, f.rect.bottom),
      (f.rect.x, f.rect.bottom),
    ])
      () {
        final (cx, cy) = f.toCanvas(x, y);
        return _toView(cx, cy, base);
      }(),
  ];

  static Offset _rotateHandle(List<Offset> k) {
    final top = (k[0] + k[1]) / 2, up = k[0] - k[3];
    final d = up.distance == 0 ? 1.0 : up.distance;
    return top + up / d * _rotateGap;
  }

  void _start(ScaleStartDetails d, Rect base) {
    final p = d.pointerCount == 1
        ? _down ?? d.localFocalPoint
        : d.localFocalPoint;
    _startFocal = p;
    _startView = widget.view.value;
    _startImage = _toImage(p, base);
    _grab = _Grab.pan;
    if (d.pointerCount > 1) return;
    final layer = c.selectedLayer;
    if (layer != null && !layer.locked && layer.visible) {
      final f = c.edit.frameOf(layer);
      if (f != null) {
        final k = _corners(f, base);
        for (var i = 0; i < 4; i++) {
          if ((k[i] - p).distance < 24) {
            _corner = i;
            _grab = _Grab.resize;
            _grabbed = layer;
            return;
          }
        }
        if (LayerEditor.canRotate(layer) &&
            (_rotateHandle(k) - p).distance < 24) {
          _grab = _Grab.rotate;
          _grabbed = layer;
          return;
        }
      }
    }
    final slop = 6 * _w / base.width;
    final selected = c.selected.value;
    final hit = c.edit.hitTest(_startImage.dx, _startImage.dy, slop: slop);
    final frame = layer == null ? null : c.edit.frameOf(layer);
    final inSelected =
        layer != null &&
        !layer.locked &&
        frame != null &&
        () {
          final (x, y) = frame.toLocal(_startImage.dx, _startImage.dy);
          return frame.rect.inflate(slop, slop).containsPoint(x, y);
        }();
    final id = inSelected ? selected : hit;
    if (id != null) {
      if (id != selected) c.selected.value = id;
      _grabbed = c.document.layer(id);
      _grab = _Grab.move;
    }
  }

  void _update(ScaleUpdateDetails d, Rect base) {
    final p = d.localFocalPoint;
    if (d.pointerCount > 1 && _grab != _Grab.pan) {
      // Um segundo dedo transforma o gesto em zoom.
      c.cancelDrag();
      _grab = _Grab.pan;
      _startFocal = p;
      _startView = widget.view.value;
    }
    final now = _toImage(p, base);
    final original = _grabbed;
    switch (_grab) {
      case _Grab.none:
        break;
      case _Grab.pan:
        final scale = (_startView.scale * d.scale).clamp(0.5, 8.0);
        final anchor =
            (_startFocal - base.topLeft - _startView.offset) / _startView.scale;
        widget.view.value = ViewTransform(
          scale,
          p - base.topLeft - anchor * scale,
        );
      case _Grab.move:
        final delta = now - _startImage;
        if (original is HighlightLayer || original is BlurLayer) {
          c.previewLayer(c.edit.moved(original!, delta.dx, delta.dy));
        } else if (original != null) {
          c.dragBy(
            original.id,
            delta.dx,
            delta.dy,
            6 * _w / base.width / widget.view.value.scale,
          );
        }
      case _Grab.resize:
        if (original == null) return;
        // Sempre a partir da camada original, para não acumular erro.
        final editor = LayerEditor(
          c.document.replaceLayer(original),
          c.measurer,
        );
        c.previewLayer(
          editor.resized(original, now.dx, now.dy, corner: _corner),
        );
      case _Grab.rotate:
        if (original == null) return;
        final f = c.edit.frameOf(original)!;
        final a = math.atan2(now.dy - f.cy, now.dx - f.cx) * 180 / math.pi;
        c.previewLayer(LayerEditor.rotated(original, a + 90));
    }
  }

  void _end() {
    switch (_grab) {
      case _Grab.move:
        c
          ..endDrag()
          ..commit();
      case _Grab.resize || _Grab.rotate:
        c.commit();
      case _Grab.none || _Grab.pan:
        break;
    }
    _grab = _Grab.none;
    _grabbed = null;
  }

  void _tap(Offset p, Rect base) {
    final at = _toImage(p, base);
    final h = c.document.format.height;
    final inside = at.dx >= 0 && at.dy >= 0 && at.dx <= _w && at.dy <= h;
    final hit = c.edit.hitTest(at.dx, at.dy, slop: 6 * _w / base.width);
    if (hit != null &&
        hit == c.selected.value &&
        c.document.layer(hit) is TextLayer) {
      setState(() => _editingText = hit);
      return;
    }
    c.selected.value =
        hit ?? (inside ? EditorController.backgroundId : null);
  }

  void zoomBy(double factor, Offset focal, Rect base) {
    final v = widget.view.value;
    final scale = (v.scale * factor).clamp(0.5, 8.0);
    final anchor = (focal - base.topLeft - v.offset) / v.scale;
    widget.view.value = ViewTransform(
      scale,
      focal - base.topLeft - anchor * scale,
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final area = constraints.biggest;
      final base = _base(area);
      return Listener(
        onPointerDown: (e) => _down = e.localPosition,
        onPointerSignal: (e) {
          if (e is PointerScrollEvent) {
            GestureBinding.instance.pointerSignalResolver.register(e, (_) {
              zoomBy(
                math.exp(-e.scrollDelta.dy / 400),
                e.localPosition,
                base,
              );
            });
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: (d) => _tap(d.localPosition, base),
          onScaleStart: (d) => _start(d, base),
          onScaleUpdate: (d) => _update(d, base),
          onScaleEnd: (_) => _end(),
          child: ClipRect(
            child: Stack(
              children: [
                Positioned.fromRect(
                  rect: base,
                  child: ValueListenableBuilder(
                    valueListenable: widget.view,
                    builder: (_, v, child) => Transform(
                      transform: Matrix4.translationValues(
                        v.offset.dx,
                        v.offset.dy,
                        0,
                      )..scaleByDouble(v.scale, v.scale, 1, 1),
                      child: child,
                    ),
                    child: Hero(
                      tag: widget.heroTag,
                      flightShuttleBuilder: (_, _, _, _, _) =>
                          widget.shuttle(context),
                      child: _layers(base.size),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _OverlayPainter(
                          this,
                          base,
                          Theme.of(context).colorScheme.primary,
                          visible:
                              widget.comparing == null && _editingText == null,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _layers(Size size) => ClipRect(
    child: Stack(
      fit: StackFit.expand,
      children: [
        RepaintBoundary(
          child: CustomPaint(painter: _BackgroundPainter(c, widget.assets)),
        ),
        ValueListenableBuilder(
          valueListenable: c.structure,
          builder: (_, ids, _) => Stack(
            fit: StackFit.expand,
            children: [
              for (final id in ids)
                if (id != _editingText)
                  _LayerView(
                    key: ValueKey(id),
                    id: id,
                    controller: c,
                    assets: widget.assets,
                  ),
            ],
          ),
        ),
        if (_editingText case final id?)
          _InlineText(
            key: ValueKey('inline-$id'),
            controller: c,
            layerId: id,
            size: size,
            onDone: () {
              if (mounted) setState(() => _editingText = null);
            },
          ),
        if (widget.comparing case final doc?)
          CustomPaint(painter: _ShotPainter(doc, widget.assets)),
      ],
    ),
  );
}

class _BackgroundPainter extends CustomPainter {
  _BackgroundPainter(this.c, this.assets)
    : super(repaint: c.signal(EditorController.backgroundId));
  final EditorController c;
  final ShotAssets assets;

  @override
  void paint(Canvas canvas, Size size) =>
      paintBackground(canvas, size, c.document.background, assets);

  @override
  bool shouldRepaint(_BackgroundPainter old) => old.assets != assets;
}

class _ShotPainter extends CustomPainter {
  _ShotPainter(this.doc, this.assets);
  final ShotDocument doc;
  final ShotAssets assets;

  @override
  void paint(Canvas canvas, Size size) => paintShot(canvas, size, doc, assets);

  @override
  bool shouldRepaint(_ShotPainter old) => old.doc != doc;
}

/// Uma camada em seu próprio limite de repintura. Durante o arraste só a
/// posição muda; sombras e desfoques não são recalculados.
class _LayerView extends StatelessWidget {
  const _LayerView({
    required this.id,
    required this.controller,
    required this.assets,
    super.key,
  });

  final String id;
  final EditorController controller;
  final ShotAssets assets;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, box) => ValueListenableBuilder(
      valueListenable: controller.drag,
      builder: (_, drag, child) {
        final k = box.maxWidth / controller.document.format.width;
        final offset = drag != null && controller.follows(id, drag.layerId)
            ? Offset(drag.snap.dx, drag.snap.dy) * k
            : Offset.zero;
        return Transform.translate(offset: offset, child: child);
      },
      child: RepaintBoundary(
        child: CustomPaint(
          size: Size.infinite,
          painter: _LayerPainter(id, controller, assets),
        ),
      ),
    ),
  );
}

class _LayerPainter extends CustomPainter {
  _LayerPainter(this.id, this.c, this.assets) : super(repaint: c.signal(id));
  final String id;
  final EditorController c;
  final ShotAssets assets;

  @override
  void paint(Canvas canvas, Size size) {
    final layer = c.document.layer(id);
    if (layer != null) paintLayer(canvas, size, c.document, layer, assets);
  }

  @override
  bool shouldRepaint(_LayerPainter old) => old.id != id || old.assets != assets;
}

class _OverlayPainter extends CustomPainter {
  _OverlayPainter(this.s, this.base, this.color, {required this.visible})
    : super(
        repaint: Listenable.merge([
          s.c.live,
          s.c.selected,
          s.c.drag,
          s.widget.view,
        ]),
      );

  final _EditorCanvasState s;
  final Rect base;
  final Color color;
  final bool visible;

  @override
  void paint(Canvas canvas, Size size) {
    if (!visible) return;
    final layer = s.c.selectedLayer;
    final frame = layer == null ? null : s.c.edit.frameOf(layer);
    if (layer == null || frame == null) return;
    final drag = s.c.drag.value;
    final k = base.width / s._w * s.widget.view.value.scale;
    final shift = drag == null
        ? Offset.zero
        : Offset(drag.snap.dx, drag.snap.dy) * k;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    if (drag != null) {
      final guide = Paint()
        ..color = const Color(0xffff3d71)
        ..strokeWidth = 1;
      if (drag.snap.guideX case final x?) {
        final vx = s._toView(x, 0, base).dx;
        canvas.drawLine(Offset(vx, 0), Offset(vx, size.height), guide);
      }
      if (drag.snap.guideY case final y?) {
        final vy = s._toView(0, y, base).dy;
        canvas.drawLine(Offset(0, vy), Offset(size.width, vy), guide);
      }
    }

    final corners = [for (final p in s._corners(frame, base)) p + shift];
    canvas.drawPath(Path()..addPolygon(corners, true), line);
    if (layer.locked || drag != null) return;
    final fill = Paint()..color = const Color(0xffffffff);
    void knob(Offset p, double r) => canvas
      ..drawCircle(p, r, fill)
      ..drawCircle(p, r, line);
    for (final p in corners) {
      knob(p, _EditorCanvasState._handle / 2);
    }
    if (LayerEditor.canRotate(layer)) {
      final r = _EditorCanvasState._rotateHandle(corners);
      canvas.drawLine((corners[0] + corners[1]) / 2, r, line);
      knob(r, _EditorCanvasState._handle / 2);
    }
  }

  @override
  bool shouldRepaint(_OverlayPainter old) =>
      old.base != base || old.visible != visible || old.color != color;
}

/// Campo de texto sobre a própria imagem, com o mesmo estilo da camada.
class _InlineText extends StatefulWidget {
  const _InlineText({
    required this.controller,
    required this.layerId,
    required this.size,
    required this.onDone,
    super.key,
  });

  final EditorController controller;
  final String layerId;
  final Size size;
  final VoidCallback onDone;

  @override
  State<_InlineText> createState() => _InlineTextState();
}

class _InlineTextState extends State<_InlineText> {
  late final _text = TextEditingController(text: _layer?.text);
  final _focus = FocusNode();

  TextLayer? get _layer => switch (widget.controller.document.layer(
    widget.layerId,
  )) {
    final TextLayer t => t,
    _ => null,
  };

  @override
  void initState() {
    super.initState();
    _focus
      ..requestFocus()
      ..addListener(() {
        if (!_focus.hasFocus) _finish();
      });
  }

  void _finish() {
    widget.controller.commit();
    widget.onDone();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.controller.live,
    builder: (context, _) => _field(context),
  );

  Widget _field(BuildContext context) {
    final t = _layer;
    if (t == null) return const SizedBox.shrink();
    final w = widget.size.width;
    return Stack(
      children: [
        Positioned(
          left: t.rect.x * w,
          top: t.rect.y * widget.size.height,
          width: t.rect.w * w,
          child: Semantics(
            label: context.l10n.textContent,
            child: TextField(
              controller: _text,
              focusNode: _focus,
              maxLines: null,
              cursorColor: Color(t.color),
              textAlign: switch (t.align) {
                TextAlignment.left => TextAlign.left,
                TextAlignment.center => TextAlign.center,
                TextAlignment.right => TextAlign.right,
              },
              style: TextStyle(
                fontFamily: t.fontFamily,
                fontSize: t.fontSize * w,
                fontWeight: FontWeight.values.firstWhere(
                  (x) => x.value == t.weight,
                  orElse: () => FontWeight.w700,
                ),
                height: t.lineHeight,
                letterSpacing: t.letterSpacing * w,
                color: Color(t.color),
              ),
              decoration: const InputDecoration.collapsed(hintText: ''),
              onChanged: (s) {
                final l = _layer;
                if (l != null) {
                  widget.controller.previewLayer(l.copyWith(text: s));
                }
              },
              onTapOutside: (_) => _focus.unfocus(),
            ),
          ),
        ),
      ],
    );
  }
}
