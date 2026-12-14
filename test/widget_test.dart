import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/features/path/background/path_background.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/streak_chip.dart';
import 'package:sprout/shared/xp_chip.dart';

void main() {
  test('AppUtils formats timer, hours, and ranks accurately', () {
    expect(
      AppUtils.formatTimer(const Duration(hours: 2, minutes: 5, seconds: 9)),
      '02:05:09',
    );
    expect(AppUtils.formatHours(40.0), '40h');
    expect(AppUtils.formatHours(42.5), '42.5h');

    expect(AppUtils.rankForXp(0).name, 'Seedling');
    expect(AppUtils.rankForXp(350).name, 'Sprout');
    expect(AppUtils.rankForXp(950).name, 'Sapling');
    expect(AppUtils.rankForXp(2000).name, 'Tree');
  });

  testWidgets('ChunkyButton, XpChip, and StreakChip render and respond to taps',
      (tester) async {
    var tapped = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              const StreakChip(days: 5),
              const XpChip(xp: 420),
              ChunkyButton(
                label: 'CLOCK IN',
                onPressed: () => tapped = true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('5'), findsOneWidget);
    expect(find.text('420 XP'), findsOneWidget);
    expect(find.text('CLOCK IN'), findsOneWidget);

    await tester.tap(find.text('CLOCK IN'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('PathBackground paints cleanly in light, dark, and reduced motion',
      (tester) async {
    final scrollController = ScrollController();
    addTearDown(scrollController.dispose);

    // Light theme with animations enabled
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: SingleChildScrollView(
            controller: scrollController,
            child: SizedBox(
              width: 390,
              height: 1600,
              child: PathBackground(
                scrollController: scrollController,
                totalWeeks: 12,
                completedWeeks: 4,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.byType(PathBackground), findsOneWidget);

    // Scroll down to exercise parallax & zone culling
    scrollController.jumpTo(500);
    await tester.pump(const Duration(milliseconds: 200));

    // Dark theme with reduced motion enabled
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: SizedBox(
              width: 390,
              height: 1600,
              child: PathBackground(
                scrollController: scrollController,
                totalWeeks: 12,
                completedWeeks: 12,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PathBackground), findsOneWidget);
  });
}
