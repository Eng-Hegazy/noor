// Reciter catalog and URL resolvers powered by Quran Foundation Content CDN (verses.quran.com).
//
// Official references:
// - Ayah-by-ayah audio API: https://api-docs.quran.com/docs/content_apis_versioned/4.0.0/recitation-audio-files/
// - Reciter catalog API: https://api-docs.quran.com/docs/content_apis_versioned/4.0.0/recitations/
// - Quran Foundation Developer Terms: https://api-docs.quran.com/legal/developer-terms/
// - Published Quran.com reciter list: https://quran.com/en/reciters
//
// Architecture & Credential Governance:
// - NOOR uses a local compiled Dart catalog and constructs direct HTTPS media URLs to Quran Foundation's
//   public CDN (`https://verses.quran.com/...`) for audio playback in ExoPlayer / just_audio.
// - NOOR does NOT query the new REST API (`https://apis.quran.foundation/content/api/v4`) at runtime,
//   and therefore does NOT package or require any confidential client secrets or auth tokens (`x-client-id`, `x-auth-token`).
//   Zero secrets or private tokens are embedded in client binaries or Git history.
//
// Legal Governance & Rights Distinction:
// - Governed by Quran Foundation Developer Terms of Service (last updated 2026-10-11).
// - Section 2.1 & 2.2: Grants non-exclusive permission to display/stream QF Content to end users
//   inside Applications, including commercial applications, without sublicensing or reselling raw data.
// - Rights Separation: Permission from Quran Foundation to access its API/CDN does NOT independently
//   prove that Quran Foundation holds copyright or sublicensing rights to the underlying sound recordings
//   (e.g., historical radio broadcasts or private studio recordings).
// - Section 8.1 (Disclaimers): APIs and content are provided "AS IS" without warranty of any kind.
//   QF explicitly disclaims all warranties, including merchantability, fitness for a particular purpose,
//   non-infringement, and accuracy. No source may be characterized as "100% legally cleared".
// - Section 9 (Indemnification): Developer agrees to defend, indemnify, and hold harmless QF against
//   third-party claims arising from the Application or content misuse.
// - Section 3.1: Developer must NOT cache or store QF Content longer than 1 week (7 days) without Content Sync.
//   Accordingly, NOOR reciters are configured as `isStreamingOnly: true` (transient playback buffers; no permanent offline files).
// - Attribution Distinction: Explicit crediting requirements in Developer Terms apply specifically to
//   social-media videos (Section 2.2) and bundling font files / Mushaf images (Section 3.1), along with the
//   prohibition against misleading users about data provenance (Section 3.1). Displaying Quran Foundation
//   attribution for audio playback in NOOR is an engineering and ethical Best Practice to maintain transparency,
//   distinguished from a literal contractual clause specific to audio streaming.
// - Mirror Provenance Policy: Reciters routing through third-party mirrors (`mirrors.quranicaudio.com/everyayah/`)
//   without documented copyright authorization from rights holders (e.g. Al-Husary, Al-Tablawi) are disabled
//   from the cleared active catalog.

import '../../data/content_providers/audio_provider.dart';

class QuranFoundationCatalog {
  QuranFoundationCatalog._();

  static const String cdnBaseUrl = 'https://verses.quran.com/';
  static const String developerTermsUrl = 'https://api-docs.quran.com/legal/developer-terms/';
  static const String licenseNotice =
      'Quran Foundation Content API Display Grant (Unverified Recording Copyright)';
  static const String sourceAttribution = 'Quran Foundation Content API (api.quran.com)';

  /// Architecture Notice:
  static const String architectureNotice =
      'NOOR uses a compiled local catalog with direct HTTPS CDN streaming URLs (verses.quran.com) '
      'with zero runtime client secrets. No runtime REST API calls requiring confidential client secrets '
      'or auth tokens are executed.';

  /// Legal Terms Record (Terms updated 2026-10-11, retrieved 2026-10-21):
  static const String asIsWarrantyDisclaimer =
      'Section 8.1: APIs and content are provided "AS IS" without warranty of any kind. '
      'Quran Foundation disclaims all warranties, express or implied, including merchantability, '
      'fitness for a particular purpose, non-infringement, and accuracy. '
      'QF terms authorize API access and display but do not establish third-party recording clearance.';

  static const String revocabilityClause =
      'Section 5 & 6: Quran Foundation reserves the right to suspend or revoke API access immediately '
      'and without liability upon breach or to protect its systems, users, or Quran integrity. '
      'Upon termination, all licenses cease and cached content must be deleted.';

  static const String developerIndemnityClause =
      'Section 9: Developer agrees to defend, indemnify, and hold harmless Quran Foundation and its '
      'affiliates against third-party claims arising from application use or content misuse.';

  static const String attributionDistinctionClause =
      'Section 3.1 & 2.2: Terms mandate attribution for social-media videos and bundled fonts/images, '
      'and prohibit misleading users about data provenance. Audio player attribution is rendered as a '
      'best-practice compliance measure for source transparency.';

  static const String credentialPolicy =
      'NOOR uses direct CDN media streaming without client secrets. '
      'Zero private credentials, client secrets, or auth tokens are embedded in client binaries or repository.';

  static const String offlineDownloadPolicy =
      'Offline persistent audio downloads are prohibited from regular API responses (Section 3.1 & Content Sync rules). '
      'All QF recitations are streaming-only via transient playback buffers.';

  /// Parses a recitations catalog JSON payload from `/api/v4/resources/recitations`.
  /// Returns a normalized list of reciter summary items.
  static List<Map<String, dynamic>> parseRecitationsCatalog(Map<String, dynamic> json) {
    final rawList = json['recitations'] as List<dynamic>? ?? [];
    final List<Map<String, dynamic>> parsed = [];
    for (final item in rawList) {
      if (item is Map<String, dynamic>) {
        final id = item['id'] as int? ?? 0;
        final reciterName = item['reciter_name'] as String? ?? '';
        final style = item['style'] as String? ?? 'Murattal';
        final translatedObj = item['translated_name'];
        final String translatedName;
        if (translatedObj is Map<String, dynamic>) {
          translatedName = translatedObj['name'] as String? ?? reciterName;
        } else {
          translatedName = reciterName;
        }

        parsed.add({
          'id': id,
          'reciter_name': reciterName,
          'style': style,
          'translated_name': translatedName,
        });
      }
    }
    return parsed;
  }

  static final List<int> all114Surahs = List<int>.generate(114, (i) => i + 1);

  // Reciter 1: Abdur-Rahman as-Sudais (Murattal) [QF ID 3]
  static const Reciter sudaisReciter = Reciter(
    id: 'qf_sudais',
    name: 'Abdur-Rahman as-Sudais',
    nameArabic: 'عبد الرحمن السديس (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1100,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 2: Abu Bakr al-Shatri [QF ID 4]
  static const Reciter shatriReciter = Reciter(
    id: 'qf_shatri',
    name: 'Abu Bakr al-Shatri',
    nameArabic: 'أبو بكر الشاطري (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '128 kbps (QF CDN)',
    estimatedSizeMb: 950,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 3: Hani ar-Rifai [QF ID 5]
  static const Reciter rifaiReciter = Reciter(
    id: 'qf_rifai',
    name: 'Hani ar-Rifai',
    nameArabic: 'هاني الرفاعي (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1100,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 4: Sa'ud ash-Shuraym [QF ID 10]
  static const Reciter shuraymReciter = Reciter(
    id: 'qf_shuraym',
    name: 'Sa\'ud ash-Shuraym',
    nameArabic: 'سعود الشريم (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '128 kbps (QF CDN)',
    estimatedSizeMb: 950,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 5: Mishari Rashid al-Afasy [QF ID 7]
  static const Reciter alafasyReciter = Reciter(
    id: 'qf_alafasy',
    name: 'Mishari Rashid al-Afasy',
    nameArabic: 'مشاري راشد العفاسي (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '128 kbps (QF CDN)',
    estimatedSizeMb: 1050,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 6: AbdulBaset AbdulSamad (Murattal) [QF ID 2]
  static const Reciter abdulbasetMurattalReciter = Reciter(
    id: 'qf_abdulbaset_murattal',
    name: 'AbdulBaset AbdulSamad (Murattal)',
    nameArabic: 'عبد الباسط عبد الصمد (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1200,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 7: AbdulBaset AbdulSamad (Mujawwad) [QF ID 1]
  static const Reciter abdulbasetMujawwadReciter = Reciter(
    id: 'qf_abdulbaset_mujawwad',
    name: 'AbdulBaset AbdulSamad (Mujawwad)',
    nameArabic: 'عبد الباسط عبد الصمد (مجود)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1300,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 8: Mohamed Siddiq al-Minshawi (Murattal) [QF ID 9]
  static const Reciter minshawiMurattalReciter = Reciter(
    id: 'qf_minshawi_murattal',
    name: 'Mohamed Siddiq al-Minshawi (Murattal)',
    nameArabic: 'محمد صديق المنشاوي (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1100,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 9: Mohamed Siddiq al-Minshawi (Mujawwad) [QF ID 8]
  static const Reciter minshawiMujawwadReciter = Reciter(
    id: 'qf_minshawi_mujawwad',
    name: 'Mohamed Siddiq al-Minshawi (Mujawwad)',
    nameArabic: 'محمد صديق المنشاوي (مجود)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '192 kbps (QF CDN)',
    estimatedSizeMb: 1250,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 10: Mahmoud Khalil Al-Husary (Murattal) [QF ID 6]
  static const Reciter husaryReciter = Reciter(
    id: 'qf_husary',
    name: 'Mahmoud Khalil Al-Husary (Murattal)',
    nameArabic: 'محمود خليل الحصري (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '64 kbps (QF Mirror)',
    estimatedSizeMb: 600,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 11: Mahmoud Khalil Al-Husary (Muallim) [QF ID 12]
  static const Reciter husaryMuallimReciter = Reciter(
    id: 'qf_husary_muallim',
    name: 'Mahmoud Khalil Al-Husary (Muallim)',
    nameArabic: 'محمود خليل الحصري (المعلم - تعليم وترديد)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '128 kbps (QF Mirror)',
    estimatedSizeMb: 1100,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  // Reciter 12: Mohamed al-Tablawi [QF ID 11]
  static const Reciter tablawiReciter = Reciter(
    id: 'qf_tablawi',
    name: 'Mohamed al-Tablawi',
    nameArabic: 'محمد محمود الطبلاوي (مرتل)',
    sourceName: sourceAttribution,
    sourceAttributionUrl: developerTermsUrl,
    quality: '128 kbps (QF Mirror)',
    estimatedSizeMb: 1050,
    isPartialCollection: false,
    availableSurahs: null,
    defaultLicense: licenseNotice,
    defaultLicenseUrl: developerTermsUrl,
    supportsAyahPlayback: true,
    supportsFullSurahPlayback: false,
    isStreamingOnly: true,
    isLicenseVerified: false,
  );

  /// All Quran Foundation reciters have unresolved master sound recording rights
  /// and are strictly disabled from the active cleared catalog. Zero QF reciters are cleared.
  static const List<Reciter> clearedReciters = [];

  /// The 12 candidate verse-by-verse reciters cataloged from Quran Foundation Content API,
  /// all disabled from selection and playback due to unresolved recording rights.
  static const List<Reciter> disabledUnresolvedReciters = [
    sudaisReciter,
    shatriReciter,
    rifaiReciter,
    shuraymReciter,
    alafasyReciter,
    minshawiMurattalReciter,
    minshawiMujawwadReciter,
    abdulbasetMurattalReciter,
    abdulbasetMujawwadReciter,
    husaryReciter,
    husaryMuallimReciter,
    tablawiReciter,
  ];

  /// Raw theoretical CDN endpoint URL construction for auditing/verification.
  static String formatAyahCdnUrl(String reciterId, int surahNumber, int ayahNumber) {
    final s = surahNumber.toString().padLeft(3, '0');
    final a = ayahNumber.toString().padLeft(3, '0');
    final filename = '$s$a.mp3';

    switch (reciterId) {
      case 'qf_sudais':
        return '${cdnBaseUrl}Sudais/mp3/$filename';
      case 'qf_shatri':
        return '${cdnBaseUrl}Shatri/mp3/$filename';
      case 'qf_rifai':
        return '${cdnBaseUrl}Rifai/mp3/$filename';
      case 'qf_shuraym':
        return '${cdnBaseUrl}Shuraym/mp3/$filename';
      case 'qf_alafasy':
        return '${cdnBaseUrl}Alafasy/mp3/$filename';
      case 'qf_abdulbaset_murattal':
        return '${cdnBaseUrl}AbdulBaset/Murattal/mp3/$filename';
      case 'qf_abdulbaset_mujawwad':
        return '${cdnBaseUrl}AbdulBaset/Mujawwad/mp3/$filename';
      case 'qf_minshawi_murattal':
        return '${cdnBaseUrl}Minshawi/Murattal/mp3/$filename';
      case 'qf_minshawi_mujawwad':
        return '${cdnBaseUrl}Minshawi/Mujawwad/mp3/$filename';
      case 'qf_husary':
      case 'qf_husary_muallim':
      case 'qf_tablawi':
        throw ArgumentError(
          'Reciter \'$reciterId\' is disabled: audio passes through third-party mirror '
          '(mirrors.quranicaudio.com/everyayah/) without documented copyright holder authorization.',
        );
      default:
        throw ArgumentError('Unsupported Quran Foundation reciter: $reciterId');
    }
  }

  /// Resolves the playback URL for a given ayah. Because all Quran Foundation reciters
  /// have unresolved master recording rights, this method throws [AudioLicensingException]
  /// fail-closed for any playback request.
  static String getAyahUrl(String reciterId, int surahNumber, int ayahNumber) {
    throw AudioLicensingException(
      'Quran Foundation reciter \'$reciterId\' has unresolved master sound recording rights '
      'and is disabled fail-closed from playback and selection. QF Developer Terms Section 8.1 disclaims all '
      'warranties of non-infringement ("AS IS"), and master phonogram copyright clearance has not been established.',
    );
  }

  /// Verification status of reciters disabled due to unverified third-party mirror provenance:
  /// Audio files for these reciters route to `mirrors.quranicaudio.com/everyayah/` rather than
  /// Quran Foundation's direct CDN (`verses.quran.com/`). Without written copyright permission
  /// from the underlying rights holders (e.g. Egyptian Radio / Sono Cairo / reciters\' estates),
  /// they are strictly disabled from the active cleared catalog.
  static const Map<String, String> disabledUnverifiedMirrorRecitersStatus = {
    'qf_husary': 'Disabled: audio routes to third-party mirror (mirrors.quranicaudio.com/everyayah/Husary_64kbps/) without documented copyright holder authorization.',
    'qf_husary_muallim': 'Disabled: audio routes to third-party mirror (mirrors.quranicaudio.com/everyayah/Husary_Muallim_128kbps/) without documented copyright holder authorization.',
    'qf_tablawi': 'Disabled: audio routes to third-party mirror (mirrors.quranicaudio.com/everyayah/Mohammad_al_Tablaway_128kbps/) without documented copyright holder authorization.',
  };

  /// Verification status of additional requested reciters not available in QF v4 verse-by-verse API:
  /// - Ahmed Al-Ajmy: Available on Quran.com CDN as whole-chapter MP3s (`download.quranicaudio.com/quran/ahmed_ibn_ali_al-ajamy/`) in beta; no verse-by-verse API.
  /// - Saad al-Ghamdi: Whole-chapter MP3s only (`download.quranicaudio.com/quran/sa3d_al-ghamdi/complete/`) in beta.
  /// - Maher al-Muaiqly: Whole-chapter MP3s only (`download.quranicaudio.com/quran/maher_almu3aiqly/year1440/`) in beta.
  /// - Khalifah Al Tunaiji: Whole-chapter MP3s only (`download.quranicaudio.com/quran/khalefa_al_tunaeji/`) in beta.
  /// - Abdullah Ali Jabir: Whole-chapter MP3s only (`download.quranicaudio.com/quran/abdullaah_3alee_jaabir/`) in beta.
  /// - Bandar Baleela: Whole-chapter MP3s only (`download.quranicaudio.com/quran/bandar_baleela/complete/`) in beta.
  /// - Yasser Ad Dussary: Whole-chapter MP3s only (`download.quranicaudio.com/quran/yasser_ad-dussary/`) with timing segments in beta.
  static const Map<String, String> candidateWholeSurahRecitersStatus = {
    'ahmed_alajmy': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'saad_alghamdi': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'maher_almuaiqly': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'khalifah_altunaiji': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'abdullah_ali_jabir': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'bandar_baleela': 'Whole-chapter audio only on Quran.com CDN (beta). No verse-by-verse endpoints in QF v4 Content API.',
    'yasser_ad_dussary': 'Whole-chapter audio only on Quran.com CDN with experimental segment timings. No verse-by-verse endpoints in QF v4 Content API.',
  };
}
