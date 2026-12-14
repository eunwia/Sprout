import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/app_assets.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/clock/clock_provider.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/shared/chunky_button.dart';
import 'package:sprout/shared/chunky_card.dart';
import 'package:sprout/shared/confirm_dialog.dart';
import 'package:sprout/shared/mascot_bubble.dart';
import 'package:uuid/uuid.dart';

/// Clock In / Out live timer experience with Inty switching poses between
/// [AppAssets.intyClockIn], [AppAssets.intyWorking], and
/// [AppAssets.intyCoffeeBreak].
class ClockSection extends ConsumerWidget {
  const ClockSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(clockSessionProvider);
    final profile = ref.watch(profileProvider);
    final totalHours = ref.watch(totalHoursProvider);

    final (mascotAsset, bubbleTitle, bubbleMessage) = switch (session.phase) {
      ClockPhase.idle => (
          AppAssets.intyClockIn,
          'Ready to start your shift?',
          'Tap CLOCK IN below to begin tracking your hours at ${profile.company}.',
        ),
      ClockPhase.working => (
          AppAssets.intyWorking,
          'In the zone!',
          'You\'re doing awesome! Remember to hydrate and take a short break when you need one.',
        ),
      ClockPhase.onBreak => (
          AppAssets.intyCoffeeBreak,
          'Coffee break time!',
          'Timer is paused. Stretch your shoulders and resume whenever you\'re ready.',
        ),
    };

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      child: Column(
        children: [
          MascotBubble(
            assetPath: mascotAsset,
            title: bubbleTitle,
            message: bubbleMessage,
          ),
          const SizedBox(height: 16),

          // Main chunky timer card
          ChunkyCard(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            borderColor: switch (session.phase) {
              ClockPhase.idle => context.cardBorder,
              ClockPhase.working => AppColors.primary,
              ClockPhase.onBreak => AppColors.amber,
            },
            child: Column(
              children: [
                _StatusPill(phase: session.phase),
                const SizedBox(height: 16),
                Image.asset(
                  mascotAsset,
                  width: 150,
                  height: 150,
                  fit: BoxFit.contain,
                )
                    .animate(key: ValueKey(session.phase))
                    .scale(
                      begin: const Offset(0.85, 0.85),
                      end: const Offset(1, 1),
                      duration: 420.ms,
                      curve: Curves.elasticOut,
                    )
                    .fadeIn(duration: 240.ms),
                const SizedBox(height: 14),
                Text(
                  AppUtils.formatTimer(session.elapsed),
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontSize: 44,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.5,
                        color: switch (session.phase) {
                          ClockPhase.idle => context.mutedText,
                          ClockPhase.working => AppColors.primary,
                          ClockPhase.onBreak => AppColors.amberShadow,
                        },
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  session.startedAt != null
                      ? 'Started at ${TimeOfDay.fromDateTime(session.startedAt!).format(context)}'
                      : 'Total logged so far: ${AppUtils.formatHours(totalHours)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 22),

                // Controls
                if (session.phase == ClockPhase.idle)
                  ChunkyButton(
                    label: 'CLOCK IN',
                    icon: Icons.play_arrow_rounded,
                    height: 58,
                    fontSize: 18,
                    onPressed: () {
                      ref.read(clockSessionProvider.notifier).clockIn();
                    },
                  )
                else ...[
                  Row(
                    children: [
                      Expanded(
                        child: ChunkyButton(
                          label: session.phase == ClockPhase.working
                              ? 'TAKE A BREAK'
                              : 'RESUME WORK',
                          icon: session.phase == ClockPhase.working
                              ? Icons.coffee_rounded
                              : Icons.play_arrow_rounded,
                          variant: session.phase == ClockPhase.working
                              ? ChunkyButtonVariant.amber
                              : ChunkyButtonVariant.primary,
                          onPressed: () {
                            final notifier =
                                ref.read(clockSessionProvider.notifier);
                            if (session.phase == ClockPhase.working) {
                              notifier.takeBreak();
                            } else {
                              notifier.resumeWork();
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ChunkyButton(
                    label: 'CLOCK OUT & SAVE',
                    icon: Icons.stop_circle_rounded,
                    variant: ChunkyButtonVariant.danger,
                    onPressed: () => _handleClockOut(context, ref),
                  ),
                  const SizedBox(height: 10),
                  // Helpful quick button so reviewers/students can test longer sessions
                  TextButton.icon(
                    onPressed: () {
                      ref
                          .read(clockSessionProvider.notifier)
                          .addDemoMinutes(60);
                    },
                    icon: const Icon(Icons.fast_forward_rounded, size: 18),
                    label: const Text('+1h Demo Fast-Forward'),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Today's quick stats card
          ChunkyCard(
            child: Row(
              children: [
                Expanded(
                  child: _MiniStat(
                    label: 'RATE',
                    value: '+${AppConstants.xpPerHourLogged} XP/hr',
                    color: AppColors.amberShadow,
                  ),
                ),
                Container(width: 2, height: 34, color: context.cardBorder),
                Expanded(
                  child: _MiniStat(
                    label: 'LOGGED',
                    value: AppUtils.formatHours(totalHours),
                    color: AppColors.primary,
                  ),
                ),
                Container(width: 2, height: 34, color: context.cardBorder),
                Expanded(
                  child: _MiniStat(
                    label: 'GOAL',
                    value: '${profile.requiredHours.toInt()}h',
                    color: AppColors.sky,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleClockOut(BuildContext context, WidgetRef ref) async {
    final session = ref.read(clockSessionProvider);
    final rawHours = session.elapsed.inSeconds / 3600.0;
    // Ensure even a short demo session logs at least 0.5h cleanly.
    final loggedHours =
        rawHours < 0.1 ? 0.5 : double.parse(rawHours.toStringAsFixed(2));
    final xpEarned = (loggedHours * AppConstants.xpPerHourLogged)
        .round()
        .clamp(AppConstants.xpMinimumClockOut, 500);

    final confirmed = await showSproutConfirmDialog(
      context: context,
      title: 'Clock out now?',
      message:
          'You\'ll log ${AppUtils.formatHours(loggedHours)} and earn +$xpEarned XP toward your OJT goal!',
      confirmLabel: 'CLOCK OUT',
      cancelLabel: 'KEEP WORKING',
      confirmVariant: ChunkyButtonVariant.primary,
    );

    if (!confirmed || !context.mounted) return;

    final finished = ref.read(clockSessionProvider.notifier).clockOut();
    final now = DateTime.now();
    final log = OjtLog(
      id: const Uuid().v4(),
      date: AppUtils.dateOnly(now),
      hoursLogged: loggedHours,
      tasksDone:
          'Completed a ${AppUtils.formatHours(loggedHours)} timed OJT work session.',
      whatILearned: '',
      challenges: '',
      xpEarned: xpEarned,
      clockInTime: finished.startedAt ?? now,
      clockOutTime: now,
      isJournalEntry: false,
    );

    await ref.read(logsProvider.notifier).addLog(log);

    if (!context.mounted) return;
    await showMilestoneModal(
      context,
      title: 'Shift Complete!',
      subtitle:
          'Great work today! You logged ${AppUtils.formatHours(loggedHours)} and kept your OJT momentum going.',
      xpGained: xpEarned,
      badgeLabel: 'Session Logged',
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.phase});

  final ClockPhase phase;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (phase) {
      ClockPhase.idle => ('READY TO CLOCK IN', context.mutedText),
      ClockPhase.working => ('ACTIVE WORK SESSION', AppColors.primary),
      ClockPhase.onBreak => ('ON COFFEE BREAK', AppColors.amberShadow),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color, width: 2),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w900,
          fontSize: 12,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w900,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
