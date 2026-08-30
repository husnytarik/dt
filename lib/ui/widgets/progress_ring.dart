import 'package:flutter/material.dart';

import '../../theme/hud.dart';

/// The focus dial: a big ring with the mm:ss readout and a status word inside.
class ProgressRing extends StatelessWidget {
  const ProgressRing({
    super.key,
    required this.progress,
    required this.timeLabel,
    required this.color,
    this.caption = 'LOCKED',
    this.indeterminate = false,
  });

  /// 0..1 fill. Ignored when [indeterminate] is true.
  final double progress;
  final String timeLabel;
  final Color color;
  final String caption;
  final bool indeterminate;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest.shortestSide.clamp(180.0, 320.0);
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox.expand(
                child: CircularProgressIndicator(
                  value: indeterminate ? null : progress,
                  strokeWidth: 4,
                  color: color,
                  backgroundColor: Hud.textFaint,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      timeLabel,
                      style: TextStyle(
                        fontSize: 58,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    caption,
                    style: const TextStyle(
                      color: Hud.danger,
                      letterSpacing: 8,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
