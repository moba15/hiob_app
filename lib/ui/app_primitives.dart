import 'package:flutter/material.dart';
import 'package:smart_home/ui/app_semantic_colors.dart';
import 'package:smart_home/ui/app_tokens.dart';

/// Groups related settings tiles or form controls inside a tonal bordered card
/// with an optional subtle section header.
class SettingsSection extends StatelessWidget {
  final String? title;
  final List<Widget> children;
  final bool showDividers;
  final EdgeInsetsGeometry? contentPadding;

  const SettingsSection({
    super.key,
    this.title,
    required this.children,
    this.showDividers = true,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final List<Widget> items = [];
    for (int i = 0; i < children.length; i++) {
      items.add(children[i]);
      if (showDividers && i < children.length - 1) {
        items.add(
          const Divider(
            height: 1,
            indent: AppTokens.spaceLg,
            endIndent: AppTokens.spaceLg,
          ),
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Padding(
            padding: const EdgeInsets.only(
              left: AppTokens.spaceXs,
              bottom: AppTokens.spaceSm,
            ),
            child: Text(
              title!,
              style: context.textTheme.labelLarge?.copyWith(
                color: context.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        Card(
          child: Padding(
            padding: contentPadding ?? EdgeInsets.zero,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: items,
            ),
          ),
        ),
      ],
    );
  }
}

/// Consistent muted trailing chevron for navigable settings rows.
class SettingsChevron extends StatelessWidget {
  const SettingsChevron({super.key});

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.chevron_right_rounded,
      size: 20,
      color: context.colorScheme.onSurfaceVariant,
    );
  }
}

/// Subtle tonal rounded container for leading icons on settings and group tiles.
class AppIconBadge extends StatelessWidget {
  final Widget icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final double size;

  const AppIconBadge({
    super.key,
    required this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.size = 36,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor ?? cs.secondaryContainer.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(AppTokens.radiusSm),
      ),
      alignment: Alignment.center,
      child: IconTheme.merge(
        data: IconThemeData(
          size: size * 0.56,
          color: foregroundColor ?? cs.onSecondaryContainer,
        ),
        child: icon,
      ),
    );
  }
}

/// Compact tonal pill for values, tags ("beta"), and inline metadata.
class StatusPill extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final IconData? icon;
  final TextStyle? textStyle;
  final int maxLines;

  const StatusPill({
    super.key,
    required this.label,
    this.backgroundColor,
    this.foregroundColor,
    this.icon,
    this.textStyle,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    final fg = foregroundColor ?? cs.onSecondaryContainer;
    final bg = backgroundColor ?? cs.secondaryContainer.withValues(alpha: 0.7);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style:
                  (textStyle ??
                          context.textTheme.labelMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ))
                      ?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// Full-width tonal banner for connection/auth status messages.
class StatusBanner extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  const StatusBanner({
    super.key,
    required this.icon,
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.spaceMd,
        vertical: 10,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: foregroundColor),
          const SizedBox(width: AppTokens.spaceSm),
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: foregroundColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Theme-aware destructive swipe background for [Dismissible] rows.
class DeleteSwipeBackground extends StatelessWidget {
  final AlignmentGeometry alignment;
  final BorderRadiusGeometry? borderRadius;

  const DeleteSwipeBackground({
    super.key,
    this.alignment = Alignment.centerRight,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final cs = context.colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: cs.errorContainer,
        borderRadius: borderRadius,
      ),
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.spaceLg),
      child: Icon(Icons.delete_outline_rounded, color: cs.onErrorContainer),
    );
  }
}
