import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/player_stats.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../theme/app_theme.dart';
import '../../theme/hud.dart';
import '../format.dart';
import '../widgets/stat_tile.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('COMBAT RECORD',
            style: AppTheme.caption(Colors.white, size: 14, spacing: 4)),
        backgroundColor: Colors.transparent,
      ),
      body: BlocBuilder<StatsCubit, PlayerStats>(
        builder: (context, stats) {
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              _RankPanel(xp: stats.xp),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                childAspectRatio: 2.4,
                children: [
                  StatTile(
                    label: 'CURRENT STREAK',
                    value: '${stats.dayStreak} d',
                  ),
                  StatTile(
                    label: 'LONGEST STREAK',
                    value: '${stats.longestStreak} d',
                    accent: Hud.purple,
                  ),
                  StatTile(
                    label: 'SESSIONS DONE',
                    value: '${stats.sessionCount}',
                    accent: Hud.orange,
                  ),
                  StatTile(
                    label: 'TOTAL FOCUS',
                    value: formatDuration(stats.totalFocusSeconds),
                    accent: Hud.cyan,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _DailyGoalRow(goal: stats.dailyGoal),
            ],
          );
        },
      ),
    );
  }
}

class _RankPanel extends StatelessWidget {
  const _RankPanel({required this.xp});
  final int xp;

  @override
  Widget build(BuildContext context) {
    final rank = Rank.forXp(xp);
    final next = rank.next;
    final progress = next == null
        ? 1.0
        : ((xp - rank.minXp) / (next.minXp - rank.minXp)).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: Hud.panelDecoration(glow: Hud.cyan),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('RANK', style: AppTheme.caption(Hud.cyan, spacing: 4)),
          const SizedBox(height: 6),
          Text(
            rank.label,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              color: Hud.cyan,
              backgroundColor: Hud.textFaint,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            next == null
                ? 'MAX RANK — $xp XP'
                : '${next.minXp - xp} XP TO ${next.label}',
            style: AppTheme.caption(Hud.textDim, spacing: 2),
          ),
        ],
      ),
    );
  }
}

class _DailyGoalRow extends StatelessWidget {
  const _DailyGoalRow({required this.goal});
  final int goal;

  @override
  Widget build(BuildContext context) {
    void set(int value) {
      HapticFeedback.selectionClick();
      context.read<StatsCubit>().setDailyGoal(value);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      decoration: Hud.panelDecoration(radius: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('DAILY GOAL', style: AppTheme.caption(Colors.white, spacing: 3)),
          Row(
            children: [
              IconButton(
                onPressed: goal > 1 ? () => set(goal - 1) : null,
                icon: const Icon(Icons.remove),
                color: Hud.cyan,
              ),
              SizedBox(
                width: 28,
                child: Text(
                  '$goal',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                onPressed: goal < 12 ? () => set(goal + 1) : null,
                icon: const Icon(Icons.add),
                color: Hud.cyan,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
