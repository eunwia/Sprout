import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';
import 'package:sprout/features/path/background/shapes/path_shapes.dart';

/// Desk & workstation close-up illustrations for Zone 3:
/// desk with monitor and keyboard, stacked-papers tray, filing cabinet,
/// potted plant, mug with steam, desk lamp, stack of books, and rolling chair.
///
/// To add a new desk prop, add a static `draw...` method below and include it
/// in `PathBackground`'s Zone 3 layout.
abstract final class DeskPropsPainter {
  /// Draws a wooden OJT desk with a monitor, keyboard, and a coffee mug.
  /// Returns the top-center offset of the mug so the animated steam layer can
  /// wiggle right above it.
  static Offset drawWorkstationDesk(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.54;
    final deskTopY = baseCenter.dy - 26;

    // Desk legs
    final legW = 5.5;
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - width * 0.44, deskTopY + 5, legW, 21),
      radius: 2.5,
      fill: palette.tone(palette.woodDark, opacity: opacity, locked: locked),
    );
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx + width * 0.44 - legW, deskTopY + 5, legW, 21),
      radius: 2.5,
      fill: palette.tone(palette.woodDark, opacity: opacity, locked: locked),
    );

    // Desk surface plank
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - width / 2, deskTopY, width, 8),
      radius: 4,
      fill: palette.tone(palette.woodLight, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.woodDark, opacity: opacity, locked: locked),
      undersideHeight: 3,
    );

    // Monitor sitting on left-center of desk
    PathShapes.monitor(
      canvas,
      Offset(baseCenter.dx - width * 0.12, deskTopY),
      width * 0.48,
      palette,
      opacity: opacity,
      locked: locked,
    );

    // Flat keyboard in front of monitor
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - width * 0.30,
        deskTopY - 3.5,
        width * 0.36,
        3.5,
      ),
      radius: 1.8,
      fill: palette.tone(palette.paperWhite, opacity: 0.75, locked: locked),
    );

    // Mug sitting on right side of desk
    final mugBase = Offset(baseCenter.dx + width * 0.30, deskTopY);
    const mugSize = 18.0;
    PathShapes.mug(
      canvas,
      mugBase,
      mugSize,
      palette,
      opacity: opacity + 0.04,
      locked: locked,
    );

    return Offset(mugBase.dx, mugBase.dy - mugSize * 0.62);
  }

  /// Draws a stacked-papers inbox tray.
  static void drawPaperTray(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.54;
    // Tray base
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - width / 2, baseCenter.dy - 10, width, 10),
      radius: 4,
      fill: palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
    // Stacked sheets peeking out
    for (var i = 0; i < 3; i++) {
      final y = baseCenter.dy - 13 - i * 4.5;
      PathShapes.roundedBox(
        canvas,
        Rect.fromLTWH(
          baseCenter.dx - width * 0.40 + (i.isEven ? 0 : 2),
          y,
          width * 0.80,
          4,
        ),
        radius: 2,
        fill: palette.tone(
          i == 1 ? palette.folderAmber : palette.paperWhite,
          opacity: 0.72,
          locked: locked,
        ),
      );
    }
  }

  /// Draws a 2-drawer metal filing cabinet with handles.
  static void drawFilingCabinet(
    Canvas canvas,
    Offset baseCenter,
    double width,
    double height,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.52;
    final rect = Rect.fromLTWH(
      baseCenter.dx - width / 2,
      baseCenter.dy - height,
      width,
      height,
    );
    PathShapes.roundedBox(
      canvas,
      rect,
      radius: 7,
      fill: palette.tone(palette.buildingMain, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      undersideHeight: 4,
    );

    // 2 drawer faces
    final pad = 5.0;
    final drawerH = (height - pad * 3 - 4) / 2;
    for (var i = 0; i < 2; i++) {
      final dRect = Rect.fromLTWH(
        rect.left + pad,
        rect.top + pad + i * (drawerH + pad),
        width - pad * 2,
        drawerH,
      );
      PathShapes.roundedBox(
        canvas,
        dRect,
        radius: 4,
        fill: palette.tone(palette.buildingShade, opacity: opacity, locked: locked),
      );
      // Handle bar
      PathShapes.roundedBox(
        canvas,
        Rect.fromCenter(
          center: Offset(dRect.center.dx, dRect.center.dy),
          width: dRect.width * 0.36,
          height: 3.5,
        ),
        radius: 1.8,
        fill: palette.tone(palette.paperWhite, opacity: 0.72, locked: locked),
      );
    }
  }

  /// Draws an angled architect desk lamp with a gentle light glow.
  static void drawDeskLamp(
    Canvas canvas,
    Offset baseCenter,
    double height,
    BackgroundPalette palette, {
    bool faceRight = true,
    bool locked = false,
  }) {
    const opacity = 0.55;
    final dir = faceRight ? 1.0 : -1.0;

    // Base
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(baseCenter.dx - 11, baseCenter.dy - 5, 22, 5),
      radius: 2.5,
      fill: palette.tone(palette.leafMid, opacity: opacity, locked: locked),
    );

    // Articulated arm
    final elbow = Offset(baseCenter.dx - dir * 8, baseCenter.dy - height * 0.55);
    final head = Offset(baseCenter.dx + dir * 10, baseCenter.dy - height);
    final armPaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(baseCenter.dx, baseCenter.dy - 5), elbow, armPaint);
    canvas.drawLine(elbow, head, armPaint);

    // Soft glow cone
    final glowPath = Path()
      ..moveTo(head.dx, head.dy + 4)
      ..lineTo(head.dx + dir * 18, baseCenter.dy - 2)
      ..lineTo(head.dx - dir * 4, baseCenter.dy - 2)
      ..close();
    canvas.drawPath(
      glowPath,
      Paint()
        ..color =
            palette.tone(palette.folderAmber, opacity: 0.16, locked: locked),
    );

    // Lamp shade
    canvas.drawCircle(
      head,
      8,
      Paint()
        ..color = palette.tone(palette.leafMid, opacity: opacity, locked: locked),
    );
  }

  /// Draws a neat horizontal stack of 3 colorful OJT reference books.
  static void drawBookStack(
    Canvas canvas,
    Offset baseCenter,
    double width,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.56;
    final books = <(double, Color, Color)>[
      (width, palette.skyBlueDeep, palette.buildingDark),
      (width * 0.88, palette.leafMid, palette.leafAccent),
      (width * 0.78, palette.folderAmber, palette.folderAmberDark),
    ];

    var y = baseCenter.dy;
    for (final (bw, fill, under) in books) {
      const bh = 8.5;
      PathShapes.roundedBox(
        canvas,
        Rect.fromLTWH(baseCenter.dx - bw / 2, y - bh, bw, bh),
        radius: 3.5,
        fill: palette.tone(fill, opacity: opacity, locked: locked),
        underside: palette.tone(under, opacity: opacity, locked: locked),
        undersideHeight: 2.5,
      );
      y -= bh + 1.0;
    }
  }

  /// Draws a rounded rolling office chair.
  static void drawOfficeChair(
    Canvas canvas,
    Offset baseCenter,
    double height,
    BackgroundPalette palette, {
    bool locked = false,
  }) {
    const opacity = 0.52;
    final w = height * 0.62;
    final darkPaint = Paint()
      ..color = palette.tone(palette.buildingDark, opacity: opacity, locked: locked)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    // Caster wheel bar & wheels
    canvas.drawLine(
      Offset(baseCenter.dx - w * 0.36, baseCenter.dy - 3),
      Offset(baseCenter.dx + w * 0.36, baseCenter.dy - 3),
      darkPaint,
    );
    canvas.drawCircle(
      Offset(baseCenter.dx - w * 0.34, baseCenter.dy - 2),
      2.5,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );
    canvas.drawCircle(
      Offset(baseCenter.dx + w * 0.34, baseCenter.dy - 2),
      2.5,
      Paint()
        ..color =
            palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
    );

    // Center stem
    canvas.drawLine(
      Offset(baseCenter.dx, baseCenter.dy - 3),
      Offset(baseCenter.dx, baseCenter.dy - height * 0.38),
      darkPaint,
    );

    // Seat cushion
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - w * 0.45,
        baseCenter.dy - height * 0.46,
        w * 0.90,
        height * 0.14,
      ),
      radius: 5,
      fill: palette.tone(palette.skyBlueDeep, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      undersideHeight: 3,
    );

    // Backrest
    PathShapes.roundedBox(
      canvas,
      Rect.fromLTWH(
        baseCenter.dx - w * 0.40,
        baseCenter.dy - height,
        w * 0.80,
        height * 0.46,
      ),
      radius: 9,
      fill: palette.tone(palette.skyBlueDeep, opacity: opacity, locked: locked),
      underside:
          palette.tone(palette.buildingDark, opacity: opacity, locked: locked),
      undersideHeight: 3.5,
    );
  }
}
