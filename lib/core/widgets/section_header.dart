import 'package:flutter/material.dart';

import 'app_section_header.dart';

/// Legacy alias for [AppSectionHeader].
/// Maintained for backwards compatibility.
class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.title,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return AppSectionHeader(
      title: title,
      subtitle: subtitle,
      trailing: trailing,
    );
  }
}
