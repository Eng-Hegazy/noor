import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'app_button.dart';

/// Standardized states (Loading, Empty, Error) for screens and widgets
/// in the NOOR Parchment & Pine design system.
class AppStateWidget extends StatelessWidget {
  const AppStateWidget({
    required this.message,
    this.title,
    this.icon,
    this.actionLabel,
    this.onAction,
    this.isLoading = false,
    super.key,
  });

  /// Factory for a calm loading state.
  factory AppStateWidget.loading({
    String? message,
    Key? key,
  }) {
    return AppStateWidget(
      key: key,
      message: message ?? 'جاري التحميل...',
      isLoading: true,
    );
  }

  /// Factory for an empty state with optional call to action.
  factory AppStateWidget.empty({
    required String message,
    String? title,
    IconData? icon,
    String? actionLabel,
    VoidCallback? onAction,
    Key? key,
  }) {
    return AppStateWidget(
      key: key,
      title: title,
      message: message,
      icon: icon ?? Icons.inbox_outlined,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  /// Factory for a clear, actionable error state.
  factory AppStateWidget.error({
    required String message,
    String? title,
    String? retryLabel,
    VoidCallback? onRetry,
    Key? key,
  }) {
    return AppStateWidget(
      key: key,
      title: title,
      message: message,
      icon: Icons.error_outline_rounded,
      actionLabel: retryLabel,
      onAction: onRetry,
    );
  }

  final String? title;
  final String message;
  final IconData? icon;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accentColor = isDark ? AppColors.gold : AppColors.tealPrimary;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isLoading)
              SizedBox(
                width: 36,
                height: 36,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(accentColor),
                ),
              )
            else if (icon != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: 32,
                  color: accentColor,
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            if (title != null && title!.isNotEmpty) ...[
              Text(
                title!,
                style: AppTypography.cardTitle(context).copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(
              message,
              style: AppTypography.bodyMedium(context).copyWith(
                color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              AppButton(
                label: actionLabel!,
                variant: AppButtonVariant.primary,
                onPressed: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
