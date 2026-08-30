import 'package:equatable/equatable.dart';

/// A fixed-length mission (ALPHA/BETA/OMEGA) or an open-ended FREE session.
enum SessionMode { fixed, free }

enum SessionOutcome { completed, failed }

/// One entry in the local session history.
class SessionRecord extends Equatable {
  const SessionRecord({
    required this.startedAt,
    required this.minutes,
    required this.mode,
    required this.outcome,
    required this.xp,
  });

  final DateTime startedAt;

  /// Whole minutes the session ran for (planned length for [SessionOutcome.completed]
  /// fixed sessions, elapsed minutes otherwise).
  final int minutes;
  final SessionMode mode;
  final SessionOutcome outcome;

  /// XP granted for this session (0 for failures and sub-threshold free sessions).
  final int xp;

  Map<String, dynamic> toMap() => {
        'startedAt': startedAt.millisecondsSinceEpoch,
        'minutes': minutes,
        'mode': mode.name,
        'outcome': outcome.name,
        'xp': xp,
      };

  static SessionRecord fromMap(Map<dynamic, dynamic> map) => SessionRecord(
        startedAt: DateTime.fromMillisecondsSinceEpoch(
          (map['startedAt'] as num?)?.toInt() ?? 0,
        ),
        minutes: (map['minutes'] as num?)?.toInt() ?? 0,
        mode: SessionMode.values.byName(map['mode'] as String? ?? 'fixed'),
        outcome:
            SessionOutcome.values.byName(map['outcome'] as String? ?? 'failed'),
        xp: (map['xp'] as num?)?.toInt() ?? 0,
      );

  @override
  List<Object?> get props => [startedAt, minutes, mode, outcome, xp];
}
