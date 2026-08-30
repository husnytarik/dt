import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/discipline_repository.dart';
import '../../data/models/player_stats.dart';
import '../../data/models/session_record.dart';

/// Thin bridge between [DisciplineRepository] and the widget tree: re-emits a
/// fresh [PlayerStats] whenever the underlying box changes, and forwards the
/// session-result calls.
class StatsCubit extends Cubit<PlayerStats> {
  StatsCubit(this.repository) : super(repository.stats) {
    repository.listenable.addListener(_sync);
  }

  final DisciplineRepository repository;

  void _sync() {
    if (!isClosed) emit(repository.stats);
  }

  void setHardcore({required bool enabled}) => repository.hardcore = enabled;

  void setDailyGoal(int goal) => repository.setDailyGoal(goal);

  SessionRecord recordSuccess({
    required int minutes,
    required SessionMode mode,
    required DateTime startedAt,
  }) =>
      repository.recordSuccess(
        minutes: minutes,
        mode: mode,
        startedAt: startedAt,
      );

  void recordFailure({
    required int minutes,
    required SessionMode mode,
    required DateTime startedAt,
  }) =>
      repository.recordFailure(
        minutes: minutes,
        mode: mode,
        startedAt: startedAt,
      );

  @override
  Future<void> close() {
    repository.listenable.removeListener(_sync);
    return super.close();
  }
}
