import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/player_stats.dart';
import '../../logic/stats/stats_cubit.dart';
import '../../theme/hud.dart';
import '../widgets/hud_button.dart';

class FailScreen extends StatelessWidget {
  const FailScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Hud.failBackground,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Hud.danger, size: 84),
              const SizedBox(height: 20),
              const Text(
                'MISSION FAILED',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Hud.danger,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'DISCIPLINE BREACHED',
                style: TextStyle(
                    color: Hud.textDim, fontSize: 10, letterSpacing: 3),
              ),
              const SizedBox(height: 12),
              BlocBuilder<StatsCubit, PlayerStats>(
                builder: (context, stats) => Text(
                  stats.hardcore
                      ? 'HARDCORE: XP WIPED  •  STREAK RESET'
                      : 'STREAK RESET',
                  style: const TextStyle(
                    fontSize: 10,
                    letterSpacing: 2,
                    color: Hud.danger,
                  ),
                ),
              ),
              const SizedBox(height: 44),
              HudButton(
                label: 'REBOOT',
                color: Hud.danger,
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
