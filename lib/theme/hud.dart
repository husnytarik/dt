import 'package:flutter/material.dart';

/// Central place for the "military HUD" visual identity: the dark ground, the
/// neon accents, and the small decorations reused across screens.
class Hud {
  Hud._();

  // Ground / surfaces
  static const Color background = Color(0xFF020205);
  static const Color failBackground = Color(0xFF100000);
  static const Color panel = Color(0x14FFFFFF); // white @ 8%
  static const Color panelBorder = Color(0x1AFFFFFF); // white10

  // Neon accents
  static const Color cyan = Color(0xFF18FFFF); // Colors.cyanAccent
  static const Color purple = Color(0xFFE040FB); // Colors.purpleAccent
  static const Color orange = Color(0xFFFFAB40); // Colors.orangeAccent
  static const Color danger = Color(0xFFFF5252); // Colors.redAccent

  // Text tints
  static const Color textDim = Color(0x3DFFFFFF); // white24
  static const Color textFaint = Color(0x1FFFFFFF); // white12

  /// Rounded, faintly-outlined container used for every "panel" in the UI.
  static BoxDecoration panelDecoration({Color? glow, double radius = 15}) {
    return BoxDecoration(
      color: panel,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: glow?.withValues(alpha: 0.3) ?? panelBorder),
    );
  }
}
