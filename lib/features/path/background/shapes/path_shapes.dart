import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';

/// Shared 2D flat vector drawing primitives used by all path background
/// painters. Strictly flat fills, rounded corners, optional chunky underside
/// strips, and outlines <= 2.5px.
abstract final class PathShapes {
  /// Draws a flat rounded rectangle with an optional darker bottom "underside"
  /// strip (matching Sprout's chunky button aesthetic).
  static void roundedBox(
    Canvas canvas,
    Rect rect, {
    required double radius,
    required Color fill,
    Color? underside,
    double undersideHeight = 3.5,
    Color? stroke,
    double strokeWidth = 1.5,
  }) {
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(radius));
    final fillPaint = Paint()
      ..color = fill
      ..style = PaintingStyle.fill;

    if (underside != null && rect.height > undersideHeight * 1.5) {
      canvas.save();
      canvas.clipRRect(rrect);
      canvas.drawRect(rect, fillPaint);
      final stripRect = Rect.fromLTWH(
        rect.left,
        rect.bottom - undersideHeight,
        rect.width,
        undersideHeight,
      );
      canvas.drawRect(
        stripRect,
        Paint()
          ..color = underside
          ..style = PaintingStyle.fill,
      );
      canvas.restore();
    } else {
      canvas.drawRRect(rrect, fillPaint);
    }

    if (stroke != null) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth.clamp(0.5, 2.5),
      );
    }
  }

  /// Draws a soft, fluffy flat 2D cloud made of overlapping circles + base pill.
  static void cloud(
    Canvas canvas,
    Offset center,
    double width,
    BackgroundPalette palette, {
    double opacity = 0.72,
    bool locked = false,
  }) {
    final h = width * 0.38;
    final fill = palette.tone(palette.cloudFill, opacity: opacity, locked: locked);
    final under =
        palette.tone(palette.cloudUnderside, opacity: opacity, locked: locked);

    final baseRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + h * 0.14),
      width: width,
      height: h * 0.56,
    );
    roundedBox(
      canvas,
      baseRect,
      radius: h * 0.28,
      fill: fill,
      underside: under,
      undersideHeight: h * 0.16,
    );

    final puffPaint = Paint()..color = fill;
    canvas.drawCircle(
      Offset(center.dx - width * 0.18, center.dy - h * 0.05),
      h * 0.34,
      puffPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + width * 0.06, center.dy - h * 0.16),
      h * 0.42,
      puffPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + width * 0.26, center.dy - h * 0.02),
      h * 0.28,
      puffPaint,
    );
  }

  /// Draws a small flat round tree with a chunky trunk and leafy crown.
  static void tree(
    Canvas canvas,
    Offset baseCenter,
    double height,
    BackgroundPalette palette, {
    double opacity = 0.52,
    bool locked = false,
  }) {
    final trunkW = height * 0.16;
    final trunkH = height * 0.40;
    final trunkRect = Rect.fromLTWH(
      baseCenter.dx - trunkW / 2,
      baseCenter.dy - trunkH,
      trunkW,
      trunkH,
    );
    roundedBox(
      canvas,
      trunkRect,
      radius: trunkW * 0.4,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.woodDark, opacity: opacity, locked: locked),
      undersideHeight: 3,
    );

    final crownR = height * 0.34;
    final crownCenter = Offset(baseCenter.dx, baseCenter.dy - trunkH - crownR * 0.55);
    canvas.drawCircle(
      crownCenter,
      crownR,
      Paint()
        ..color =
            palette.tone(palette.leafMid, opacity: opacity, locked: locked),
    );
    // Light top-left highlight puff
    canvas.drawCircle(
      Offset(crownCenter.dx - crownR * 0.25, crownCenter.dy - crownR * 0.22),
      crownR * 0.48,
      Paint()
        ..color =
            palette.tone(palette.leafLight, opacity: opacity, locked: locked),
    );
  }

  /// Draws a low rounded bush with two overlapping leafy mounds.
  static void bush(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    double opacity = 0.48,
    bool locked = false,
  }) {
    final h = width * 0.44;
    final mainPaint = Paint()
      ..color = palette.tone(palette.leafMid, opacity: opacity, locked: locked);
    final lightPaint = Paint()
      ..color =
          palette.tone(palette.leafLight, opacity: opacity, locked: locked);

    canvas.drawCircle(
      Offset(baseCenter.dx - width * 0.18, baseCenter.dy - h * 0.45),
      h * 0.48,
      mainPaint,
    );
    canvas.drawCircle(
      Offset(baseCenter.dx + width * 0.16, baseCenter.dy - h * 0.42),
      h * 0.44,
      mainPaint,
    );
    canvas.drawCircle(
      Offset(baseCenter.dx, baseCenter.dy - h * 0.58),
      h * 0.42,
      lightPaint,
    );

    // Flatten bottom cleanly
    roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - width * 0.42,
        baseCenter.dy - h * 0.32,
        width * 0.84,
        h * 0.32,
      ),
      radius: h * 0.16,
      fill: palette.tone(palette.leafMid, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.leafAccent, opacity: opacity, locked: locked),
      undersideHeight: 3,
    );
  }

  /// Draws a cute potted office plant (terracotta/wood pot + 3 sprout leaves).
  static void pottedPlant(
    Canvas canvas,
    Offset baseCenter,
    double size,
    BackgroundPalette palette, {
    double opacity = 0.54,
    bool locked = false,
  }) {
    final potW = size * 0.54;
    final potH = size * 0.36;
    final potRect = Rect.fromLTWH(
      baseCenter.dx - potW / 2,
      baseCenter.dy - potH,
      potW,
      potH,
    );
    roundedBox(
      canvas,
      potRect,
      radius: 6,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.woodDark, opacity: opacity, locked: locked),
      undersideHeight: 4,
    );
    // Pot rim
    roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - potW * 0.56,
        baseCenter.dy - potH - 4,
        potW * 1.12,
        7,
      ),
      radius: 4,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
    );

    final stemBase = Offset(baseCenter.dx, baseCenter.dy - potH - 3);
    final stemPaint = Paint()
      ..color =
          palette.tone(palette.leafAccent, opacity: opacity, locked: locked)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      stemBase,
      Offset(stemBase.dx, stemBase.dy - size * 0.38),
      stemPaint,
    );

    // Left, right, and top leaves
    _drawLeaf(
      canvas,
      Offset(stemBase.dx - size * 0.16, stemBase.dy - size * 0.24),
      size * 0.24,
      -0.65,
      palette.tone(palette.leafMid, opacity: opacity, locked: locked),
    );
    _drawLeaf(
      canvas,
      Offset(stemBase.dx + size * 0.16, stemBase.dy - size * 0.22),
      size * 0.24,
      0.65,
      palette.tone(palette.leafLight, opacity: opacity, locked: locked),
    );
    _drawLeaf(
      canvas,
      Offset(stemBase.dx, stemBase.dy - size * 0.42),
      size * 0.22,
      0.0,
      palette.tone(palette.leafLight, opacity: opacity, locked: locked),
    );
  }

  static void _drawLeaf(
    Canvas canvas,
    Offset center,
    double length,
    double angle,
    Color color,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    final oval = Rect.fromCenter(
      center: Offset.zero,
      width: length * 0.55,
      height: length,
    );
    canvas.drawOval(oval, Paint()..color = color);
    canvas.restore();
  }

  /// Draws a flat coffee mug (steam is animated separately when needed).
  static void mug(
    Canvas canvas,
    Offset baseCenter,
    double size,
    BackgroundPalette palette, {
    double opacity = 0.55,
    bool locked = false,
  }) {
    final w = size * 0.68;
    final h = size * 0.62;
    final rect = Rect.fromLTWH(
      baseCenter.dx - w / 2,
      baseCenter.dy - h,
      w,
      h,
    );

    // Handle on right
    final handleRect = Rect.fromCenter(
      center: Offset(rect.right + size * 0.06, rect.center.dy),
      width: size * 0.24,
      height: h * 0.52,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(handleRect, Radius.circular(size * 0.12)),
      Paint()
        ..color =
            palette.tone(palette.folderAmberDark, opacity: opacity, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    roundedBox(
      canvas,
      rect,
      radius: 6,
      fill: palette.tone(palette.folderAmber, opacity: opacity, locked: locked),
      underside: palette.tone(palette.folderAmberDark,
          opacity: opacity, locked: locked),
      undersideHeight: 4,
    );
  }

  /// Draws animated or static coffee steam wisps above a mug.
  static void mugSteam(
    Canvas canvas,
    Offset mugTopCenter,
    double size,
    double phase,
    BackgroundPalette palette, {
    double opacity = 0.45,
    bool locked = false,
  }) {
    final paint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (var i = -1; i <= 1; i += 2) {
      final startX = mugTopCenter.dx + i * size * 0.12;
      final wiggle = sin(phase * 2 * pi + i) * 2.5;
      final path = Path()
        ..moveTo(startX, mugTopCenter.dy - 3)
        ..quadraticBezierTo(
          startX + wiggle,
          mugTopCenter.dy - size * 0.22,
          startX - wiggle * 0.8,
          mugTopCenter.dy - size * 0.42,
        );
      canvas.drawPath(path, paint);
    }
  }

  /// Draws a flat desktop monitor on a stand.
  static void monitor(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    double opacity = 0.55,
    bool locked = false,
  }) {
    final screenH = width * 0.62;
    final standH = width * 0.16;
    final screenRect = Rect.fromLTWH(
      baseCenter.dx - width / 2,
      baseCenter.dy - standH - screenH,
      width,
      screenH,
    );

    // Stand neck & base
    roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - width * 0.08,
        baseCenter.dy - standH,
        width * 0.16,
        standH,
      ),
      radius: 2,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
    roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - width * 0.26,
        baseCenter.dy - 4,
        width * 0.52,
        4,
      ),
      radius: 2,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );

    // Outer monitor frame
    roundedBox(
      canvas,
      screenRect,
      radius: 7,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingShade, opacity: opacity, locked: locked),
      undersideHeight: 4,
    );

    // Inner blue screen
    final inner = screenRect.deflate(4.5);
    roundedBox(
      canvas,
      inner,
      radius: 4,
      fill: palette.tone(palette.skyBlue, opacity: opacity, locked: locked),
    );

    // Simple code/chart bars on screen
    final barPaint = Paint()
      ..color =
          palette.tone(palette.paperWhite, opacity: opacity + 0.1, locked: locked)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(inner.left + 6, inner.top + 8),
      Offset(inner.left + inner.width * 0.55, inner.top + 8),
      barPaint,
    );
    canvas.drawLine(
      Offset(inner.left + 6, inner.top + 14),
      Offset(inner.left + inner.width * 0.78, inner.top + 14),
      barPaint,
    );
    canvas.drawLine(
      Offset(inner.left + 6, inner.top + 20),
      Offset(inner.left + inner.width * 0.42, inner.top + 20),
      Paint()
        ..color =
            palette.tone(palette.leafMid, opacity: opacity + 0.08, locked: locked)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );
  }

  /// Draws a single rectangular building window (lit amber or cool blue).
  static void windowPane(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    required bool litAmber,
    double opacity = 0.55,
    bool locked = false,
  }) {
    final fill = litAmber
        ? palette.tone(palette.folderAmber, opacity: opacity, locked: locked)
        : palette.tone(palette.skyBlue, opacity: opacity, locked: locked);
    roundedBox(canvas, rect, radius: 2.5, fill: fill);
  }

  /// Draws a 4-point flat sparkle star.
  static void sparkle(
    Canvas canvas,
    Offset center,
    double radius,
    Color color,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }
}
