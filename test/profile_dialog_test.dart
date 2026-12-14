import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/models/company_contact.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/models/requirement_item.dart';
import 'package:sprout/data/models/student_profile.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/data/repositories/sprout_repository.dart';
import 'package:sprout/features/profile/profile_screen.dart';

class _FakeSproutRepository extends SproutRepository {
  StudentProfile _profile = StudentProfile(
    name: 'Maya Santos',
    school: 'State University',
    company: 'BrightLeaf',
    requiredHours: 300,
    startDate: DateTime(2026, 1, 1),
  );

  @override
  StudentProfile loadProfile() => _profile;

  @override
  Future<void> saveProfile(StudentProfile profile) async {
    _profile = profile;
  }

  @override
  List<OjtLog> loadLogs() => const [];

  @override
  List<RequirementItem> loadRequirements() => const [];

  @override
  List<CompanyContact> loadCompanies() => const [];
}

void main() {
  testWidgets('Editing profile and saving does not throw framework assertion',
      (tester) async {
    final repo = _FakeSproutRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sproutRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const ProfileScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Profile'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'Juan Dela Cruz');
    await tester.tap(find.text('SAVE CHANGES'));
    await tester.pumpAndSettle();

    expect(find.text('Juan Dela Cruz'), findsOneWidget);
  });
}
