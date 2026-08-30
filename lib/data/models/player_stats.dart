import 'package:equatable/equatable.dart';

/// Immutable snapshot of the player's persisted progression, as exposed to the UI.
class PlayerStats extends Equatable {
  const PlayerStats({
    required this.xp,
    required this.dayStreak,
    required this.longestStreak,
    required this.sessionCount,
    required this.totalFocusSeconds,
    required this.dailyGoal,
    required this.dailyCompleted,
    required this.hardcore,
  });

  static const empty = PlayerStats(
    xp: 0,
    dayStreak: 0,
    longestStreak: 0,
    sessionCount: 0,
    totalFocusSeconds: 0,
    dailyGoal: 3,
    dailyCompleted: 0,
    hardcore: false,
  );

  /// Total experience points earned across every successful session.
  final int xp;

  /// Consecutive calendar days with at least one completed session.
  final int dayStreak;
  final int longestStreak;
  final int sessionCount;
  final int totalFocusSeconds;

  /// How many sessions the player aims to complete each day.
  final int dailyGoal;

  /// Sessions completed so far *today*.
  final int dailyCompleted;

  final bool hardcore;

  bool get dailyGoalReached => dailyCompleted >= dailyGoal;

  @override
  List<Object?> get props => [
        xp,
        dayStreak,
        longestStreak,
        sessionCount,
        totalFocusSeconds,
        dailyGoal,
        dailyCompleted,
        hardcore,
      ];
}

/// Progression tiers, unchanged from the original XP thresholds.
enum Rank {
  novice('NOVICE', 0),
  disciplined('DISCIPLINED', 500),
  ironMind('IRON MIND', 1500),
  spartan('SPARTAN', 3000),
  unbreakable('UNBREAKABLE', 6000);

  const Rank(this.label, this.minXp);

  final String label;
  final int minXp;

  static Rank forXp(int xp) {
    var result = Rank.novice;
    for (final rank in Rank.values) {
      if (xp >= rank.minXp) result = rank;
    }
    return result;
  }

  /// The next tier up, or `null` if already at the top.
  Rank? get next {
    final i = index + 1;
    return i < Rank.values.length ? Rank.values[i] : null;
  }
}
