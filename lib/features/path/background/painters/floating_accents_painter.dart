import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';
import 'package:sprout/features/path/background/shapes/path_shapes.dart';

/// Small, sparse floating OJT accents placed across all zones, plus Zone 5
/// celebration motifs (graduation cap, trophy, confetti).
///
/// To add a new floating accent, add a static `draw...` method below and add a
/// case to `drawAccentByIndex`.
abstract final class FloatingAccentsPainter {
  /// Dispatches one of the 7 sparse floating accents by index so placement
  /// stays deterministic and varied across zones.
  static void drawAccentByIndex(
    Canvas canvas,
    int kindIndex,
    Offset center,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    switch (kindIndex % 7) {
      case 0:
        drawPaperPlane(canvas, center, 22, palette, locked: locked);
      case 1:
        drawTinyLeaf(canvas, center, 16, palette, locked: locked);
      case 2:
        drawLightbulb(canvas, center, 18, palette, locked: locked);
      case 3:
        drawCheckmarkClipboard(canvas, center, 22, palette, locked: locked);
      case 4:
        drawIdLanyard(canvas, center, 22, palette, locked: locked);
      case 5:
        drawMiniTrophy(canvas, center, 20, palette, locked: locked);
      default:
        drawMiniStar(canvas, center, 13, palette, locked: locked);
    }
  }

  /// Paper plane gliding slightly upward.
  static void drawPaperPlane(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.22);

    final path = Path()
      ..moveTo(-size * 0.5, 0)
      ..lineTo(size * 0.5, -size * 0.34)
      ..lineTo(size * 0.14, size * 0.42)
      ..lineTo(-size * 0.08, size * 0.12)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = palette.tone(palette.paperWhite, opacity: 0.74, locked: locked),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: 0.45, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeJoin = StrokeJoin.round,
    );

    // Fold crease
    canvas.drawLine(
      Offset(size * 0.5, -size * 0.34),
      Offset(-size * 0.08, size * 0.12),
      Paint()
        ..color =
            palette.tone(palette.skyBlueDeep, opacity: 0.60, locked: locked)
        ..strokeWidth = 1.5,
    );
    canvas.restore();
  }

  /// Tiny floating sprout leaf.
  static void drawTinyLeaf(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(0.45);
    canvas.drawOval(
      Rect.fromCenter(center: Offset.zero, width: size * 0.56, height: size),
      Paint()
        ..color = palette.tone(palette.leafLight, opacity: 0.62, locked: locked),
    );
    canvas.drawLine(
      Offset(0, -size * 0.32),
      Offset(0, size * 0.45),
      Paint()
        ..color =
            palette.tone(palette.leafAccent, opacity: 0.55, locked: locked)
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  /// Idea lightbulb icon.
  static void drawLightbulb(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    canvas.drawCircle(
      Offset(center.dx, center.dy - size * 0.14),
      size * 0.42,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.60, locked: locked),
    );
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size * 0.34),
        width: size * 0.38,
        height: size * 0.26,
      ),
      radius: 3,
      fill: palette.tone(palette.buildingDark, opacity: 0.55, locked: locked),
    );
  }

  /// Small clipboard with a green checkmark.
  static void drawCheckmarkClipboard(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final w = size * 0.82;
    final h = size * 1.05;
    final rect = Rect.fromCenter(center: center, width: w, height: h);
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 4,
      fill: palette.tone(palette.woodLight, opacity: 0.52, locked: locked),
    );
    PathShapes.roundedBox(
      canvas,
      rect.deflate(2.8),
      radius: 2.5,
      fill: palette.tone(palette.paperWhite, opacity: 0.78, locked: locked),
    );
    // Clip at top
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, rect.top + 1),
        width: w * 0.44,
        height: 4,
      ),
      radius: 2,
      fill: palette.tone(palette.buildingDark, opacity: 0.58, locked: locked),
    );
    // Checkmark
    final check = Path()
      ..moveTo(center.dx - 4.5, center.dy + 1)
      ..lineTo(center.dx - 1.2, center.dy + 4.5)
      ..lineTo(center.dx + 5, center.dy - 3);
    canvas.drawPath(
      check,
      Paint()
        ..color = palette.tone(palette.leafMid, opacity: 0.75, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  /// Student OJT ID badge hanging from a small lanyard V-strap.
  static void drawIdLanyard(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final cardRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + 4),
      width: size * 0.85,
      height: size * 0.95,
    );
    // Lanyard strap
    final strap = Path()
      ..moveTo(center.dx - 6, cardRect.top - 10)
      ..lineTo(center.dx, cardRect.top)
      ..lineTo(center.dx + 6, cardRect.top - 10);
    canvas.drawPath(
      strap,
      Paint()
        ..color = palette.tone(palette.leafMid, opacity: 0.62, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round,
    );
    // Card
    PathShapes.roundedBox(
      canvas,
      cardRect,
      radius: 4,
      fill: palette.tone(palette.paperWhite, opacity: 0.78, locked: locked),
      stroke: palette.tone(palette.leafMid, opacity: 0.55, locked: locked),
      strokeWidth: 1.5,
    );
    // Tiny avatar circle
    canvas.drawCircle(
      Offset(cardRect.center.dx, cardRect.top + 7),
      3.2,
      Paint()
        ..color = palette.tone(palette.skyBlueDeep, opacity: 0.68, locked: locked),
    );
  }

  /// Small trophy cup accent.
  static void drawMiniTrophy(
    Canvas canvas,
    Offset center,
    double size,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final fill = palette.tone(palette.folderAmber, opacity: 0.62, locked: locked);
    final dark =
        palette.tone(palette.folderAmberDark, opacity: 0.62, locked: locked);

    // Cup bowl
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, center.dy - size * 0.14),
        width: size * 0.70,
        height: size * 0.56,
      ),
      radius: 6,
      fill: fill,
      underside: dark,
      undersideHeight: 3,
    );
    // Stem & pedestal
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size * 0.24),
        width: size * 0.18,
        height: size * 0.26,
      ),
      radius: 2,
      fill: dark,
    );
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + size * 0.40),
        width: size * 0.58,
        height: size * 0.16,
      ),
      radius: 3,
      fill: dark,
    );
  }

  /// Small flat 5-point star accent.
  static void drawMiniStar(
    Canvas canvas,
    Offset center,
    double radius,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.46;
      final angle = -pi / 2 + i * pi / 5;
      final pt = Offset(center.dx + cos(angle) * r, center.dy + sin(angle) * r);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(
      path,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.62, locked: locked),
    );
  }

  /// Zone 5 celebration: flat graduation mortarboard cap with amber tassel.
  static void drawGraduationCap(
    Canvas canvas,
    Offset center,
    double width,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.58;
    // Cap skull base
    PathShapes.roundedBox(
      canvas,
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + width * 0.16),
        width: width * 0.52,
        height: width * 0.28,
      ),
      radius: 6,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );

    // Diamond top board
    final board = Path()
      ..moveTo(center.dx, center.dy - width * 0.24)
      ..lineTo(center.dx + width * 0.52, center.dy)
      ..lineTo(center.dx, center.dy + width * 0.20)
      ..lineTo(center.dx - width * 0.52, center.dy)
      ..close();
    canvas.drawPath(
      board,
      Paint()
        ..color =
            palette.tone(palette.buildingShade, opacity: opacity + 0.08, locked: locked),
    );

    // Tassel cord + bob
    final tasselPaint = Paint()
      ..color = palette.tone(palette.folderAmber, opacity: 0.78, locked: locked)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(center.dx + width * 0.36, center.dy + width * 0.22),
      tasselPaint,
    );
    canvas.drawCircle(
      Offset(center.dx + width * 0.36, center.dy + width * 0.26),
      3.5,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.80, locked: locked),
    );
  }

  /// Zone 5 celebration: deterministic pastel confetti bits in the gutters.
  static void drawConfettiBits(
    Canvas canvas,
    Rect zoneRect,
    double centerX,
    int seed,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final rng = Random(seed);
    final colors = [
      palette.leafMid,
      palette.leafLight,
      palette.folderAmber,
      palette.skyBlueDeep,
    ];

    for (var i = 0; i < 18; i++) {
      final onLeft = i.isEven;
      final x = onLeft
          ? 16 + rng.nextDouble() * (centerX - 110).clamp(24.0, 140.0)
          : centerX + 94 + rng.nextDouble() * (centerX - 110).clamp(24.0, 140.0);
      final y = zoneRect.top + 18 + rng.nextDouble() * (zoneRect.height - 36);
      final color =
          palette.tone(colors[i % colors.length], opacity: 0.62, locked: locked);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rng.nextDouble() * pi);
      if (i % 3 == 0) {
        canvas.drawCircle(Offset.zero, 3.2, Paint()..color = color);
      } else {
        PathShapes.roundedBox(
          canvas,
          const Rect.fromLTWH(-5, -2.5, 10, 5),
          radius: 2,
          fill: color,
        );
      }
      canvas.restore();
    }
  }
}
