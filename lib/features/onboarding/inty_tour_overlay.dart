import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/shared/chunky_button.dart';

class _TourStep {
  const _TourStep({
    required this.tabIndex,
    this.logModeIndex,
    required this.badgeLabel,
    required this.title,
    required this.description,
    required this.mascotAsset,
    required this.icon,
  });

  final int tabIndex;
  final int? logModeIndex;
  final String badgeLabel;
  final String title;
  final String description;
  final String mascotAsset;
  final IconData icon;
}

/// Interactive post-onboarding Inty wizard that switches tabs live behind a
/// dimmed backdrop to introduce every core feature of Sprout.
class IntyTourOverlay extends ConsumerStatefulWidget {
  const IntyTourOverlay({super.key});

  @override
  ConsumerState<IntyTourOverlay> createState() => _IntyTourOverlayState();
}

class _IntyTourOverlayState extends ConsumerState<IntyTourOverlay> {
  static const List<_TourStep> _steps = [
    _TourStep(
      tabIndex: 0,
      badgeLabel: 'PATH TAB',
      title: 'Your OJT Journey Path',
      description:
          'Track your total hours, rank, and weekly milestones here! Every 40 hours logged completes a week node — tap any unlocked node to view your logs.',
      mascotAsset: AppAssets.intyWorkstation,
      icon: Icons.route_rounded,
    ),
    _TourStep(
      tabIndex: 1,
      logModeIndex: 0,
      badgeLabel: 'LOG TAB • TIMER',
      title: 'Live Clock In / Out Timer',
      description:
          'Starting your shift? Tap Clock In to track your hours live. When you Clock Out, your session is saved and you earn +25 XP per hour!',
      mascotAsset: AppAssets.intyClockIn,
      icon: Icons.timer_rounded,
    ),
    _TourStep(
      tabIndex: 1,
      logModeIndex: 1,
      badgeLabel: 'LOG TAB • JOURNAL',
      title: 'Daily OJT Journal',
      description:
          'Prefer logging manually or writing daily reflections? Record tasks done, what you learned, and challenges here for +30 bonus XP per entry!',
      mascotAsset: AppAssets.intyTakingNotes,
      icon: Icons.edit_note_rounded,
    ),
    _TourStep(
      tabIndex: 2,
      badgeLabel: 'REQUIREMENTS TAB',
      title: 'OJT Paperwork Checklist',
      description:
          'Keep track of your MOA, DTR, and evaluations. Tap any document to move it from Todo → Submitted → Approved and earn extra XP!',
      mascotAsset: AppAssets.intyPaperworks,
      icon: Icons.assignment_turned_in_rounded,
    ),
    _TourStep(
      tabIndex: 3,
      badgeLabel: 'PROFILE TAB',
      title: 'Student ID & Badges',
      description:
          'Check your Sprout Student ID, unlock OJT badges, browse companies, switch Dark Theme, or edit your profile anytime.',
      mascotAsset: AppAssets.intyId,
      icon: Icons.badge_rounded,
    ),
    _TourStep(
      tabIndex: 3,
      badgeLabel: 'SPROUT SHOP',
      title: 'Earn & Spend Leaf Coins!',
      description:
          'Every 5 XP earns 1 Leaf Coin without ever lowering your Level or Rank! Open Sprout Shop (or tap your XP chip) for Streak Freezes, App Themes, ID Lanyards, and Mascot Poses.',
      mascotAsset: AppAssets.intyMilestoneAchieved,
      icon: Icons.storefront_rounded,
    ),
  ];

  int _stepIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _syncTabForStep(0);
    });
  }

  void _syncTabForStep(int index) {
    final step = _steps[index];
    ref.read(navIndexProvider.notifier).setIndex(step.tabIndex);
    if (step.logModeIndex != null) {
      ref.read(logModeIndexProvider.notifier).setIndex(step.logModeIndex!);
    }
  }

  void _goToStep(int index) {
    HapticFeedback.selectionClick();
    setState(() => _stepIndex = index);
    _syncTabForStep(index);
  }

  Future<void> _finishTour() async {
    HapticFeedback.mediumImpact();
    ref.read(navIndexProvider.notifier).setIndex(0);
    ref.read(logModeIndexProvider.notifier).setIndex(0);
    await ref.read(profileProvider.notifier).completeTour();
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_stepIndex];
    final isFirst = _stepIndex == 0;
    final isLast = _stepIndex == _steps.length - 1;

    return Positioned.fill(
      child: Material(
        color: Colors.black.withValues(alpha: 0.48),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 86),
            child: Column(
              children: [
                // Top Skip pill
                Align(
                  alignment: Alignment.topRight,
                  child: GestureDetector(
                    onTap: _finishTour,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: context.cardSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: context.cardBorder,
                          width: 2,
                        ),
                      ),
                      child: Text(
                        'Skip Tour',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: context.mutedText,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // Inty Wizard Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: context.cardSurface,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: context.accent, width: 2.5),
                    boxShadow: [
                      BoxShadow(
                        color: context.accentShadow,
                        offset: const Offset(0, 5),
                        blurRadius: 0,
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Badge row + step counter
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: context.isDark
                                  ? context.accent.withValues(alpha: 0.22)
                                  : context.accentSoft,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: context.accent,
                                width: 1.5,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  step.icon,
                                  size: 14,
                                  color: context.accent,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  step.badgeLabel,
                                  style: TextStyle(
                                    color: context.isDark
                                        ? context.accentLight
                                        : context.accentShadow,
                                    fontWeight: FontWeight.w900,
                                    fontSize: 11,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${_stepIndex + 1} / ${_steps.length}',
                            style:
                                Theme.of(context).textTheme.bodySmall?.copyWith(
                                      fontWeight: FontWeight.w900,
                                    ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 14),

                      // Mascot + explanation
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 220),
                            child: Container(
                              key: ValueKey(step.mascotAsset),
                              width: 78,
                              height: 78,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: context.isDark
                                    ? context.accent.withValues(alpha: 0.16)
                                    : context.accentSoft,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: context.accent,
                                  width: 2,
                                ),
                              ),
                              child: Image.asset(
                                step.mascotAsset,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  step.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleLarge
                                      ?.copyWith(fontSize: 18),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  step.description,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: context.mutedText,
                                        height: 1.38,
                                        fontSize: 13.5,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Step dots
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_steps.length, (i) {
                          final active = i == _stepIndex;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3.5),
                            width: active ? 22 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: active
                                  ? context.accent
                                  : context.cardBorder,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          );
                        }),
                      ),

                      const SizedBox(height: 14),

                      // Navigation buttons
                      Row(
                        children: [
                          if (!isFirst) ...[
                            Expanded(
                              flex: 2,
                              child: ChunkyButton(
                                label: 'BACK',
                                variant: ChunkyButtonVariant.outline,
                                height: 46,
                                fontSize: 14,
                                onPressed: () => _goToStep(_stepIndex - 1),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Expanded(
                            flex: 3,
                            child: ChunkyButton(
                              label: isLast ? 'LET\'S GROW!' : 'NEXT',
                              icon: isLast
                                  ? Icons.rocket_launch_rounded
                                  : Icons.arrow_forward_rounded,
                              height: 46,
                              fontSize: 14,
                              onPressed: isLast
                                  ? _finishTour
                                  : () => _goToStep(_stepIndex + 1),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(duration: 240.ms)
                    .slideY(begin: 0.08, end: 0, duration: 260.ms),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
