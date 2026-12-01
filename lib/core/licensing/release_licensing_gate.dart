import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;

/// Represents a single blocked content issue preventing release.
class BlockedContentIssue {
  final String filePath;
  final String contentDescription;
  final String currentStatus;
  final bool commercialRedistribution;
  final String failureReason;
  final List<String> requiredDocumentationUpdates;

  const BlockedContentIssue({
    required this.filePath,
    required this.contentDescription,
    required this.currentStatus,
    required this.commercialRedistribution,
    required this.failureReason,
    required this.requiredDocumentationUpdates,
  });

  @override
  String toString() {
    final buffer = StringBuffer();
    buffer.writeln('  - Asset: $filePath');
    buffer.writeln('    Description: $contentDescription');
    buffer.writeln('    Current Status: $currentStatus');
    buffer.writeln('    Commercial Redistribution: $commercialRedistribution');
    buffer.writeln('    Failure Reason: $failureReason');
    buffer.writeln('    Required Documentation Updates:');
    for (final update in requiredDocumentationUpdates) {
      buffer.writeln('      * $update');
    }
    return buffer.toString();
  }
}

/// Result of evaluating the release licensing gate.
class ReleaseGateResult {
  final bool isReleaseBuild;
  final bool isCleared;
  final String? topLevelVerdict;
  final List<BlockedContentIssue> blockedIssues;
  final List<String> warnings;

  const ReleaseGateResult({
    required this.isReleaseBuild,
    required this.isCleared,
    this.topLevelVerdict,
    required this.blockedIssues,
    required this.warnings,
  });

  bool get isBlocked => !isCleared;

  /// Generates a human-readable diagnostic report for terminal / logs.
  String generateDiagnosticReport() {
    final buffer = StringBuffer();
    buffer.writeln('=' * 80);
    if (isBlocked) {
      buffer.writeln('NOOR RELEASE LICENSING GATE: FAILED (RELEASE BUILD BLOCKED)');
      buffer.writeln('=' * 80);
      buffer.writeln(
        'The release build has been blocked fail-closed because bundled content has\n'
        'unresolved, unverified, or unauthorized commercial redistribution status.',
      );
      buffer.writeln();
      buffer.writeln('TOP-LEVEL VERDICT:');
      buffer.writeln('  $topLevelVerdict');
      buffer.writeln();
      buffer.writeln('BLOCKED CONTENT ASSETS (${blockedIssues.length}):');
      for (final issue in blockedIssues) {
        buffer.write(issue.toString());
        buffer.writeln();
      }
      buffer.writeln('WHAT MUST BE DONE TO AUTHORIZE A RELEASE:');
      buffer.writeln(
        '  1. Obtain formal written legal opinions from qualified copyright counsel\n'
        '     for each target distribution territory.\n'
        '  2. Update the documented fields listed above in \'licenses/content-sources.json\'.\n'
        '  3. Provide valid legal clearance evidence (\'legalOpinionReference\',\n'
        '     \'counselSignOff\', \'counselReviewDate\', \'clearedTerritories\',\n'
        '     \'evidenceDocument\', and \'evidenceHash\').\n'
        '  4. Update \'licenses/THIRD_PARTY_NOTICES.md\' and\n'
        '     \'docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md\'.\n'
        '\n'
        'NOTE: Debug and development builds remain available for owner testing.\n'
        'To build for development testing, use: flutter run --debug or flutter build apk --debug.\n'
        'Store release builds remain strictly blocked until written legal clearance is secured.',
      );
    } else {
      buffer.writeln('NOOR RELEASE LICENSING GATE: PASSED');
      buffer.writeln('=' * 80);
      if (!isReleaseBuild) {
        buffer.writeln('Build Mode: DEVELOPMENT / DEBUG (Non-Store Testing Build)');
        buffer.writeln('Notice: Release clearance requirements are waived for local development testing.');
      } else {
        buffer.writeln('Build Mode: RELEASE / STORE');
        buffer.writeln('All bundled content has verified legal clearance for commercial distribution.');
      }
      if (warnings.isNotEmpty) {
        buffer.writeln();
        buffer.writeln('WARNINGS / NOTICES (${warnings.length}):');
        for (final w in warnings) {
          buffer.writeln('  [!] $w');
        }
      }
    }
    buffer.writeln('=' * 80);
    return buffer.toString();
  }
}

/// Fail-closed release gate validator.
class ReleaseLicensingGate {
  static const Set<String> _disallowedStatusKeywords = {
    'LEGAL_REVIEW_REQUIRED',
    'REQUIRES_LEGAL_REVIEW',
    'UNVERIFIED',
    'NOT_AUTHORIZED',
    'NOT_AUTHORIZED_FOR_DISTRIBUTION',
    'COMMERCIAL_DISTRIBUTION_NOT_AUTHORIZED',
    'PENDING',
    'PENDING_LEGAL_REVIEW',
    'BLOCKED',
    'GATED',
    'UNDER_LEGAL_REVIEW',
    'RESEARCH_COMPLETED',
  };

  static const Set<String> _allowedClearedStatuses = {
    'CLEARED',
    'CLEARED_WITH_DOCUMENTED_SCOPE',
    'CLEARED_FOR_COMMERCIAL_RELEASE',
  };

  static const Set<String> _placeholderValues = {
    'TODO',
    'TBD',
    'PENDING',
    'NONE',
    'N/A',
    'NA',
    'DRAFT',
    'PLACEHOLDER',
    'TEST',
    'UNKNOWN',
    '<TODO>',
    '<TBD>',
  };

  /// Validates the provided content sources manifest JSON against release criteria.
  static ReleaseGateResult validate({
    required Map<String, dynamic> manifest,
    String? rootDirectoryPath,
    bool isReleaseBuild = true,
  }) {
    final blockedIssues = <BlockedContentIssue>[];
    final warnings = <String>[];

    final topLevelVerdict = manifest['releaseVerdict'] as String? ?? 'UNSPECIFIED';

    // 1. In debug mode, allow owner development builds but log clear warnings
    if (!isReleaseBuild) {
      final assets = manifest['assets'] as List<dynamic>? ?? [];
      for (final rawAsset in assets) {
        if (rawAsset is! Map<String, dynamic>) continue;
        final filePath = rawAsset['filePath'] as String? ?? 'unknown';
        final status = rawAsset['clearanceStatus'] as String? ?? '';
        final isUncleared = _disallowedStatusKeywords.any((kw) => status.toUpperCase().contains(kw));
        if (isUncleared) {
          warnings.add(
            'Development build permitted for local testing. Asset \'$filePath\' has status \'$status\' '
            'and must be resolved before store release.',
          );
        }
      }
      return ReleaseGateResult(
        isReleaseBuild: false,
        isCleared: true,
        topLevelVerdict: topLevelVerdict,
        blockedIssues: const [],
        warnings: warnings,
      );
    }

    // 2. RELEASE BUILD ENFORCEMENT (Fail-Closed)

    // Check top-level verdict
    final isTopLevelUncleared = _disallowedStatusKeywords.any(
      (kw) => topLevelVerdict.toUpperCase().contains(kw),
    );
    final isTopLevelCleared = topLevelVerdict.toUpperCase() == 'READY FOR COMMERCIAL RELEASE — WITH DOCUMENTED SCOPE' ||
        topLevelVerdict.toUpperCase() == 'READY_FOR_COMMERCIAL_RELEASE' ||
        topLevelVerdict.toUpperCase() == 'CLEARED_FOR_COMMERCIAL_RELEASE';

    if (isTopLevelUncleared || !isTopLevelCleared) {
      blockedIssues.add(
        BlockedContentIssue(
          filePath: 'licenses/content-sources.json',
          contentDescription: 'Global Project Content Release Verdict',
          currentStatus: topLevelVerdict,
          commercialRedistribution: false,
          failureReason:
              'Top-level release verdict is \'$topLevelVerdict\'. Commercial distribution is not cleared.',
          requiredDocumentationUpdates: [
            'Update \'licenses/content-sources.json\' -> \'releaseVerdict\' to \'READY_FOR_COMMERCIAL_RELEASE\' only after all assets are formally cleared.',
            'Update \'licenses/content-sources.json\' -> \'geographicScope\' with counsel-cleared territorial scope.',
          ],
        ),
      );
    }

    // Check each declared asset
    final assets = manifest['assets'] as List<dynamic>? ?? [];
    bool reciterManifestValidated = false;
    for (final rawAsset in assets) {
      if (rawAsset is! Map<String, dynamic>) continue;

      final filePath = rawAsset['filePath'] as String? ?? 'unknown';
      final status = (rawAsset['clearanceStatus'] as String? ?? '').trim();
      final commercialRedist = rawAsset['commercialRedistribution'] as bool? ?? false;
      final offlineBundling = rawAsset['offlineBundling'] as bool? ?? false;
      final action = (rawAsset['action'] as String? ?? '').trim();
      final author = rawAsset['author'] as String? ?? rawAsset['contentType'] as String? ?? filePath;

      // Assets formally removed from build must not exist on disk
      if (status == 'REMOVED_FROM_BUILD' || action == 'REPLACED BY PICKTHALL') {
        if (rootDirectoryPath != null) {
          final candidateFile = File(p.join(rootDirectoryPath, filePath));
          if (candidateFile.existsSync()) {
            blockedIssues.add(
              BlockedContentIssue(
                filePath: filePath,
                contentDescription: author,
                currentStatus: status,
                commercialRedistribution: commercialRedist,
                failureReason:
                    'Asset is designated as REMOVED_FROM_BUILD, but the physical file exists on disk at ${candidateFile.path}.',
                requiredDocumentationUpdates: [
                  'Delete physical file \'$filePath\' to ensure copyleft or restricted content is not packaged.',
                ],
              ),
            );
          }
        }
        continue;
      }

      // Check unverified / fail-closed gating (e.g. EveryAyah audio, Quran Foundation audio)
      if (status.contains('GATED') || action.contains('GATED')) {
        // Enforce fail-closed verification: unresolved audio must NEVER be bundled, selectable, or playable.
        // A passing gate must not merely accept a GATED_UNVERIFIED status while leaving the recording usable.

        // 1. Must NOT be offline bundled
        if (offlineBundling) {
          blockedIssues.add(
            BlockedContentIssue(
              filePath: filePath,
              contentDescription: author,
              currentStatus: status,
              commercialRedistribution: commercialRedist,
              failureReason: 'Gated/unresolved audio source \'$filePath\' must not be offline bundled (offlineBundling is true).',
              requiredDocumentationUpdates: [
                'Set offlineBundling: false in licenses/content-sources.json.',
                'Ensure zero audio files are packaged in the release APK.',
              ],
            ),
          );
          continue;
        }

        if (rootDirectoryPath != null) {
          // 2. Physical check: Any bundled audio file in assets/audio must be formally cleared in the manifest

          final audioDir = Directory(p.join(rootDirectoryPath, 'assets', 'audio'));

          if (audioDir.existsSync()) {

            final files = audioDir.listSync().whereType<File>();

            for (final f in files) {

              final relPath = p.relative(f.path, from: rootDirectoryPath).replaceAll(r'\', '/');


              final isClearedBundledAsset = assets.any((a) =>

                  a is Map<String, dynamic> &&

                  a['filePath'] == relPath &&

                  _allowedClearedStatuses.contains((a['clearanceStatus'] as String? ?? '').toUpperCase()) &&

                  (a['offlineBundling'] == true),
              );

              if (!isClearedBundledAsset) {

                blockedIssues.add(

                  BlockedContentIssue(

                    filePath: filePath,
                    contentDescription: author,
                    currentStatus: status,
                    commercialRedistribution: commercialRedist,
                    failureReason: 'Found bundled audio files in assets/audio/ ($relPath) for gated source \'$filePath\'. Unauthorized or uncleared bundled audio file \'$relPath\' on disk.',

                    requiredDocumentationUpdates: [

                      'Purge unauthorized audio recording \'$relPath\' from assets/audio/ or document its formal clearance in licenses/content-sources.json.',

                    ],

                  ),

                );

              }

            }

          }


          // 3. Selectable check: Source must NOT be exposed in active cleared reciters
          final audioProvidersFile = File(
            p.join(rootDirectoryPath, 'lib', 'services', 'audio', 'audio_providers.dart'),
          );
          if (audioProvidersFile.existsSync()) {
            final code = audioProvidersFile.readAsStringSync();
            final audioProviderMatch = RegExp(
              r'final\s+audioProvider\s*=\s*Provider<AudioProvider>\(\(ref\)\s*\{([^}]+)\}\);',
              multiLine: true,
              dotAll: true,
            ).firstMatch(code);
            final audioProviderBody = audioProviderMatch?.group(1) ?? code;

            final isSelectable = (filePath.contains('Quran Foundation') &&
                    (audioProviderBody.contains('QuranFoundationCatalog.clearedReciters') ||
                        audioProviderBody.contains('qf_') ||
                        audioProviderBody.contains('qfProv') ||
                        audioProviderBody.contains('QuranFoundationAudioProvider'))) ||
                (filePath.contains('EveryAyah') &&
                    (audioProviderBody.contains('husaryReciter') ||
                        audioProviderBody.contains('minshawyReciter') ||
                        audioProviderBody.contains('abdulbasetReciter'))) ||
                (filePath.contains('Aaqib Azeez') &&
                    audioProviderBody.contains('aaqibAzeezReciter')) ||
                (filePath.contains('Anas Adam') &&
                    audioProviderBody.contains('anasAdamReciter'));

            if (isSelectable) {
              blockedIssues.add(
                BlockedContentIssue(
                  filePath: filePath,
                  contentDescription: author,
                  currentStatus: status,
                  commercialRedistribution: commercialRedist,
                  failureReason:
                      'Unresolved audio source \'$filePath\' is configured as selectable in audio_providers.dart. '
                      'A gated audio source must not be selectable by end users.',
                  requiredDocumentationUpdates: [
                    'Remove unresolved reciters from \'clearedReciters\' in lib/services/audio/audio_providers.dart.',
                    'Keep all unverified reciters disabled and unavailable for selection.',
                  ],
                ),
              );
            }
          }

          // 4. Playable check: Resolving playback for gated reciter must throw AudioLicensingException fail-closed
          if (filePath.contains('Quran Foundation')) {
            final qfCatalogFile = File(
              p.join(rootDirectoryPath, 'lib', 'services', 'audio', 'quran_foundation_catalog.dart'),
            );
            if (qfCatalogFile.existsSync()) {
              final qfCode = qfCatalogFile.readAsStringSync();
              // getAyahUrl must throw AudioLicensingException rather than return a valid streaming URL
              if (!qfCode.contains('throw AudioLicensingException')) {
                blockedIssues.add(
                  BlockedContentIssue(
                    filePath: filePath,
                    contentDescription: author,
                    currentStatus: status,
                    commercialRedistribution: commercialRedist,
                    failureReason:
                        'Quran Foundation catalog does not fail closed: getAyahUrl must throw AudioLicensingException '
                        'because recording rights remain unresolved.',
                    requiredDocumentationUpdates: [
                      'Ensure QuranFoundationCatalog.getAyahUrl throws AudioLicensingException fail-closed.',
                    ],
                  ),
                );
              }
            }
          }
        }

        continue;
      }

      // Bundled assets MUST be formally cleared
      final hasDisallowedKeywords = _disallowedStatusKeywords.any(
        (kw) => status.toUpperCase().contains(kw),
      );
      final isClearedStatus = _allowedClearedStatuses.contains(status.toUpperCase());

      // If status is uncleared, unresolved, or not authorized:
      if (hasDisallowedKeywords || !isClearedStatus || !commercialRedist) {
        final reasons = <String>[];
        if (hasDisallowedKeywords) {
          reasons.add('Status contains unresolved keyword: \'$status\'');
        }
        if (!isClearedStatus) {
          reasons.add('Status \'$status\' is not recognized as cleared for release');
        }
        if (!commercialRedist) {
          reasons.add('commercialRedistribution is false');
        }

        blockedIssues.add(
          BlockedContentIssue(
            filePath: filePath,
            contentDescription: author,
            currentStatus: status,
            commercialRedistribution: commercialRedist,
            failureReason: reasons.join('; '),
            requiredDocumentationUpdates: [
              'In \'licenses/content-sources.json\', update \'assets[filePath="$filePath"].clearanceStatus\' to \'CLEARED\' or \'CLEARED_WITH_DOCUMENTED_SCOPE\'.',
              'In \'licenses/content-sources.json\', update \'assets[filePath="$filePath"].commercialRedistribution\' to true.',
              'Provide valid \'legalClearance\' block with formal counsel references.',
              'Update \'licenses/THIRD_PARTY_NOTICES.md\' and \'docs/audit/NOOR_CONTENT_AND_LICENSE_REGISTER.md\'.',
            ],
          ),
        );
        continue;
      }

      // ANTI-BYPASS VERIFICATION:
      // If an asset claims status 'CLEARED' or 'CLEARED_WITH_DOCUMENTED_SCOPE',
      // ensure changing documentation status alone cannot accidentally bypass the gate.
      // For any work requiring legal review (notably translations or third-party literature),
      // verify that legalClearance evidence block exists and is valid.
      final isTranslationOrRestoredWork = filePath.contains('pickthall') ||
          filePath.contains('translation') ||
          rawAsset.containsKey('legalClearance');

      if (isTranslationOrRestoredWork) {
        final legalClearance = rawAsset['legalClearance'] as Map<String, dynamic>?;
        if (legalClearance == null) {
          blockedIssues.add(
            BlockedContentIssue(
              filePath: filePath,
              contentDescription: author,
              currentStatus: status,
              commercialRedistribution: commercialRedist,
              failureReason:
                  'Asset claims status \'$status\', but is missing mandatory \'legalClearance\' evidence block. '
                  'Documentation status alone cannot bypass the release gate without documented legal evidence.',
              requiredDocumentationUpdates: [
                'Add \'legalClearance\' object to \'licenses/content-sources.json\' for \'$filePath\'.',
                'Specify \'legalOpinionReference\', \'counselSignOff\', \'counselReviewDate\', and \'clearedTerritories\'.',
                'Provide valid \'evidenceDocument\' and \'evidenceHash\'.',
              ],
            ),
          );
          continue;
        }

        // Validate legalClearance fields
        final opinionRef = (legalClearance['legalOpinionReference'] as String? ?? '').trim();
        final counselSignOff = (legalClearance['counselSignOff'] as String? ?? '').trim();
        final reviewDate = (legalClearance['counselReviewDate'] as String? ?? '').trim();
        final clearedTerritories = legalClearance['clearedTerritories'] as List<dynamic>? ?? [];
        final evidenceDoc = (legalClearance['evidenceDocument'] as String? ?? '').trim();
        final evidenceHash = (legalClearance['evidenceHash'] as String? ?? '').trim().toUpperCase();

        final invalidFields = <String>[];
        if (opinionRef.length < 8 || _placeholderValues.contains(opinionRef.toUpperCase())) {
          invalidFields.add('legalOpinionReference is missing or placeholder (\'$opinionRef\')');
        }
        if (counselSignOff.length < 4 || _placeholderValues.contains(counselSignOff.toUpperCase())) {
          invalidFields.add('counselSignOff is missing or placeholder (\'$counselSignOff\')');
        }
        if (!_isValidIsoDate(reviewDate)) {
          invalidFields.add('counselReviewDate is invalid or missing (\'$reviewDate\', expected YYYY-MM-DD)');
        }
        if (clearedTerritories.isEmpty ||
            clearedTerritories.any((t) => _placeholderValues.contains(t.toString().toUpperCase()))) {
          invalidFields.add('clearedTerritories is empty or contains placeholders');
        }

        if (evidenceDoc.isNotEmpty && rootDirectoryPath != null) {
          final docFile = File(p.join(rootDirectoryPath, evidenceDoc));
          if (!docFile.existsSync()) {
            invalidFields.add('evidenceDocument does not exist on disk at \'${docFile.path}\'');
          } else if (evidenceHash.isNotEmpty) {
            final computedHash = sha256.convert(docFile.readAsBytesSync()).toString().toUpperCase();
            if (computedHash != evidenceHash) {
              invalidFields.add(
                'evidenceHash mismatch for \'$evidenceDoc\' (expected: $evidenceHash, actual: $computedHash)',
              );
            }
          }
        }

        if (invalidFields.isNotEmpty) {
          blockedIssues.add(
            BlockedContentIssue(
              filePath: filePath,
              contentDescription: author,
              currentStatus: status,
              commercialRedistribution: commercialRedist,
              failureReason:
                  'Invalid or incomplete legal clearance evidence: ${invalidFields.join('; ')}',
              requiredDocumentationUpdates: [
                'Ensure all fields in \'legalClearance\' are complete, non-placeholder, and reference genuine legal opinions.',
              ],
            ),
          );
          continue;
        }
      }

      // Verify file presence and SHA-256 integrity on disk if rootDirectoryPath provided
      if (rootDirectoryPath != null && rawAsset.containsKey('sha256')) {
        final expectedHash = (rawAsset['sha256'] as String).trim().toUpperCase();
        final assetFile = File(p.join(rootDirectoryPath, filePath));
        if (!assetFile.existsSync()) {
          blockedIssues.add(
            BlockedContentIssue(
              filePath: filePath,
              contentDescription: author,
              currentStatus: status,
              commercialRedistribution: commercialRedist,
              failureReason: 'Physical asset file does not exist on disk at \'${assetFile.path}\'.',
              requiredDocumentationUpdates: [
                'Ensure \'$filePath\' exists in repository and has not been corrupted or moved.',
              ],
            ),
          );
        } else {
          final actualHash = sha256.convert(assetFile.readAsBytesSync()).toString().toUpperCase();
          if (actualHash != expectedHash) {
            blockedIssues.add(
              BlockedContentIssue(
                filePath: filePath,
                contentDescription: author,
                currentStatus: status,
                commercialRedistribution: commercialRedist,
                failureReason:
                    'Cryptographic SHA-256 mismatch (manifest: $expectedHash, actual disk: $actualHash).',
                requiredDocumentationUpdates: [
                  'Verify file integrity or update manifest sha256 after authoritative review.',
                ],
              ),
            );
          }
        }
      }

      // Verify recitations verified manifest for cleared audio recitations
      final isAudioRecitation = filePath.contains('Wikimedia Commons') ||
          (rawAsset['contentType']?.toString() ?? '').contains('Quran Audio Recitations');

      if (isAudioRecitation && commercialRedist && !reciterManifestValidated) {
        if (rootDirectoryPath != null) {
          reciterManifestValidated = true;
          _validateReciterManifest(
            rootDirectoryPath,
            blockedIssues,
            warnings,
          );
        }
      }
    }

    return ReleaseGateResult(
      isReleaseBuild: true,
      isCleared: blockedIssues.isEmpty,
      topLevelVerdict: topLevelVerdict,
      blockedIssues: blockedIssues,
      warnings: warnings,
    );
  }

  /// Convenience helper to validate from a manifest File on disk.
  static ReleaseGateResult validateFile(
    File manifestFile, {
    String? rootDirectoryPath,
    bool isReleaseBuild = true,
  }) {
    if (!manifestFile.existsSync()) {
      return ReleaseGateResult(
        isReleaseBuild: isReleaseBuild,
        isCleared: false,
        topLevelVerdict: 'FILE_NOT_FOUND',
        blockedIssues: [
          BlockedContentIssue(
            filePath: manifestFile.path,
            contentDescription: 'Content Sources Manifest',
            currentStatus: 'MISSING',
            commercialRedistribution: false,
            failureReason: 'Manifest file does not exist at \'${manifestFile.path}\'.',
            requiredDocumentationUpdates: [
              'Ensure \'licenses/content-sources.json\' exists.',
            ],
          ),
        ],
        warnings: const [],
      );
    }

    final effectiveRoot = rootDirectoryPath ?? manifestFile.parent.parent.path;
    try {
      final jsonContent = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
      return validate(
        manifest: jsonContent,
        rootDirectoryPath: effectiveRoot,
        isReleaseBuild: isReleaseBuild,
      );
    } catch (e) {
      return ReleaseGateResult(
        isReleaseBuild: isReleaseBuild,
        isCleared: false,
        topLevelVerdict: 'INVALID_JSON',
        blockedIssues: [
          BlockedContentIssue(
            filePath: manifestFile.path,
            contentDescription: 'Content Sources Manifest',
            currentStatus: 'CORRUPTED',
            commercialRedistribution: false,
            failureReason: 'Failed to parse JSON: $e',
            requiredDocumentationUpdates: [
              'Fix JSON syntax errors in \'licenses/content-sources.json\'.',
            ],
          ),
        ],
        warnings: const [],
      );
    }
  }

  static bool _isValidIsoDate(String dateStr) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(dateStr)) return false;
    try {
      final parsed = DateTime.parse(dateStr);
      final now = DateTime.now();
      // Allow slight clock skew (+1 day) but not future years
      if (parsed.isAfter(now.add(const Duration(days: 1)))) return false;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Validates the verified reciter provenance manifest (licenses/quran-recitations-verified-manifest.json).
  /// Enforces fail-closed verification: catalog expectations cannot substitute for missing or
  /// mismatched upstream license metadata.
  static void _validateReciterManifest(
    String rootDirectoryPath,
    List<BlockedContentIssue> blockedIssues,
    List<String> warnings,
  ) {
    final manifestPath = p.join(rootDirectoryPath, 'licenses', 'quran-recitations-verified-manifest.json');
    final manifestFile = File(manifestPath);

    if (!manifestFile.existsSync()) {
      blockedIssues.add(
        BlockedContentIssue(
          filePath: 'licenses/quran-recitations-verified-manifest.json',
          contentDescription: 'Quran Recitations Verified Manifest',
          currentStatus: 'MISSING',
          commercialRedistribution: false,
          failureReason: 'Verified recitations provenance manifest does not exist at \'$manifestPath\'.',
          requiredDocumentationUpdates: [
            'Generate \'licenses/quran-recitations-verified-manifest.json\' from audited Wikimedia Commons source data.',
          ],
        ),
      );
      return;
    }

    Map<String, dynamic> manifestData;
    try {
      manifestData = jsonDecode(manifestFile.readAsStringSync()) as Map<String, dynamic>;
    } catch (e) {
      blockedIssues.add(
        BlockedContentIssue(
          filePath: 'licenses/quran-recitations-verified-manifest.json',
          contentDescription: 'Quran Recitations Verified Manifest',
          currentStatus: 'INVALID_JSON',
          commercialRedistribution: false,
          failureReason: 'Failed to parse verified recitations manifest: $e',
          requiredDocumentationUpdates: [
            'Fix JSON syntax errors in \'licenses/quran-recitations-verified-manifest.json\'.',
          ],
        ),
      );
      return;
    }

    final rawReciters = manifestData['reciters'] as List<dynamic>? ?? [];
    if (rawReciters.isEmpty) {
      blockedIssues.add(
        const BlockedContentIssue(
          filePath: 'licenses/quran-recitations-verified-manifest.json',
          contentDescription: 'Quran Reciters List',
          currentStatus: 'EMPTY',
          commercialRedistribution: false,
          failureReason: 'Verified recitations manifest contains no reciters.',
          requiredDocumentationUpdates: [
            'Ensure verified reciters are populated in \'licenses/quran-recitations-verified-manifest.json\'.',
          ],
        ),
      );
      return;
    }

    int unknownLicenseCount = 0;
    int mismatchedLicenseCount = 0;
    int non200UrlCount = 0;
    int invalidUrlCount = 0;
    final issueDetails = <String>[];

    for (final rawReciter in rawReciters) {
      if (rawReciter is! Map<String, dynamic>) continue;
      final reciterId = rawReciter['reciterId'] as String? ?? 'unknown';
      final reciterName = rawReciter['name'] as String? ?? reciterId;
      final recordings = rawReciter['recordings'] as List<dynamic>? ?? [];

      for (final rawRec in recordings) {
        if (rawRec is! Map<String, dynamic>) continue;
        final surah = rawRec['surahNumber'] as int? ?? 0;
        final verifiedLic = (rawRec['verifiedLicense'] as String? ?? '').trim();
        final httpStatus = rawRec['httpStatus'] as int? ?? 0;
        final filePageUrl = rawRec['canonicalFilePageUrl'] as String? ?? '';
        final mediaUrl = rawRec['canonicalMediaUrl'] as String? ?? '';

        // 1. Check for missing or unknown license
        final isUnknown = verifiedLic.isEmpty ||
            _placeholderValues.contains(verifiedLic.toUpperCase()) ||
            verifiedLic.toUpperCase() == 'UNKNOWN' ||
            verifiedLic.toUpperCase().contains('UNVERIFIED');

        if (isUnknown) {
          unknownLicenseCount++;
          issueDetails.add('Surah $surah ($reciterName): missing or unknown upstream license (\'$verifiedLic\')');
          continue;
        }

        // 2. Check supported license
        final normLic = verifiedLic.toUpperCase();
        final isSupported = normLic.contains('CC0') || normLic.contains('CC BY-SA');
        if (!isSupported) {
          mismatchedLicenseCount++;
          issueDetails.add('Surah $surah ($reciterName): unsupported or mismatched license (\'$verifiedLic\')');
        }

        // 3. HTTP status check
        if (httpStatus != 200) {
          non200UrlCount++;
          issueDetails.add('Surah $surah ($reciterName): non-200 HTTP status ($httpStatus)');
        }

        // 4. URL format checks
        if (!filePageUrl.startsWith('https://commons.wikimedia.org/wiki/File:') ||
            filePageUrl.contains(' ') ||
            RegExp(r'[\u0600-\u06FF]').hasMatch(filePageUrl)) {
          invalidUrlCount++;
          issueDetails.add('Surah $surah ($reciterName): invalid or unencoded canonical file page URL (\'$filePageUrl\')');
        }

        if (!mediaUrl.startsWith('https://upload.wikimedia.org/wikipedia/commons/') ||
            mediaUrl.contains(' ')) {
          invalidUrlCount++;
          issueDetails.add('Surah $surah ($reciterName): invalid media URL (\'$mediaUrl\')');
        }
      }
    }

    if (unknownLicenseCount > 0 || mismatchedLicenseCount > 0 || non200UrlCount > 0 || invalidUrlCount > 0) {
      final reasons = <String>[];
      if (unknownLicenseCount > 0) {
        reasons.add('$unknownLicenseCount recordings have missing or unknown upstream licenses (catalog expectation cannot substitute for missing upstream metadata)');
      }
      if (mismatchedLicenseCount > 0) {
        reasons.add('$mismatchedLicenseCount recordings have unsupported or mismatched licenses');
      }
      if (non200UrlCount > 0) {
        reasons.add('$non200UrlCount recordings returned non-200 HTTP status');
      }
      if (invalidUrlCount > 0) {
        reasons.add('$invalidUrlCount recordings have invalid canonical or media URLs');
      }

      blockedIssues.add(
        BlockedContentIssue(
          filePath: 'licenses/quran-recitations-verified-manifest.json',
          contentDescription: 'Quran Recitations Provenance Manifest',
          currentStatus: unknownLicenseCount > 0 ? 'UNKNOWN_LICENSES_DETECTED' : 'UNVERIFIED_RECORDINGS',
          commercialRedistribution: false,
          failureReason: 'Reciter provenance verification failed: ${reasons.join("; ")}. Sample issues: ${issueDetails.take(5).join("; ")}',
          requiredDocumentationUpdates: [
            'Regenerate \'licenses/quran-recitations-verified-manifest.json\' with verified upstream metadata from Wikimedia Commons API.',
            'Ensure every recording has verifiedLicense matching upstream API metadata and HTTP 200 status.',
          ],
        ),
      );
    }
  }
}
