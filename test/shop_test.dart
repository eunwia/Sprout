import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/shop_catalog.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/models/student_profile.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/data/repositories/sprout_repository.dart';
import 'package:sprout/features/shop/shop_screen.dart';

class _ShopTestRepository extends SproutRepository {
  _ShopTestRepository({required this.logs, required this.profile});

  StudentProfile profile;
  final List<OjtLog> logs;

  @override
  StudentProfile loadProfile() => profile;

  @override
  Future<void> saveProfile(StudentProfile updated) async {
    profile = updated;
  }

  @override
  List<OjtLog> loadLogs() => logs;

  @override
  List<RequirementItem> loadRequirements() => const [];

  @override
  List<CompanyContact> loadCompanies() => const [];
}

void main() {
  test('Leaf Coins purchase preserves XP and Streak Freeze bridges 1 missed day',
      () async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final repo = _ShopTestRepository(
      profile: StudentProfile(
        name: 'Maya',
        school: 'SUT',
        company: 'BrightLeaf',
        requiredHours: 300,
        startDate: today.subtract(const Duration(days: 10)),
        bonusXp: 1000, // 200 Leaf Coins
      ),
      logs: [
        // Logged today and 2 days ago (1-day gap yesterday!)
        OjtLog(
          id: '1',
          date: today,
          hoursLogged: 8,
          tasksDone: 'Today work',
          whatILearned: 'Flutter',
          challenges: '',
          xpEarned: 200,
        ),
        OjtLog(
          id: '2',
          date: today.subtract(const Duration(days: 2)),
          hoursLogged: 8,
          tasksDone: 'Earlier work',
          whatILearned: 'Dart',
          challenges: '',
          xpEarned: 200,
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [sproutRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);

    // Total XP = 1400 -> 280 Leaf Coins
    expect(container.read(totalXpProvider), 1400);
    expect(container.read(leafCoinsProvider), 280);
    // Without freeze, gap breaks streak -> 1 day
    expect(container.read(streakDaysProvider), 1);

    // Buy Streak Freeze (100 coins)
    final freezeItem = ShopCatalog.byCategory(ShopCategory.powerUp).first;
    final ok = await container
        .read(profileProvider.notifier)
        .purchaseShopItem(freezeItem, container.read(leafCoinsProvider));
    expect(ok, isTrue);

    // XP unchanged, coins decreased by 100, streak bridged to 2 days!
    expect(container.read(totalXpProvider), 1400);
    expect(container.read(leafCoinsProvider), 180);
    expect(container.read(streakDaysProvider), 2);
  });

  testWidgets('ShopScreen renders categories and allows unlocking an item',
      (tester) async {
    final repo = _ShopTestRepository(
      profile: StudentProfile(
        name: 'Maya',
        school: 'SUT',
        company: 'BrightLeaf',
        requiredHours: 300,
        startDate: DateTime(2026, 1, 1),
        bonusXp: 1500, // 300 Leaf Coins
      ),
      logs: const [],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [sproutRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ShopScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('300 Leaf Coins'), findsOneWidget);
    expect(find.text('Streak Freeze'), findsOneWidget);

    // Buy Streak Freeze
    await tester.tap(find.text('100 COINS').first);
    await tester.pumpAndSettle();

    expect(find.text('200 Leaf Coins'), findsOneWidget);
    expect(find.text('Owned: 1/3'), findsOneWidget);

    // Filter to Accents and unlock Ocean Sky
    await tester.tap(find.text('Accents'));
    await tester.pumpAndSettle();
    expect(find.text('Ocean Sky'), findsOneWidget);
    await tester.tap(find.text('120 COINS').first);
    await tester.pumpAndSettle();

    expect(find.text('80 Leaf Coins'), findsOneWidget);
  });
}
