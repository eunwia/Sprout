import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';
import 'package:sprout/features/path/background/shapes/path_shapes.dart';

/// Exterior / city skyline illustrations for Zone 1:
/// sun, drifting clouds, 3-4 office buildings with rectangular windows,
/// rooftop plant, antenna, round trees, bushes, bench, and street lamp.
///
/// To add a new exterior prop, add a static `draw...` method below and call it
/// from `PathBackground`'s Zone 1 layout.
abstract final class SkylinePainter {
  /// Draws a soft pastel sun with a subtle outer halo ring.
  static void drawSun(
    Canvas canvas,
    Offset center,
    double radius,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    canvas.drawCircle(
      center,
      radius * 1.45,
      Paint()
        ..color = palette.tone(
          palette.folderAmber,
          opacity: 0.18,
          locked: locked,
        ),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = palette.tone(
          palette.folderAmber,
          opacity: 0.52,
          locked: locked,
        ),
    );
  }

  /// Draws a flat 2D office building with rectangular windows, optional
  /// rooftop plant, and optional rooftop antenna.
  static void drawOfficeBuilding(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    required int rows,
    required int cols,
    required int seed,
    bool hasRooftopPlant = false,
    bool hasAntenna = false,
    bool locked = false,
  }) {
    const opacity = 0.50;
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 8,
      fill: palette.tone(palette.buildingMain, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingShade, opacity: opacity, locked: locked),
      undersideHeight: 6,
    );

    // Subtle roof ledge
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(rect.left - 3, rect.top - 4, rect.width + 6, 7),
      radius: 3.5,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );

    // Rooftop antenna
    if (hasAntenna) {
      final ax = rect.center.dx + rect.width * 0.14;
      final antennaPaint = Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: 0.55, locked: locked)
        ..strokeWidth = 2.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(ax, rect.top - 4),
        Offset(ax, rect.top - 24),
        antennaPaint,
      );
      canvas.drawCircle(
        Offset(ax, rect.top - 26),
        3,
        Paint()
          ..color = palette.tone(
            palette.folderAmber,
            opacity: 0.65,
            locked: locked,
          ),
      );
    }

    // Rooftop plant
    if (hasRooftopPlant) {
      PathShapes.pottedPlant(
        canvas,
        Offset(rect.center.dx - rect.width * 0.16, rect.top - 4),
        24,
        palette,
        opacity: 0.55,
        locked: locked,
      );
    }

    // Rectangular window grid
    final padX = rect.width * 0.15;
    final padTop = 12.0;
    final padBottom = 14.0;
    final availW = rect.width - padX * 2;
    final availH = (rect.height - padTop - padBottom).clamp(16.0, 500.0);
    final gapX = cols > 1 ? 6.0 : 0.0;
    final gapY = rows > 1 ? 7.0 : 0.0;
    final winW = ((availW - gapX * (cols - 1)) / cols).clamp(5.0, 18.0);
    final winH = ((availH - gapY * (rows - 1)) / rows).clamp(6.0, 14.0);

    final rng = Random(seed);
    for (var r = 0; r < rows; r++) {
      for (var c = 0; c < cols; c++) {
        final wx = rect.left + padX + c * (winW + gapX);
        final wy = rect.top + padTop + r * (winH + gapY);
        final litAmber = rng.nextDouble() < 0.35;
        PathShapes.windowPane(
          canvas,
          Rect.fromLTWH(wx, wy, winW, winH),
          palette,
          litAmber: litAmber,
          opacity: 0.58,
          locked: locked,
        );
      }
    }
  }

  /// Draws a cozy park bench with wooden slats and dark legs.
  static void drawParkBench(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.52;
    final legPaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;

    final leftLegX = baseCenter.dx - width * 0.36;
    final rightLegX = baseCenter.dx + width * 0.36;

    // Legs
    canvas.drawLine(
      Offset(leftLegX, baseCenter.dy),
      Offset(leftLegX, baseCenter.dy - 14),
      legPaint,
    );
    canvas.drawLine(
      Offset(rightLegX, baseCenter.dy),
      Offset(rightLegX, baseCenter.dy - 14),
      legPaint,
    );

    // Seat slat
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - width / 2, baseCenter.dy - 11, width, 5),
      radius: 2.5,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.woodDark, opacity: opacity, locked: locked),
      undersideHeight: 2,
    );

    // Backrest slat
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - width * 0.46,
        baseCenter.dy - 20,
        width * 0.92,
        6,
      ),
      radius: 3,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.woodDark, opacity: opacity, locked: locked),
      undersideHeight: 2,
    );
  }

  /// Draws a tall flat street lamp with a warm glowing bulb.
  static void drawStreetLamp(
    Canvas canvas,
    Offset baseCenter,
    double height,
    BackgroundPalette palette, {
    bool faceRight = true,
    bool locked = false,
  }) {
    const opacity = 0.50;
    final dir = faceRight ? 1.0 : -1.0;
    final polePaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Base foot
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - 6, baseCenter.dy - 4, 12, 4),
      radius: 2,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );

    // Vertical pole & curved top arm
    final topY = baseCenter.dy - height;
    canvas.drawLine(
      Offset(baseCenter.dx, baseCenter.dy - 4),
      Offset(baseCenter.dx, topY + 6),
      polePaint,
    );

    final armPath = Path()
      ..moveTo(baseCenter.dx, topY + 6)
      ..quadraticBezierTo(
        baseCenter.dx,
        topY,
        baseCenter.dx + dir * 14,
        topY,
      );
    canvas.drawPath(
      armPath,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round,
    );

    // Lamp head & soft amber glow
    final bulbCenter = Offset(baseCenter.dx + dir * 14, topY + 4);
    canvas.drawCircle(
      bulbCenter,
      10,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.18, locked: locked),
    );
    canvas.drawCircle(
      bulbCenter,
      4.5,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.65, locked: locked),
    );
  }

  /// Animated layer: draws slowly drifting clouds across the top sky band.
  static void drawDriftingClouds(
    Canvas canvas,
    Size size,
    double zoneTop,
    double animValue,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    final span = size.width + 180;
    final c1X = ((animValue * span) % span) - 90;
    final c2X = (((animValue + 0.52) * span) % span) - 90;

    PathShapes.cloud(
      canvas,
      Offset(c1X, zoneTop + 34),
      78,
      palette,
      opacity: 0.68,
      locked: locked,
    );
    PathShapes.cloud(
      canvas,
      Offset(c2X, zoneTop + 74),
      60,
      palette,
      opacity: 0.56,
      locked: locked,
    );
  }

  /// Animated layer: gently blinks a few skyline windows on/off every few
  /// seconds.
  static void drawBlinkingWindows(
    Canvas canvas,
    List<Rect> windowRects,
    double animValue,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    if (locked || windowRects.isEmpty) return;
    for (var i = 0; i < windowRects.length; i++) {
      // Slow sine wave per window so they twinkle independently
      final pulse = sin((animValue * 2 * pi * 2) + i * 1.9);
      if (pulse > 0.25) {
        final alpha = ((pulse - 0.25) / 0.75 * 0.55).clamp(0.0, 0.55);
        PathShapes.roundedBox(
          canvas,
          windowRects[i],
          radius: 2.5,
          fill: palette.folderAmber.withValues(alpha: alpha),
        );
      }
    }
  }
}
