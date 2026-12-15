import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sprout/core/constants.dart';
import 'package:sprout/core/theme.dart';
import 'package:sprout/core/utils.dart';
import 'package:sprout/data/models/ojt_log.dart';
import 'package:sprout/data/providers/sprout_providers.dart';
import 'package:sprout/features/clock/clock_provider.dart';
import 'package:sprout/features/journal/log_screen.dart';
import 'package:sprout/features/milestones/milestone_modal.dart';
import 'package:sprout/features/onboarding/inty_tour_overlay.dart';
import 'package:sprout/features/path/path_screen.dart';
import 'package:sprout/features/profile/help_tips_screen.dart';
import 'package:sprout/features/profile/profile_screen.dart';
import 'package:sprout/features/requirements/requirements_screen.dart';
import 'package:sprout/shared/confirm_dialog.dart';
import 'package:uuid/uuid.dart';

/// Main 4-tab bottom navigation shell: Path, Log, Requirements, Profile.
class SproutShell extends ConsumerStatefulWidget {
  const SproutShell({super.key});

  @override
  ConsumerState<SproutShell> createState() => _SproutShellState();
}

class _SproutShellState extends ConsumerState<SproutShell>
    with WidgetsBindingObserver {
  bool _isClockDialogOpen = false;
  bool _wasPausedWithActiveClock = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final session = ref.read(clockSessionProvider);
      if (session.wasRestoredFromStorage && session.phase != ClockPhase.idle) {
        ref.read(clockSessionProvider.notifier).acknowledgeRestored();
        _showRecoveryPrompt();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final session = ref.read(clockSessionProvider);
    if (state == AppLifecycleState.paused) {
      _wasPausedWithActiveClock = session.phase != ClockPhase.idle;
    } else if (state == AppLifecycleState.resumed) {
      if (session.phase != ClockPhase.idle) {
        ref.read(clockSessionProvider.notifier).syncElapsed();
        if (_wasPausedWithActiveClock) {
          _wasPausedWithActiveClock = false;
          _showRecoveryPrompt();
        }
      } else {
        _wasPausedWithActiveClock = false;
      }
    }
  }

  Future<({double hours, int xp})> _saveActiveClockSession() async {
    final finished = ref.read(clockSessionProvider.notifier).clockOut();
    final rawHours = finished.elapsed.inSeconds / 3600.0;
    final loggedHours =
        rawHours < 0.1 ? 0.5 : double.parse(rawHours.toStringAsFixed(2));
    final xpEarned = (loggedHours * AppConstants.xpPerHourLogged)
        .round()
        .clamp(AppConstants.xpMinimumClockOut, 500);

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
    return (hours: loggedHours, xp: xpEarned);
  }

  Future<void> _showRecoveryPrompt() async {
    if (_isClockDialogOpen || !mounted) return;
    _isClockDialogOpen = true;

    try {
      ref.read(clockSessionProvider.notifier).syncElapsed();
      final session = ref.read(clockSessionProvider);
      if (session.phase == ClockPhase.idle) return;

      final rawHours = session.elapsed.inSeconds / 3600.0;
      final loggedHours =
          rawHours < 0.1 ? 0.5 : double.parse(rawHours.toStringAsFixed(2));
      final xpEarned = (loggedHours * AppConstants.xpPerHourLogged)
          .round()
          .clamp(AppConstants.xpMinimumClockOut, 500);

      final action = await showClockRecoveryDialog(
        context: context,
        formattedElapsed: AppUtils.formatTimer(session.elapsed),
        formattedHours: AppUtils.formatHours(loggedHours),
        xpEarned: xpEarned,
        isOnBreak: session.phase == ClockPhase.onBreak,
      );

      if (!mounted) return;

      switch (action) {
        case ClockRecoveryAction.resume:
          break;
        case ClockRecoveryAction.saveSession:
          final saved = await _saveActiveClockSession();
          if (!mounted) return;
          await showMilestoneModal(
            context,
            title: 'Shift Complete!',
            subtitle:
                'Great work today! You logged ${AppUtils.formatHours(saved.hours)} and kept your OJT momentum going.',
            xpGained: saved.xp,
            badgeLabel: 'Session Logged',
          );
        case ClockRecoveryAction.discard:
          ref.read(clockSessionProvider.notifier).clockOut();
      }
    } finally {
      _isClockDialogOpen = false;
    }
  }

  Future<void> _handleExitWithActiveClock() async {
    if (_isClockDialogOpen || !mounted) return;
    _isClockDialogOpen = true;

    try {
      ref.read(clockSessionProvider.notifier).syncElapsed();
      final session = ref.read(clockSessionProvider);
      final rawHours = session.elapsed.inSeconds / 3600.0;
      final loggedHours =
          rawHours < 0.1 ? 0.5 : double.parse(rawHours.toStringAsFixed(2));
      final xpEarned = (loggedHours * AppConstants.xpPerHourLogged)
          .round()
          .clamp(AppConstants.xpMinimumClockOut, 500);

      final action = await showClockExitDialog(
        context: context,
        formattedElapsed: AppUtils.formatTimer(session.elapsed),
        formattedHours: AppUtils.formatHours(loggedHours),
        xpEarned: xpEarned,
        isOnBreak: session.phase == ClockPhase.onBreak,
      );

      if (!mounted) return;

      switch (action) {
        case ClockExitAction.saveAndExit:
          await _saveActiveClockSession();
          await SystemNavigator.pop();
        case ClockExitAction.discardAndExit:
          ref.read(clockSessionProvider.notifier).clockOut();
          await SystemNavigator.pop();
        case ClockExitAction.cancel:
          break;
      }
    } finally {
      _isClockDialogOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = ref.watch(navIndexProvider);
    final showTour =
        !ref.watch(profileProvider.select((p) => p.hasCompletedTour));
    final isClockActive = ref.watch(
      clockSessionProvider.select((s) => s.phase != ClockPhase.idle),
    );

    final pages = <Widget>[
      PathScreen(
        onOpenHelpTips: () {
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => const HelpTipsScreen(),
            ),
          );
        },
      ),
      const LogScreen(),
      const RequirementsScreen(),
      const ProfileScreen(),
    ];

    return PopScope(
      canPop: !isClockActive,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleExitWithActiveClock();
      },
      child: Stack(
        children: [
          Scaffold(
            body: IndexedStack(
              index: currentIndex,
              children: [
                for (var i = 0; i < pages.length; i++)
                  TickerMode(
                    enabled: currentIndex == i,
                    child: pages[i],
                  ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: context.cardSurface,
                border: Border(
                  top: BorderSide(color: context.cardBorder, width: 2),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                  child: Row(
                    children: [
                      _NavItem(
                        icon: Icons.route_rounded,
                        label: 'Path',
                        selected: currentIndex == 0,
                        onTap: () => _selectTab(0),
                      ),
                      _NavItem(
                        icon: Icons.timer_rounded,
                        label: 'Log',
                        selected: currentIndex == 1,
                        onTap: () => _selectTab(1),
                      ),
                      _NavItem(
                        icon: Icons.assignment_turned_in_rounded,
                        label: 'Requirements',
                        selected: currentIndex == 2,
                        onTap: () => _selectTab(2),
                      ),
                      _NavItem(
                        icon: Icons.badge_rounded,
                        label: 'Profile',
                        selected: currentIndex == 3,
                        onTap: () => _selectTab(3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (showTour) const IntyTourOverlay(),
        ],
      ),
    );
  }

  void _selectTab(int index) {
    HapticFeedback.selectionClick();
    ref.read(navIndexProvider.notifier).setIndex(index);
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: selected
                ? (context.isDark
                    ? context.accent.withValues(alpha: 0.2)
                    : context.accentSoft)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: selected
                ? Border.all(color: context.accent, width: 2)
                : Border.all(color: Colors.transparent, width: 2),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 24,
                color: selected ? context.accent : context.mutedText,
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: selected
                      ? (context.isDark
                          ? context.accentLight
                          : context.accentShadow)
                      : context.mutedText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
