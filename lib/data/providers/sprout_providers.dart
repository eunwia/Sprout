import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/shop_catalog.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/models/student_profile.dart';
import 'package:sprout/data/repositories/sprout_repository.dart';

/// Event emitted when the student unlocks a milestone or earns a notable reward.
class MilestoneEvent {
  const MilestoneEvent({
    required this.title,
    required this.subtitle,
    required this.xpGained,
    this.badgeTitle,
  });

  final String title;
  final String subtitle;
  final int xpGained;
  final String? badgeTitle;
}

/// Overridden in `main.dart` after Hive initialization.
final sproutRepositoryProvider = Provider<SproutRepository>((ref) {
  throw UnimplementedError('sproutRepositoryProvider must be overridden');
});

// --- Profile State ---

class ProfileNotifier extends Notifier<StudentProfile> {
  @override
  StudentProfile build() {
    return ref.watch(sproutRepositoryProvider).loadProfile();
  }

  Future<void> updateProfile(StudentProfile updated) async {
    state = updated;
    await ref.read(sproutRepositoryProvider).saveProfile(updated);
  }

  Future<void> completeOnboarding({
    required String name,
    required String school,
    required String course,
    required String company,
    required double requiredHours,
    required DateTime startDate,
  }) async {
    final updated = state.copyWith(
      name: name.trim().isEmpty
          ? (state.name.isEmpty ? 'OJT Student' : state.name)
          : name.trim(),
      school: school.trim().isEmpty
          ? (state.school.isEmpty ? 'My University' : state.school)
          : school.trim(),
      course: course.trim(),
      company: company.trim(),
      requiredHours: requiredHours,
      startDate: startDate,
      hasCompletedOnboarding: true,
    );
    await updateProfile(updated);
  }

  Future<void> toggleDarkMode(bool enabled) async {
    await updateProfile(state.copyWith(darkMode: enabled));
  }

  Future<void> completeTour() async {
    await updateProfile(state.copyWith(hasCompletedTour: true));
  }

  Future<void> replayTour() async {
    ref.read(navIndexProvider.notifier).setIndex(0);
    await updateProfile(state.copyWith(hasCompletedTour: false));
  }

  Future<void> markBadgesSeen(List<String> badgeIds) async {
    final merged = {...state.seenBadges, ...badgeIds}.toList();
    await updateProfile(state.copyWith(seenBadges: merged));
  }

  /// Purchases a shop item using available Leaf Coins without lowering XP/Rank.
  /// Returns `true` if the purchase succeeded.
  Future<bool> purchaseShopItem(ShopItem item, int availableCoins) async {
    if (availableCoins < item.cost) return false;

    if (item.category == ShopCategory.powerUp) {
      if (state.streakFreezes >= ShopCatalog.maxStreakFreezes) return false;
      await updateProfile(
        state.copyWith(
          spentCoins: state.spentCoins + item.cost,
          streakFreezes: state.streakFreezes + 1,
        ),
      );
      return true;
    }

    if (state.ownsShopItem(item)) return false;

    final unlocked = {...state.unlockedShopIds, item.id}.toList();
    final updated = switch (item.category) {
      ShopCategory.accentTheme => state.copyWith(
          spentCoins: state.spentCoins + item.cost,
          unlockedShopIds: unlocked,
          equippedAccentId: item.id,
        ),
      ShopCategory.idTheme => state.copyWith(
          spentCoins: state.spentCoins + item.cost,
          unlockedShopIds: unlocked,
          equippedIdThemeId: item.id,
        ),
      ShopCategory.mascot => state.copyWith(
          spentCoins: state.spentCoins + item.cost,
          unlockedShopIds: unlocked,
          equippedMascotId: item.id,
        ),
      ShopCategory.powerUp => state,
    };

    await updateProfile(updated);
    return true;
  }

  /// Equips an already-owned cosmetic item.
  Future<void> equipShopItem(ShopItem item) async {
    if (!state.ownsShopItem(item)) return;
    final updated = switch (item.category) {
      ShopCategory.accentTheme => state.copyWith(equippedAccentId: item.id),
      ShopCategory.idTheme => state.copyWith(equippedIdThemeId: item.id),
      ShopCategory.mascot => state.copyWith(equippedMascotId: item.id),
      ShopCategory.powerUp => state,
    };
    await updateProfile(updated);
  }

  /// Wipes all saved data so the student can start completely fresh.
  Future<void> resetAllData() async {
    final repo = ref.read(sproutRepositoryProvider);
    await repo.clearAllData();
    state = repo.loadProfile();
    ref.read(navIndexProvider.notifier).setIndex(0);
    ref.invalidate(logsProvider);
    ref.invalidate(requirementsProvider);
    ref.invalidate(companiesProvider);
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, StudentProfile>(
  ProfileNotifier.new,
);

// --- Logs State ---

class LogsNotifier extends Notifier<List<OjtLog>> {
  @override
  List<OjtLog> build() {
    return ref.watch(sproutRepositoryProvider).loadLogs();
  }

  Future<void> addLog(OjtLog log) async {
    await ref.read(sproutRepositoryProvider).upsertLog(log);
    final updated = [log, ...state.where((l) => l.id != log.id)]
      ..sort((a, b) => b.date.compareTo(a.date));
    state = updated;
  }

  Future<void> deleteLog(String id) async {
    await ref.read(sproutRepositoryProvider).deleteLog(id);
    state = state.where((l) => l.id != id).toList();
  }
}

final logsProvider = NotifierProvider<LogsNotifier, List<OjtLog>>(
  LogsNotifier.new,
);

// --- Requirements State ---

class RequirementsNotifier extends Notifier<List<RequirementItem>> {
  @override
  List<RequirementItem> build() {
    return ref.watch(sproutRepositoryProvider).loadRequirements();
  }

  /// Cycles status Todo -> Submitted -> Approved -> Todo and returns delta XP.
  Future<int> setStatus(String id, RequirementStatus newStatus) async {
    final index = state.indexWhere((r) => r.id == id);
    if (index == -1) return 0;

    final current = state[index];
    final targetXp = switch (newStatus) {
      RequirementStatus.todo => 0,
      RequirementStatus.submitted => AppConstants.xpPerDocumentSubmitted,
      RequirementStatus.approved => AppConstants.xpPerDocumentApproved,
    };

    // Keep highest XP awarded so toggling back doesn't feel punishing, or award
    // the difference when advancing.
    final nextXp = targetXp > current.xpAwarded ? targetXp : current.xpAwarded;
    final xpGained = nextXp - current.xpAwarded;

    final updated = current.copyWith(
      status: newStatus,
      xpAwarded: nextXp,
    );

    await ref.read(sproutRepositoryProvider).upsertRequirement(updated);
    final list = [...state];
    list[index] = updated;
    state = list;
    return xpGained;
  }

  Future<void> addRequirement(RequirementItem item) async {
    await ref.read(sproutRepositoryProvider).upsertRequirement(item);
    final list = [...state, item]
      ..sort((a, b) => a.dueDate.compareTo(b.dueDate));
    state = list;
  }

  Future<void> deleteRequirement(String id) async {
    await ref.read(sproutRepositoryProvider).deleteRequirement(id);
    state = state.where((r) => r.id != id).toList();
  }
}

final requirementsProvider =
    NotifierProvider<RequirementsNotifier, List<RequirementItem>>(
  RequirementsNotifier.new,
);

// --- Companies State ---

class CompaniesNotifier extends Notifier<List<CompanyContact>> {
  @override
  List<CompanyContact> build() {
    return ref.watch(sproutRepositoryProvider).loadCompanies();
  }

  Future<void> toggleSaved(String id) async {
    final index = state.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final updated = state[index].copyWith(isSaved: !state[index].isSaved);
    await ref.read(sproutRepositoryProvider).upsertCompany(updated);
    final list = [...state];
    list[index] = updated;
    state = list;
  }

  Future<void> addCompany(CompanyContact company) async {
    await ref.read(sproutRepositoryProvider).upsertCompany(company);
    final list = [...state, company]
      ..sort((a, b) => a.name.compareTo(b.name));
    state = list;
  }
}

final companiesProvider =
    NotifierProvider<CompaniesNotifier, List<CompanyContact>>(
  CompaniesNotifier.new,
);

// --- Navigation Tab Provider ---

class NavIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final navIndexProvider = NotifierProvider<NavIndexNotifier, int>(
  NavIndexNotifier.new,
);

// --- Log Mode (0 = Clock In/Out, 1 = Daily Journal) ---

class LogModeIndexNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void setIndex(int index) => state = index;
}

final logModeIndexProvider = NotifierProvider<LogModeIndexNotifier, int>(
  LogModeIndexNotifier.new,
);

// --- Derived Gamification Providers ---

final totalHoursProvider = Provider<double>((ref) {
  final logs = ref.watch(logsProvider);
  return logs.fold<double>(0.0, (sum, log) => sum + log.hoursLogged);
});

final totalXpProvider = Provider<int>((ref) {
  final logs = ref.watch(logsProvider);
  final reqs = ref.watch(requirementsProvider);
  final profile = ref.watch(profileProvider);
  final logXp = logs.fold<int>(0, (sum, l) => sum + l.xpEarned);
  final reqXp = reqs.fold<int>(0, (sum, r) => sum + r.xpAwarded);
  return logXp + reqXp + profile.bonusXp;
});

/// Spendable Leaf Coins earned from XP (5 XP = 1 Leaf Coin) minus spent coins.
final leafCoinsProvider = Provider<int>((ref) {
  final totalXp = ref.watch(totalXpProvider);
  final spentCoins = ref.watch(profileProvider.select((p) => p.spentCoins));
  final earned = totalXp ~/ AppConstants.xpPerLeafCoin;
  return (earned - spentCoins).clamp(0, 999999);
});

final streakDaysProvider = Provider<int>((ref) {
  final logs = ref.watch(logsProvider);
  final freezes = ref.watch(profileProvider.select((p) => p.streakFreezes));
  if (logs.isEmpty) return 0;

  final loggedDays = logs.map((l) => AppUtils.dateOnly(l.date)).toSet();
  final today = AppUtils.dateOnly(DateTime.now());
  final yesterday = today.subtract(const Duration(days: 1));

  var remainingFreezes = freezes;
  DateTime cursor;
  if (loggedDays.contains(today)) {
    cursor = today;
  } else if (loggedDays.contains(yesterday)) {
    cursor = yesterday;
  } else if (remainingFreezes > 0) {
    // Allow streak freezes to bridge missed recent days before streak breaks.
    DateTime? found;
    for (var gap = 1; gap <= remainingFreezes; gap++) {
      final candidate = yesterday.subtract(Duration(days: gap));
      if (loggedDays.contains(candidate)) {
        found = candidate;
        remainingFreezes -= gap;
        break;
      }
    }
    if (found == null) return 0;
    cursor = found;
  } else {
    return 0;
  }

  int streak = 0;
  while (true) {
    if (loggedDays.contains(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    } else if (remainingFreezes > 0 &&
        loggedDays.contains(cursor.subtract(const Duration(days: 1)))) {
      // Streak Freeze bridges a 1-day gap without breaking the streak.
      remainingFreezes--;
      cursor = cursor.subtract(const Duration(days: 1));
    } else {
      break;
    }
  }
  return streak;
});

final unlockedBadgeIdsProvider = Provider<Set<String>>((ref) {
  final logs = ref.watch(logsProvider);
  final reqs = ref.watch(requirementsProvider);
  final profile = ref.watch(profileProvider);
  final totalHours = ref.watch(totalHoursProvider);
  final streak = ref.watch(streakDaysProvider);

  final unlocked = <String>{};

  if (logs.isNotEmpty) {
    unlocked.add('first_day');
  }
  if (streak >= 7) {
    unlocked.add('week_streak');
  }
  if (totalHours >= 50) {
    unlocked.add('fifty_hours');
  }
  if (profile.requiredHours > 0 &&
      totalHours >= profile.requiredHours * 0.5) {
    unlocked.add('halfway');
  }
  final approvedCount =
      reqs.where((r) => r.status == RequirementStatus.approved).length;
  if (approvedCount >= 4) {
    unlocked.add('paperwork_pro');
  }
  if (profile.requiredHours > 0 && totalHours >= profile.requiredHours) {
    unlocked.add('completed_ojt');
  }

  return unlocked;
});
