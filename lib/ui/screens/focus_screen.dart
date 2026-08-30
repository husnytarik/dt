import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/session_record.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../logic/timer/timer_cubit.dart';
import '../../logic/timer/timer_state.dart';
import '../../theme/hud.dart';
import '../format.dart';
import '../widgets/progress_ring.dart';
import 'fail_screen.dart';
import 'success_screen.dart';

/// The locked focus session. Owns a per-session [TimerCubit] so a finished
/// session can never bleed state into the next one.
class FocusScreen extends StatelessWidget {
  const FocusScreen({
    super.key,
    required this.mode,
    required this.color,
    this.minutes = 0,
  });

  final SessionMode mode;
  final int minutes;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TimerCubit()..start(mode: mode, minutes: minutes),
      child: _FocusView(color: color),
    );
  }
}

class _FocusView extends StatefulWidget {
  const _FocusView({required this.color});
  final Color color;

  @override
  State<_FocusView> createState() => _FocusViewState();
}

class _FocusViewState extends State<_FocusView> with WidgetsBindingObserver {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final cubit = context.read<TimerCubit>();
    switch (state) {
      case AppLifecycleState.paused:
        cubit.onAppBackgrounded();
      case AppLifecycleState.resumed:
        cubit.onAppForegrounded();
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
      case AppLifecycleState.detached:
        break; // brief system interruptions do not fail the session
    }
  }

  void _onFinished(BuildContext context, TimerState state) {
    if (_navigated) return;
    _navigated = true;

    final stats = context.read<StatsCubit>();
    final startedAt = context.read<TimerCubit>().startedAt;

    if (state.status == SessionStatus.completed) {
      final minutes = state.isFree
          ? state.elapsedMinutes
          : state.totalSeconds ~/ 60;
      final record = stats.recordSuccess(
        minutes: minutes,
        mode: state.mode,
        startedAt: startedAt,
      );
      HapticFeedback.mediumImpact();
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => SuccessScreen(record: record),
      ));
    } else {
      stats.recordFailure(
        minutes: state.elapsedSeconds ~/ 60,
        mode: state.mode,
        startedAt: startedAt,
      );
      HapticFeedback.heavyImpact();
      Navigator.of(context).pushReplacement(MaterialPageRoute(
        builder: (_) => const FailScreen(),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: BlocConsumer<TimerCubit, TimerState>(
          listenWhen: (p, c) => p.status != c.status,
          listener: (context, state) {
            if (state.status != SessionStatus.running) {
              _onFinished(context, state);
            }
          },
          builder: (context, state) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),
                    ProgressRing(
                      progress: state.progress,
                      indeterminate: state.isFree,
                      timeLabel: formatClock(state.displaySeconds),
                      color: widget.color,
                      caption: state.isFree ? 'FREE RUN' : 'LOCKED',
                    ),
                    const Spacer(),
                    _EndControl(color: widget.color, isFree: state.isFree),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Long-press to leave a session on purpose. In fixed mode that is a failure;
/// in free mode it simply ends the run and banks the time.
class _EndControl extends StatelessWidget {
  const _EndControl({required this.color, required this.isFree});
  final Color color;
  final bool isFree;

  @override
  Widget build(BuildContext context) {
    final label = isFree ? 'HOLD TO END RUN' : 'HOLD TO ABANDON';
    final accent = isFree ? color : Hud.danger;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 1),
          content: Text(isFree ? 'Hold to end the run.' : 'Hold to abandon.'),
        ),
      ),
      onLongPress: () {
        HapticFeedback.heavyImpact();
        final cubit = context.read<TimerCubit>();
        if (isFree) {
          cubit.endFreeSession();
        } else {
          cubit.abandon();
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: accent.withValues(alpha: 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(color: accent, fontSize: 11, letterSpacing: 3),
        ),
      ),
    );
  }
}
