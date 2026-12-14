import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';

/// Categories of items available in the Sprout Shop.
enum ShopCategory {
  powerUp,
  accentTheme,
  idTheme,
  mascot,
}

/// Color bundle for an unlockable app accent theme.
class AccentPaletteData {
  const AccentPaletteData({
    required this.id,
    required this.primary,
    required this.shadow,
    required this.soft,
    required this.light,
  });

  final String id;
  final Color primary;
  final Color shadow;
  final Color soft;
  final Color light;
}

/// Color bundle for an unlockable Student ID card lanyard & border.
class IdCardThemeData {
  const IdCardThemeData({
    required this.id,
    required this.headerStart,
    required this.headerEnd,
    required this.borderColor,
    required this.idBadgeTextColor,
    required this.avatarBg,
    required this.headerLabel,
  });

  final String id;
  final Color headerStart;
  final Color headerEnd;
  final Color borderColor;
  final Color idBadgeTextColor;
  final Color avatarBg;
  final String headerLabel;
}

/// A purchasable or equippable item in the Sprout Shop.
class ShopItem {
  const ShopItem({
    required this.id,
    required this.title,
    required this.description,
    required this.cost,
    required this.category,
    this.isDefaultFree = false,
    this.icon,
    this.previewColor,
    this.previewSecondaryColor,
    this.assetPath,
  });

  final String id;
  final String title;
  final String description;
  final int cost;
  final ShopCategory category;
  final bool isDefaultFree;
  final IconData? icon;
  final Color? previewColor;
  final Color? previewSecondaryColor;
  final String? assetPath;
}

/// Static catalog of all Sprout Shop rewards and their visual palettes.
abstract final class ShopCatalog {
  static const String streakFreezeId = 'powerup_streak_freeze';
  static const int maxStreakFreezes = 3;

  static const String defaultAccentId = 'accent_sprout';
  static const String defaultIdThemeId = 'id_classic';
  static const String defaultMascotId = 'mascot_workstation';

  // --- Accent Palettes ---

  static const Map<String, AccentPaletteData> accentPalettes = {
    'accent_sprout': AccentPaletteData(
      id: 'accent_sprout',
      primary: Color(0xFF58CC02),
      shadow: Color(0xFF46A302),
      soft: Color(0xFFE9FBD8),
      light: Color(0xFFA3E635),
    ),
    'accent_sky': AccentPaletteData(
      id: 'accent_sky',
      primary: Color(0xFF1CB0F6),
      shadow: Color(0xFF1488C4),
      soft: Color(0xFFE1F5FE),
      light: Color(0xFF67D4FF),
    ),
    'accent_sakura': AccentPaletteData(
      id: 'accent_sakura',
      primary: Color(0xFFFF6B9D),
      shadow: Color(0xFFD94A7B),
      soft: Color(0xFFFFE8F0),
      light: Color(0xFFFFA3C2),
    ),
    'accent_sunset': AccentPaletteData(
      id: 'accent_sunset',
      primary: Color(0xFFFF8A00),
      shadow: Color(0xFFCC6D00),
      soft: Color(0xFFFFF0D9),
      light: Color(0xFFFFB74D),
    ),
    'accent_lavender': AccentPaletteData(
      id: 'accent_lavender',
      primary: Color(0xFFA855F7),
      shadow: Color(0xFF8432D6),
      soft: Color(0xFFF3E8FF),
      light: Color(0xFFC994FF),
    ),
  };

  static AccentPaletteData accentFor(String id) =>
      accentPalettes[id] ?? accentPalettes[defaultAccentId]!;

  // --- Student ID Card Themes ---

  static const Map<String, IdCardThemeData> idThemes = {
    'id_classic': IdCardThemeData(
      id: 'id_classic',
      headerStart: Color(0xFF58CC02),
      headerEnd: Color(0xFF46A302),
      borderColor: Color(0xFF58CC02),
      idBadgeTextColor: Color(0xFFE9FBD8),
      avatarBg: Color(0xFFE9FBD8),
      headerLabel: 'SPROUT OJT STUDENT ID',
    ),
    'id_gold': IdCardThemeData(
      id: 'id_gold',
      headerStart: Color(0xFFFFC800),
      headerEnd: Color(0xFFE59E00),
      borderColor: Color(0xFFE5A900),
      idBadgeTextColor: Color(0xFFFFF8DC),
      avatarBg: Color(0xFFFFF5CC),
      headerLabel: 'HONOR ROLL STUDENT ID',
    ),
    'id_midnight': IdCardThemeData(
      id: 'id_midnight',
      headerStart: Color(0xFF2B3A67),
      headerEnd: Color(0xFF1B2648),
      borderColor: Color(0xFF496A9B),
      idBadgeTextColor: Color(0xFFBAE6FD),
      avatarBg: Color(0xFFE0F2FE),
      headerLabel: 'MIDNIGHT TECH ID',
    ),
    'id_sakura': IdCardThemeData(
      id: 'id_sakura',
      headerStart: Color(0xFFFF6B9D),
      headerEnd: Color(0xFFE0487B),
      borderColor: Color(0xFFFF6B9D),
      idBadgeTextColor: Color(0xFFFFE8F0),
      avatarBg: Color(0xFFFFE8F0),
      headerLabel: 'SAKURA CAMPUS ID',
    ),
    'id_aurora': IdCardThemeData(
      id: 'id_aurora',
      headerStart: Color(0xFF14B8A6),
      headerEnd: Color(0xFF0D9488),
      borderColor: Color(0xFF14B8A6),
      idBadgeTextColor: Color(0xFFCCFBF1),
      avatarBg: Color(0xFFCCFBF1),
      headerLabel: 'AURORA INTERN ID',
    ),
  };

  static IdCardThemeData idThemeFor(String id) =>
      idThemes[id] ?? idThemes[defaultIdThemeId]!;

  // --- Mascot Poses ---

  static const Map<String, String> mascotAssets = {
    'mascot_workstation': AppAssets.intyWorkstation,
    'mascot_stand': AppAssets.intyStandStill,
    'mascot_coffee': AppAssets.intyCoffeeBreak,
    'mascot_working': AppAssets.intyWorking,
    'mascot_notes': AppAssets.intyTakingNotes,
    'mascot_champion': AppAssets.intyMilestoneAchieved,
  };

  static String mascotAssetFor(String id) =>
      mascotAssets[id] ?? AppAssets.intyWorkstation;

  // --- Full Shop Catalog ---

  static const List<ShopItem> items = [
    // Power-Ups
    ShopItem(
      id: streakFreezeId,
      title: 'Streak Freeze',
      description:
          'Protects your daily OJT streak if you miss a day (hold up to $maxStreakFreezes).',
      cost: 100,
      category: ShopCategory.powerUp,
      icon: Icons.ac_unit_rounded,
      previewColor: Color(0xFF1CB0F6),
      previewSecondaryColor: Color(0xFFE1F5FE),
    ),

    // App Accent Themes
    ShopItem(
      id: 'accent_sprout',
      title: 'Sprout Green',
      description: 'The classic fresh Sprout leaf green theme.',
      cost: 0,
      category: ShopCategory.accentTheme,
      isDefaultFree: true,
      icon: Icons.eco_rounded,
      previewColor: Color(0xFF58CC02),
      previewSecondaryColor: Color(0xFFE9FBD8),
    ),
    ShopItem(
      id: 'accent_sky',
      title: 'Ocean Sky',
      description: 'Crisp sky-blue buttons, highlights, and progress bars.',
      cost: 120,
      category: ShopCategory.accentTheme,
      icon: Icons.water_drop_rounded,
      previewColor: Color(0xFF1CB0F6),
      previewSecondaryColor: Color(0xFFE1F5FE),
    ),
    ShopItem(
      id: 'accent_sakura',
      title: 'Sakura Blossom',
      description: 'Playful cherry-blossom pink accent across the app.',
      cost: 140,
      category: ShopCategory.accentTheme,
      icon: Icons.local_florist_rounded,
      previewColor: Color(0xFFFF6B9D),
      previewSecondaryColor: Color(0xFFFFE8F0),
    ),
    ShopItem(
      id: 'accent_sunset',
      title: 'Sunset Tangerine',
      description: 'Warm, energetic tangerine orange accent palette.',
      cost: 140,
      category: ShopCategory.accentTheme,
      icon: Icons.wb_sunny_rounded,
      previewColor: Color(0xFFFF8A00),
      previewSecondaryColor: Color(0xFFFFF0D9),
    ),
    ShopItem(
      id: 'accent_lavender',
      title: 'Dreamy Lavender',
      description: 'Cozy lavender-purple accents for stylish OJT tracking.',
      cost: 160,
      category: ShopCategory.accentTheme,
      icon: Icons.auto_awesome_rounded,
      previewColor: Color(0xFFA855F7),
      previewSecondaryColor: Color(0xFFF3E8FF),
    ),

    // Student ID Card Themes
    ShopItem(
      id: 'id_classic',
      title: 'Classic Lanyard',
      description: 'Standard Sprout green Student ID lanyard.',
      cost: 0,
      category: ShopCategory.idTheme,
      isDefaultFree: true,
      icon: Icons.badge_rounded,
      previewColor: Color(0xFF58CC02),
      previewSecondaryColor: Color(0xFF46A302),
    ),
    ShopItem(
      id: 'id_gold',
      title: 'Honor Roll Gold',
      description: 'Shiny golden lanyard and border for top interns.',
      cost: 110,
      category: ShopCategory.idTheme,
      icon: Icons.workspace_premium_rounded,
      previewColor: Color(0xFFFFC800),
      previewSecondaryColor: Color(0xFFE59E00),
    ),
    ShopItem(
      id: 'id_midnight',
      title: 'Midnight Tech',
      description: 'Sleek navy-indigo lanyard inspired by engineering badges.',
      cost: 130,
      category: ShopCategory.idTheme,
      icon: Icons.terminal_rounded,
      previewColor: Color(0xFF2B3A67),
      previewSecondaryColor: Color(0xFF1B2648),
    ),
    ShopItem(
      id: 'id_sakura',
      title: 'Sakura Campus',
      description: 'Cute rosy-pink campus lanyard for your Student ID.',
      cost: 130,
      category: ShopCategory.idTheme,
      icon: Icons.favorite_rounded,
      previewColor: Color(0xFFFF6B9D),
      previewSecondaryColor: Color(0xFFE0487B),
    ),
    ShopItem(
      id: 'id_aurora',
      title: 'Aurora Mint',
      description: 'Refreshing teal-mint lanyard with cool highlights.',
      cost: 150,
      category: ShopCategory.idTheme,
      icon: Icons.waves_rounded,
      previewColor: Color(0xFF14B8A6),
      previewSecondaryColor: Color(0xFF0D9488),
    ),

    // Inty Mascot Poses
    ShopItem(
      id: 'mascot_workstation',
      title: 'Workstation Inty',
      description: 'Inty hard at work at a cozy OJT desk setup.',
      cost: 0,
      category: ShopCategory.mascot,
      isDefaultFree: true,
      assetPath: AppAssets.intyWorkstation,
    ),
    ShopItem(
      id: 'mascot_coffee',
      title: 'Coffee Break Inty',
      description: 'Chill vibes with a warm cup of coffee beside your path.',
      cost: 80,
      category: ShopCategory.mascot,
      assetPath: AppAssets.intyCoffeeBreak,
    ),
    ShopItem(
      id: 'mascot_working',
      title: 'Focus Mode Inty',
      description: 'Locked-in Inty powering through sprint tasks.',
      cost: 90,
      category: ShopCategory.mascot,
      assetPath: AppAssets.intyWorking,
    ),
    ShopItem(
      id: 'mascot_notes',
      title: 'Note-Taker Inty',
      description: 'Always jotting down OJT takeaways and supervisor tips.',
      cost: 90,
      category: ShopCategory.mascot,
      assetPath: AppAssets.intyTakingNotes,
    ),
    ShopItem(
      id: 'mascot_champion',
      title: 'Champion Inty',
      description: 'Celebratory Inty cheering you all the way to graduation!',
      cost: 150,
      category: ShopCategory.mascot,
      assetPath: AppAssets.intyMilestoneAchieved,
    ),
  ];

  static List<ShopItem> byCategory(ShopCategory category) =>
      items.where((i) => i.category == category).toList();
}
