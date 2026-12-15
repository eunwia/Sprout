import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sprout/data/providers/sprout_providers.dart';

/// Current state of an active OJT work session.
enum ClockPhase { idle, working, onBreak }

class ClockSessionState {
  const ClockSessionState({
    this.phase = ClockPhase.idle,
    this.elapsed = Duration.zero,
    this.startedAt,
    this.wasRestoredFromStorage = false,
  });

  final ClockPhase phase;
  final Duration elapsed;
  final DateTime? startedAt;

  /// True when an unfinished session was automatically restored from Hive on
  /// app launch, so the UI can prompt the user to resume, save, or discard it.
  final bool wasRestoredFromStorage;

  ClockSessionState copyWith({
    ClockPhase? phase,
    Duration? elapsed,
    DateTime? startedAt,
    bool clearStart = false,
    bool? wasRestoredFromStorage,
  }) {
    return ClockSessionState(
      phase: phase ?? this.phase,
      elapsed: elapsed ?? this.elapsed,
      startedAt: clearStart ? null : (startedAt ?? this.startedAt),
      wasRestoredFromStorage:
          wasRestoredFromStorage ?? this.wasRestoredFromStorage,
    );
  }
}

/// Manages the live Clock In / Break / Clock Out timer across tab switches,
/// backgrounding, and app restarts via Hive persistence.
class ClockSessionNotifier extends Notifier<ClockSessionState> {
  Timer? _timer;
  int _accumulatedSeconds = 0;
  DateTime? _resumedAt;

  @override
  ClockSessionState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });

    final saved = ref.read(sproutRepositoryProvider).loadActiveClockSession();
    if (saved != null) {
      final phaseName = saved['phase'] as String?;
      final startedMs = saved['startedAt'] as int?;
      final accSec = (saved['accumulatedSeconds'] as num?)?.toInt() ?? 0;
      final resumedMs = saved['resumedAt'] as int?;

      if (phaseName == 'working' || phaseName == 'onBreak') {
        final phase = phaseName == 'working'
            ? ClockPhase.working
            : ClockPhase.onBreak;
        _accumulatedSeconds = accSec.clamp(0, 86400 * 7);
        _resumedAt = resumedMs != null
            ? DateTime.fromMillisecondsSinceEpoch(resumedMs)
            : null;
        final startedAt = startedMs != null
            ? DateTime.fromMillisecondsSinceEpoch(startedMs)
            : DateTime.now();

        if (phase == ClockPhase.working) {
          _resumedAt ??= DateTime.now();
          _startTicker();
        }

        return ClockSessionState(
          phase: phase,
          elapsed: _computeElapsed(phase),
          startedAt: startedAt,
          wasRestoredFromStorage: true,
        );
      }
    }

    return const ClockSessionState();
  }

  Duration _computeElapsed(ClockPhase phase) {
    if (phase == ClockPhase.working && _resumedAt != null) {
      final runningSec = DateTime.now().difference(_resumedAt!).inSeconds;
      final totalSec = _accumulatedSeconds + (runningSec > 0 ? runningSec : 0);
      return Duration(seconds: totalSec);
    }
    return Duration(seconds: _accumulatedSeconds);
  }

  void _persist() {
    final repo = ref.read(sproutRepositoryProvider);
    if (state.phase == ClockPhase.idle) {
      repo.clearActiveClockSession();
      return;
    }
    repo.saveActiveClockSession({
      'phase': state.phase == ClockPhase.working ? 'working' : 'onBreak',
      'startedAt': (state.startedAt ?? DateTime.now()).millisecondsSinceEpoch,
      'accumulatedSeconds': _accumulatedSeconds,
      'resumedAt': _resumedAt?.millisecondsSinceEpoch,
    });
  }

  void clockIn() {
    _timer?.cancel();
    final now = DateTime.now();
    _accumulatedSeconds = 0;
    _resumedAt = now;
    state = ClockSessionState(
      phase: ClockPhase.working,
      elapsed: Duration.zero,
      startedAt: now,
      wasRestoredFromStorage: false,
    );
    _persist();
    _startTicker();
  }

  void takeBreak() {
    if (state.phase != ClockPhase.working) return;
    _timer?.cancel();
    final currentElapsed = _computeElapsed(ClockPhase.working);
    _accumulatedSeconds = currentElapsed.inSeconds;
    _resumedAt = null;
    state = state.copyWith(
      phase: ClockPhase.onBreak,
      elapsed: currentElapsed,
      wasRestoredFromStorage: false,
    );
    _persist();
  }

  void resumeWork() {
    if (state.phase != ClockPhase.onBreak) return;
    _resumedAt = DateTime.now();
    state = state.copyWith(
      phase: ClockPhase.working,
      wasRestoredFromStorage: false,
    );
    _persist();
    _startTicker();
  }

  /// Syncs displayed elapsed time immediately with wall-clock time (e.g. when
  /// returning from background).
  void syncElapsed() {
    if (state.phase == ClockPhase.idle) return;
    state = state.copyWith(elapsed: _computeElapsed(state.phase));
  }

  /// Clears the one-shot restored flag once the recovery dialog has been shown.
  void acknowledgeRestored() {
    if (!state.wasRestoredFromStorage) return;
    state = state.copyWith(wasRestoredFromStorage: false);
  }

  /// Adds 30 minutes to the active timer for easy demo testing.
  void addDemoMinutes(int minutes) {
    if (state.phase == ClockPhase.idle) return;
    _accumulatedSeconds += minutes * 60;
    state = state.copyWith(elapsed: _computeElapsed(state.phase));
    _persist();
  }

  ClockSessionState clockOut() {
    _timer?.cancel();
    final finished = state.copyWith(elapsed: _computeElapsed(state.phase));
    _accumulatedSeconds = 0;
    _resumedAt = null;
    state = const ClockSessionState();
    ref.read(sproutRepositoryProvider).clearActiveClockSession();
    return finished;
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (state.phase != ClockPhase.working) return;
      state = state.copyWith(elapsed: _computeElapsed(ClockPhase.working));
    });
  }
}

final clockSessionProvider =
    NotifierProvider<ClockSessionNotifier, ClockSessionState>(
  ClockSessionNotifier.new,
);
