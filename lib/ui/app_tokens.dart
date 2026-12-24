import 'package:flutter/material.dart';

/// Shared spacing, radius, and sizing constants for consistent UI styling.
abstract final class AppTokens {
  // Spacing scale
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 24;

  // Border radii
  static const double radiusSm = 10;
  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 20;
  static const double radiusSheet = 24;
  static const double radiusPill = 999;

  // Strokes & chrome
  static const double borderWidth = 1;
  static const double toolbarHeight = 60;

  // Common paddings
  static const EdgeInsets pagePadding = EdgeInsets.symmetric(
    horizontal: spaceLg,
    vertical: spaceMd,
  );
  static const EdgeInsets gridPadding = EdgeInsets.all(spaceMd);
  static const EdgeInsets cardPadding = EdgeInsets.all(spaceLg);
  static const EdgeInsets tilePadding = EdgeInsets.symmetric(
    horizontal: spaceLg,
    vertical: spaceXs,
  );
}
