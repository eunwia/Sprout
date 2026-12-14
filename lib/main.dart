import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/data/repositories/sprout_repository.dart';
import 'package:sprout/features/onboarding/onboarding_screen.dart';
import 'package:sprout/features/onboarding/splash_screen.dart';
import 'package:sprout/shared/sprout_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = SproutRepository();
  await repository.init();

  runApp(
    ProviderScope(
      overrides: [
        sproutRepositoryProvider.overrideWithValue(repository),
      ],
      child: const SproutApp(),
    ),
  );
}

/// Root widget for Sprout, managing theme mode and initial splash/onboarding
/// routing.
class SproutApp extends ConsumerStatefulWidget {
  const SproutApp({super.key});

  @override
  ConsumerState<SproutApp> createState() => _SproutAppState();
}

enum _AppStage { splash, onboarding, home }

class _SproutAppState extends ConsumerState<SproutApp> {
  _AppStage _stage = _AppStage.splash;

  @override
  Widget build(BuildContext context) {
    final darkMode = ref.watch(profileProvider.select((p) => p.darkMode));
    final accentId =
        ref.watch(profileProvider.select((p) => p.equippedAccentId));
    final hasCompletedOnboarding =
        ref.watch(profileProvider.select((p) => p.hasCompletedOnboarding));

    final effectiveStage = _stage == _AppStage.splash
        ? _AppStage.splash
        : (hasCompletedOnboarding ? _AppStage.home : _AppStage.onboarding);

    return MaterialApp(
      title: 'Sprout — OJT Companion',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightThemeFor(accentId),
      darkTheme: AppTheme.darkThemeFor(accentId),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      themeAnimationDuration: Duration.zero,
      home: switch (effectiveStage) {
        _AppStage.splash => SplashScreen(
            onComplete: (completed) {
              setState(() {
                _stage = completed ? _AppStage.home : _AppStage.onboarding;
              });
            },
          ),
        _AppStage.onboarding => OnboardingScreen(
            onFinished: () => setState(() => _stage = _AppStage.home),
          ),
        _AppStage.home => const SproutShell(),
      },
    );
  }
}
