import 'package:flutter/material.dart';

import '../accessibility/accessible_tap_target.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Reusable Chip component conforming to NOOR's Parchment & Pine design tokens.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    this.onTap,
    this.onSelected,
    this.isSelected = false,
    this.icon,
    this.badgeText,
    this.semanticLabel,
    super.key,
  }) : assert(onTap != null || onSelected != null, 'Either onTap or onSelected must be provided');

  final String label;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onSelected;
  final bool isSelected;
  final IconData? icon;
  final String? badgeText;
  final String? semanticLabel;

  void _handleTap() {
    if (onSelected != null) {
      onSelected!(!isSelected);
    }
    if (onTap != null) {
      onTap!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color bgColor;
    final Color fgColor;
    final BorderSide borderSide;

    if (isSelected) {
      bgColor = (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.18);
      fgColor = isDark ? AppColors.gold : AppColors.tealPrimary;
      borderSide = BorderSide(
        color: isDark ? AppColors.gold : AppColors.tealPrimary,
        width: 1.5,
      );
    } else {
      bgColor = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
      fgColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
      borderSide = BorderSide(
        color: isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder,
        width: 1.0,
      );
    }

    return AccessibleTapTarget(
      semanticLabel: semanticLabel ?? label,
      onTap: _handleTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 48.0),
        alignment: Alignment.center,
        child: Material(
          color: bgColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            side: borderSide,
          ),
          child: InkWell(
            onTap: _handleTap,
            borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon != null) ...[
                    Icon(icon, size: 16, color: fgColor),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    label,
                    style: AppTypography.caption(context).copyWith(
                      color: fgColor,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  if (badgeText != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: fgColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        badgeText!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: fgColor,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
