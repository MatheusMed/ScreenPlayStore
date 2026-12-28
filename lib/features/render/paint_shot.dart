import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../core/geometry.dart';
import '../document/domain/screenshot_geometry.dart';
import '../document/domain/shot_document.dart';
import 'shot_assets.dart';
import 'text_layout.dart';

/// Único renderizador do app: prévia, miniatura e arquivo final passam por aqui.
void paintShot(Canvas canvas, Size size, ShotDocument doc, ShotAssets assets) {
  canvas.save();
  canvas.clipRect(Offset.zero & size);
  paintBackground(canvas, size, doc.background, assets);
  for (final layer in doc.layers) {
    paintLayer(canvas, size, doc, layer, assets);
  }
  canvas.restore();
}

Rect _rect(NRect r) => Rect.fromLTWH(r.x, r.y, r.w, r.h);

double _sigma(double blur) => math.max(0.01, blur * 0.5);

void _paintImage(Canvas c, ui.Image image, Rect src, Rect dst) {
  if (src.isEmpty || dst.isEmpty) return;
  c.drawImageRect(
    image,
    src,
    dst,
    Paint()
      ..filterQuality = dst.width > src.width
          ? FilterQuality.high
          : FilterQuality.medium,
  );
}

// ---------------------------------------------------------------------------
// Fundo

void paintBackground(
  Canvas canvas,
  Size size,
  ShotBackground background,
  ShotAssets assets,
) {
  final full = Offset.zero & size;
  switch (background) {
    case SolidBackground(:final color):
      canvas.drawRect(full, Paint()..color = Color(color | 0xff000000));
    case GradientBackground(:final colors, :final angle):
      // O gradiente cobre o panorama inteiro; cada imagem mostra sua faixa.
      final world = Rect.fromLTWH(
        -background.slice * size.width,
        0,
        size.width * background.slices,
        size.height,
      );
      final list = [for (final c in colors) Color(c | 0xff000000)];
      if (list.length < 2) {
        canvas.drawRect(
          full,
          Paint()..color = list.firstOrNull ?? const Color(0xffffffff),
        );
        return;
      }
      final a = angle * math.pi / 180;
      final half =
          (world.width * math.cos(a).abs() + world.height * math.sin(a).abs()) /
          2;
      final d = Offset(math.cos(a), math.sin(a)) * half;
      canvas.drawRect(
        full,
        Paint()
          ..shader = ui.Gradient.linear(
            world.center - d,
            world.center + d,
            list,
            [for (var i = 0; i < list.length; i++) i / (list.length - 1)],
          ),
      );
    case final PatternBackground p:
      canvas.drawRect(full, Paint()..color = Color(p.color | 0xff000000));
      _paintPattern(canvas, size, p);
    case ImageBackground(:final assetId, :final blur, :final dim):
      canvas.drawRect(full, Paint()..color = const Color(0xff202024));
      final image = assets.image(assetId);
      if (image != null) {
        final src = Size(image.width.toDouble(), image.height.toDouble());
        final fit = applyBoxFit(BoxFit.cover, src, size);
        final sigma = blur * size.width * 0.05;
        if (sigma > 0) {
          canvas.saveLayer(
            full,
            Paint()
              ..imageFilter = ui.ImageFilter.blur(
                sigmaX: sigma,
                sigmaY: sigma,
                tileMode: TileMode.clamp,
              ),
          );
        }
        _paintImage(
          canvas,
          image,
          Alignment.center.inscribe(fit.source, Offset.zero & src),
          // Folga para o desfoque não clarear as bordas.
          sigma > 0 ? full.inflate(sigma * 2) : full,
        );
        if (sigma > 0) canvas.restore();
      }
      if (dim > 0) {
        canvas.drawRect(
          full,
          Paint()..color = Color.fromRGBO(0, 0, 0, dim.clamp(0.0, 1.0)),
        );
      }
  }
}

void _paintPattern(Canvas canvas, Size size, PatternBackground p) {
  final w = size.width, h = size.height;
  final step = math.max(4.0, p.scale * w);
  final offset = p.slice * w;
  final fill = Paint()
    ..color = Color(p.foreground)
    ..isAntiAlias = true;
  final stroke = Paint()
    ..color = Color(p.foreground)
    ..style = PaintingStyle.stroke
    ..strokeWidth = math.max(1, step * 0.06);
  final startX = -(offset % step);
  switch (p.kind) {
    case PatternKind.dots:
      for (var y = step / 2; y < h + step; y += step) {
        for (var x = startX - step / 2; x < w + step; x += step) {
          canvas.drawCircle(Offset(x, y), step * 0.12, fill);
        }
      }
    case PatternKind.grid:
      for (var x = startX; x < w + step; x += step) {
        canvas.drawLine(Offset(x, 0), Offset(x, h), stroke);
      }
      for (var y = 0.0; y < h + step; y += step) {
        canvas.drawLine(Offset(0, y), Offset(w, y), stroke);
      }
    case PatternKind.diagonal:
      stroke.strokeWidth = step * 0.3;
      final first = -((h + offset) / step).ceil() * step - offset % step;
      for (var x = first; x < w + step; x += step) {
        canvas.drawLine(Offset(x, h), Offset(x + h, 0), stroke);
      }
    case PatternKind.circles:
      final total = w * p.slices;
      for (var i = 0; i < 3 * p.slices; i++) {
        final cx = (i + 0.35) / (3 * p.slices) * total - offset;
        final cy = h * (0.15 + 0.7 * ((i * 0.618) % 1));
        canvas.drawCircle(Offset(cx, cy), step * (2 + i % 3), fill);
      }
    case PatternKind.waves:
      // A fase depende da posição no panorama, então a onda continua na
      // imagem seguinte.
      for (var band = 0; band < 3; band++) {
        final base = h * (0.45 + band * 0.18), amp = h * 0.05;
        final path = Path()..moveTo(0, h);
        for (var i = 0; i <= 64; i++) {
          final x = w * i / 64, gx = x + offset;
          path.lineTo(
            x,
            base + amp * math.sin(gx / w * math.pi * 1.3 + band * 1.1),
          );
        }
        path
          ..lineTo(w, h)
          ..close();
        canvas.drawPath(path, fill);
      }
  }
}

// ---------------------------------------------------------------------------
// Camadas

void paintLayer(
  Canvas canvas,
  Size size,
  ShotDocument doc,
  ShotLayer layer,
  ShotAssets assets,
) {
  if (!layer.visible) return;
  switch (layer) {
    case final ScreenshotLayer s:
      _paintScreenshot(canvas, size, doc, s, assets);
    case final TextLayer t:
      _paintText(canvas, size, t);
    case final HighlightLayer h:
      final shot = doc.screenshot(h.targetId);
      if (shot != null && shot.visible) {
        _paintHighlight(canvas, size, doc, h, shot, assets);
      }
    case final ShapeLayer s:
      _paintShape(canvas, size, s);
    case BlurLayer():
      // Faz parte do conteúdo do print (ver [_paintContent]), para que nenhum
      // zoom ou reordenação de camadas revele a área sensível.
      break;
  }
}

void _rotateAround(Canvas canvas, double cx, double cy, double radians) {
  if (radians == 0) return;
  canvas
    ..translate(cx, cy)
    ..rotate(radians)
    ..translate(-cx, -cy);
}

RRect _screenShape(ScreenshotGeometry g) {
  final side = FrameInsets.of(g.layer.frame).side;
  final radius = math.max(0.0, g.layer.cornerRadius - side) * g.outer.w;
  final bottom = g.layer.frame == FrameKind.laptop ? radius * 0.2 : radius;
  return RRect.fromRectAndCorners(
    _rect(g.screen),
    topLeft: Radius.circular(radius),
    topRight: Radius.circular(radius),
    bottomLeft: Radius.circular(bottom),
    bottomRight: Radius.circular(bottom),
  );
}

void _paintScreenshot(
  Canvas canvas,
  Size size,
  ShotDocument doc,
  ScreenshotLayer s,
  ShotAssets assets,
) {
  final g = ScreenshotGeometry(s, size.width, size.height);
  final outer = RRect.fromRectAndRadius(
    _rect(g.outer),
    Radius.circular(s.cornerRadius * g.outer.w),
  );
  canvas.save();
  _rotateAround(canvas, g.outer.cx, g.outer.cy, g.radians);

  final shadow = s.shadow;
  if (shadow != null) {
    canvas.drawRRect(
      outer.shift(Offset(shadow.dx * size.width, shadow.dy * size.width)),
      Paint()
        ..color = Color(shadow.color)
        ..maskFilter = MaskFilter.blur(
          BlurStyle.normal,
          _sigma(shadow.blur * size.width),
        ),
    );
  }
  if (s.frame != FrameKind.none) _paintFrame(canvas, g, outer);

  canvas
    ..save()
    ..clipRRect(_screenShape(g));
  _paintContent(canvas, doc, g, assets);
  canvas
    ..restore()
    ..restore();
}

void _paintFrame(Canvas canvas, ScreenshotGeometry g, RRect outer) {
  final w = g.outer.w;
  final base = Color(g.layer.frameColor);
  final light = Color.lerp(base, const Color(0xffffffff), 0.28)!;
  final dark = Color.lerp(base, const Color(0xff000000), 0.35)!;
  final body = Paint()..color = base;

  if (g.layer.frame == FrameKind.phone) {
    // Botões laterais genéricos.
    final button = Paint()..color = dark;
    final bw = w * 0.012;
    for (final (y, h) in [(0.24, 0.10), (0.38, 0.16)]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(g.outer.right - bw * 0.4, g.outer.y + w * y, bw, w * h),
          Radius.circular(bw / 2),
        ),
        button,
      );
    }
  }
  canvas.drawRRect(outer, body);
  canvas.drawRRect(
    outer.deflate(w * 0.003),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.006
      ..shader = ui.Gradient.linear(
        outer.outerRect.topLeft,
        outer.outerRect.bottomRight,
        [light, dark, light],
        const [0, 0.5, 1],
      ),
  );
  if (g.layer.frame == FrameKind.laptop) {
    // Base do notebook, dentro da própria moldura.
    final top = g.screen.bottom + w * 0.022;
    canvas.drawRect(
      Rect.fromLTWH(g.outer.x + w * 0.02, top, w * 0.96, w * 0.003),
      Paint()..color = dark,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(g.outer.cx, top + w * 0.008),
          width: w * 0.14,
          height: w * 0.01,
        ),
        Radius.circular(w * 0.005),
      ),
      Paint()..color = dark,
    );
  }
}

/// Conteúdo da tela: print, barra de status limpa e desfoques.
void _paintContent(
  Canvas canvas,
  ShotDocument doc,
  ScreenshotGeometry g,
  ShotAssets assets,
) {
  final s = g.layer;
  final dst = _rect(g.screen);
  final image = assets.image(s.assetId);
  if (image == null) {
    canvas.drawRect(dst, Paint()..color = const Color(0xffc9c9cf));
    return;
  }
  final src = Rect.fromLTWH(
    s.crop.x * image.width,
    s.crop.y * image.height,
    s.crop.w * image.width,
    s.crop.h * image.height,
  );
  _paintImage(canvas, image, src, dst);

  final bar = s.statusBar;
  if (bar != null) {
    _paintStatusBar(
      canvas,
      _rect(g.sourceToScreen(NRect(0, 0, 1, bar.height))),
      bar,
    );
  }
  for (final b in doc.layers.whereType<BlurLayer>()) {
    if (!b.visible || b.targetId != s.id) continue;
    final area = _rect(g.sourceToScreen(b.region));
    final sigma = math.max(
      dst.width * 0.012,
      math.min(area.height, area.width) * (0.35 + b.intensity * 0.5),
    );
    canvas
      ..save()
      ..clipRect(area)
      ..drawRect(area, Paint()..color = const Color(0xff9a9aa2))
      ..saveLayer(
        area,
        Paint()
          ..imageFilter = ui.ImageFilter.blur(
            sigmaX: sigma,
            sigmaY: sigma,
            tileMode: TileMode.clamp,
          ),
      );
    _paintImage(canvas, image, src, dst);
    canvas
      ..restore()
      ..restore();
  }
}

void _paintStatusBar(Canvas canvas, Rect r, CleanStatusBar bar) {
  canvas.drawRect(
    Rect.fromLTRB(r.left - 1, r.top - 1, r.right + 1, r.bottom),
    Paint()..color = Color(bar.background | 0xff000000),
  );
  final color = Color(bar.foreground | 0xff000000);
  final unit = math.min(r.height * 0.42, r.width * 0.045);
  final cy = r.center.dy;
  final text = TextPainter(
    text: TextSpan(
      text: bar.time,
      style: TextStyle(
        fontFamily: 'Poppins',
        fontWeight: FontWeight.w600,
        fontSize: unit,
        height: 1,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
  )..layout();
  text.paint(canvas, Offset(r.left + r.width * 0.07, cy - text.height / 2));
  text.dispose();

  final fill = Paint()..color = color;
  // Bateria cheia.
  var x = r.right - r.width * 0.06 - unit * 1.7;
  final body = Rect.fromLTWH(x, cy - unit * 0.42, unit * 1.55, unit * 0.84);
  canvas
    ..drawRRect(
      RRect.fromRectAndRadius(body, Radius.circular(unit * 0.2)),
      fill,
    )
    ..drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(body.right + unit * 0.06, cy - unit * 0.16, unit * 0.1, unit * 0.32),
        Radius.circular(unit * 0.05),
      ),
      fill,
    );
  // Wi-Fi cheio.
  x -= unit * 0.45;
  final wifi = Offset(x - unit * 0.55, cy + unit * 0.42);
  canvas.drawPath(
    Path()
      ..moveTo(wifi.dx, wifi.dy)
      ..arcTo(
        Rect.fromCircle(center: wifi, radius: unit * 0.92),
        -math.pi * 0.75,
        math.pi * 0.5,
        false,
      )
      ..close(),
    fill,
  );
  // Sinal cheio.
  x -= unit * 1.6;
  for (var i = 0; i < 4; i++) {
    final h = unit * (0.32 + i * 0.18);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x - unit * (3 - i) * 0.26 - unit * 0.18, cy + unit * 0.42 - h, unit * 0.18, h),
        Radius.circular(unit * 0.05),
      ),
      fill,
    );
  }
}

void _paintText(Canvas canvas, Size size, TextLayer t) {
  if (t.text.isEmpty) return;
  final p = layoutText(t, size.width);
  final at = Offset(t.rect.x * size.width, t.rect.y * size.height);
  canvas.save();
  if (t.rotation != 0) {
    final b = const FlutterTextMeasurer().measure(t, size.width, size.height);
    _rotateAround(canvas, b.bounds.cx, b.bounds.cy, t.rotation * math.pi / 180);
  }
  p.paint(canvas, at);
  canvas.restore();
  p.dispose();
}

void _paintHighlight(
  Canvas canvas,
  Size size,
  ShotDocument doc,
  HighlightLayer h,
  ScreenshotLayer shot,
  ShotAssets assets,
) {
  final g = ScreenshotGeometry(shot, size.width, size.height);
  final visible = g.sourceToScreen(h.region).intersect(g.screen);
  if (visible == null) return;
  final unit = size.width;
  final k = h.intensity.clamp(0.0, 1.0);
  final area = RRect.fromRectAndRadius(
    _rect(visible),
    Radius.circular(math.min(unit * 0.018, visible.h * 0.3)),
  );

  if (h.effect == HighlightEffect.zoom) {
    final source = g.screenToSource(visible);
    final to = zoomCalloutRect(g, source, k, size.width, size.height);
    final shape = RRect.fromRectAndRadius(
      _rect(to),
      Radius.circular(math.min(unit * 0.03, to.h * 0.3)),
    );
    canvas
      ..drawRRect(
        shape.shift(Offset(0, unit * 0.012)),
        Paint()
          ..color = const Color(0x73000000)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.02),
      )
      ..save()
      ..clipRRect(shape)
      ..translate(to.x, to.y)
      ..scale(to.w / visible.w, to.h / visible.h)
      ..translate(-visible.x, -visible.y);
    _paintContent(canvas, doc, g, assets);
    canvas
      ..restore()
      ..drawRRect(
        shape,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 0.006
          ..color = Color(h.color),
      );
    return;
  }

  canvas.save();
  _rotateAround(canvas, g.outer.cx, g.outer.cy, g.radians);
  switch (h.effect) {
    case HighlightEffect.outline:
      canvas.drawRRect(
        area.inflate(unit * 0.004),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * (0.004 + 0.01 * k)
          ..color = Color(h.color),
      );
    case HighlightEffect.glow:
      for (final (width, sigma) in [(0.03, 0.03), (0.014, 0.012)]) {
        canvas.drawRRect(
          area.inflate(unit * 0.004),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = unit * width * (0.5 + k)
            ..color = Color(h.color)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              unit * sigma * (0.4 + k),
            ),
        );
      }
      canvas.drawRRect(
        area.inflate(unit * 0.004),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = unit * 0.005
          ..color = Color(h.color),
      );
    case HighlightEffect.shadow:
      canvas
        ..save()
        ..clipRRect(_screenShape(g))
        ..drawRRect(
          area.shift(Offset(0, unit * 0.01)),
          Paint()
            ..color = Color.fromRGBO(0, 0, 0, 0.35 + 0.45 * k)
            ..maskFilter = MaskFilter.blur(
              BlurStyle.normal,
              unit * (0.012 + 0.02 * k),
            ),
        )
        ..clipRRect(area);
      _paintContent(canvas, doc, g, assets);
      canvas.restore();
    case HighlightEffect.dim:
      canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRRect(_screenShape(g))
          ..addRRect(area),
        Paint()..color = Color.fromRGBO(0, 0, 0, 0.2 + 0.55 * k),
      );
    case HighlightEffect.zoom:
      break;
  }
  canvas.restore();
}

void _paintShape(Canvas canvas, Size size, ShapeLayer s) {
  final r = _rect(s.rect.scale(size.width, size.height));
  final width = s.strokeWidth * size.width;
  final paint = Paint()
    ..color = Color(s.color)
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..style = s.filled ? PaintingStyle.fill : PaintingStyle.stroke;
  canvas.save();
  _rotateAround(canvas, r.center.dx, r.center.dy, s.rotation * math.pi / 180);
  switch (s.kind) {
    case ShapeKind.rectangle:
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(size.width * 0.015)),
        paint,
      );
    case ShapeKind.ellipse:
      canvas.drawOval(r, paint);
    case ShapeKind.line:
      canvas.drawLine(
        r.centerLeft,
        r.centerRight,
        paint..style = PaintingStyle.stroke,
      );
    case ShapeKind.arrow:
      final head = math.min(math.max(width * 3.5, r.height / 2), r.width / 2);
      canvas.drawPath(
        Path()
          ..moveTo(r.left, r.center.dy)
          ..lineTo(r.right, r.center.dy)
          ..moveTo(r.right - head, r.center.dy - head * 0.7)
          ..lineTo(r.right, r.center.dy)
          ..lineTo(r.right - head, r.center.dy + head * 0.7),
        paint..style = PaintingStyle.stroke,
      );
    case ShapeKind.badge:
      canvas.drawRRect(
        RRect.fromRectAndRadius(r, Radius.circular(r.shortestSide / 2)),
        paint,
      );
      if (s.label.isNotEmpty) {
        final p = TextPainter(
          text: TextSpan(
            text: s.label,
            style: TextStyle(
              fontFamily: 'Poppins',
              fontWeight: FontWeight.w700,
              fontSize: r.height * 0.45,
              height: 1.1,
              color: Color(s.labelColor),
            ),
          ),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
          maxLines: 1,
        )..layout();
        final k = math.min(1.0, r.width * 0.86 / math.max(1, p.width));
        canvas
          ..translate(r.center.dx, r.center.dy)
          ..scale(k);
        p.paint(canvas, Offset(-p.width / 2, -p.height / 2));
        p.dispose();
      }
  }
  canvas.restore();
}
