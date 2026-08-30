import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'models/player_stats.dart';
import 'models/session_record.dart';

/// The **only** component that reads or writes persisted progression.
///
/// The original app scattered `box.put(...)` calls across the Cubit and the
/// success screen; here every rule (XP maths, day-streak rollover, the Hardcore
/// wipe, history) lives in one place and the UI only ever calls these methods.
class DisciplineRepository {
  DisciplineRepository(this._box, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now;

  static const boxName = 'disciplineBox';
  static const _historyCap = 200;

  /// Base XP awarded per focused minute.
  static const xpPerMinute = 10;

  /// Free sessions shorter than this grant nothing and don't touch the streak.
  static const freeMinimumMinutes = 5;

  final Box _box;
  final DateTime Function() _clock;

  // Hive keys ------------------------------------------------------------------
  static const _kXp = 'xp';
  static const _kHardcore = 'hardcore';
  static const _kStreak = 'streak'; // reused from v1 as the day streak
  static const _kLongest = 'longestStreak';
  static const _kSessions = 'sessionCount';
  static const _kFocusSeconds = 'totalFocusSeconds';
  static const _kDailyGoal = 'dailyGoal';
  static const _kDailyDone = 'dailyCompleted';
  static const _kLastYmd = 'lastCompletionYmd';
  static const _kHistory = 'history';

  late final ValueListenable<Box> listenable = _box.listenable();

  // --- Reads ---------------------------------------------------------------

  PlayerStats get stats {
    _normalizeForToday();
    return PlayerStats(
      xp: _int(_kXp),
      dayStreak: _int(_kStreak),
      longestStreak: _int(_kLongest),
      sessionCount: _int(_kSessions),
      totalFocusSeconds: _int(_kFocusSeconds),
      dailyGoal: _int(_kDailyGoal, 3).clamp(1, 12),
      dailyCompleted: _int(_kDailyDone),
      hardcore: _box.get(_kHardcore, defaultValue: false) as bool,
    );
  }

  List<SessionRecord> get history {
    final raw = (_box.get(_kHistory, defaultValue: const <dynamic>[]) as List)
        .whereType<Map>()
        .map(SessionRecord.fromMap)
        .toList();
    // Newest first for display.
    return raw.reversed.toList(growable: false);
  }

  Rank get rank => Rank.forXp(_int(_kXp));

  // --- Writes ------------------------------------------------------------------

  set hardcore(bool value) => _box.put(_kHardcore, value);

  void setDailyGoal(int goal) => _box.put(_kDailyGoal, goal.clamp(1, 12));

  /// XP a session of [minutes] would grant. Fixed missions get a length bonus;
  /// free sessions are flat rate.
  int xpForSession({required int minutes, required SessionMode mode}) {
    if (mode == SessionMode.free && minutes < freeMinimumMinutes) return 0;
    var multiplier = 1.0;
    if (mode == SessionMode.fixed) {
      if (minutes >= 60) {
        multiplier = 1.5;
      } else if (minutes >= 45) {
        multiplier = 1.3;
      } else if (minutes >= 25) {
        multiplier = 1.1;
      }
    }
    return (minutes * xpPerMinute * multiplier).round();
  }

  /// Records a successful session and returns the stored record (its [xp] is the
  /// amount just awarded, so the success screen can display it).
  SessionRecord recordSuccess({
    required int minutes,
    required SessionMode mode,
    required DateTime startedAt,
  }) {
    _normalizeForToday();
    final now = _clock();
    final today = _ymd(now);
    final last = _int(_kLastYmd);
    final earned = xpForSession(minutes: minutes, mode: mode);

    final countsTowardStreak = earned > 0;
    if (countsTowardStreak) {
      final int newStreak;
      if (last == today) {
        newStreak = math.max(1, _int(_kStreak));
      } else if (last == _ymd(now.subtract(const Duration(days: 1)))) {
        newStreak = _int(_kStreak) + 1;
      } else {
        newStreak = 1;
      }
      final dailyDone = (last == today ? _int(_kDailyDone) : 0) + 1;

      _box.put(_kStreak, newStreak);
      _box.put(_kLongest, math.max(_int(_kLongest), newStreak));
      _box.put(_kDailyDone, dailyDone);
      _box.put(_kLastYmd, today);
    }

    _box.put(_kXp, _int(_kXp) + earned);
    _box.put(_kSessions, _int(_kSessions) + 1);
    _box.put(_kFocusSeconds, _int(_kFocusSeconds) + minutes * 60);

    final record = SessionRecord(
      startedAt: startedAt,
      minutes: minutes,
      mode: mode,
      outcome: SessionOutcome.completed,
      xp: earned,
    );
    _appendHistory(record);
    return record;
  }

  /// Records a failed / abandoned session. Resets the streak, and — if Hardcore
  /// Protocol is on — burns all XP and today's progress.
  void recordFailure({
    required int minutes,
    required SessionMode mode,
    required DateTime startedAt,
  }) {
    _box.put(_kStreak, 0);
    if (_box.get(_kHardcore, defaultValue: false) as bool) {
      _box.put(_kXp, 0);
      _box.put(_kDailyDone, 0);
    }
    _appendHistory(SessionRecord(
      startedAt: startedAt,
      minutes: minutes,
      mode: mode,
      outcome: SessionOutcome.failed,
      xp: 0,
    ));
  }

  // --- Internals -------------------------------------------------------------

  /// Keeps the day streak / daily counter honest when the app is opened on a new
  /// calendar day. A streak stays alive the day after its last completion; miss
  /// a whole day and the chain is broken.
  void _normalizeForToday() {
    final now = _clock();
    final today = _ymd(now);
    final last = _int(_kLastYmd);
    if (last == today) return;

    if (_int(_kDailyDone) != 0) _box.put(_kDailyDone, 0);
    final yesterday = _ymd(now.subtract(const Duration(days: 1)));
    if (last != yesterday && _int(_kStreak) != 0) {
      _box.put(_kStreak, 0);
    }
  }

  void _appendHistory(SessionRecord record) {
    final list = List<dynamic>.from(
      _box.get(_kHistory, defaultValue: const <dynamic>[]) as List,
    )..add(record.toMap());
    if (list.length > _historyCap) {
      list.removeRange(0, list.length - _historyCap);
    }
    _box.put(_kHistory, list);
  }

  int _int(String key, [int fallback = 0]) =>
      (_box.get(key, defaultValue: fallback) as num).toInt();

  static int _ymd(DateTime d) => d.year * 10000 + d.month * 100 + d.day;
}
