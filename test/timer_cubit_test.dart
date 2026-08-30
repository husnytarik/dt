import 'package:discipline_timer/data/models/session_record.dart';
import 'package:discipline_timer/logic/timer/timer_cubit.dart';
import 'package:discipline_timer/logic/timer/timer_state.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final start = DateTime(2026, 1, 1, 12);

  TimerCubit build(FakeAsync async, {Duration grace = const Duration(seconds: 3)}) {
    return TimerCubit(clock: () => start.add(async.elapsed), grace: grace);
  }

  test('fixed session counts down and completes when time is up', () {
    fakeAsync((async) {
      final cubit = build(async)..start(mode: SessionMode.fixed, minutes: 1);

      async.elapse(const Duration(seconds: 30));
      expect(cubit.state.remainingSeconds, 30);
      expect(cubit.state.status, SessionStatus.running);

      async.elapse(const Duration(seconds: 31));
      expect(cubit.state.status, SessionStatus.completed);
      expect(cubit.state.elapsedSeconds, 60);

      cubit.close();
    });
  });

  test('free session counts up and ends only on demand', () {
    fakeAsync((async) {
      final cubit = build(async)..start(mode: SessionMode.free);

      async.elapse(const Duration(minutes: 10));
      expect(cubit.state.elapsedSeconds, 600);
      expect(cubit.state.status, SessionStatus.running);

      cubit.endFreeSession();
      expect(cubit.state.status, SessionStatus.completed);
      expect(cubit.state.elapsedMinutes, 10);

      cubit.close();
    });
  });

  test('leaving within the grace window keeps the session alive', () {
    fakeAsync((async) {
      final cubit = build(async)..start(mode: SessionMode.fixed, minutes: 30);
      async.elapse(const Duration(seconds: 5));

      cubit.onAppBackgrounded();
      async.elapse(const Duration(seconds: 2));
      cubit.onAppForegrounded();

      expect(cubit.state.status, SessionStatus.running);
      cubit.close();
    });
  });

  test('leaving past the grace window fails the session', () {
    fakeAsync((async) {
      final cubit = build(async)..start(mode: SessionMode.fixed, minutes: 30);
      async.elapse(const Duration(seconds: 5));

      cubit.onAppBackgrounded();
      async.elapse(const Duration(seconds: 4));
      cubit.onAppForegrounded();

      expect(cubit.state.status, SessionStatus.failed);
      cubit.close();
    });
  });

  test('abandon fails immediately in fixed mode', () {
    fakeAsync((async) {
      final cubit = build(async)..start(mode: SessionMode.fixed, minutes: 25);
      async.elapse(const Duration(minutes: 3));

      cubit.abandon();
      expect(cubit.state.status, SessionStatus.failed);

      cubit.close();
    });
  });
}
