import 'dart:io';

import 'package:discipline_timer/data/discipline_repository.dart';
import 'package:discipline_timer/data/models/session_record.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late Directory dir;
  late Box box;
  var counter = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('dt_repo');
    Hive.init(dir.path);
    // Disable Hive's async background compaction: in the test process its
    // futures can resolve after a box is closed and surface as stray errors.
    box = await Hive.openBox(
      'repo_${counter++}',
      compactionStrategy: (_, __) => false,
    );
  });

  tearDown(() async {
    await box.close();
    await Hive.deleteFromDisk();
    await dir.delete(recursive: true);
  });

  DisciplineRepository repoOn(DateTime day) =>
      DisciplineRepository(box, clock: () => day);

  test('xp maths: fixed thresholds and free flat rate', () {
    final r = repoOn(DateTime(2026, 8, 30, 10));
    expect(r.xpForSession(minutes: 24, mode: SessionMode.fixed), 240);
    expect(r.xpForSession(minutes: 25, mode: SessionMode.fixed), 275);
    expect(r.xpForSession(minutes: 45, mode: SessionMode.fixed), 585);
    expect(r.xpForSession(minutes: 60, mode: SessionMode.fixed), 900);
    expect(r.xpForSession(minutes: 30, mode: SessionMode.free), 300);
    expect(r.xpForSession(minutes: 3, mode: SessionMode.free), 0);
  });

  test('day streak: same day holds, next day grows, a skipped day breaks it', () {
    var day = DateTime(2026, 8, 30, 10);
    final d1 = repoOn(day);
    d1.recordSuccess(minutes: 25, mode: SessionMode.fixed, startedAt: day);
    expect(d1.stats.dayStreak, 1);

    d1.recordSuccess(minutes: 25, mode: SessionMode.fixed, startedAt: day);
    expect(d1.stats.dayStreak, 1, reason: 'a second session same day does not bump');
    expect(d1.stats.dailyCompleted, 2);

    day = DateTime(2026, 8, 31, 10);
    final d2 = repoOn(day);
    expect(d2.stats.dailyCompleted, 0, reason: 'new day resets the daily counter');
    expect(d2.stats.dayStreak, 1, reason: 'streak still alive the day after');
    d2.recordSuccess(minutes: 25, mode: SessionMode.fixed, startedAt: day);
    expect(d2.stats.dayStreak, 2);

    day = DateTime(2026, 9, 2, 10); // skipped Sep 1
    expect(repoOn(day).stats.dayStreak, 0);
  });

  test('failure resets the streak; hardcore also wipes xp and daily progress', () {
    final day = DateTime(2026, 8, 30, 10);
    final r = repoOn(day);
    r.recordSuccess(minutes: 60, mode: SessionMode.fixed, startedAt: day);
    expect(r.stats.xp, 900);
    expect(r.stats.dayStreak, 1);

    r.recordFailure(minutes: 10, mode: SessionMode.fixed, startedAt: day);
    expect(r.stats.dayStreak, 0);
    expect(r.stats.xp, 900, reason: 'non-hardcore keeps xp');

    r.hardcore = true;
    r.recordSuccess(minutes: 25, mode: SessionMode.fixed, startedAt: day);
    r.recordFailure(minutes: 5, mode: SessionMode.fixed, startedAt: day);
    expect(r.stats.xp, 0);
    expect(r.stats.dailyCompleted, 0);
  });

  test('history keeps only the most recent 200 entries, newest first', () {
    final day = DateTime(2026, 8, 30, 10);
    final r = repoOn(day);
    for (var i = 0; i < 210; i++) {
      r.recordSuccess(
        minutes: 25,
        mode: SessionMode.fixed,
        startedAt: day.add(Duration(minutes: i)),
      );
    }
    final history = r.history;
    expect(history.length, 200);
    expect(history.first.startedAt.isAfter(history.last.startedAt), isTrue);
  });
}
