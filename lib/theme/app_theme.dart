import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'hud.dart';

/// The single dark theme for the whole app. Every text style flows from
/// [GoogleFonts.orbitronTextTheme] so typography is consistent (the old code
/// applied Orbitron globally but then hand-rolled bare `TextStyle`s that fell
/// back to the platform font).
class AppTheme {
  AppTheme._();

  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: Hud.background,
      colorScheme: base.colorScheme.copyWith(
        primary: Hud.cyan,
        secondary: Hud.purple,
        surface: Hud.background,
      ),
      textTheme: GoogleFonts.orbitronTextTheme(base.textTheme),
      splashColor: Hud.cyan.withValues(alpha: 0.08),
      highlightColor: Hud.cyan.withValues(alpha: 0.04),
    );
  }

  /// Wide-tracked label used for the small HUD captions ("ACTIVE STREAK", etc).
  static TextStyle caption(Color color, {double size = 10, double spacing = 4}) {
    return GoogleFonts.orbitron(
      fontSize: size,
      letterSpacing: spacing,
      color: color,
      fontWeight: FontWeight.w600,
    );
  }
}
