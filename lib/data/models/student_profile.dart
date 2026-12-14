import 'package:sprout/core/shop_catalog.dart';

/// Persistent student OJT profile and app preferences.
class StudentProfile {
  const StudentProfile({
    required this.name,
    required this.school,
    required this.company,
    required this.requiredHours,
    required this.startDate,
    this.course = '',
    this.studentId = '2023-01482',
    this.hasCompletedOnboarding = false,
    this.hasCompletedTour = false,
    this.darkMode = false,
    this.seenBadges = const [],
    this.bonusXp = 0,
    this.spentCoins = 0,
    this.streakFreezes = 0,
    this.unlockedShopIds = const [],
    this.equippedAccentId = ShopCatalog.defaultAccentId,
    this.equippedIdThemeId = ShopCatalog.defaultIdThemeId,
    this.equippedMascotId = ShopCatalog.defaultMascotId,
  });

  final String name;
  final String school;
  final String company;
  final double requiredHours;
  final DateTime startDate;
  final String course;
  final String studentId;
  final bool hasCompletedOnboarding;
  final bool hasCompletedTour;
  final bool darkMode;
  final List<String> seenBadges;
  final int bonusXp;
  final int spentCoins;
  final int streakFreezes;
  final List<String> unlockedShopIds;
  final String equippedAccentId;
  final String equippedIdThemeId;
  final String equippedMascotId;

  bool ownsShopItem(ShopItem item) =>
      item.isDefaultFree || unlockedShopIds.contains(item.id);

  bool isShopItemEquipped(ShopItem item) => switch (item.category) {
        ShopCategory.accentTheme => equippedAccentId == item.id,
        ShopCategory.idTheme => equippedIdThemeId == item.id,
        ShopCategory.mascot => equippedMascotId == item.id,
        ShopCategory.powerUp => false,
      };

  StudentProfile copyWith({
    String? name,
    String? school,
    String? company,
    double? requiredHours,
    DateTime? startDate,
    String? course,
    String? studentId,
    bool? hasCompletedOnboarding,
    bool? hasCompletedTour,
    bool? darkMode,
    List<String>? seenBadges,
    int? bonusXp,
    int? spentCoins,
    int? streakFreezes,
    List<String>? unlockedShopIds,
    String? equippedAccentId,
    String? equippedIdThemeId,
    String? equippedMascotId,
  }) {
    return StudentProfile(
      name: name ?? this.name,
      school: school ?? this.school,
      company: company ?? this.company,
      requiredHours: requiredHours ?? this.requiredHours,
      startDate: startDate ?? this.startDate,
      course: course ?? this.course,
      studentId: studentId ?? this.studentId,
      hasCompletedOnboarding:
          hasCompletedOnboarding ?? this.hasCompletedOnboarding,
      hasCompletedTour: hasCompletedTour ?? this.hasCompletedTour,
      darkMode: darkMode ?? this.darkMode,
      seenBadges: seenBadges ?? this.seenBadges,
      bonusXp: bonusXp ?? this.bonusXp,
      spentCoins: spentCoins ?? this.spentCoins,
      streakFreezes: streakFreezes ?? this.streakFreezes,
      unlockedShopIds: unlockedShopIds ?? this.unlockedShopIds,
      equippedAccentId: equippedAccentId ?? this.equippedAccentId,
      equippedIdThemeId: equippedIdThemeId ?? this.equippedIdThemeId,
      equippedMascotId: equippedMascotId ?? this.equippedMascotId,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'school': school,
        'company': company,
        'requiredHours': requiredHours,
        'startDate': startDate.toIso8601String(),
        'course': course,
        'studentId': studentId,
        'hasCompletedOnboarding': hasCompletedOnboarding,
        'hasCompletedTour': hasCompletedTour,
        'darkMode': darkMode,
        'seenBadges': seenBadges,
        'bonusXp': bonusXp,
        'spentCoins': spentCoins,
        'streakFreezes': streakFreezes,
        'unlockedShopIds': unlockedShopIds,
        'equippedAccentId': equippedAccentId,
        'equippedIdThemeId': equippedIdThemeId,
        'equippedMascotId': equippedMascotId,
      };

  factory StudentProfile.fromMap(Map<dynamic, dynamic> map) {
    return StudentProfile(
      name: (map['name'] as String?) ?? 'Maya Santos',
      school: (map['school'] as String?) ?? 'State University of Technology',
      company: (map['company'] as String?) ?? 'BrightLeaf Digital Labs',
      requiredHours: ((map['requiredHours'] as num?) ?? 300).toDouble(),
      startDate: DateTime.tryParse((map['startDate'] as String?) ?? '') ??
          DateTime.now().subtract(const Duration(days: 24)),
      course: (map['course'] as String?) ?? '',
      studentId: (map['studentId'] as String?) ?? '2023-01482',
      hasCompletedOnboarding: (map['hasCompletedOnboarding'] as bool?) ?? false,
      hasCompletedTour: (map['hasCompletedTour'] as bool?) ?? false,
      darkMode: (map['darkMode'] as bool?) ?? false,
      seenBadges: ((map['seenBadges'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      bonusXp: (map['bonusXp'] as int?) ?? 0,
      spentCoins: (map['spentCoins'] as int?) ?? 0,
      streakFreezes: (map['streakFreezes'] as int?) ?? 0,
      unlockedShopIds: ((map['unlockedShopIds'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      equippedAccentId:
          (map['equippedAccentId'] as String?) ?? ShopCatalog.defaultAccentId,
      equippedIdThemeId:
          (map['equippedIdThemeId'] as String?) ?? ShopCatalog.defaultIdThemeId,
      equippedMascotId:
          (map['equippedMascotId'] as String?) ?? ShopCatalog.defaultMascotId,
    );
  }
}
