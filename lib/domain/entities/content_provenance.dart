/// Attached to every piece of religious content shown in the UI so the
/// app can always answer: where did this text come from, what license
/// governs it, and who do we credit. Screens that display religious
/// content must render `attributionText` (see
/// core/constants/attribution_badge.dart for the shared widget), not
/// just the text itself.
class ContentProvenance {
  const ContentProvenance({
    required this.sourceName,
    required this.license,
    required this.attributionText,
    required this.licenseDocUrl,
    required this.verificationStatus,
  });

  final String sourceName;
  final String license;
  final String attributionText;
  final String licenseDocUrl;
  final String verificationStatus; // mirrors VerificationStatus enum
}
