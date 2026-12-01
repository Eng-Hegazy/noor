import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

enum AppBadgeVariant {
  subtle,
  outline,
  solid,
}

/// Standardized badge/pill component for tags, status indicators, and counters.
///
/// Ensures consistent typographic scale and colors across NOOR.
class AppBadge extends StatelessWidget {
  const AppBadge({
    required this.label,
    this.icon,
    this.color,
    this.backgroundColor,
    this.borderColor,
    this.variant = AppBadgeVariant.subtle,
    this.padding,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Color? color;
  final Color? backgroundColor;
  final Color? borderColor;
  final AppBadgeVariant variant;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = color ?? (isDark ? AppColors.gold : AppColors.tealPrimary);

    Color bg;
    BorderSide border;

    switch (variant) {
      case AppBadgeVariant.subtle:
        bg = backgroundColor ??
            (isDark
                ? AppColors.gold.withValues(alpha: 0.15)
                : AppColors.tealPrimary.withValues(alpha: 0.12));
        border = BorderSide(
          color: borderColor ?? fg.withValues(alpha: 0.25),
          width: 1.0,
        );
        break;
      case AppBadgeVariant.outline:
        bg = backgroundColor ?? Colors.transparent;
        border = BorderSide(
          color: borderColor ?? fg,
          width: 1.0,
        );
        break;
      case AppBadgeVariant.solid:
        bg = backgroundColor ?? fg;
        border = BorderSide.none;
        break;
    }

    final effectiveFg = variant == AppBadgeVariant.solid
        ? (isDark ? Colors.black : Colors.white)
        : fg;

    return Container(
      padding: padding ?? const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: border != BorderSide.none ? Border.fromBorderSide(border) : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: effectiveFg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: AppTypography.badge(context, color: effectiveFg),
          ),
        ],
      ),
    );
  }
}
