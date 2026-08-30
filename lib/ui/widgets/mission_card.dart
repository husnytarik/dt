import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../theme/hud.dart';

/// One selectable mission on the home screen. Also used, with [infinite] set,
/// for the open-ended FREE session.
class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.code,
    required this.color,
    required this.onTap,
    this.minutes,
    this.infinite = false,
  });

  final String code;
  final Color color;
  final VoidCallback onTap;
  final int? minutes;
  final bool infinite;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () {
        HapticFeedback.mediumImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              code,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              infinite ? '∞' : '${minutes ?? 0}',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(
              infinite ? 'FREE' : 'MIN',
              style: const TextStyle(fontSize: 10, color: Hud.textDim),
            ),
          ],
        ),
      ),
    );
  }
}
