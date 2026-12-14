import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Current state of an active OJT work session.
enum ClockPhase { idle, working, onBreak }

class ClockSessionState {
  const ClockSessionState({
    this.phase = ClockPhase.idle,
    this.elapsed = Duration.zero,
    this.startedAt,
  });

  final ClockPhase phase;
  final Duration elapsed;
  final DateTime? startedAt;

  ClockSessionState copyWith({
    ClockPhase? phase,
    Duration? elapsed,
    DateTime? startedAt,
    bool clearStart = false,
  }) {
    return ClockSessionState(
      phase: phase ?? this.phase,
      elapsed: elapsed ?? this.elapsed,
      startedAt: clearStart ? null : (startedAt ?? this.startedAt),
    );
  }
}

/// Manages the live Clock In / Break / Clock Out timer across tab switches.
class ClockSessionNotifier extends Notifier<ClockSessionState> {
  Timer? _timer;

  @override
  ClockSessionState build() {
    ref.onDispose(() {
      _timer?.cancel();
    });
    return const ClockSessionState();
  }

  void clockIn() {
    _timer?.cancel();
    state = ClockSessionState(
      phase: ClockPhase.working,
      elapsed: Duration.zero,
      startedAt: DateTime.now(),
    );
    _startTicker();
  }

  void takeBreak() {
    if (state.phase != ClockPhase.working) return;
    _timer?.cancel();
    state = state.copyWith(phase: ClockPhase.onBreak);
  }

  void resumeWork() {
    if (state.phase != ClockPhase.onBreak) return;
    state = state.copyWith(phase: ClockPhase.working);
    _startTicker();
  }

  /// Adds 30 minutes to the active timer for easy demo testing.
  void addDemoMinutes(int minutes) {
    if (state.phase == ClockPhase.idle) return;
    state = state.copyWith(
      elapsed: state.elapsed + Duration(minutes: minutes),
    );
  }

  ClockSessionState clockOut() {
    _timer?.cancel();
    final finished = state;
    state = const ClockSessionState();
    return finished;
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(
        elapsed: state.elapsed + const Duration(seconds: 1),
      );
    });
  }
}

final clockSessionProvider =
    NotifierProvider<ClockSessionNotifier, ClockSessionState>(
  ClockSessionNotifier.new,
);
