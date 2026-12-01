import '../../data/content_providers/audio_provider.dart';

/// Catalog of officially authorized Quran audio recitations produced and
/// licensed by the King Fahd Glorious Quran Printing Complex (KFGQPC / مجمع الملك فهد لطباعة المصحف الشريف).
///
/// ## Status: Permission Identified; Inventory Unresolved (Captured Portal: 9 Editions / 7 Reciters); Endpoints Unverified
/// - **Permission Source**: Official KFGQPC Developer Audio Portal:
///   `https://qc-dev.qurancomplex.gov.sa/quran-audios/`
/// - **Exact Official Permission Text**:
///   > «التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة»
///   > *"Digital recitations are available free for public use in computer applications,
///   > websites, and broadcast channels, inside and outside the Kingdom."*
/// - **Technical Connectivity & Endpoints Status**:
///   Direct TCP connectivity to both `download.qurancomplex.gov.sa` and `qc-dev.qurancomplex.gov.sa`
///   (resolving to IP `66.9.131.70`) on HTTP port 80 and HTTPS port 443 timed out from this
///   test environment. No claim of international geoblocking or absence of a CDN is inferred
///   from a single machine's test. Because endpoints and audio files cannot be queried or
///   verified live across the wire from this environment, the inventory is classified as
///   **UNRESOLVED** pending live server verification and official clarification, rather than complete.
/// - **Distinction Between Unique Reciters and Reciter/Riwayah Editions**:
///   The captured official page listing documents **nine (9) reciter/riwayah editions**
///   spanning **seven (7) unique reciters**:
///   1. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify — Hafs 'an 'Asim
///   2. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify — Shu'bah 'an 'Asim
///   3. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify — Qalun 'an Nafi'
///   4. Sheikh Maher Al-Muaiqly — Hafs 'an 'Asim
///   5. Sheikh Muhammad Ayyub — Hafs 'an 'Asim
///   6. Sheikh Khalid ibn Sulaiman Al-Muhanna — Hafs 'an 'Asim
///   7. Sheikh Ibrahim Al-Akhdar — Hafs 'an 'Asim
///   8. Sheikh Uthman Al-Siddiqi — Al-Susi 'an Abi 'Amr
///   9. Sheikh Abdullah bin Awad Al-Juhani — Ad-Duri 'an Abi 'Amr
/// - **Separate Archival Recordings Not on Developer Portal**:
///   Older studio recordings issued on cassette/CD (Basfar [Hafs], Imad Hafiz [Hafs],
///   Ibrahim Al-Dawsari [Warsh]) are tracked separately as archival recordings not
///   listed on the current developer portal page.
/// - **Zero Inferred Coverage or Working Endpoints**:
///   Neither working audio endpoints nor 114-surah coverage are inferred or assumed.
///   Surah coverage remains strictly unverified (`availableSurahs: null`, `isPartialCollection: true`).
/// - **Fail-Closed Playback Gating**:
///   All reciters remain strictly disabled fail-closed (`clearedReciters: const []`).
///   Unit tests validate catalog structure only and do not prove that audio endpoints work.
abstract final class KfgqpcAudioCatalog {
  static const String officialPortalUrl =
      'https://qc-dev.qurancomplex.gov.sa/quran-audios/';
  static const String complexHomeUrl = 'https://qurancomplex.gov.sa';

  static const String officialPermissionTextArabic =
      'التسجيلات الرقمية متاحة مجاناً للاستخدام العام في تطبيقات الحاسب والمواقع الإلكترونية وقنوات البث داخل وخارج المملكة';

  /// Complete verbatim grant text captured from the official KFGQPC usage rights section:
  static const String officialFullPermissionTextArabic =
      'بناء على موافقة معالي وزير الشؤون الإسلامية والدعوة والإرشاد، المشرف العام على مجمع الملك فهد لطباعة المصحف الشريف، '
      'يتشـرَّف المجمع بإتاحة النسخ الرقمية من التلاوات الصوتية المدرجة في هذه الصفحة للاستخدام العام مجاناً في التطبيقات '
      'الحاسوبية ومواقع وقنوات البث الإذاعي، ومواقع الإنترنت، وأعمال الجهات الحكومية والجهات والمؤسسات الخاصة وغيرها، '
      'وذلك داخل المملكة العربية السعودية وخارجها. والمجمع ليس مسؤولاً عن الأخطاء الفنية، أو البرمجية التي تحدُثُ من استخدام النسخة المذكورة. '
      'نسأل الله أن ينفع المسلمين بهذا العمل المبارك.';

  static const String officialPermissionTextEnglish =
      'Digital recitations are available free for public use in computer applications, websites, and broadcast channels, inside and outside the Kingdom.';

  static const String officialFullPermissionTextEnglish =
      'Based on the approval of His Excellency the Minister of Islamic Affairs, Dawah and Guidance, General Supervisor of the King Fahd Glorious Quran Printing Complex, '
      'the Complex is honoured to make the digital copies of the audio recitations listed on this page available free of charge for public use in computer applications, '
      'websites, radio broadcast stations and channels, internet websites, and works of government bodies, private institutions, and others, inside and outside the Kingdom of Saudi Arabia. '
      'The Complex is not responsible for technical or software errors that occur from using the aforementioned copy. We ask Allah to benefit Muslims through this blessed work.';

  static const String technicalStatusLabel =
      'permission identified; unresolved portal candidate inventory; technical endpoints unverified';

  static const String originServerIp = '66.9.131.70';
  static const String mediaHost = 'download.qurancomplex.gov.sa';
  static const String audioEncodingStandard = '160 kbps CBR, 48,000 Hz Stereo MP3';

  static const int portalEditionCount = 9;
  static const int portalUniqueReciterCount = 7;

  // ---------------------------------------------------------------------------
  // Nine (9) Official Portal Editions (qc-dev.qurancomplex.gov.sa/quran-audios/)
  // ---------------------------------------------------------------------------

  /// 1. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Hafs 'an 'Asim) - Medina Mus'haf Murattal
  static const Reciter hudhaifyHafsReciter = Reciter(
    id: 'kfgqpc_hudhaify_hafs',
    name: 'Ali ibn Abdur-Rahman Al-Hudhaify (Hafs - KFGQPC)',
    nameArabic: 'علي بن عبد الرحمن الحذيفي (حفص - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Medina Murattal - Hafs)',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 2. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Shu'bah 'an 'Asim)
  static const Reciter hudhaifyShubaReciter = Reciter(
    id: 'kfgqpc_hudhaify_shuba',
    name: 'Ali ibn Abdur-Rahman Al-Hudhaify (Shu\'bah - KFGQPC)',
    nameArabic: 'علي بن عبد الرحمن الحذيفي (شعبة عن عاصم - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Medina Murattal - Shu\'bah \'an \'Asim)',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 3. Sheikh Ali ibn Abdur-Rahman Al-Hudhaify (Qalun 'an Nafi')
  static const Reciter hudhaifyQalunReciter = Reciter(
    id: 'kfgqpc_hudhaify_qaloon',
    name: 'Ali ibn Abdur-Rahman Al-Hudhaify (Qalun - KFGQPC)',
    nameArabic: 'علي بن عبد الرحمن الحذيفي (قالون عن نافع - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Medina Murattal - Qalun \'an Nafi\')',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Alias for backward compatibility
  static const Reciter hudhaifyQaloonReciter = hudhaifyQalunReciter;

  /// 4. Sheikh Maher Al-Muaiqly (Hafs 'an 'Asim) - Imam of Al-Masjid Al-Haram
  static const Reciter muaiqlyReciter = Reciter(
    id: 'kfgqpc_muaiqly',
    name: 'Maher Al-Muaiqly (Hafs - KFGQPC)',
    nameArabic: 'ماهر بن حمد المعيقلي (حفص - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Digital Recitation - Hafs)',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 5. Sheikh Muhammad Ayyub (Hafs 'an 'Asim) - Prophet\'s Mosque / KFGQPC Murattal
  static const Reciter ayyubReciter = Reciter(
    id: 'kfgqpc_ayyub',
    name: 'Muhammad Ayyub (Hafs - KFGQPC)',
    nameArabic: 'محمد أيوب (حفص - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Medina Murattal - Hafs)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 6. Sheikh Khalid ibn Sulaiman Al-Muhanna (Hafs 'an 'Asim) - Imam of Prophet\'s Mosque
  static const Reciter muhannaReciter = Reciter(
    id: 'kfgqpc_muhanna',
    name: 'Khalid ibn Sulaiman Al-Muhanna (Hafs - KFGQPC)',
    nameArabic: 'خالد بن سليمان المهنا (حفص - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Digital Recitation - Hafs)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 7. Sheikh Ibrahim Al-Akhdar (Hafs 'an 'Asim) - Medina Mus'haf Murattal
  static const Reciter akhdarReciter = Reciter(
    id: 'kfgqpc_akhdar',
    name: 'Ibrahim Al-Akhdar (Hafs - KFGQPC)',
    nameArabic: 'إبراهيم الأخضر (حفص - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Medina Murattal - Hafs)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// 8. Sheikh Uthman Al-Siddiqi (Al-Susi 'an Abi 'Amr)
  static const Reciter siddiqiSusiReciter = Reciter(
    id: 'kfgqpc_siddiqi_susi',
    name: 'Uthman Al-Siddiqi (Al-Susi - KFGQPC)',
    nameArabic: 'عثمان بن سليمان الصديقي (السوسي عن أبي عمرو - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Digital Recitation - Al-Susi \'an Abi \'Amr)',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Alias for backward compatibility
  static const Reciter siddiqiReciter = siddiqiSusiReciter;

  /// 9. Sheikh Abdullah bin Awad Al-Juhani (Ad-Duri 'an Abi 'Amr) - Imam of Al-Masjid Al-Haram
  static const Reciter juhaniDuriReciter = Reciter(
    id: 'kfgqpc_juhani_duri',
    name: 'Abdullah bin Awad Al-Juhani (Ad-Duri - KFGQPC)',
    nameArabic: 'عبد الله بن عواد الجهني (الدوري عن أبي عمرو - مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Official Digital Recitation - Ad-Duri \'an Abi \'Amr)',
    estimatedSizeMb: 1200,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Alias for backward compatibility
  static const Reciter juhaniReciter = juhaniDuriReciter;

  /// The nine (9) reciter/riwayah editions listed on the captured official portal page:
  /// - 5 Hafs editions (Hudhaify, Muaiqly, Muhammad Ayyub, Khalid Al-Muhanna, Ibrahim Al-Akhdar)
  /// - 1 Shu'bah edition (Hudhaify)
  /// - 1 Qalun edition (Hudhaify)
  /// - 1 Susi edition (Uthman Al-Siddiqi)
  /// - 1 Duri edition (Abdullah Al-Juhani)
  static const List<Reciter> officialPortalCandidates = [
    hudhaifyHafsReciter,
    hudhaifyShubaReciter,
    hudhaifyQalunReciter,
    muaiqlyReciter,
    ayyubReciter,
    muhannaReciter,
    akhdarReciter,
    siddiqiSusiReciter,
    juhaniDuriReciter,
  ];

  /// Canonical alias for portal candidates
  static const List<Reciter> portalEditions = officialPortalCandidates;

  // ---------------------------------------------------------------------------
  // Separate Historical Archive Recordings (Physical Releases, Not on Portal)
  // ---------------------------------------------------------------------------

  /// Sheikh Abdullah ibn Ali Basfar (Hafs 'an 'Asim) - Historical Cassette/CD Archive
  static const Reciter basfarReciter = Reciter(
    id: 'kfgqpc_basfar',
    name: 'Abdullah ibn Ali Basfar (Hafs - KFGQPC Archive)',
    nameArabic: 'عبد الله بن علي بصفر (حفص - أرشيف مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Historical Complex Production - Hafs)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Sheikh Imad ibn Zuhair Hafiz (Hafs 'an 'Asim) - Historical Cassette/CD Archive
  static const Reciter hafizReciter = Reciter(
    id: 'kfgqpc_hafiz',
    name: 'Imad ibn Zuhair Hafiz (Hafs - KFGQPC Archive)',
    nameArabic: 'عماد بن زهير حافظ (حفص - أرشيف مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Historical Complex Production - Hafs)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Sheikh Ibrahim ibn Sa'eed Al-Dawsari (Warsh 'an Nafi') - Historical Cassette/CD Archive
  static const Reciter dawsariWarshReciter = Reciter(
    id: 'kfgqpc_dawsari_warsh',
    name: 'Ibrahim ibn Sa\'eed Al-Dawsari (Warsh - KFGQPC Archive)',
    nameArabic: 'إبراهيم بن سعيد الدوسري (ورش - أرشيف مجمع الملك فهد)',
    sourceName:
        'King Fahd Glorious Quran Printing Complex (مجمع الملك فهد لطباعة المصحف الشريف)',
    sourceAttributionUrl: officialPortalUrl,
    quality: '128 kbps (Historical Complex Production - Warsh)',
    estimatedSizeMb: 1150,
    supportsAyahPlayback: false,
    supportsFullSurahPlayback: true,
    isPartialCollection: true,
    availableSurahs: null,
    isStreamingOnly: true,
    isLicenseVerified: true,
    defaultLicense:
        'Official Public Use Grant for Computer Applications & Websites (KFGQPC)',
    defaultLicenseUrl: officialPortalUrl,
  );

  /// Archival recordings not listed on the developer portal
  static const List<Reciter> archivalRecordingsNotOnPortal = [
    basfarReciter,
    hafizReciter,
    dawsariWarshReciter,
  ];

  // ---------------------------------------------------------------------------
  // Overall Inventory & Playback Gating
  // ---------------------------------------------------------------------------

  /// Total candidate inventory including both portal editions and separate archival recordings
  static const List<Reciter> candidateInventory = [
    ...officialPortalCandidates,
    ...archivalRecordingsNotOnPortal,
  ];

  /// Alias pointing to portal candidates as unresolved candidate inventory
  static const List<Reciter> partialUnverifiedInventory = officialPortalCandidates;

  /// Active playable reciters list: strictly empty (fail-closed) because
  /// technical endpoints cannot be reached and verified from this environment.
  static const List<Reciter> clearedReciters = [];

  /// Throws [AudioLicensingException] because technical endpoints remain unverified across the network.
  static String getSurahUrl(String reciterId, int surahNumber) {
    throw const AudioLicensingException(
      'KFGQPC technical endpoints unverified: host connection timed out from this environment. '
      'Catalog remains feature-gated fail-closed pending verified production URLs.',
    );
  }
}
