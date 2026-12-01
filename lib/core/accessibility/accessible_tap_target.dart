import 'package:flutter/material.dart';

/// Wraps an interactive child in a touch target that guarantees at least
/// a 48×48dp physical hitbox, conforming to WCAG 2.5.5 / 2.5.8 requirements.
///
/// Ensures low-vision or motor-impaired users can reliably trigger actions
/// even when visual icons or text labels are visually compact.
class AccessibleTapTarget extends StatelessWidget {
  const AccessibleTapTarget({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.semanticHint,
    this.minWidth = 48.0,
    this.minHeight = 48.0,
    this.borderRadius,
    this.customBorder,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final String? semanticHint;
  final double minWidth;
  final double minHeight;
  final BorderRadius? borderRadius;
  final ShapeBorder? customBorder;

  @override
  Widget build(BuildContext context) {
    Widget content = ConstrainedBox(
      constraints: BoxConstraints(
        minWidth: minWidth,
        minHeight: minHeight,
      ),
      child: Center(
        widthFactor: 1.0,
        heightFactor: 1.0,
        child: child,
      ),
    );

    if (onTap != null) {
      content = InkWell(
        onTap: onTap,
        borderRadius: customBorder == null ? (borderRadius ?? BorderRadius.circular(8.0)) : null,
        customBorder: customBorder,
        child: content,
      );
    }

    if (semanticLabel != null) {
      content = Semantics(
        label: semanticLabel,
        hint: semanticHint,
        button: onTap != null,
        child: content,
      );
    }

    return content;
  }
}
