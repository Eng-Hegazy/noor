import 'package:flutter/material.dart';

import '../accessibility/accessible_tap_target.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Available button visual variants in NOOR's Parchment & Pine design system.
enum AppButtonVariant {
  primary,
  secondary,
  outline,
  ghost,
}

/// Standard button sizes with accessible touch target enforcement.
enum AppButtonSize {
  small,
  medium,
  large,
}

/// Unified, accessible, and responsive button component adhering to
/// NOOR's Parchment & Pine design tokens.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.isLoading = false,
    this.isFullWidth = false,
    this.semanticLabel,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final bool isFullWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isDisabled = onPressed == null || isLoading;

    // Minimum dimensions
    final double minHeight;
    final double horizontalPadding;
    final double fontSize;
    final double iconSize;

    switch (size) {
      case AppButtonSize.small:
        minHeight = 48.0; // Strictly enforce 48px touch target
        horizontalPadding = AppSpacing.sm;
        fontSize = 13.0;
        iconSize = 16.0;
        break;
      case AppButtonSize.medium:
        minHeight = 48.0;
        horizontalPadding = AppSpacing.md;
        fontSize = 14.5;
        iconSize = 18.0;
        break;
      case AppButtonSize.large:
        minHeight = 54.0;
        horizontalPadding = AppSpacing.lg;
        fontSize = 16.0;
        iconSize = 20.0;
        break;
    }

    // Color tokens based on variant & theme
    Color backgroundColor;
    Color foregroundColor;
    BorderSide borderSide = BorderSide.none;

    switch (variant) {
      case AppButtonVariant.primary:
        backgroundColor = isDark ? AppColors.gold : AppColors.tealPrimary;
        foregroundColor = isDark ? Colors.black : Colors.white;
        break;
      case AppButtonVariant.secondary:
        backgroundColor = isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle;
        foregroundColor = isDark ? AppColors.gold : AppColors.tealPrimary;
        borderSide = BorderSide(
          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
        );
        break;
      case AppButtonVariant.outline:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? AppColors.gold : AppColors.tealPrimary;
        borderSide = BorderSide(
          color: isDark ? AppColors.gold : AppColors.tealPrimary,
          width: 1.25,
        );
        break;
      case AppButtonVariant.ghost:
        backgroundColor = Colors.transparent;
        foregroundColor = isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
        break;
    }

    if (isDisabled) {
      backgroundColor = isDark ? Colors.white10 : Colors.black12;
      foregroundColor = isDark ? Colors.white38 : Colors.black38;
      borderSide = BorderSide.none;
    }

    final Widget content = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
        ] else if (icon != null) ...[
          Icon(icon, size: iconSize, color: foregroundColor),
          const SizedBox(width: AppSpacing.xs),
        ],
        Text(
          label,
          style: AppTypography.button(context).copyWith(
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            color: foregroundColor,
          ),
        ),
      ],
    );

    return AccessibleTapTarget(
      semanticLabel: semanticLabel ?? label,
      onTap: isDisabled ? null : onPressed,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: minHeight,
          minWidth: isFullWidth ? double.infinity : 48.0,
        ),
        child: Material(
          color: backgroundColor,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            side: borderSide,
          ),
          child: InkWell(
            onTap: isDisabled ? null : onPressed,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: AppSpacing.xs,
              ),
              child: Center(
                widthFactor: isFullWidth ? null : 1.0,
                child: content,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
