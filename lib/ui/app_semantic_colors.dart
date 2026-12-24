import 'package:flutter/material.dart';

/// Theme-aware semantic colors for statuses, badges, and feedback.
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  final Color success;
  final Color successContainer;
  final Color onSuccessContainer;

  final Color warning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color info;
  final Color infoContainer;
  final Color onInfoContainer;

  final Color neutral;
  final Color neutralContainer;
  final Color onNeutralContainer;

  const AppSemanticColors({
    required this.success,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.info,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.neutral,
    required this.neutralContainer,
    required this.onNeutralContainer,
  });

  factory AppSemanticColors.light(ColorScheme colorScheme) {
    return AppSemanticColors(
      success: const Color(0xFF1B7F4B),
      successContainer: const Color(0xFFDDF3E6),
      onSuccessContainer: const Color(0xFF0E4D2C),
      warning: const Color(0xFFB26A00),
      warningContainer: const Color(0xFFFFF0D4),
      onWarningContainer: const Color(0xFF5C3600),
      info: const Color(0xFF1565C0),
      infoContainer: const Color(0xFFDCEBFF),
      onInfoContainer: const Color(0xFF0B3A70),
      neutral: colorScheme.onSurfaceVariant,
      neutralContainer: colorScheme.surfaceContainerHighest,
      onNeutralContainer: colorScheme.onSurfaceVariant,
    );
  }

  factory AppSemanticColors.dark(ColorScheme colorScheme) {
    return AppSemanticColors(
      success: const Color(0xFF66D19A),
      successContainer: const Color(0xFF133A27),
      onSuccessContainer: const Color(0xFFB8F2D2),
      warning: const Color(0xFFFFC15E),
      warningContainer: const Color(0xFF3F2B0A),
      onWarningContainer: const Color(0xFFFFE2B3),
      info: const Color(0xFF7CB7FF),
      infoContainer: const Color(0xFF122E4D),
      onInfoContainer: const Color(0xFFC9E2FF),
      neutral: colorScheme.onSurfaceVariant,
      neutralContainer: colorScheme.surfaceContainerHighest,
      onNeutralContainer: colorScheme.onSurfaceVariant,
    );
  }

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? info,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? neutral,
    Color? neutralContainer,
    Color? onNeutralContainer,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      info: info ?? this.info,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      neutral: neutral ?? this.neutral,
      neutralContainer: neutralContainer ?? this.neutralContainer,
      onNeutralContainer: onNeutralContainer ?? this.onNeutralContainer,
    );
  }

  @override
  AppSemanticColors lerp(ThemeExtension<AppSemanticColors>? other, double t) {
    if (other is! AppSemanticColors) {
      return this;
    }
    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      neutral: Color.lerp(neutral, other.neutral, t)!,
      neutralContainer: Color.lerp(
        neutralContainer,
        other.neutralContainer,
        t,
      )!,
      onNeutralContainer: Color.lerp(
        onNeutralContainer,
        other.onNeutralContainer,
        t,
      )!,
    );
  }
}

/// Concise context shortcuts for accessing theme and semantic tokens.
extension AppThemeContext on BuildContext {
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  TextTheme get textTheme => Theme.of(this).textTheme;
  AppSemanticColors get semanticColors {
    final theme = Theme.of(this);
    return theme.extension<AppSemanticColors>() ??
        (theme.brightness == Brightness.dark
            ? AppSemanticColors.dark(theme.colorScheme)
            : AppSemanticColors.light(theme.colorScheme));
  }
}
