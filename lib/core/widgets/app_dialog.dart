import 'package:flutter/material.dart';

import '../accessibility/accessible_tap_target.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';

/// Reusable, overflow-safe modal dialog conforming to NOOR's Parchment & Pine
/// design system.
///
/// Designed to gracefully handle large text scaling and narrow screens without
/// pixel overflows.
class AppDialog extends StatelessWidget {
  const AppDialog({
    required this.title,
    required this.content,
    this.subtitle,
    this.icon,
    this.primaryActionText,
    this.onPrimaryAction,
    this.secondaryActionText,
    this.onSecondaryAction,
    this.isDestructive = false,
    this.showCloseButton = true,
    super.key,
  });

  final String title;
  final Widget content;
  final String? subtitle;
  final IconData? icon;
  final String? primaryActionText;
  final VoidCallback? onPrimaryAction;
  final String? secondaryActionText;
  final VoidCallback? onSecondaryAction;
  final bool isDestructive;
  final bool showCloseButton;

  /// Helper to display this dialog cleanly.
  static Future<T?> show<T>({
    required BuildContext context,
    required String title,
    required Widget content,
    String? subtitle,
    IconData? icon,
    String? primaryActionText,
    VoidCallback? onPrimaryAction,
    String? secondaryActionText,
    VoidCallback? onSecondaryAction,
    bool isDestructive = false,
    bool barrierDismissible = true,
  }) {
    return showDialog<T>(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (dialogCtx) => AppDialog(
        title: title,
        content: content,
        subtitle: subtitle,
        icon: icon,
        primaryActionText: primaryActionText,
        onPrimaryAction: onPrimaryAction != null
            ? () {
                onPrimaryAction();
                Navigator.of(dialogCtx).pop();
              }
            : null,
        secondaryActionText: secondaryActionText,
        onSecondaryAction: onSecondaryAction != null
            ? () {
                onSecondaryAction();
                Navigator.of(dialogCtx).pop();
              }
            : null,
        isDestructive: isDestructive,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Dialog(
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(
          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.2),
          width: 1.0,
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.lg,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 480,
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Row
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (icon != null) ...[
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                      ),
                      child: Icon(
                        icon,
                        color: isDark ? AppColors.gold : AppColors.tealPrimary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTypography.cardTitle(context).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null && subtitle!.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: AppTypography.caption(context).copyWith(
                              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (showCloseButton)
                    AccessibleTapTarget(
                      semanticLabel: 'Close Dialog',
                      onTap: () => Navigator.of(context).pop(),
                      child: Icon(
                        Icons.close,
                        size: 20,
                        color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Divider(
                color: (isDark ? AppColors.darkDivider : AppColors.lightDivider),
                height: 1,
              ),
              const SizedBox(height: AppSpacing.sm),

              // Scrollable Content Body (Overflow-safe)
              Flexible(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: content,
                ),
              ),

              // Actions Footer
              if (primaryActionText != null || secondaryActionText != null) ...[
                const SizedBox(height: AppSpacing.md),
                Divider(
                  color: (isDark ? AppColors.darkDivider : AppColors.lightDivider),
                  height: 1,
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (secondaryActionText != null) ...[
                      AppButton(
                        label: secondaryActionText!,
                        variant: AppButtonVariant.ghost,
                        onPressed: onSecondaryAction ?? () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                    ],
                    if (primaryActionText != null)
                      AppButton(
                        label: primaryActionText!,
                        variant: isDestructive ? AppButtonVariant.secondary : AppButtonVariant.primary,
                        onPressed: onPrimaryAction,
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
