import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/player_stats.dart';
import '../../data/models/session_record.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../theme/hud.dart';
import '../widgets/hud_button.dart';

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({super.key, required this.record});

  final SessionRecord record;

  @override
  Widget build(BuildContext context) {
    final counted = record.xp > 0;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle_outline,
                  color: Hud.cyan, size: 84),
              const SizedBox(height: 20),
              const Text(
                'SUCCESS',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Hud.cyan,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                counted
                    ? '+${record.xp} XP EARNED'
                    : 'TOO SHORT TO COUNT',
                style: const TextStyle(fontSize: 13, letterSpacing: 2),
              ),
              const SizedBox(height: 12),
              BlocBuilder<StatsCubit, PlayerStats>(
                builder: (context, stats) => Text(
                  'STREAK  ${stats.dayStreak}   •   ${stats.dailyCompleted}/${stats.dailyGoal} TODAY',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: Hud.textDim,
                  ),
                ),
              ),
              const SizedBox(height: 40),
              HudButton(
                label: 'CONFIRM',
                color: Hud.cyan,
                onPressed: () =>
                    Navigator.of(context).popUntil((r) => r.isFirst),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
