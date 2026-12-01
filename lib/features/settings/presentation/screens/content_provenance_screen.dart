import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';

class ProvenanceItem {
  final String titleAr;
  final String titleEn;
  final String categoryAr;
  final String categoryEn;
  final String sourceAr;
  final String sourceEn;
  final String licenseAr;
  final String licenseEn;
  final String detailsAr;
  final String detailsEn;
  final IconData icon;

  const ProvenanceItem({
    required this.titleAr,
    required this.titleEn,
    required this.categoryAr,
    required this.categoryEn,
    required this.sourceAr,
    required this.sourceEn,
    required this.licenseAr,
    required this.licenseEn,
    required this.detailsAr,
    required this.detailsEn,
    required this.icon,
  });
}

class ContentProvenanceScreen extends StatelessWidget {
  const ContentProvenanceScreen({super.key});

  static const List<ProvenanceItem> _items = [
    ProvenanceItem(
      titleAr: 'نص المصحف الشريف بالرسم العثماني',
      titleEn: 'Holy Quran Uthmani Script',
      categoryAr: 'القرآن الكريم',
      categoryEn: 'Holy Quran',
      sourceAr: 'مشروع تنزيل (Tanzil Project) - النسخة المعتمدة والمراجعة',
      sourceEn: 'Tanzil Project (Tanzil.net) - Verified and Audited Text',
      licenseAr: 'ترخيص المشاع الإبداعي نَسْبُ المُصنَّف 3.0 (CC BY 3.0)',
      licenseEn: 'Creative Commons Attribution 3.0 Unported (CC BY 3.0)',
      detailsAr: 'النص القرآني مدقق حرفياً ومطابق لمصحف المدينة النبوية الصادر عن مجمع الملك فهد لطباعة المصحف الشريف، مع كامل علامات الضبط والوقف والتشكيل والسجدات.',
      detailsEn: 'Audited letter-by-letter to match the Medina Mushaf of the King Fahd Complex, including all diacritics, stop signs, and Sajdah marks.',
      icon: Icons.menu_book,
    ),
    ProvenanceItem(
      titleAr: 'ترجمة معاني القرآن الكريم (الإنجليزية)',
      titleEn: 'English Meaning Translation',
      categoryAr: 'التراجم',
      categoryEn: 'Translations',
      sourceAr: 'مستودع تنزيل للتراجم (ترجمة محمد مارمادوك بكتال ١٩٣٠)',
      sourceEn: 'Tanzil Translation Repository (Mohammed Marmaduke Pickthall, 1930)',
      licenseAr: 'قيد المراجعة القانونية (لا يُعد تصريحاً بالتوزيع)',
      licenseEn: 'Under Legal Review (Not Distribution Clearance)',
      detailsAr: 'تخضع طبعة الترجمة وحقوق التوزيع الإقليمي لمراجعة قانونية متخصصة. لا يُعد هذا العرض تصريحاً بالتوزيع أو إقراراً بسقوط حقوق النشر في أي ولاية قضائية.',
      detailsEn: 'Exact translation edition and territorial distribution rights are under formal legal review. This documentation does not constitute distribution clearance or a legal determination for any jurisdiction.',
      icon: Icons.gavel,
    ),
    ProvenanceItem(
      titleAr: 'ترجمة القرآن الواضح (The Clear Quran)',
      titleEn: 'The Clear Quran Translation (Talal Itani)',
      categoryAr: 'التراجم',
      categoryEn: 'Translations',
      sourceAr: 'ترجمة معاني القرآن الكريم بقلم طلال عيتاني، ClearQuran.com (طبعة لفظ الجلالة Allah Edition، محدثة بتاريخ ٩ أكتوبر ٢٠٢٦)',
      sourceEn: 'Translation by Talal Itani, ClearQuran.com (Clear Quran - Allah Edition, updated October 9, 2026)',
      licenseAr: 'رخصة المشاع الإبداعي نسب المُصنَّف - منع الاشتقاق 4.0 الدولية (CC BY-ND 4.0) مع تصريح إعادة توزيع وتحويل تجاري صريح',
      licenseEn: 'Creative Commons Attribution-NoDerivatives 4.0 International (CC BY-ND 4.0) with explicit commercial waiver',
      detailsAr: 'نص الترجمة الإنجليزية منشور برخصة CC BY-ND 4.0 مع منحة إضافية صريحة من المترجم طلال عيتاني تبيح الاستخدام التجاري والتخزين والتحويل والتقسيم والتوزيع الحر بشرط الحفاظ التام على ألفاظ الترجمة دون أي تغيير أو زيادة أو نقصان وعزو النص إلى: "Translation by Talal Itani, ClearQuran.com". النص متطابق ومتحقق منه رقمياً.',
      detailsEn: 'English translation released under CC BY-ND 4.0 with explicit additional permission granted by copyright holder Talal Itani: "These Quran files are free to use, store, convert, and distribute, including in commercial projects. No permission is required. Just keep the translation\'s wording unchanged and credit the source: Translation by Talal Itani, ClearQuran.com." Verified verbatim with SHA-256 digest.',
      icon: Icons.verified_user,
    ),
    ProvenanceItem(
      titleAr: 'موسوعة الأحاديث النبوية وشروحها (HadeethEnc.com)',
      titleEn: 'HadeethEnc Verified Hadith & Commentary',
      categoryAr: 'الحديث الشريف',
      categoryEn: 'Prophetic Hadith',
      sourceAr: 'موسوعة الأحاديث النبوية (HadeethEnc.com) - مركز رواد الترجمة',
      sourceEn: 'HadeethEnc.com - Rowwad Translation Center',
      licenseAr: 'شروط النشر المعتمدة لموسوعة HadeethEnc (الالتزام بالشروط السبعة كاملة)',
      licenseEn: 'HadeethEnc Republication Terms (All 7 Conditions Implemented)',
      detailsAr: 'تتضمن الترجمة الإنجليزية والشرح الإيضاحي المعتمد وفوائد الأحاديث للأربعين النووية كاملة (٤٢ حديثاً). تم الحفاظ على نص الترجمة والشرح والمعلومات التوثيقية ودرجة الحديث دون أي اجتزاء أو تعديل، مع ذكر رقم الإصدار (v1.0.0)، وعزو العمل للمصدر، وتوفير قناة التواصل (info@hadeethenc.com) لإبداء أي ملاحظات.',
      detailsEn: 'Authorized English translations, scholarly commentary (Sharh), and benefits for all 42 Forty Hadiths of Imam An-Nawawi. Full transcript information, explanations, authenticity grades, and version numbers are preserved verbatim without truncation in full compliance with all 7 HadeethEnc republication conditions. Note reporting route: info@hadeethenc.com.',
      icon: Icons.menu_book_outlined,
    ),
    ProvenanceItem(
      titleAr: 'مجموعة الأدعية النبوية الموثقة (HadeethEnc.com)',
      titleEn: 'HadeethEnc Verified Supplications Collection',
      categoryAr: 'الأذكار والدعاء',
      categoryEn: 'Supplications & Adhkar',
      sourceAr: 'موسوعة الأحاديث النبوية (HadeethEnc.com) - مركز رواد الترجمة',
      sourceEn: 'HadeethEnc.com - Rowwad Translation Center',
      licenseAr: 'شروط النشر المعتمدة لموسوعة HadeethEnc (الالتزام بالشروط السبعة كاملة)',
      licenseEn: 'HadeethEnc Republication Terms (All 7 Conditions Implemented)',
      detailsAr: 'تتضمن ٢٥ دعاءً وذكراً نبوياً موثقاً من أمهات كتب السنة مع الترجمة والشرح والفوائد والتخريج كاملة. تم نشرها كمجموعة منفصلة حفاظاً على دقة العزو، مع إتاحة الشرح الكامل لكل بطاقة التزاماً بالشرط الرابع، مع الحفاظ على أذكار حصن المسلم الأساسية الـ ٢٨ دون تعديل.',
      detailsEn: '25 verified prophetic supplications from Sunnah collections with authorized English translations, commentary, benefits, and takhrij. Deployed as a separate compliant collection with complete transcripts in detail sheets, preserving NOOR\'s 28 core Hisn al-Muslim items.',
      icon: Icons.verified_outlined,
    ),
    ProvenanceItem(
      titleAr: 'الخط القرآني المطبوع (خط أميري)',
      titleEn: 'Amiri Quranic Typeface',
      categoryAr: 'الخطوط والطباعة',
      categoryEn: 'Typography',
      sourceAr: 'د. خالد حسني - مشروع خط أميري المستوحى من مصحف بولاق ١٩٢٤',
      sourceEn: 'Dr. Khaled Hosny - Amiri Font Project inspired by the 1924 Bulaq Press',
      licenseAr: 'رخصة الخطوط المفتوحة SIL Open Font License 1.1 (OFL-1.1)',
      licenseEn: 'SIL Open Font License 1.1 (OFL-1.1)',
      detailsAr: 'خط كلاسيكي أصيل يحاكي خط المصاحف العثمانية بأعلى درجات الدقة والوضوح الجمالي على الشاشات الحديثة ومفتوح المصدر بالكامل.',
      detailsEn: 'Classical Naskh typeface designed for fine Quranic typesetting with full OpenType feature support and completely open-source licensing.',
      icon: Icons.font_download,
    ),
    ProvenanceItem(
      titleAr: 'حسابات مواقيت الصلاة والقبلة',
      titleEn: 'Prayer & Qibla Calculations',
      categoryAr: 'المواقيت والفلك',
      categoryEn: 'Astronomy & Times',
      sourceAr: 'خوارزميات فلكية محلية وفق المعايير المعتمدة لدور الإفتاء والهيئات الرسمية',
      sourceEn: 'Offline astronomical algorithms following official Islamic survey authorities',
      licenseAr: 'خوارزميات مفتوحة المصدر (MIT / BSD)',
      licenseEn: 'Open Source Algorithms (MIT / BSD)',
      detailsAr: 'تُحسب المواقيت محلياً دون أي اتصال بخوادم خارجية أو أطراف ثالثة، وتدعم: الهيئة المصرية العامة للمساحة، أم القرى بمكة المكرمة، رابطة العالم الإسلامي، جامعة العلوم الإسلامية بكراتشي، والاتحاد الإسلامي لأمريكا الشمالية (ISNA).',
      detailsEn: 'Calculated 100% on-device without internet access, supporting Egyptian Survey, Umm al-Qura Makkah, Muslim World League, Karachi, and ISNA conventions.',
      icon: Icons.access_time,
    ),
    ProvenanceItem(
      titleAr: 'متون الحديث والأذكار النبوية',
      titleEn: 'Hadith & Remembrance Corpus',
      categoryAr: 'الحديث الشريف',
      categoryEn: 'Hadith & Adhkar',
      sourceAr: 'صحيح البخاري، صحيح مسلم، السنن الأربعة، الأربعون النووية، وحصن المسلم',
      sourceEn: 'Sahih al-Bukhari, Sahih Muslim, Four Sunan, Nawawi 40, and Hisn al-Muslim',
      licenseAr: 'تراث إسلامي في الملكية العامة (Public Domain)',
      licenseEn: 'Classical Islamic Heritage (Public Domain)',
      detailsAr: 'كل حديث أو ذكر مصحوب برقم وروده في المصادر الأصلية والباب الفقهي ودرجة صحته المعتمدة عند أئمة الحديث، دون أي تعديل أو زيادة.',
      detailsEn: 'Every narration is accompanied by its verified reference number, chapter heading, and authenticity grade in primary Hadith collections.',
      icon: Icons.auto_stories,
    ),
    ProvenanceItem(
      titleAr: 'التلاوة الصوتية المعتمدة (القارئ أنس آدم)',
      titleEn: 'Verified Quran Audio Recitation (Qari Anas Adam)',
      categoryAr: 'الصوتيات والتلاوة',
      categoryEn: 'Audio Recitations',
      sourceAr: 'ويكيميديا كومنز (User: Anasskoko - Wiki Loves Folklore 2021) - نيجيريا',
      sourceEn: 'Wikimedia Commons (User: Anasskoko - Wiki Loves Folklore 2021) - Nigeria',
      licenseAr: 'رخصة المشاع الإبداعي نَسْب المُصنَّف - بالمثل 4.0 الدولية (CC BY-SA 4.0)',
      licenseEn: 'Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0)',
      detailsAr: 'تسجيلات صوتية موثقة لـ ٢٧ سورة من القرآن الكريم (سورة الفاتحة، سورة الحاقة، والسور من ٩٠ إلى ١١٤) برواية حفص عن عاصم، مسجلة بولاية كادونا بنيجيريا ومرفوعة بترخيص حر CC BY-SA 4.0، تُبث وتُخزن محلياً كمجموعة وسائط مجمعة (Aggregate) وفق البند 2(a)(4).',
      detailsEn: 'Verified sound recordings of 27 Surahs (Surah 1 Al-Fatiha, Surah 69 Al-Haaqqah, and Surahs 90 through 114) in Hafs recitation recorded in Kaduna State, Nigeria and published on Wikimedia Commons under CC BY-SA 4.0 International. Streamed on-demand and cached unmodified as an Aggregate compilation.',
      icon: Icons.record_voice_over,
    ),
    ProvenanceItem(
      titleAr: 'سياسة تراخيص التلاوات الصوتية',
      titleEn: 'Audio Recitation Licensing Policy',
      categoryAr: 'الصوتيات',
      categoryEn: 'Audio Services',
      sourceAr: 'سياسة الحماية الصارمة (Fail-Closed Audio Licensing)',
      sourceEn: 'Strict Fail-Closed Licensing Safeguard',
      licenseAr: 'حماية الحقوق الفكرية والأمانة الدينية',
      licenseEn: 'Strict Rights Integrity & Religious Trust',
      detailsAr: 'يلتزم تطبيق "نور" بعدم إدراج أي تسجيل صوتي أو قارئ دون وجود تفويض شرعي وقانوني واضح. تُحجب أي تلاوة غير موثقة تلقائياً عبر استثناء Fail-Closed منعاً للتعدي.',
      detailsEn: 'NOOR strictly prohibits streaming or caching recitations without verifiable distribution rights. Unverified streams are blocked fail-closed.',
      icon: Icons.headphones,
    ),
    ProvenanceItem(
      titleAr: 'الخصوصية وعدم التتبع والسيادة الرقمية',
      titleEn: 'Privacy & Zero Telemetry Guarantee',
      categoryAr: 'الأمان والخصوصية',
      categoryEn: 'Privacy & Trust',
      sourceAr: 'هندسة معمارية محلية بالكامل (Local-First Architecture)',
      sourceEn: 'Strict Local-First Architecture',
      licenseAr: 'احترام كامل لخصوصية المستخدم وحريته',
      licenseEn: 'Uncompromising User Privacy & Freedom',
      detailsAr: 'صفر حسابات، صفر إعلانات، صفر أدوات تتبع (Analytics)، صفر خوادم سحابية. بياناتك وملاحظاتك وختماتك وصلواتك مخزنة فقط على هاتفك، ولك وحدك الحق في تصديرها أو حذفها.',
      detailsEn: 'Zero accounts, zero ads, zero telemetry, zero cloud sync. All worship logs, notes, and khatmahs stay solely on your physical device.',
      icon: Icons.security,
    ),
    ProvenanceItem(
      titleAr: 'الأذان الصوتي المحلي (ملفات المستخدم الخاصة)',
      titleEn: 'Local-First User Adhan Audio',
      categoryAr: 'الصوتيات والمنبه',
      categoryEn: 'Audio & Alarms',
      sourceAr: 'التخزين المحلي للهاتف (Private App Storage / SAF)',
      sourceEn: 'Local Device Storage (Private Sandbox / SAF)',
      licenseAr: 'استخدام شخصي محلي (Private Non-Commercial Playback)',
      licenseEn: 'Private On-Device Use (Zero Bundled Audio)',
      detailsAr: 'يلتزم تطبيق "نور" بالسيادة الرقمية والأمانة الفكرية؛ لا يتضمن التطبيق أي تسجيلات أذان تجارية مدمجة منعاً للنزاعات الحقوقية. يتيح التطبيق للمستخدم اختيار ملف الأذان بصوته أو تفضيله الخاص عبر منتقي الملفات الرسمي للهاتف، ويبقى الملف مخزناً محلياً على الجهاز فقط دون أي رفع أو مزامنة سحابية.',
      detailsEn: 'NOOR bundles zero proprietary Adhan recordings into the binary to protect religious integrity and rights compliance. Users may configure custom local audio files via the native system picker, stored exclusively on-device in private sandboxed storage with zero telemetry or network transfer.',
      icon: Icons.notifications_active_outlined,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Text(isArabic ? 'سجل الأمانة العلمية والتراخيص' : 'Content Provenance & Rights'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          // Intro banner card
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      color: isDark ? AppColors.gold : AppColors.tealPrimary,
                      size: 26,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        isArabic ? 'الأمانة العلمية وحقوق المحتوى' : 'Verifiable Islamic Heritage',
                        style: AppTypography.headlineMedium(context),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'يلتزم تطبيق "نور" بأعلى معايير الدقة الشرعية والأمانة العلمية في توثيق مصادر النصوص القرآنية والحديثية والتراجم والخطوط، احتراماً للمصادر الموثوقة وحفظاً للحقوق.'
                      : 'NOOR is committed to the highest standards of Islamic accuracy and intellectual integrity, meticulously documenting all Quranic texts, Hadith citations, translations, and typefaces.',
                  style: AppTypography.bodySmall(context).copyWith(height: 1.5),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.md),

          // Items
          ..._items.map((item) => _buildItemCard(context, item, isArabic, isDark)),
        ],
      ),
    );
  }

  Widget _buildItemCard(BuildContext context, ProvenanceItem item, bool isArabic, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceSubtle
                        : AppColors.tealPrimary.withAlpha(20),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    item.icon,
                    color: isDark ? AppColors.gold : AppColors.tealPrimary,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark
                              ? AppColors.gold.withAlpha(25)
                              : AppColors.tealPrimary.withAlpha(20),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          isArabic ? item.categoryAr : item.categoryEn,
                          style: AppTypography.labelSmall(context).copyWith(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        isArabic ? item.titleAr : item.titleEn,
                        style: AppTypography.titleMedium(context).copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),

            // Source field
            _buildInfoRow(
              context: context,
              label: isArabic ? 'المصدر:' : 'Source:',
              value: isArabic ? item.sourceAr : item.sourceEn,
              isDark: isDark,
            ),
            const SizedBox(height: 4),

            // License field
            _buildInfoRow(
              context: context,
              label: isArabic ? 'الترخيص والحقوق:' : 'License:',
              value: isArabic ? item.licenseAr : item.licenseEn,
              isDark: isDark,
              valueColor: isDark ? AppColors.gold : AppColors.tealPrimary,
            ),
            const SizedBox(height: AppSpacing.sm),

            // Details text
            Text(
              isArabic ? item.detailsAr : item.detailsEn,
              style: AppTypography.bodySmall(context).copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required BuildContext context,
    required String label,
    required String value,
    required bool isDark,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$label ',
          style: AppTypography.labelSmall(context).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: AppTypography.bodySmall(context).copyWith(
              fontWeight: FontWeight.w600,
              color: valueColor ?? (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary),
            ),
          ),
        ),
      ],
    );
  }
}
