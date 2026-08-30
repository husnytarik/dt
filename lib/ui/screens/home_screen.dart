import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/player_stats.dart';
import '../../data/models/session_record.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../theme/app_theme.dart';
import '../../theme/hud.dart';
import '../widgets/mission_card.dart';
import 'focus_screen.dart';
import 'history_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _launch(BuildContext context,
      {required SessionMode mode,
      required int minutes,
      required Color color}) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => FocusScreen(mode: mode, minutes: minutes, color: color),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<StatsCubit, PlayerStats>(
          builder: (context, stats) {
            return LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: IntrinsicHeight(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
                        child: Column(
                          children: [
                            _TopBar(stats: stats),
                            const Spacer(),
                            _StreakBlock(stats: stats),
                            const Spacer(),
                            _Missions(
                              onSelect: (mode, minutes, color) => _launch(
                                context,
                                mode: mode,
                                minutes: minutes,
                                color: color,
                              ),
                            ),
                            const SizedBox(height: 20),
                            _HardcoreRow(enabled: stats.hardcore),
                            TextButton(
                              onPressed: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const HistoryScreen()),
                              ),
                              child: Text(
                                'SESSION HISTORY  ▸',
                                style: AppTheme.caption(Hud.textDim, spacing: 3),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const StatsScreen()),
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
        decoration: Hud.panelDecoration(),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('DISCIPLINE XP',
                    style: AppTheme.caption(Hud.cyan, spacing: 2)),
                const SizedBox(height: 2),
                Text('${stats.xp} PTS',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16)),
              ],
            ),
            Row(
              children: [
                Text(Rank.forXp(stats.xp).label,
                    style: AppTheme.caption(Hud.cyan, spacing: 2)),
                const SizedBox(width: 8),
                const Icon(Icons.military_tech, color: Hud.cyan),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StreakBlock extends StatelessWidget {
  const _StreakBlock({required this.stats});
  final PlayerStats stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('ACTIVE STREAK',
            style: AppTheme.caption(Hud.textDim, size: 12, spacing: 8)),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${stats.dayStreak}',
            style: const TextStyle(
                fontSize: 120, fontWeight: FontWeight.w900, height: 1),
          ),
        ),
        const SizedBox(height: 16),
        _DailyDots(goal: stats.dailyGoal, done: stats.dailyCompleted),
        const SizedBox(height: 6),
        Text(
          stats.dailyGoalReached
              ? 'DAILY GOAL COMPLETE'
              : '${stats.dailyCompleted} / ${stats.dailyGoal} TODAY',
          style: AppTheme.caption(
            stats.dailyGoalReached ? Hud.cyan : Hud.textDim,
            spacing: 3,
          ),
        ),
      ],
    );
  }
}

class _DailyDots extends StatelessWidget {
  const _DailyDots({required this.goal, required this.done});
  final int goal;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: List.generate(goal, (i) {
        final filled = i < done;
        return Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? Hud.cyan : Colors.transparent,
            border: Border.all(
              color: filled ? Hud.cyan : Hud.panelBorder,
              width: 1.5,
            ),
          ),
        );
      }),
    );
  }
}

class _Missions extends StatelessWidget {
  const _Missions({required this.onSelect});
  final void Function(SessionMode mode, int minutes, Color color) onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MissionCard(
                code: 'ALPHA',
                minutes: 25,
                color: Hud.cyan,
                onTap: () => onSelect(SessionMode.fixed, 25, Hud.cyan),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MissionCard(
                code: 'BETA',
                minutes: 45,
                color: Hud.purple,
                onTap: () => onSelect(SessionMode.fixed, 45, Hud.purple),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: MissionCard(
                code: 'OMEGA',
                minutes: 60,
                color: Hud.orange,
                onTap: () => onSelect(SessionMode.fixed, 60, Hud.orange),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        MissionCard(
          code: 'OPEN PROTOCOL',
          infinite: true,
          color: Colors.white70,
          onTap: () => onSelect(SessionMode.free, 0, Colors.white70),
        ),
      ],
    );
  }
}

class _HardcoreRow extends StatelessWidget {
  const _HardcoreRow({required this.enabled});
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'HARDCORE PROTOCOL',
          style: AppTheme.caption(
            enabled ? Hud.danger : Hud.textDim,
            spacing: 2,
          ),
        ),
        Switch(
          value: enabled,
          activeThumbColor: Hud.danger,
          onChanged: (value) {
            HapticFeedback.heavyImpact();
            context.read<StatsCubit>().setHardcore(enabled: value);
          },
        ),
      ],
    );
  }
}
