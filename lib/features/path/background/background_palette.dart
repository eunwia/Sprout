import 'package:material_ui/material_ui.dart';

/// Centralized color palette for the 2D code-drawn Path background.
///
/// Reuses Sprout's theme colors at low contrast (pastel ~35-60% opacity on
/// cream in light mode; deeper desaturated tones in dark mode) so the path
/// nodes, week labels, and Inty always remain crisp and readable.
class BackgroundPalette {
  const BackgroundPalette({
    required this.isDark,
    required this.base,
    required this.skyTop,
    required this.skyBottom,
    required this.zoneTintA,
    required this.zoneTintB,
    required this.dividerLine,
    required this.leafLight,
    required this.leafMid,
    required this.leafAccent,
    required this.skyBlue,
    required this.skyBlueDeep,
    required this.woodLight,
    required this.woodDark,
    required this.paperWhite,
    required this.paperShade,
    required this.folderAmber,
    required this.folderAmberDark,
    required this.buildingMain,
    required this.buildingShade,
    required this.buildingDark,
    required this.cloudFill,
    required this.cloudUnderside,
    required this.stroke,
  });

  final bool isDark;
  final Color base;
  final Color skyTop;
  final Color skyBottom;
  final Color zoneTintA;
  final Color zoneTintB;
  final Color dividerLine;
  final Color leafLight;
  final Color leafMid;
  final Color leafAccent;
  final Color skyBlue;
  final Color skyBlueDeep;
  final Color woodLight;
  final Color woodDark;
  final Color paperWhite;
  final Color paperShade;
  final Color folderAmber;
  final Color folderAmberDark;
  final Color buildingMain;
  final Color buildingShade;
  final Color buildingDark;
  final Color cloudFill;
  final Color cloudUnderside;
  final Color stroke;

  /// Light theme palette built on Sprout's cream (#FFF8E7) base.
  static const BackgroundPalette light = BackgroundPalette(
    isDark: false,
    base: Color(0xFFFFF8E7),
    skyTop: Color(0x52CDEBFF), // soft sky tint at top of Zone 1
    skyBottom: Color(0x00FFF8E7),
    zoneTintA: Color(0x28CDEBFF),
    zoneTintB: Color(0x22A3E635),
    dividerLine: Color(0x55C9D6DF),
    leafLight: Color(0xFFBCEE68), // soft #A3E635
    leafMid: Color(0xFF8CDD4E), // faded #58CC02
    leafAccent: Color(0xFF68B62E), // small #46A302 accents
    skyBlue: Color(0xFFCDEBFF),
    skyBlueDeep: Color(0xFF9ED3F5),
    woodLight: Color(0xFFD9A066),
    woodDark: Color(0xFFB97A45),
    paperWhite: Color(0xFFFFFFFF),
    paperShade: Color(0xFFEDE6D6),
    folderAmber: Color(0xFFFFDA5C), // faded #FFC800
    folderAmberDark: Color(0xFFE5B526),
    buildingMain: Color(0xFFC9D6DF),
    buildingShade: Color(0xFFB4C4CF),
    buildingDark: Color(0xFF9FB2C0),
    cloudFill: Color(0xE6FFFFFF),
    cloudUnderside: Color(0x99CDEBFF),
    stroke: Color(0x459FB2C0),
  );

  /// Dark theme palette: same shapes with deeper desaturated colors.
  static const BackgroundPalette dark = BackgroundPalette(
    isDark: true,
    base: Color(0xFF131F24),
    skyTop: Color(0x401C3B4D),
    skyBottom: Color(0x00131F24),
    zoneTintA: Color(0x26243D4A),
    zoneTintB: Color(0x221E3629),
    dividerLine: Color(0x45314652),
    leafLight: Color(0xFF4F7A29),
    leafMid: Color(0xFF3A6B1C),
    leafAccent: Color(0xFF2D5615),
    skyBlue: Color(0xFF35586B),
    skyBlueDeep: Color(0xFF284657),
    woodLight: Color(0xFF6B4F36),
    woodDark: Color(0xFF533B27),
    paperWhite: Color(0xFF384C57),
    paperShade: Color(0xFF2B3D47),
    folderAmber: Color(0xFF8A7126),
    folderAmberDark: Color(0xFF6E591C),
    buildingMain: Color(0xFF263842),
    buildingShade: Color(0xFF1F2F38),
    buildingDark: Color(0xFF19262E),
    cloudFill: Color(0x663B5564),
    cloudUnderside: Color(0x55273B47),
    stroke: Color(0x404B6675),
  );

  static BackgroundPalette of(bool isDark) => isDark ? dark : light;

  /// Adjusts a color's opacity and optional desaturation for locked zones so
  /// unlocked zones look lively and locked zones feel quieter.
  Color tone(Color color, {required double opacity, bool locked = false}) {
    final baseColor = locked ? _desaturate(color, 0.55) : color;
    final lockedFactor = locked ? 0.58 : 1.0;
    final a = (baseColor.a * opacity * lockedFactor).clamp(0.0, 1.0);
    return baseColor.withValues(alpha: a);
  }

  static Color _desaturate(Color c, double amount) {
    final luma = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b;
    return Color.from(
      alpha: c.a,
      red: c.r + (luma - c.r) * amount,
      green: c.g + (luma - c.g) * amount,
      blue: c.b + (luma - c.b) * amount,
    );
  }
}
