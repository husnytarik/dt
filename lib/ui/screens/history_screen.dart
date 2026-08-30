import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/player_stats.dart';
import '../../data/models/session_record.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../theme/app_theme.dart';
import '../../theme/hud.dart';
import '../format.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SESSION LOG',
            style: AppTheme.caption(Colors.white, size: 14, spacing: 4)),
        backgroundColor: Colors.transparent,
      ),
      body: BlocBuilder<StatsCubit, PlayerStats>(
        builder: (context, _) {
          final records = context.read<StatsCubit>().repository.history;
          if (records.isEmpty) {
            return Center(
              child: Text('NO SESSIONS YET',
                  style: AppTheme.caption(Hud.textDim, spacing: 4)),
            );
          }
          final groups = _groupByDay(records);
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            itemCount: groups.length,
            itemBuilder: (context, i) => _DaySection(
              day: groups[i].key,
              records: groups[i].value,
            ),
          );
        },
      ),
    );
  }

  List<MapEntry<DateTime, List<SessionRecord>>> _groupByDay(
      List<SessionRecord> records) {
    final map = <int, List<SessionRecord>>{};
    final keys = <int, DateTime>{};
    for (final r in records) {
      final d = DateTime(r.startedAt.year, r.startedAt.month, r.startedAt.day);
      final k = d.millisecondsSinceEpoch;
      map.putIfAbsent(k, () => []).add(r);
      keys[k] = d;
    }
    final sorted = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return [for (final k in sorted) MapEntry(keys[k]!, map[k]!)];
  }
}

class _DaySection extends StatelessWidget {
  const _DaySection({required this.day, required this.records});
  final DateTime day;
  final List<SessionRecord> records;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 8),
          child: Text(formatDay(day),
              style: AppTheme.caption(Hud.cyan, spacing: 3)),
        ),
        ...records.map((r) => _HistoryTile(record: r)),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({required this.record});
  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final ok = record.outcome == SessionOutcome.completed;
    final accent = ok ? Hud.cyan : Hud.danger;
    final kind = record.mode == SessionMode.free ? 'FREE' : 'MISSION';
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: Hud.panelDecoration(radius: 12),
      child: Row(
        children: [
          Icon(ok ? Icons.check : Icons.close, color: accent, size: 18),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$kind • ${record.minutes} MIN',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(formatTime(record.startedAt),
                    style: AppTheme.caption(Hud.textDim, spacing: 1)),
              ],
            ),
          ),
          Text(
            ok ? '+${record.xp}' : 'FAIL',
            style: TextStyle(
                color: accent, fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
