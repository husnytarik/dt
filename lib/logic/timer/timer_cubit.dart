import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/session_record.dart';
import 'timer_state.dart';

/// Drives one focus session.
///
/// Key differences from the original:
///  * time is derived from the wall clock every tick, so it can't drift or
///    desync after a dropped frame or a brief suspension;
///  * leaving the app only fails the session on a real background
///    ([onAppBackgrounded]) *and* only after [grace] elapses — short system
///    interruptions (Control Center, permission dialogs) are survivable;
///  * the cubit is created per session, so a finished `completed`/`failed`
///    state can never leak into the next run.
class TimerCubit extends Cubit<TimerState> {
  TimerCubit({
    DateTime Function()? clock,
    this.grace = const Duration(seconds: 3),
    this.tick = const Duration(milliseconds: 250),
  })  : _clock = clock ?? DateTime.now,
        super(TimerState.initial(SessionMode.fixed, 0));

  final DateTime Function() _clock;
  final Duration grace;
  final Duration tick;

  Timer? _ticker;
  DateTime _startedAt = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime? _backgroundedAt;

  DateTime get startedAt => _startedAt;

  void start({required SessionMode mode, int minutes = 0}) {
    _startedAt = _clock();
    _backgroundedAt = null;
    emit(TimerState.initial(mode, minutes * 60));
    _ticker?.cancel();
    _ticker = Timer.periodic(tick, (_) => _sync());
  }

  /// FREE mode: the player decides the session is done.
  void endFreeSession() {
    if (state.status == SessionStatus.running && state.isFree) {
      _finish(SessionStatus.completed);
    }
  }

  /// Deliberate give-up in any mode — counts as a failure.
  void abandon() {
    if (state.status == SessionStatus.running) _finish(SessionStatus.failed);
  }

  // --- Lifecycle, forwarded from the FocusScreen observer -------------------

  void onAppBackgrounded() {
    if (state.status == SessionStatus.running) _backgroundedAt = _clock();
  }

  void onAppForegrounded() {
    if (state.status != SessionStatus.running) return;
    final since = _backgroundedAt;
    _backgroundedAt = null;
    if (since != null && _clock().difference(since) > grace) {
      _finish(SessionStatus.failed);
    } else {
      _sync();
    }
  }

  // --- Internals ----------------------------------------------------------

  void _sync() {
    if (state.status != SessionStatus.running) return;
    final elapsed = _clock().difference(_startedAt).inSeconds;
    final safe = elapsed < 0 ? 0 : elapsed;
    if (!state.isFree && safe >= state.totalSeconds) {
      _finish(SessionStatus.completed);
      return;
    }
    if (safe != state.elapsedSeconds) {
      emit(state.copyWith(elapsedSeconds: safe));
    }
  }

  void _finish(SessionStatus status) {
    _ticker?.cancel();
    final elapsed = _clock().difference(_startedAt).inSeconds;
    emit(state.copyWith(
      status: status,
      elapsedSeconds: state.isFree
          ? (elapsed < 0 ? 0 : elapsed)
          : (status == SessionStatus.completed
              ? state.totalSeconds
              : state.elapsedSeconds),
    ));
  }

  @override
  Future<void> close() {
    _ticker?.cancel();
    return super.close();
  }
}
