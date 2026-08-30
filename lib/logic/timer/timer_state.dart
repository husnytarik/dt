import 'package:equatable/equatable.dart';

import '../../data/models/session_record.dart';

enum SessionStatus { running, completed, failed }

/// Pure timing snapshot for a single focus session. Knows nothing about XP or
/// persistence — it only measures time and reports how the session ended.
class TimerState extends Equatable {
  const TimerState({
    required this.mode,
    required this.totalSeconds,
    required this.elapsedSeconds,
    required this.status,
  });

  factory TimerState.initial(SessionMode mode, int totalSeconds) => TimerState(
        mode: mode,
        totalSeconds: totalSeconds,
        elapsedSeconds: 0,
        status: SessionStatus.running,
      );

  final SessionMode mode;

  /// Planned length. `0` for [SessionMode.free] (count-up).
  final int totalSeconds;
  final int elapsedSeconds;
  final SessionStatus status;

  bool get isFree => mode == SessionMode.free;

  int get remainingSeconds => isFree
      ? elapsedSeconds
      : (totalSeconds - elapsedSeconds).clamp(0, totalSeconds);

  /// Seconds to show on the dial (counts up in free mode, down otherwise).
  int get displaySeconds => isFree ? elapsedSeconds : remainingSeconds;

  /// Ring fill 0..1 (empties as a fixed session runs out; full in free mode).
  double get progress =>
      isFree || totalSeconds == 0 ? 1 : remainingSeconds / totalSeconds;

  int get elapsedMinutes => elapsedSeconds ~/ 60;

  TimerState copyWith({int? elapsedSeconds, SessionStatus? status}) => TimerState(
        mode: mode,
        totalSeconds: totalSeconds,
        elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
        status: status ?? this.status,
      );

  @override
  List<Object?> get props => [mode, totalSeconds, elapsedSeconds, status];
}
