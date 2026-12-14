import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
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
}
