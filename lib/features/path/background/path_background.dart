import 'dart:math';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:sprout/features/path/background/background_palette.dart';
import 'package:sprout/features/path/background/painters/desk_props_painter.dart';
import 'package:sprout/features/path/background/painters/floating_accents_painter.dart';
import 'package:sprout/features/path/background/painters/office_interior_painter.dart';
import 'package:sprout/features/path/background/painters/skyline_painter.dart';
import 'package:sprout/features/path/background/shapes/path_shapes.dart';

/// Thematic background zones along the OJT path (~3 weeks each).
///
/// To add a new zone:
/// 1. Add a value to [PathZoneKind].
/// 2. Map it in [_zoneKindForIndex].
/// 3. Add a `case` in [_recordZonePicture] to draw its gutter props.
enum PathZoneKind {
  skyline,
  lobby,
  workstation,
  meetingRoom,
  celebration,
}

/// Code-drawn 2D illustrated OJT/office landscape placed in a [Stack] behind the
/// winding path nodes inside [PathScreen].
///
/// Features:
/// - 100% Canvas/CustomPainter flat vector art (zero external image assets)
/// - Deterministic seeded layout placed in opposite gutters (>=90px clearance)
/// - Static layers cached in [ui.Picture] per zone; only ambient details animate
/// - Gentle 0.6x scroll parallax + visible-range culling for 60fps performance
/// - Respects [MediaQuery.disableAnimationsOf] and wrapped in [ExcludeSemantics]
class PathBackground extends StatefulWidget {
  const PathBackground({
    super.key,
    required this.scrollController,
    required this.totalWeeks,
    required this.completedWeeks,
    this.headerOffsetEstimate = 270.0,
  });

  final ScrollController scrollController;
  final int totalWeeks;
  final int completedWeeks;

  /// Approximate vertical height of header widgets above this path section so
  /// visible-range culling and parallax stay accurately aligned.
  final double headerOffsetEstimate;

  @override
  State<PathBackground> createState() => _PathBackgroundState();
}

class _PathBackgroundState extends State<PathBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  final _ZonePictureCache _cache = _ZonePictureCache();

  @override
  void initState() {
    super.initState();
    // Single slow 24-second ambient loop for clouds, clock, windows, and steam.
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    if (disableAnimations) {
      _animController.stop();
    } else if (!_animController.isAnimating) {
      _animController.repeat();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    _cache.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final palette = BackgroundPalette.of(isDark);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final viewportHeight = MediaQuery.sizeOf(context).height;

    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Layer 1: Cached static zone illustrations (ui.Picture per zone).
            CustomPaint(
              painter: _PathStaticBackgroundPainter(
                scrollController: widget.scrollController,
                palette: palette,
                totalWeeks: widget.totalWeeks,
                completedWeeks: widget.completedWeeks,
                headerOffsetEstimate: widget.headerOffsetEstimate,
                viewportHeight: viewportHeight,
                cache: _cache,
              ),
              isComplex: true,
              willChange: false,
            ),
            // Layer 2: Lightweight ambient animations (clouds, blinking
            // windows, clock hands, mug steam, sparkles).
            CustomPaint(
              painter: _PathAnimatedOverlayPainter(
                scrollController: widget.scrollController,
                animation: _animController,
                disableAnimations: disableAnimations,
                palette: palette,
                totalWeeks: widget.totalWeeks,
                completedWeeks: widget.completedWeeks,
                headerOffsetEstimate: widget.headerOffsetEstimate,
                viewportHeight: viewportHeight,
                cache: _cache,
              ),
              willChange: !disableAnimations,
            ),
          ],
        ),
      ),
    );
  }
}

/// Metadata recorded alongside each cached static zone so the animated overlay
/// knows exact anchor coordinates (clocks, mugs, skyline windows, sparkles).
class _ZoneAnimAnchors {
  _ZoneAnimAnchors({
    required this.zoneRect,
    required this.kind,
    required this.locked,
    required this.blinkingWindows,
    required this.clockCenters,
    required this.mugSteamAnchors,
    required this.sparkleAnchors,
  });

  final Rect zoneRect;
  final PathZoneKind kind;
  final bool locked;
  final List<Rect> blinkingWindows;
  final List<Offset> clockCenters;
  final List<Offset> mugSteamAnchors;
  final List<Offset> sparkleAnchors;
}

class _CachedZone {
  _CachedZone({
    required this.picture,
    required this.anchors,
  });

  final ui.Picture picture;
  final _ZoneAnimAnchors anchors;
}

/// Caches one [ui.Picture] per zone so scrolling and ambient animation ticks
/// never re-tessellate the static buildings, furniture, or props.
class _ZonePictureCache {
  String? _signature;
  final List<_CachedZone> zones = [];

  void ensureBuilt({
    required Size size,
    required BackgroundPalette palette,
    required int totalWeeks,
    required int completedWeeks,
  }) {
    final sig =
        '${size.width.round()}x${size.height.round()}_${palette.isDark}_${totalWeeks}_$completedWeeks';
    if (_signature == sig && zones.isNotEmpty) return;

    dispose();
    _signature = sig;

    final totalNodes = totalWeeks + 1;
    // Roughly 3 weeks per zone, ensuring at least 2 zones (start + celebration).
    final zoneCount = ((totalWeeks / 3).ceil() + 1).clamp(2, 6);
    final zoneHeight = size.height / zoneCount;

    for (var z = 0; z < zoneCount; z++) {
      final kind = _zoneKindForIndex(z, zoneCount);
      final zoneTop = z * zoneHeight;
      final zoneRect = Rect.fromLTWH(0, zoneTop, size.width, zoneHeight);

      // A zone is considered "completed/alive" if the user has reached it.
      final zoneStartWeek = (z * 3).clamp(0, totalWeeks);
      final locked = kind == PathZoneKind.celebration
          ? completedWeeks < totalWeeks
          : completedWeeks < zoneStartWeek;

      zones.add(
        _recordZonePicture(
          size: size,
          zoneIndex: z,
          zoneRect: zoneRect,
          kind: kind,
          locked: locked,
          palette: palette,
          totalNodes: totalNodes,
        ),
      );
    }
  }

  void dispose() {
    for (final z in zones) {
      z.picture.dispose();
    }
    zones.clear();
    _signature = null;
  }
}

PathZoneKind _zoneKindForIndex(int index, int totalZones) {
  if (index == 0) return PathZoneKind.skyline;
  if (index == totalZones - 1) return PathZoneKind.celebration;
  const middle = [
    PathZoneKind.lobby,
    PathZoneKind.workstation,
    PathZoneKind.meetingRoom,
  ];
  return middle[(index - 1) % middle.length];
}

/// Computes the horizontal center of node [nodeIndex] using the same sine-wave
/// formula as `_WindingPathNode` in `PathScreen`.
double _nodeCenterX(double canvasWidth, int nodeIndex) {
  return (canvasWidth / 2) + sin(nodeIndex * 1.05) * 64.0;
}

/// Returns a safe X coordinate in the gutter OPPOSITE the nearest node,
/// preserving ~90px clearance from the node center.
double _gutterX({
  required double canvasWidth,
  required double y,
  required double totalHeight,
  required int totalNodes,
  required double propHalfWidth,
  bool? forceLeft,
}) {
  final centerX = canvasWidth / 2;
  final nodeStep = totalHeight / totalNodes;
  final nearestNode = (y / nodeStep).floor().clamp(0, totalNodes - 1);
  final nodeX = _nodeCenterX(canvasWidth, nearestNode);

  final placeLeft = forceLeft ?? (nodeX >= centerX);
  const edgePad = 12.0;
  const nodeClearance = 90.0;

  if (placeLeft) {
    final maxAllowed = (nodeX - nodeClearance - propHalfWidth)
        .clamp(edgePad + propHalfWidth, centerX - 64);
    final ideal = edgePad + propHalfWidth + 8;
    return ideal.clamp(edgePad + propHalfWidth, maxAllowed);
  } else {
    final minAllowed = (nodeX + nodeClearance + propHalfWidth)
        .clamp(centerX + 64, canvasWidth - edgePad - propHalfWidth);
    final ideal = canvasWidth - edgePad - propHalfWidth - 8;
    return ideal.clamp(minAllowed, canvasWidth - edgePad - propHalfWidth);
  }
}

_CachedZone _recordZonePicture({
  required Size size,
  required int zoneIndex,
  required Rect zoneRect,
  required PathZoneKind kind,
  required bool locked,
  required BackgroundPalette palette,
  required int totalNodes,
}) {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final blinkingWindows = <Rect>[];
  final clockCenters = <Offset>[];
  final mugSteamAnchors = <Offset>[];
  final sparkleAnchors = <Offset>[];

  final w = size.width;
  final h = zoneRect.height;
  final top = zoneRect.top;
  final bottom = zoneRect.bottom;
  final centerX = w / 2;
  final rng = Random(4207 + zoneIndex * 97);

  // Subtle zone background wash & curved top divider
  if (kind == PathZoneKind.skyline) {
    // Very subtle sky tint at the very top of Zone 1 (allowed per spec)
    final skyRect = Rect.fromLTWH(0, top, w, h * 0.72);
    canvas.drawRect(
      skyRect,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, top),
          Offset(0, top + h * 0.72),
          [palette.skyTop, palette.skyBottom],
        ),
    );
  } else {
    // Soft curved divider separating zones
    final dividerPath = Path()
      ..moveTo(0, top + 14)
      ..quadraticBezierTo(w * 0.25, top - 8, w * 0.5, top + 10)
      ..quadraticBezierTo(w * 0.75, top + 28, w, top + 8);
    canvas.drawPath(
      dividerPath,
      Paint()
        ..color = palette.tone(palette.dividerLine, opacity: 0.75, locked: locked)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Subtle pastel wash band in alternating zones
    if (zoneIndex.isOdd) {
      final bandPath = Path()
        ..moveTo(0, top + 14)
        ..quadraticBezierTo(w * 0.25, top - 8, w * 0.5, top + 10)
        ..quadraticBezierTo(w * 0.75, top + 28, w, top + 8)
        ..lineTo(w, bottom + 8)
        ..quadraticBezierTo(w * 0.75, bottom + 28, w * 0.5, bottom + 10)
        ..quadraticBezierTo(w * 0.25, bottom - 8, 0, bottom + 14)
        ..close();
      canvas.drawPath(
        bandPath,
        Paint()
          ..color = palette.tone(
            zoneIndex % 4 == 1 ? palette.zoneTintA : palette.zoneTintB,
            opacity: 0.55,
            locked: locked,
          ),
      );
    }
  }

  // --- Zone-specific illustrations (placed in left/right gutters) ---
  switch (kind) {
    case PathZoneKind.skyline:
      // Sun in upper-right sky
      SkylinePainter.drawSun(
        canvas,
        Offset(w - 54, top + 46),
        22,
        palette,
        locked: locked,
      );

      final groundY = top + h * 0.64;

      // Left skyline cluster (2 buildings)
      final b1 = Rect.fromLTWH(10, groundY - 122, 56, 122);
      final b2 = Rect.fromLTWH(56, groundY - 88, 44, 88);
      SkylinePainter.drawOfficeBuilding(
        canvas,
        b1,
        palette,
        rows: 5,
        cols: 2,
        seed: 101,
        hasAntenna: true,
        locked: locked,
      );
      SkylinePainter.drawOfficeBuilding(
        canvas,
        b2,
        palette,
        rows: 3,
        cols: 2,
        seed: 202,
        hasRooftopPlant: true,
        locked: locked,
      );

      // Right skyline cluster (2 buildings)
      final b3 = Rect.fromLTWH(w - 64, groundY - 114, 54, 114);
      final b4 = Rect.fromLTWH(w - 102, groundY - 76, 44, 76);
      SkylinePainter.drawOfficeBuilding(
        canvas,
        b3,
        palette,
        rows: 4,
        cols: 2,
        seed: 303,
        hasRooftopPlant: true,
        locked: locked,
      );
      SkylinePainter.drawOfficeBuilding(
        canvas,
        b4,
        palette,
        rows: 3,
        cols: 2,
        seed: 404,
        locked: locked,
      );

      // Select a few window rects for gentle ambient blinking
      blinkingWindows.addAll([
        Rect.fromLTWH(b1.left + 10, b1.top + 28, 13, 10),
        Rect.fromLTWH(b1.left + 32, b1.top + 62, 13, 10),
        Rect.fromLTWH(b3.left + 10, b3.top + 42, 12, 10),
        Rect.fromLTWH(b4.left + 12, b4.top + 22, 10, 9),
      ]);

      // Ground foliage, park bench, and street lamp in gutters
      PathShapes.tree(canvas, Offset(24, groundY + 4), 48, palette,
          locked: locked);
      PathShapes.bush(canvas, Offset(66, groundY + 4), 44, palette,
          locked: locked);
      PathShapes.tree(canvas, Offset(w - 26, groundY + 4), 44, palette,
          locked: locked);
      PathShapes.bush(canvas, Offset(w - 66, groundY + 4), 40, palette,
          locked: locked);

      final benchY = top + h * 0.88;
      final benchX = _gutterX(
        canvasWidth: w,
        y: benchY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 34,
      );
      SkylinePainter.drawParkBench(
        canvas,
        Offset(benchX, benchY),
        54,
        palette,
        locked: locked,
      );
      SkylinePainter.drawStreetLamp(
        canvas,
        Offset(benchX < centerX ? benchX + 36 : benchX - 36, benchY),
        64,
        palette,
        faceRight: benchX < centerX,
        locked: locked,
      );

    case PathZoneKind.lobby:
      // Upper gutter: Office window with blinds
      final winY = top + h * 0.28;
      final winX = _gutterX(
        canvasWidth: w,
        y: winY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 36,
      );
      OfficeInteriorPainter.drawWindowWithBlinds(
        canvas,
        Rect.fromCenter(center: Offset(winX, winY), width: 66, height: 60),
        palette,
        locked: locked,
      );

      // Mid gutter: Wall clock (animated hands overlaid) + potted plant
      final clockY = top + h * 0.56;
      final clockX = _gutterX(
        canvasWidth: w,
        y: clockY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 24,
      );
      final clockCenter = Offset(clockX, clockY);
      OfficeInteriorPainter.drawWallClockFace(
        canvas,
        clockCenter,
        22,
        palette,
        locked: locked,
      );
      clockCenters.add(clockCenter);

      // Lower gutter: Bulletin board with sticky notes + potted plant
      final boardY = top + h * 0.82;
      final boardX = _gutterX(
        canvasWidth: w,
        y: boardY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 40,
      );
      OfficeInteriorPainter.drawBulletinBoard(
        canvas,
        Rect.fromCenter(center: Offset(boardX, boardY), width: 74, height: 52),
        palette,
        locked: locked,
      );
      PathShapes.pottedPlant(
        canvas,
        Offset(boardX < centerX ? w - 34 : 34, boardY + 24),
        38,
        palette,
        locked: locked,
      );

    case PathZoneKind.workstation:
      // Upper gutter: Workstation desk with monitor, keyboard & steaming mug
      final deskY = top + h * 0.34;
      final deskX = _gutterX(
        canvasWidth: w,
        y: deskY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 48,
      );
      final mugTop = DeskPropsPainter.drawWorkstationDesk(
        canvas,
        Offset(deskX, deskY),
        86,
        palette,
        locked: locked,
      );
      mugSteamAnchors.add(mugTop);

      // Mid gutter: Rolling office chair + desk lamp
      final chairY = top + h * 0.62;
      final chairX = _gutterX(
        canvasWidth: w,
        y: chairY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 32,
      );
      DeskPropsPainter.drawOfficeChair(
        canvas,
        Offset(chairX, chairY),
        52,
        palette,
        locked: locked,
      );
      DeskPropsPainter.drawDeskLamp(
        canvas,
        Offset(chairX < centerX ? chairX + 34 : chairX - 34, chairY),
        34,
        palette,
        faceRight: chairX < centerX,
        locked: locked,
      );

      // Lower gutter: Filing cabinet, paper tray, and stack of books
      final cabY = top + h * 0.88;
      final cabX = _gutterX(
        canvasWidth: w,
        y: cabY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 38,
      );
      DeskPropsPainter.drawFilingCabinet(
        canvas,
        Offset(cabX, cabY),
        40,
        52,
        palette,
        locked: locked,
      );
      DeskPropsPainter.drawPaperTray(
        canvas,
        Offset(cabX, cabY - 52),
        34,
        palette,
        locked: locked,
      );
      DeskPropsPainter.drawBookStack(
        canvas,
        Offset(cabX < centerX ? w - 38 : 38, cabY),
        42,
        palette,
        locked: locked,
      );

    case PathZoneKind.meetingRoom:
      // Upper gutter: Whiteboard with upward line chart
      final wbY = top + h * 0.30;
      final wbX = _gutterX(
        canvasWidth: w,
        y: wbY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 44,
      );
      OfficeInteriorPainter.drawWhiteboard(
        canvas,
        Rect.fromCenter(center: Offset(wbX, wbY), width: 82, height: 56),
        palette,
        locked: locked,
      );

      // Mid gutter: Wall calendar
      final calY = top + h * 0.58;
      final calX = _gutterX(
        canvasWidth: w,
        y: calY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 30,
      );
      OfficeInteriorPainter.drawWallCalendar(
        canvas,
        Rect.fromCenter(center: Offset(calX, calY), width: 52, height: 54),
        palette,
        locked: locked,
      );

      // Lower gutter: Potted plant + coffee mug on book stack
      final propY = top + h * 0.85;
      final propX = _gutterX(
        canvasWidth: w,
        y: propY,
        totalHeight: size.height,
        totalNodes: totalNodes,
        propHalfWidth: 34,
      );
      DeskPropsPainter.drawBookStack(
        canvas,
        Offset(propX, propY),
        44,
        palette,
        locked: locked,
      );
      final mugBase = Offset(propX, propY - 28);
      PathShapes.mug(canvas, mugBase, 20, palette, locked: locked);
      mugSteamAnchors.add(Offset(mugBase.dx, mugBase.dy - 12));

    case PathZoneKind.celebration:
      // Confetti in left & right gutters
      FloatingAccentsPainter.drawConfettiBits(
        canvas,
        zoneRect,
        centerX,
        9001 + zoneIndex,
        palette,
        locked: locked,
      );

      // Graduation cap in left gutter
      FloatingAccentsPainter.drawGraduationCap(
        canvas,
        Offset(46, top + h * 0.42),
        56,
        palette,
        locked: locked,
      );
      // Celebration trophy in right gutter
      FloatingAccentsPainter.drawMiniTrophy(
        canvas,
        Offset(w - 46, top + h * 0.52),
        46,
        palette,
        locked: locked,
      );

      sparkleAnchors.addAll([
        Offset(38, top + h * 0.22),
        Offset(w - 38, top + h * 0.28),
        Offset(54, top + h * 0.72),
        Offset(w - 50, top + h * 0.76),
      ]);
  }

  // Sparse deterministic floating accents in every zone (2 per zone)
  for (var i = 0; i < 2; i++) {
    final ay = top + h * (0.20 + i * 0.52) + (rng.nextDouble() - 0.5) * 18;
    final ax = _gutterX(
      canvasWidth: w,
      y: ay,
      totalHeight: size.height,
      totalNodes: totalNodes,
      propHalfWidth: 18,
      forceLeft: (zoneIndex + i).isEven,
    );
    FloatingAccentsPainter.drawAccentByIndex(
      canvas,
      zoneIndex * 2 + i,
      Offset(ax, ay),
      palette,
      locked: locked,
    );
    sparkleAnchors.add(Offset(ax + (ax < centerX ? 20 : -20), ay - 14));
  }

  return _CachedZone(
    picture: recorder.endRecording(),
    anchors: _ZoneAnimAnchors(
      zoneRect: zoneRect,
      kind: kind,
      locked: locked,
      blinkingWindows: blinkingWindows,
      clockCenters: clockCenters,
      mugSteamAnchors: mugSteamAnchors,
      sparkleAnchors: sparkleAnchors,
    ),
  );
}

/// Computes the 0.6x parallax vertical shift (applied inside the 1.0x scrolling
/// stack, so shifting down by +0.4x produces 0.6x net scroll motion) and the
/// visible Y band for culling off-screen zones.
({double parallaxDy, double visibleTop, double visibleBottom})
    _computeParallaxAndVisibility({
  required ScrollController scrollController,
  required double headerOffsetEstimate,
  required double viewportHeight,
  required double totalHeight,
}) {
  final rawScroll =
      scrollController.hasClients ? scrollController.offset : 0.0;
  final localScroll = (rawScroll - headerOffsetEstimate).clamp(0.0, totalHeight);

  // Subtle 0.6x parallax capped gently so the last celebration zone still
  // aligns cleanly near the bottom node.
  final maxShift = (totalHeight * 0.14).clamp(0.0, 140.0);
  final parallaxDy = (localScroll * 0.40).clamp(0.0, maxShift);

  final visibleTop = (localScroll - parallaxDy - 180.0);
  final visibleBottom = (localScroll - parallaxDy + viewportHeight + 180.0);

  return (
    parallaxDy: parallaxDy,
    visibleTop: visibleTop,
    visibleBottom: visibleBottom,
  );
}

class _PathStaticBackgroundPainter extends CustomPainter {
  _PathStaticBackgroundPainter({
    required this.scrollController,
    required this.palette,
    required this.totalWeeks,
    required this.completedWeeks,
    required this.headerOffsetEstimate,
    required this.viewportHeight,
    required this.cache,
  }) : super(repaint: scrollController);

  final ScrollController scrollController;
  final BackgroundPalette palette;
  final int totalWeeks;
  final int completedWeeks;
  final double headerOffsetEstimate;
  final double viewportHeight;
  final _ZonePictureCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    cache.ensureBuilt(
      size: size,
      palette: palette,
      totalWeeks: totalWeeks,
      completedWeeks: completedWeeks,
    );

    final metrics = _computeParallaxAndVisibility(
      scrollController: scrollController,
      headerOffsetEstimate: headerOffsetEstimate,
      viewportHeight: viewportHeight,
      totalHeight: size.height,
    );

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, metrics.parallaxDy);

    for (final zone in cache.zones) {
      final rect = zone.anchors.zoneRect;
      // Skip off-screen zones for 60fps performance
      if (rect.bottom < metrics.visibleTop || rect.top > metrics.visibleBottom) {
        continue;
      }
      canvas.drawPicture(zone.picture);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PathStaticBackgroundPainter oldDelegate) {
    return oldDelegate.palette.isDark != palette.isDark ||
        oldDelegate.totalWeeks != totalWeeks ||
        oldDelegate.completedWeeks != completedWeeks;
  }
}

class _PathAnimatedOverlayPainter extends CustomPainter {
  _PathAnimatedOverlayPainter({
    required this.scrollController,
    required this.animation,
    required this.disableAnimations,
    required this.palette,
    required this.totalWeeks,
    required this.completedWeeks,
    required this.headerOffsetEstimate,
    required this.viewportHeight,
    required this.cache,
  }) : super(
          repaint: disableAnimations
              ? scrollController
              : Listenable.merge([animation, scrollController]),
        );

  final ScrollController scrollController;
  final Animation<double> animation;
  final bool disableAnimations;
  final BackgroundPalette palette;
  final int totalWeeks;
  final int completedWeeks;
  final double headerOffsetEstimate;
  final double viewportHeight;
  final _ZonePictureCache cache;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    cache.ensureBuilt(
      size: size,
      palette: palette,
      totalWeeks: totalWeeks,
      completedWeeks: completedWeeks,
    );

    final animValue = disableAnimations ? 0.25 : animation.value;
    final metrics = _computeParallaxAndVisibility(
      scrollController: scrollController,
      headerOffsetEstimate: headerOffsetEstimate,
      viewportHeight: viewportHeight,
      totalHeight: size.height,
    );

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(0, metrics.parallaxDy);

    for (final zone in cache.zones) {
      final anchors = zone.anchors;
      final rect = anchors.zoneRect;
      if (rect.bottom < metrics.visibleTop || rect.top > metrics.visibleBottom) {
        continue;
      }

      if (anchors.kind == PathZoneKind.skyline) {
        SkylinePainter.drawDriftingClouds(
          canvas,
          size,
          rect.top,
          animValue,
          palette,
          locked: anchors.locked,
        );
        SkylinePainter.drawBlinkingWindows(
          canvas,
          anchors.blinkingWindows,
          animValue,
          palette,
          locked: anchors.locked,
        );
      }

      for (final clockCenter in anchors.clockCenters) {
        OfficeInteriorPainter.drawWallClockHands(
          canvas,
          clockCenter,
          22,
          animValue,
          palette,
          locked: anchors.locked,
        );
      }

      for (final mugTop in anchors.mugSteamAnchors) {
        PathShapes.mugSteam(
          canvas,
          mugTop,
          18,
          animValue * 3,
          palette,
          locked: anchors.locked,
        );
      }

      for (var i = 0; i < anchors.sparkleAnchors.length; i++) {
        final twinkle = disableAnimations
            ? 0.5
            : (0.35 + 0.35 * sin(animValue * 2 * pi * 2 + i * 1.4));
        PathShapes.sparkle(
          canvas,
          anchors.sparkleAnchors[i],
          6.0,
          palette.tone(
            palette.folderAmber,
            opacity: twinkle,
            locked: anchors.locked,
          ),
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _PathAnimatedOverlayPainter oldDelegate) {
    return oldDelegate.palette.isDark != palette.isDark ||
        oldDelegate.disableAnimations != disableAnimations ||
        oldDelegate.totalWeeks != totalWeeks ||
        oldDelegate.completedWeeks != completedWeeks;
  }
}
