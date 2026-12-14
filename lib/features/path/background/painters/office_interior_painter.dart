import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';
import 'package:sprout/features/path/background/shapes/path_shapes.dart';

/// Office interior illustrations for Zones 2 & 4 (lobby/hallway & meeting room):
/// wall clock, window with blinds, bulletin board with sticky notes,
/// whiteboard with a simple line chart, and a wall calendar.
///
/// To add a new wall fixture, add a static `draw...` method here and place it
/// in a gutter slot inside `PathBackground`.
abstract final class OfficeInteriorPainter {
  /// Draws the static wall clock face (outer ring, cream dial, hour ticks).
  static void drawWallClockFace(
    Canvas canvas,
    Offset center,
    double radius,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.55;
    // Outer frame
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
    // Dial face
    canvas.drawCircle(
      center,
      radius - 3.5,
      Paint()
        ..color =
            palette.tone(palette.paperWhite, opacity: 0.78, locked: locked),
    );

    // 4 cardinal hour ticks
    final tickPaint = Paint()
      ..color =
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < 4; i++) {
      final a = i * pi / 2;
      final p1 = Offset(
        center.dx + cos(a) * (radius - 9),
        center.dy + sin(a) * (radius - 9),
      );
      final p2 = Offset(
        center.dx + cos(a) * (radius - 5.5),
        center.dy + sin(a) * (radius - 5.5),
      );
      canvas.drawLine(p1, p2, tickPaint);
    }
  }

  /// Animated layer: draws the ticking clock hands for a wall clock.
  static void drawWallClockHands(
    Canvas canvas,
    Offset center,
    double radius,
    double animValue,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.65;
    // Hour hand (slowly drifts)
    final hourAngle = -pi / 2 + (animValue * pi / 6);
    // Minute/second hand (ticks in 12 crisp steps per loop)
    final step = (animValue * 12).floor() / 12.0;
    final tickAngle = -pi / 2 + step * 2 * pi;

    final handPaint = Paint()
      ..color =
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(
      center,
      Offset(
        center.dx + cos(hourAngle) * (radius * 0.44),
        center.dy + sin(hourAngle) * (radius * 0.44),
      ),
      handPaint,
    );

    canvas.drawLine(
      center,
      Offset(
        center.dx + cos(tickAngle) * (radius * 0.64),
        center.dy + sin(tickAngle) * (radius * 0.64),
      ),
      Paint()
        ..color =
            palette.tone(palette.leafAccent, opacity: opacity, locked: locked)
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      center,
      2.5,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
  }

  /// Draws an office window with soft blue panes and horizontal blinds.
  static void drawWindowWithBlinds(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.54;
    // Frame
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 8,
      fill: palette.tone(palette.buildingMain, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      undersideHeight: 4,
    );

    // Glass area
    final glass = rect.deflate(5);
    PathShapes.roundedBox(
      canvas,
      glass,
      radius: 5,
      fill: palette.tone(palette.skyBlue, opacity: 0.62, locked: locked),
    );

    // Subtle diagonal glass highlight stripe
    final highlight = Paint()
      ..color = palette.tone(palette.paperWhite, opacity: 0.45, locked: locked)
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(glass.left + 8, glass.bottom - 10),
      Offset(glass.left + 22, glass.top + 16),
      highlight,
    );

    // Top blinds slats
    final blindCount = 4;
    final blindH = glass.height * 0.42;
    final slatStep = blindH / blindCount;
    for (var i = 0; i < blindCount; i++) {
      PathShapes.roundedBox(
        canvas,
        Rect.fromLTWH(
          glass.left + 2,
          glass.top + 2 + i * slatStep,
          glass.width - 4,
          slatStep - 2.5,
        ),
        radius: 2,
        fill: palette.tone(palette.paperWhite, opacity: 0.72, locked: locked),
      );
    }

    // Center mullion
    canvas.drawLine(
      Offset(glass.center.dx, glass.top),
      Offset(glass.center.dx, glass.bottom),
      Paint()
        ..color =
            palette.tone(palette.buildingMain, opacity: opacity, locked: locked)
        ..strokeWidth = 2.0,
    );
  }

  /// Draws a cork bulletin board with colorful pinned sticky notes.
  static void drawBulletinBoard(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.54;
    // Wood outer frame
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 8,
      fill: palette.tone(palette.woodDark, opacity: opacity, locked: locked),
    );
    // Cork inner board
    final inner = rect.deflate(4.5);
    PathShapes.roundedBox(
      canvas,
      inner,
      radius: 5,
      fill: palette.tone(palette.woodLight, opacity: 0.42, locked: locked),
    );

    // 3 sticky notes with tiny pushpins
    final noteW = (inner.width - 18) / 2.2;
    final noteH = noteW * 0.88;
    final notes = <(Offset, Color)>[
      (Offset(inner.left + 6, inner.top + 7), palette.folderAmber),
      (Offset(inner.left + noteW + 12, inner.top + 9), palette.leafLight),
      (Offset(inner.left + 14, inner.top + noteH + 12), palette.paperWhite),
    ];

    for (final (pos, color) in notes) {
      if (pos.dy + noteH > inner.bottom - 2) continue;
      final noteRect = Rect.fromLTWH(pos.dx, pos.dy, noteW, noteH);
      PathShapes.roundedBox(
        canvas,
        noteRect,
        radius: 3,
        fill: palette.tone(color, opacity: 0.72, locked: locked),
        underside:
            palette.tone(palette.paperShade, opacity: 0.45, locked: locked),
        undersideHeight: 2,
      );
      // Pin dot
      canvas.drawCircle(
        Offset(noteRect.center.dx, noteRect.top + 3.5),
        2.0,
        Paint()
          ..color = palette.tone(
            palette.leafAccent,
            opacity: 0.65,
            locked: locked,
          ),
      );
    }
  }

  /// Draws a meeting-room whiteboard with a simple upward growth line chart.
  static void drawWhiteboard(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.56;
    // Outer frame
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 8,
      fill: palette.tone(palette.buildingMain, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      undersideHeight: 4,
    );
    // White board surface
    final inner = rect.deflate(4.5);
    PathShapes.roundedBox(
      canvas,
      inner,
      radius: 5,
      fill: palette.tone(palette.paperWhite, opacity: 0.80, locked: locked),
    );

    // Axes
    final axisPaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: 0.45, locked: locked)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final origin = Offset(inner.left + 10, inner.bottom - 10);
    canvas.drawLine(origin, Offset(inner.left + 10, inner.top + 10), axisPaint);
    canvas.drawLine(
      origin,
      Offset(inner.right - 10, inner.bottom - 10),
      axisPaint,
    );

    // Upward OJT progress line chart
    final pts = <Offset>[
      Offset(inner.left + 14, inner.bottom - 14),
      Offset(inner.left + inner.width * 0.36, inner.bottom - 22),
      Offset(inner.left + inner.width * 0.58, inner.bottom - 18),
      Offset(inner.right - 14, inner.top + 13),
    ];
    final chartPath = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      chartPath.lineTo(pts[i].dx, pts[i].dy);
    }
    canvas.drawPath(
      chartPath,
      Paint()
        ..color =
            palette.tone(palette.leafMid, opacity: 0.72, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final p in pts) {
      canvas.drawCircle(
        p,
        2.6,
        Paint()
          ..color =
              palette.tone(palette.leafAccent, opacity: 0.75, locked: locked),
      );
    }

    // Marker tray at bottom
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(rect.left + rect.width * 0.25, rect.bottom - 1, rect.width * 0.5, 4),
      radius: 2,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
  }

  /// Draws a cute wall calendar with a green top bar and grid of days.
  static void drawWallCalendar(
    Canvas canvas,
    Rect rect,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.56;
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 7,
      fill: palette.tone(palette.paperWhite, opacity: 0.78, locked: locked),
      underside:
          palette.tone(palette.paperShade, opacity: 0.65, locked: locked),
      undersideHeight: 3.5,
      stroke: palette.tone(palette.stroke, opacity: 0.7, locked: locked),
    );

    // Header bar
    final headerRect = Rect.fromLTWH(
      rect.left,
      rect.top,
      rect.width,
      rect.height * 0.30,
    );
    PathShapes.roundedBox(
      canvas,
      headerRect,
      radius: 7,
      fill: palette.tone(palette.leafMid, opacity: opacity, locked: locked),
    );

    // Binding rings
    final ringPaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.28, rect.top - 3),
      Offset(rect.left + rect.width * 0.28, rect.top + 4),
      ringPaint,
    );
    canvas.drawLine(
      Offset(rect.left + rect.width * 0.72, rect.top - 3),
      Offset(rect.left + rect.width * 0.72, rect.top + 4),
      ringPaint,
    );

    // 3x3 calendar day dots
    final startX = rect.left + rect.width * 0.22;
    final startY = headerRect.bottom + 8;
    final dx = rect.width * 0.28;
    final dy = (rect.height - headerRect.height - 14) / 2.2;
    for (var r = 0; r < 3; r++) {
      for (var c = 0; c < 3; c++) {
        final isToday = r == 1 && c == 1;
        canvas.drawCircle(
          Offset(startX + c * dx, startY + r * dy),
          isToday ? 3.2 : 2.1,
          Paint()
            ..color = palette.tone(
              isToday ? palette.folderAmber : palette.buildingMain,
              opacity: isToday ? 0.85 : 0.7,
              locked: locked,
            ),
        );
      }
    }
  }
}
