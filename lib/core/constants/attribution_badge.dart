import 'package:flutter/material.dart';

import '../../domain/entities/content_provenance.dart';

/// Renders the required source attribution beneath any piece of
/// religious content. Several of the licenses in the content audit
/// (Tanzil, QuranEnc, Sunnah.com) make visible attribution a condition
/// of use, not a nicety — so this widget exists specifically to make
/// omitting it a conscious choice, not an oversight, at every call site
/// that shows Qur'an/Hadith/Adhkar text.
class AttributionBadge extends StatelessWidget {
  const AttributionBadge({required this.provenance, super.key});

  final ContentProvenance provenance;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        provenance.attributionText,
        style: textTheme.labelSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
