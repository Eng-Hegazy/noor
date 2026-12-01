import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/localization/generated/app_localizations.dart';
import '../../../../core/navigation/app_shell.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/app_card.dart';
import '../../../../core/providers/database_providers.dart';
import '../../../../data/database/drift/noor_database.dart' as db;
import '../../../../data/repositories/daily_sunnah_repository.dart';
import '../../../../data/repositories/hadith_repository.dart';
import '../../../../data/repositories/hadeethenc_repository.dart';
import '../../../../core/widgets/ayah_rosette.dart';
import '../../../../core/utils/quran_text_utils.dart';

enum ShareCardTheme {
  teal,
  obsidian,
  ivory,
  gold,
}

enum ShareContentType {
  hadith,
  ayah,
}

/// Represents an individual Ayah within a multi-ayah Quran selection.
class ShareAyahVerse {
  const ShareAyahVerse({
    required this.ayahNumber,
    required this.arabicText,
    this.englishText,
  });

  final int ayahNumber;
  final String arabicText;
  final String? englishText;
}

/// Payload model for pre-selecting or custom rendering an Ayah, multi-ayah range, or Hadith.
class ShareCardPayload {
  const ShareCardPayload({
    this.contentType = ShareContentType.hadith,
    this.hadithNumber,
    this.hadithItem,
    this.dailySunnahItem,
    this.surahNumber,
    this.surahNameArabic,
    this.surahNameEnglish,
    this.startAyah,
    this.endAyah,
    this.arabicText,
    this.englishText,
    this.reference,
    this.narratorArabic,
    this.narratorEnglish,
    this.verseList,
  });

  final ShareContentType contentType;
  final int? hadithNumber;
  final HadithItem? hadithItem;
  final DailySunnahItem? dailySunnahItem;
  final int? surahNumber;
  final String? surahNameArabic;
  final String? surahNameEnglish;
  final int? startAyah;
  final int? endAyah;
  final String? arabicText;
  final String? englishText;
  final String? reference;
  final String? narratorArabic;
  final String? narratorEnglish;
  final List<ShareAyahVerse>? verseList;
}

/// Unified display item for share cards supporting both Hadith and Quranic Ayat.
class ShareableCardItem {
  const ShareableCardItem({
    required this.id,
    required this.arabicText,
    required this.englishText,
    required this.reference,
    this.narratorArabic,
    this.narratorEnglish,
    this.hadithNumber,
    this.isQuran = false,
    this.surahNumber,
    this.startAyah,
    this.endAyah,
    this.verses,
  });

  final String id;
  final String arabicText;
  final String englishText;
  final String reference;
  final String? narratorArabic;
  final String? narratorEnglish;
  final int? hadithNumber;
  final bool isQuran;
  final int? surahNumber;
  final int? startAyah;
  final int? endAyah;
  final List<ShareAyahVerse>? verses;
}

/// Feature WP-4.3: Elegant Verse & Hadith Share Card Generator with PNG Export.
///
/// Features:
/// 1. 100% offline, privacy-first, zero analytics, zero external API tracking.
/// 2. Allows switching between verified canonical Prophetic Hadiths and Quranic Ayat.
/// 3. Multiple elegant card themes conforming to NOOR's Pine Teal & Gold design system.
/// 4. High-resolution PNG image export via on-device [RepaintBoundary].
/// 5. One-tap formatted text copy with authentic citations for messaging apps.
class SharingHomeScreen extends ConsumerStatefulWidget {
  const SharingHomeScreen({
    this.initialPayload,
    super.key,
  });

  final ShareCardPayload? initialPayload;

  @override
  ConsumerState<SharingHomeScreen> createState() => SharingHomeScreenState();
}

class SharingHomeScreenState extends ConsumerState<SharingHomeScreen> {
  final GlobalKey _cardKey = GlobalKey();
  int _currentIndex = 0;
  ShareCardTheme _selectedTheme = ShareCardTheme.teal;
  ShareContentType _contentType = ShareContentType.hadith;
  bool _isExporting = false;
  bool _payloadApplied = false;
  bool _isSplitMode = false;
  ShareCardPayload? _activeCustomQuranPayload;
  ShareCardPayload? _activeCustomHadithPayload;

  @override
  void initState() {
    super.initState();
    if (widget.initialPayload != null) {
      _contentType = widget.initialPayload!.contentType;
      _currentIndex = 0;
      final verseList = widget.initialPayload!.verseList;
      if (verseList != null && verseList.length >= 4) {
        _isSplitMode = true;
      } else {
        _isSplitMode = false;
      }
      if (widget.initialPayload!.contentType == ShareContentType.ayah) {
        _activeCustomQuranPayload = widget.initialPayload;
      } else if (widget.initialPayload!.contentType == ShareContentType.hadith) {
        _activeCustomHadithPayload = widget.initialPayload;
      }
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(hadeethEncRepositoryProvider).initialize().then((_) {
        if (mounted) setState(() {});
      });
    });
  }

  @override
  void didUpdateWidget(SharingHomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPayload != oldWidget.initialPayload && widget.initialPayload != null) {
      setState(() {
        _contentType = widget.initialPayload!.contentType;
        _currentIndex = 0;
        _payloadApplied = false;
        final verseList = widget.initialPayload!.verseList;
        if (verseList != null && verseList.length >= 4) {
          _isSplitMode = true;
        } else {
          _isSplitMode = false;
        }
        if (widget.initialPayload!.contentType == ShareContentType.ayah) {
          _activeCustomQuranPayload = widget.initialPayload;
        } else if (widget.initialPayload!.contentType == ShareContentType.hadith) {
          _activeCustomHadithPayload = widget.initialPayload;
        }
      });
    }
  }

  static const List<DailySunnahItem> _verifiedQuranicVerses = [
    DailySunnahItem(
      id: 'quran_ayat_kursi',
      arabicText:
          'اللَّهُ لَا إِلَٰهَ إِلَّا هُوَ الْحَيُّ الْقَيُّومُ ۚ لَا تَأْخُذُهُ سِنَةٌ وَلَا نَوْمٌ ۚ لَّهُ مَا فِي السَّمَاوَاتِ وَمَا فِي الْأَرْضِ',
      englishText:
          'Allah! There is no god except He, the Living, the Everlasting. Neither slumber overtakes Him, nor sleep. To Him belongs everything in the heavens and everything on earth. Who is he that can intercede with Him except with His permission? He knows what is before them, and what is behind them; and they cannot grasp any of His knowledge, except as He wills. His Throne extends over the heavens and the earth, and their preservation does not burden Him. He is the Most High, the Great.',
      reference: 'Surah Al-Baqarah [2:255] — آية الكرسي',
      collectionNameArabic: 'القرآن الكريم',
      collectionNameEnglish: 'The Noble Quran',
      hadithNumber: '255',
      grade: 'تنزيل حكيم',
      narratorArabic: 'سورة البقرة • آية 255',
      narratorEnglish: 'Surah Al-Baqarah, Ayah 255',
    ),
    DailySunnahItem(
      id: 'quran_inshirah',
      arabicText: 'فَإِنَّ مَعَ الْعُسْرِ يُسْرًا • إِنَّ مَعَ الْعُسْرِ يُسْرًا',
      englishText: 'With hardship comes ease. With hardship comes ease.',
      reference: 'Surah Al-Inshirah [94:5-6]',
      collectionNameArabic: 'القرآن الكريم',
      collectionNameEnglish: 'The Noble Quran',
      hadithNumber: '5-6',
      grade: 'تنزيل حكيم',
      narratorArabic: 'سورة الشرح • آيتان 5-6',
      narratorEnglish: 'Surah Al-Inshirah, Ayat 5-6',
    ),
    DailySunnahItem(
      id: 'quran_rad',
      arabicText:
          'الَّذِينَ آمَنُوا وَتَطْمَئِنُّ قُلُوبُهُم بِذِكْرِ اللَّهِ ۗ أَلَا بِذِكْرِ اللَّهِ تَطْمَئِنُّ الْقُلُوبُ',
      englishText:
          'Those who believe, and whose hearts find comfort in the remembrance of Allah. Surely, it is in the remembrance of Allah that hearts find comfort.',
      reference: 'Surah Ar-Ra\'d [13:28]',
      collectionNameArabic: 'القرآن الكريم',
      collectionNameEnglish: 'The Noble Quran',
      hadithNumber: '28',
      grade: 'تنزيل حكيم',
      narratorArabic: 'سورة الرعد • آية 28',
      narratorEnglish: 'Surah Ar-Ra\'d, Ayah 28',
    ),
    DailySunnahItem(
      id: 'quran_qareeb',
      arabicText: 'وَإِذَا سَأَلَكَ عِبَادِي عَنِّي فَإِنِّي قَرِيبٌ ۖ أُجِيبُ دَعْوَةَ الدَّاعِ إِذَا دَعَانِ',
      englishText:
          'And when My servants ask you about Me, I am near; I answer the call of the caller when he calls on Me. So let them answer Me, and have faith in Me, that they may be rightly guided.',
      reference: 'Surah Al-Baqarah [2:186]',
      collectionNameArabic: 'القرآن الكريم',
      collectionNameEnglish: 'The Noble Quran',
      hadithNumber: '186',
      grade: 'تنزيل حكيم',
      narratorArabic: 'سورة البقرة • آية 186',
      narratorEnglish: 'Surah Al-Baqarah, Ayah 186',
    ),
    DailySunnahItem(
      id: 'quran_shukr',
      arabicText: 'وَإِذْ تَأَذَّنَ رَبُّكُمْ لَئِن شَكَرْتُمْ لَأَزِيدَنَّكُمْ',
      englishText:
          'And when your Lord proclaimed: “If you give thanks, I will grant you increase; but if you are ungrateful, My punishment is severe.”',
      reference: 'Surah Ibrahim [14:7]',
      collectionNameArabic: 'القرآن الكريم',
      collectionNameEnglish: 'The Noble Quran',
      hadithNumber: '7',
      grade: 'تنزيل حكيم',
      narratorArabic: 'سورة إبراهيم • آية 7',
      narratorEnglish: 'Surah Ibrahim, Ayah 7',
    ),
  ];

  void _nextItem(int total) {
    setState(() {
      _currentIndex = (_currentIndex + 1) % total;
    });
  }

  void _previousItem(int total) {
    setState(() {
      _currentIndex = (_currentIndex - 1 + total) % total;
    });
  }

  List<ShareableCardItem> _getHadithItems(WidgetRef ref) {
    final List<ShareableCardItem> list = [];
    final activePayload = _activeCustomHadithPayload ??
        (widget.initialPayload?.contentType == ShareContentType.hadith ? widget.initialPayload : null);

    // 1. If an active custom Hadith payload was passed, put it first
    if (activePayload != null &&
        activePayload.contentType == ShareContentType.hadith &&
        activePayload.arabicText != null &&
        activePayload.arabicText!.isNotEmpty) {
      list.add(
        ShareableCardItem(
          id: 'payload_hadith_${activePayload.hadithNumber ?? 0}',
          arabicText: activePayload.arabicText!,
          englishText: activePayload.englishText ?? '',
          reference: activePayload.reference ?? '',
          narratorArabic: activePayload.narratorArabic,
          narratorEnglish: activePayload.narratorEnglish,
          hadithNumber: activePayload.hadithNumber,
        ),
      );
    }

    // 2. Add Daily Sunnah items (verified authentic with English translation)
    final sunnahRepo = ref.read(dailySunnahRepositoryProvider);
    for (final s in sunnahRepo.getAllItems()) {
      if (list.any((i) => i.arabicText == s.arabicText)) continue;
      list.add(
        ShareableCardItem(
          id: s.id,
          arabicText: s.arabicText,
          englishText: s.englishText,
          reference: s.reference,
          narratorArabic: s.narratorArabic,
          narratorEnglish: s.narratorEnglish,
        ),
      );
    }

    // 3. Add Nawawi 40 authentic Hadiths with verified HadeethEnc English translations
    final hadithRepo = ref.read(hadithRepositoryProvider);
    final encRepo = ref.read(hadeethEncRepositoryProvider);
    for (final h in hadithRepo.getAllFortyTwoHadiths()) {
      if (list.any((i) => i.arabicText == h.arabicText || (h.number == i.hadithNumber))) continue;
      final enc = encRepo.getByNumber(h.number);
      final enText = h.englishText.isNotEmpty ? h.englishText : (enc?.hadeeth ?? '');
      final refStr = (h.englishText.isEmpty && enc != null)
          ? '${h.attribution} • [Translation: HadeethEnc.com]'
          : h.attribution;
      list.add(
        ShareableCardItem(
          id: 'nawawi_${h.number}',
          arabicText: h.arabicText,
          englishText: enText,
          reference: refStr,
          narratorArabic: 'الحديث ${h.number} • ${h.titleArabic}',
          narratorEnglish: 'Hadith ${h.number} • ${h.titleEnglish}',
          hadithNumber: h.number,
        ),
      );
    }

    return list;
  }

  static String _stripDecorations(String text) => QuranTextUtils.stripDecorations(text);

  bool _shouldShowHeaderBasmala(ShareableCardItem item) {
    // Hadiths always show header Bismillah
    if (!item.isQuran) return true;

    // Surah 9 (At-Tawbah) NEVER has a Basmala
    final ref = item.reference.toLowerCase();
    if (item.surahNumber == 9 ||
        ref.contains('التوبة') ||
        ref.contains('at-tawbah') ||
        ref.contains('al-tawbah') ||
        ref.contains('[9:')) {
      return false;
    }

    final ayahNumbers = item.verses?.map((v) => v.ayahNumber).toList();
    final startAyah = item.startAyah ?? (ayahNumbers?.isNotEmpty == true ? ayahNumbers!.first : 1);

    return QuranTextUtils.shouldShowOpeningBasmala(
      surahNumber: item.surahNumber ?? _extractSurahNumberFromRef(item.reference),
      startAyah: startAyah,
      ayahNumbers: ayahNumbers,
    );
  }

  int _extractSurahNumberFromRef(String ref) {
    final match = RegExp(r'\[(\d+):').firstMatch(ref);
    if (match != null) {
      return int.tryParse(match.group(1) ?? '') ?? 0;
    }
    return 0;
  }

  List<ShareableCardItem> _getQuranItems(bool isArabic) {
    final List<ShareableCardItem> list = [];
    final activePayload = _activeCustomQuranPayload ??
        (widget.initialPayload?.contentType == ShareContentType.ayah ? widget.initialPayload : null);

    // 1. If custom payload with Quranic verse/range passed, place it first
    if (activePayload != null &&
        activePayload.contentType == ShareContentType.ayah) {
      if (_isSplitMode &&
          activePayload.verseList != null &&
          activePayload.verseList!.length > 1) {
        final total = activePayload.verseList!.length;
        for (int i = 0; i < total; i++) {
          final v = activePayload.verseList![i];
          final surahAr = activePayload.surahNameArabic ?? '';
          final surahEn = activePayload.surahNameEnglish ?? '';
          final cleanVerseArabic = QuranTextUtils.stripOpeningBasmalaIfNeeded(
            v.arabicText,
            surahNumber: activePayload.surahNumber ?? 0,
            ayahNumber: v.ayahNumber,
          );
          list.add(
            ShareableCardItem(
              id: 'payload_quran_split_${activePayload.surahNumber}_${v.ayahNumber}',
              isQuran: true,
              surahNumber: activePayload.surahNumber,
              startAyah: v.ayahNumber,
              endAyah: v.ayahNumber,
              arabicText: cleanVerseArabic,
              englishText: v.englishText ?? '',
              reference: isArabic
                  ? 'سورة $surahAr [${v.ayahNumber}] (${i + 1}/$total)'
                  : 'Surah $surahEn [${activePayload.surahNumber ?? ""}:${v.ayahNumber}] (${i + 1}/$total)',
              narratorArabic: 'سورة $surahAr • آية ${v.ayahNumber}',
              narratorEnglish: 'Surah $surahEn • Ayah ${v.ayahNumber}',
              verses: [
                ShareAyahVerse(
                  ayahNumber: v.ayahNumber,
                  arabicText: cleanVerseArabic,
                  englishText: v.englishText,
                ),
              ],
            ),
          );
        }
        return list;
      } else if (activePayload.arabicText != null &&
          activePayload.arabicText!.isNotEmpty) {
        final cleanVerses = activePayload.verseList?.map((v) {
          final cText = QuranTextUtils.stripOpeningBasmalaIfNeeded(
            v.arabicText,
            surahNumber: activePayload.surahNumber ?? 0,
            ayahNumber: v.ayahNumber,
          );
          return ShareAyahVerse(
            ayahNumber: v.ayahNumber,
            arabicText: cText,
            englishText: v.englishText,
          );
        }).toList();

        final cleanArabicText = cleanVerses != null && cleanVerses.isNotEmpty
            ? (cleanVerses.length > 1
                ? cleanVerses.map((v) => '${v.arabicText} \uFD3E${AyahRosette.toArabicDigits(v.ayahNumber)}\uFD3F').join(' ')
                : cleanVerses.first.arabicText)
            : QuranTextUtils.stripOpeningBasmalaIfNeeded(
                activePayload.arabicText!,
                surahNumber: activePayload.surahNumber ?? 0,
                ayahNumber: activePayload.startAyah ?? 1,
              );

        list.add(
          ShareableCardItem(
            id: 'payload_quran_${activePayload.surahNumber}_${activePayload.startAyah}_${activePayload.endAyah}',
            isQuran: true,
            surahNumber: activePayload.surahNumber,
            startAyah: activePayload.startAyah,
            endAyah: activePayload.endAyah,
            arabicText: cleanArabicText,
            englishText: activePayload.englishText ?? '',
            reference: activePayload.reference ?? '',
            narratorArabic: activePayload.narratorArabic,
            narratorEnglish: activePayload.narratorEnglish,
            verses: cleanVerses ?? activePayload.verseList,
          ),
        );
        return list;
      }
    }

    // 2. Standard verified Quranic verses (shown when no custom payload is passed)
    for (final q in _verifiedQuranicVerses) {
      if (list.any((i) => i.arabicText == q.arabicText)) continue;
      final ayahNum = int.tryParse(q.hadithNumber) ?? 1;
      final surahNum = _extractSurahNumberFromRef(q.reference);
      list.add(
        ShareableCardItem(
          id: q.id,
          isQuran: true,
          surahNumber: surahNum,
          startAyah: ayahNum,
          endAyah: ayahNum,
          arabicText: q.arabicText,
          englishText: q.englishText,
          reference: q.reference,
          narratorArabic: q.narratorArabic,
          narratorEnglish: q.narratorEnglish,
          verses: [
            ShareAyahVerse(
              ayahNumber: ayahNum,
              arabicText: q.arabicText,
              englishText: q.englishText,
            ),
          ],
        ),
      );
    }

    return list;
  }

  void _copyFullRangeText(ShareCardPayload payload, BuildContext context, bool isArabic) {
    final buffer = StringBuffer();
    final isSurah9 = payload.surahNumber == 9;
    final isFatihah1 = payload.surahNumber == 1 && (payload.startAyah == 1);
    if (!isSurah9 && !isFatihah1) {
      buffer.writeln('﷽');
      buffer.writeln();
    }

    if (payload.verseList != null && payload.verseList!.isNotEmpty) {
      final formattedAyahs = payload.verseList!.map((v) {
        final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
          v.arabicText,
          surahNumber: payload.surahNumber ?? 0,
          ayahNumber: v.ayahNumber,
        );
        final clean = _stripDecorations(textWithoutBasmala);
        return '$clean ﴿${AyahRosette.toArabicDigits(v.ayahNumber)}﴾';
      }).join(' ');
      buffer.writeln(formattedAyahs);
    } else if (payload.arabicText != null && payload.arabicText!.isNotEmpty) {
      final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
        payload.arabicText!,
        surahNumber: payload.surahNumber ?? 0,
        ayahNumber: payload.startAyah ?? 1,
      );
      final clean = _stripDecorations(textWithoutBasmala);
      buffer.writeln(clean);
    }
    buffer.writeln();

    if (payload.narratorArabic != null && payload.narratorArabic!.isNotEmpty) {
      buffer.writeln('(${payload.narratorArabic})');
      buffer.writeln();
    }
    if (payload.englishText != null && payload.englishText!.trim().isNotEmpty) {
      buffer.writeln('"${payload.englishText!.trim()}"');
      buffer.writeln();
    }
    if (payload.reference != null && payload.reference!.isNotEmpty) {
      buffer.writeln('— ${payload.reference}');
    }
    buffer.writeln(
      isArabic
          ? '📱 تطبيق نور الرحمن (Noor) — تطبيق إسلامي مجاني وخالٍ تماماً من الإعلانات'
          : '📱 Noor Al-Rahman App — 100% Free & Ad-Free Islamic App',
    );

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم نسخ كامل النطاق المختار بنجاح إلى الحافظة!'
              : 'Full selected Quran range copied to clipboard!',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _copyFormattedText(ShareableCardItem item, BuildContext context, bool isArabic) {
    final buffer = StringBuffer();
    if (_shouldShowHeaderBasmala(item)) {
      buffer.writeln('﷽');
      buffer.writeln();
    }

    if (item.isQuran) {
      if (item.verses != null && item.verses!.isNotEmpty) {
        final formattedAyahs = item.verses!.map((v) {
          final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
            v.arabicText,
            surahNumber: item.surahNumber ?? 0,
            ayahNumber: v.ayahNumber,
          );
          final clean = _stripDecorations(textWithoutBasmala);
          return '$clean ﴿${AyahRosette.toArabicDigits(v.ayahNumber)}﴾';
        }).join(' ');
        buffer.writeln(formattedAyahs);
      } else {
        final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
          item.arabicText,
          surahNumber: item.surahNumber ?? 0,
          ayahNumber: item.startAyah ?? 1,
        );
        final clean = _stripDecorations(textWithoutBasmala);
        final num = item.startAyah ?? int.tryParse(item.hadithNumber?.toString() ?? '') ?? 1;
        buffer.writeln('$clean ﴿${AyahRosette.toArabicDigits(num)}﴾');
      }
    } else {
      buffer.writeln('«${item.arabicText}»');
    }
    if (item.narratorArabic != null && item.narratorArabic!.isNotEmpty) {
      buffer.writeln('(${item.narratorArabic})');
    }
    buffer.writeln();

    if (item.englishText.trim().isNotEmpty) {
      buffer.writeln('"${item.englishText.trim()}"');
      buffer.writeln();
    }
    buffer.writeln('— ${item.reference}');
    buffer.writeln(
      isArabic
          ? '📱 تطبيق نور الرحمن (Noor) — تطبيق إسلامي مجاني وخالٍ تماماً من الإعلانات'
          : '📱 Noor Al-Rahman App — 100% Free & Ad-Free Islamic App',
    );

    Clipboard.setData(ClipboardData(text: buffer.toString()));

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final isAyah = _contentType == ShareContentType.ayah;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isArabic
              ? 'تم نسخ النص المنسق بنجاح إلى الحافظة!'
              : (isAyah ? 'Formatted Ayah text copied to clipboard!' : 'Formatted Hadith text copied to clipboard!'),
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Exports the current card as a high-resolution PNG image on device.
  Future<File?> exportCardPng({double pixelRatio = 3.0, Directory? outputDirectory}) async {
    setState(() => _isExporting = true);
    try {
      final boundary = _cardKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      if (boundary == null) {
        throw Exception('Share card is not ready for rendering');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: pixelRatio);
      final ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) {
        throw Exception('Failed to encode image to PNG format');
      }

      final bytes = byteData.buffer.asUint8List();
      final dir = outputDirectory ?? await getTemporaryDirectory();
      final file = File('${dir.path}/noor_share_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes);

      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                  ? 'تم تصدير وحفظ صورة البطاقة عالية الدقة بنجاح!'
                  : 'High-resolution card image exported successfully!',
            ),
            backgroundColor: AppColors.tealPrimary,
            duration: const Duration(seconds: 3),
          ),
        );
      }
      return file;
    } catch (e) {
      if (mounted) {
        final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic ? 'تعذر تصدير صورة البطاقة: $e' : 'Failed to export card image: $e',
            ),
            backgroundColor: AppColors.error,
          ),
        );
      }
      return null;
    } finally {
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _showQuranVersePickerSheet(BuildContext context, bool isArabic, bool isDark) async {
    final repo = ref.read(quranRepositoryProvider);
    final surahs = await repo.getAllSurahs();
    if (!context.mounted || surahs.isEmpty) return;

    final int selectedSurahNum = _activeCustomQuranPayload?.surahNumber ?? 1;
    db.Surah selectedSurah = surahs.firstWhere(
      (s) => s.number == selectedSurahNum,
      orElse: () => surahs.first,
    );
    int startAyah = _activeCustomQuranPayload?.startAyah ?? 1;
    int endAyah = _activeCustomQuranPayload?.endAyah ?? 1;
    if (startAyah > selectedSurah.ayahCount) startAyah = 1;
    if (endAyah > selectedSurah.ayahCount || endAyah < startAyah) endAyah = startAyah;
    if (endAyah - startAyah + 1 > 10) {
      endAyah = startAyah + 9;
    }

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (dialogCtx, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 16,
                  bottom: MediaQuery.of(dialogCtx).viewInsets.bottom + 20,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      isArabic ? 'اختيار آية أو نطاق من المصحف' : 'Select Ayah or Range from Quran',
                      style: AppTypography.cardTitle(dialogCtx).copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      initialValue: selectedSurah.number,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: isArabic ? 'السورة' : 'Surah',
                        filled: true,
                        fillColor: isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                      ),
                      items: surahs.map((s) {
                        return DropdownMenuItem<int>(
                          value: s.number,
                          child: Text(
                            isArabic
                                ? '${s.number}. سورة ${s.nameArabic} (${s.ayahCount} آية)'
                                : '${s.number}. Surah ${s.nameTransliteration} (${s.ayahCount} verses)',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setSheetState(() {
                            selectedSurah = surahs.firstWhere((s) => s.number == val);
                            startAyah = 1;
                            endAyah = 1;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        Column(
                          children: [
                            Text(isArabic ? 'من آية' : 'From Ayah', style: AppTypography.caption(dialogCtx)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: const Key('start_ayah_decrement'),
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: startAyah > 1
                                      ? () => setSheetState(() {
                                            startAyah--;
                                            if (endAyah - startAyah + 1 > 10) {
                                              endAyah = startAyah + 9;
                                            }
                                          })
                                      : null,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: isDark ? AppColors.gold : AppColors.tealPrimary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('$startAyah', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                IconButton(
                                  key: const Key('start_ayah_increment'),
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: startAyah < selectedSurah.ayahCount
                                      ? () => setSheetState(() {
                                            if (startAyah < endAyah) {
                                              startAyah++;
                                            } else if (endAyah < selectedSurah.ayahCount) {
                                              startAyah++;
                                              endAyah++;
                                            }
                                          })
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                        Column(
                          children: [
                            Text(isArabic ? 'إلى آية' : 'To Ayah', style: AppTypography.caption(dialogCtx)),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  key: const Key('end_ayah_decrement'),
                                  icon: const Icon(Icons.remove_circle_outline),
                                  onPressed: endAyah > 1
                                      ? () => setSheetState(() {
                                            if (endAyah > startAyah) {
                                              endAyah--;
                                            } else if (startAyah > 1) {
                                              startAyah--;
                                              endAyah--;
                                            }
                                          })
                                      : null,
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: isDark ? AppColors.gold : AppColors.tealPrimary),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text('$endAyah', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                ),
                                IconButton(
                                  key: const Key('end_ayah_increment'),
                                  icon: const Icon(Icons.add_circle_outline),
                                  onPressed: (endAyah < selectedSurah.ayahCount && (endAyah - startAyah + 1) < 10)
                                      ? () => setSheetState(() {
                                            endAyah++;
                                          })
                                      : null,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    if (endAyah - startAyah + 1 >= 10) ...[
                      const SizedBox(height: 12),
                      Container(
                        key: const Key('verse_limit_warning'),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                          border: Border.all(
                            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 16,
                              color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                isArabic
                                    ? 'الحد الأقصى للمشاركة هو 10 آيات'
                                    : 'Maximum 10 verses per share card',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                        foregroundColor: isDark ? Colors.black : Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppSpacing.radiusMd)),
                      ),
                      onPressed: () async {
                        if (endAyah - startAyah + 1 > 10) {
                          endAyah = startAyah + 9;
                        }
                        final ayahs = await repo.getSurah(selectedSurah.number);
                        final selectedAyahs = ayahs
                            .where((a) => a.ayahNumberInSurah >= startAyah && a.ayahNumberInSurah <= endAyah)
                            .toList();
                        final transList = await repo.getTranslationsForSurah(selectedSurah.number, 'en');
                        final transMap = <int, String>{};
                        for (final t in transList) {
                          final parts = t.contentId.split(':');
                          if (parts.length >= 3) {
                            final aNum = int.tryParse(parts[2]);
                            if (aNum != null) transMap[aNum] = t.text;
                          }
                        }

                        final verseList = selectedAyahs.map((a) {
                          final cleanAyahText = QuranTextUtils.stripOpeningBasmalaIfNeeded(
                            a.arabicText,
                            surahNumber: selectedSurah.number,
                            ayahNumber: a.ayahNumberInSurah,
                          );
                          return ShareAyahVerse(
                            ayahNumber: a.ayahNumberInSurah,
                            arabicText: cleanAyahText,
                            englishText: transMap[a.ayahNumberInSurah],
                          );
                        }).toList();

                        final arabicText = verseList.length > 1
                            ? verseList.map((v) => '${v.arabicText} \uFD3E${AyahRosette.toArabicDigits(v.ayahNumber)}\uFD3F').join(' ')
                            : (verseList.isNotEmpty ? verseList.first.arabicText : '');


                        final englishText = [
                          for (int i = startAyah; i <= endAyah; i++)
                            transMap[i] ?? '',
                        ].where((t) => t.isNotEmpty).join(' ');

                        final refStr = isArabic
                            ? 'سورة ${selectedSurah.nameArabic} [${startAyah == endAyah ? "$startAyah" : "$startAyah-$endAyah"}]'
                            : 'Surah ${selectedSurah.nameTransliteration} [${selectedSurah.number}:${startAyah == endAyah ? "$startAyah" : "$startAyah-$endAyah"}]';
                        final narratorStr = isArabic
                            ? 'سورة ${selectedSurah.nameArabic} • ${startAyah == endAyah ? "الآية $startAyah" : "الآيات $startAyah-$endAyah"}'
                            : 'Surah ${selectedSurah.nameTransliteration} • ${startAyah == endAyah ? "Ayah $startAyah" : "Ayat $startAyah-$endAyah"}';

                        final newPayload = ShareCardPayload(
                          contentType: ShareContentType.ayah,
                          surahNumber: selectedSurah.number,
                          surahNameArabic: selectedSurah.nameArabic,
                          surahNameEnglish: selectedSurah.nameTransliteration,
                          startAyah: startAyah,
                          endAyah: endAyah,
                          arabicText: arabicText,
                          englishText: englishText,
                          reference: refStr,
                          narratorArabic: narratorStr,
                          verseList: verseList,
                        );

                        if (sheetCtx.mounted) Navigator.pop(sheetCtx);
                        setState(() {
                          _activeCustomQuranPayload = newPayload;
                          _contentType = ShareContentType.ayah;
                          _currentIndex = 0;
                          _isSplitMode = verseList.length >= 4;
                        });
                      },
                      icon: const Icon(Icons.check_circle_outline, size: 20),
                      label: Text(
                        isArabic ? 'تطبيق وعرض البطاقة' : 'Apply & Generate Card',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _showHadithPickerSheet(
    BuildContext context,
    bool isArabic,
    bool isDark, [
    List<ShareableCardItem>? hadithItems,
  ]) async {
    final items = hadithItems ?? _getHadithItems(ref);
    if (!context.mounted || items.isEmpty) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppSpacing.radiusLg)),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(sheetCtx).size.height * 0.75,
            child: Column(
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkDivider : AppColors.lightDivider,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          isArabic ? 'اختيار حديث نبوي شريف' : 'Select Prophetic Hadith',
                          style: AppTypography.cardTitle(sheetCtx).copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          isArabic ? '${items.length} حديثاً' : '${items.length} Hadiths',
                          style: AppTypography.caption(sheetCtx).copyWith(
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(height: 1),
                Expanded(
                  child: ListView.separated(
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (itemCtx, index) {
                      final h = items[index];
                      final isSelected = index == _currentIndex;
                      final title = (isArabic
                              ? (h.narratorArabic ?? h.reference)
                              : (h.narratorEnglish ?? h.reference))
                          .trim();
                      final preview = h.arabicText.replaceAll('\n', ' ').trim();
                      final shortenedPreview = preview.length > 70
                          ? '${preview.substring(0, 70)}...'
                          : preview;

                      return ListTile(
                        key: Key('hadith_picker_item_$index'),
                        leading: CircleAvatar(
                          radius: 16,
                          backgroundColor: isSelected
                              ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                              : (isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle),
                          foregroundColor: isSelected
                              ? (isDark ? Colors.black : Colors.white)
                              : (isDark ? Colors.white : Colors.black87),
                          child: Text(
                            '${index + 1}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        title: Text(
                          title.isNotEmpty ? title : (isArabic ? 'حديث شريف' : 'Hadith'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                            fontSize: 14,
                            color: isSelected
                                ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                : null,
                          ),
                        ),
                        subtitle: Text(
                          shortenedPreview,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.caption(itemCtx).copyWith(fontSize: 12),
                        ),
                        trailing: isSelected
                            ? Icon(
                                Icons.check_circle,
                                size: 20,
                                color: isDark ? AppColors.gold : AppColors.tealPrimary,
                              )
                            : null,
                        onTap: () {
                          setState(() {
                            _currentIndex = index;
                          });
                          Navigator.pop(sheetCtx);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final activeQuranPayload = _activeCustomQuranPayload ??
        (widget.initialPayload?.contentType == ShareContentType.ayah ? widget.initialPayload : null);

    final List<ShareableCardItem> items =
        _contentType == ShareContentType.ayah ? _getQuranItems(isArabic) : _getHadithItems(ref);

    if (!_payloadApplied && widget.initialPayload != null) {
      _payloadApplied = true;
      if (widget.initialPayload!.contentType == _contentType) {
        if (widget.initialPayload!.hadithNumber != null) {
          final idx = items.indexWhere((it) => it.hadithNumber == widget.initialPayload!.hadithNumber);
          if (idx != -1) {
            _currentIndex = idx;
          }
        }
      }
    }

    final total = items.isNotEmpty ? items.length : 1;
    final item = items.isNotEmpty ? items[_currentIndex % items.length] : null;

    return Scaffold(
      appBar: NoorAppBar(
        title: Text(isArabic ? 'بطاقات النشر والمشاركة' : l10n.navSharing),
        showSettings: true,
      ),
      body: item == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Header description
                Text(
                  isArabic ? 'صانع بطاقات الآيات والأحاديث' : 'Islamic Card Generator',
                  style: AppTypography.cardTitle(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  isArabic
                      ? 'اختر النمط المناسب وشارك الآيات والأحاديث الموثقة بنص منسق أو بصورة عالية الدقة.'
                      : 'Customize and share authentic Ayat & Hadiths with verified citations and high-res image export.',
                  style: AppTypography.caption(context).copyWith(
                    color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Responsive Controls: Content Type and Theme Selector
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    SegmentedButton<ShareContentType>(
                      style: const ButtonStyle(visualDensity: VisualDensity.compact),
                      segments: [
                        ButtonSegment(
                          value: ShareContentType.hadith,
                          label: Text(isArabic ? 'حديث' : 'Hadith'),
                        ),
                        ButtonSegment(
                          value: ShareContentType.ayah,
                          label: Text(isArabic ? 'قرآن' : 'Ayah'),
                        ),
                      ],
                      selected: {_contentType},
                      onSelectionChanged: (val) {
                        setState(() {
                          _contentType = val.first;
                          _currentIndex = 0;
                        });
                      },
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildThemeButton(
                          theme: ShareCardTheme.teal,
                          color: AppColors.tealPrimary,
                          label: isArabic ? 'زمردي' : 'Teal',
                        ),
                        const SizedBox(width: 6),
                        _buildThemeButton(
                          theme: ShareCardTheme.obsidian,
                          color: AppColors.darkBackground,
                          label: isArabic ? 'داكن' : 'Dark',
                        ),
                        const SizedBox(width: 6),
                        _buildThemeButton(
                          theme: ShareCardTheme.gold,
                          color: AppColors.gold,
                          label: isArabic ? 'ذهبي' : 'Gold',
                        ),
                        const SizedBox(width: 6),
                        _buildThemeButton(
                          theme: ShareCardTheme.ivory,
                          color: AppColors.lightBackground,
                          borderColor: Colors.grey.shade400,
                          label: isArabic ? 'عاجي' : 'Ivory',
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Hadith picker action chip when on Hadith content
                if (_contentType == ShareContentType.hadith) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Center(
                      child: ActionChip(
                        key: const Key('hadith_picker_action_chip'),
                        avatar: const Icon(Icons.menu_book, size: 18),
                        label: Text(
                          isArabic ? 'اختيار حديث من القائمة' : 'Select Hadith from List',
                        ),
                        onPressed: () => _showHadithPickerSheet(context, isArabic, isDark, items),
                      ),
                    ),
                  ),
                ],

                // Quran verse selection action chip when on Ayah content
                if (_contentType == ShareContentType.ayah) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Center(
                      child: ActionChip(
                        avatar: const Icon(Icons.menu_book_rounded, size: 18),
                        label: Text(
                          activeQuranPayload != null
                              ? (isArabic
                                  ? 'تغيير الآيات المختارة (${activeQuranPayload.narratorArabic})'
                                  : 'Change Ayah Selection (${activeQuranPayload.narratorEnglish ?? activeQuranPayload.reference})')
                              : (isArabic ? 'اختيار آية أو نطاق من المصحف الشريف' : 'Select Ayah / Range from Holy Quran'),
                        ),
                        onPressed: () => _showQuranVersePickerSheet(context, isArabic, isDark),
                      ),
                    ),
                  ),
                ],

                // Multi-card Split / Combined Range Toggle (for ranges > 1 verse)
                if (activeQuranPayload != null &&
                    activeQuranPayload.verseList != null &&
                    activeQuranPayload.verseList!.length > 1) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.xs,
                      children: [
                        ChoiceChip(
                          label: Text(isArabic ? 'بطاقة شاملة (كامل الآيات)' : 'Combined (Full Range)'),
                          selected: !_isSplitMode,
                          onSelected: (selected) {
                            if (selected && _isSplitMode) {
                              setState(() {
                                _isSplitMode = false;
                                _currentIndex = 0;
                              });
                            }
                          },
                        ),
                        ChoiceChip(
                          label: Text(
                            isArabic
                                ? 'بطاقات مقسمة (${activeQuranPayload.verseList!.length} بطاقات)'
                                : 'Split Cards (${activeQuranPayload.verseList!.length})',
                          ),
                          selected: _isSplitMode,
                          onSelected: (selected) {
                            if (selected && !_isSplitMode) {
                              setState(() {
                                _isSplitMode = true;
                                _currentIndex = 0;
                              });
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  if (!_isSplitMode && activeQuranPayload.verseList!.length >= 4)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: Text(
                        isArabic
                            ? '💡 يُفضّل استخدام "البطاقات المقسمة" للنطاقات الطويلة لقراءة أوضح وحجم خط أكبر.'
                            : '💡 Tip: Split Cards recommended for longer ranges for optimal readability & larger text.',
                        style: AppTypography.caption(context).copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.gold
                              : AppColors.tealPrimary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                ],

                // The Rendered Share Card wrapped in RepaintBoundary for high-res PNG capture
                RepaintBoundary(
                  key: _cardKey,
                  child: _buildShareCard(item, context, isArabic),
                ),

                const SizedBox(height: AppSpacing.md),

                // Traversal Controls (Previous, Counter / Hadith Picker, Next)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    OutlinedButton.icon(
                      onPressed: () => _previousItem(total),
                      icon: Icon(
                        isArabic ? Icons.arrow_forward : Icons.arrow_back,
                        size: 16,
                      ),
                      label: Text(isArabic ? 'السابق' : 'Previous'),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_contentType == ShareContentType.hadith) ...[
                          IconButton(
                            key: const Key('hadith_picker_button'),
                            tooltip: isArabic ? 'قائمة الأحاديث الشريفة' : 'Hadith List',
                            icon: const Icon(Icons.format_list_bulleted, size: 20),
                            onPressed: () => _showHadithPickerSheet(context, isArabic, isDark, items),
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          '${_currentIndex + 1} / $total',
                          textDirection: TextDirection.ltr,
                          style: AppTypography.caption(context).copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _nextItem(total),
                      icon: Icon(
                        isArabic ? Icons.arrow_back : Icons.arrow_forward,
                        size: 16,
                      ),
                      label: Text(isArabic ? 'التالي' : 'Next'),
                    ),
                  ],
                ),

                const SizedBox(height: AppSpacing.lg),

                // Action Buttons: Copy Text & Export Image
                Row(
                  children: [
                    // Copy Formatted Text Button
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                        onPressed: () => _copyFormattedText(item, context, isArabic),
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: Text(
                          isArabic ? 'نسخ النص' : 'Copy Formatted Text to Share',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    // Export High-Res PNG Button
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
                          backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                          foregroundColor: isDark ? Colors.black : Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                          ),
                        ),
                        onPressed: _isExporting ? null : () => exportCardPng(),
                        icon: _isExporting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.image_outlined, size: 18),
                        label: Text(
                          isArabic ? 'تصدير صورة' : 'Export PNG',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_isSplitMode &&
                    activeQuranPayload != null &&
                    activeQuranPayload.verseList != null &&
                    activeQuranPayload.verseList!.length > 1) ...[
                  const SizedBox(height: AppSpacing.xs),
                  OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      ),
                    ),
                    onPressed: () => _copyFullRangeText(activeQuranPayload, context, isArabic),
                    icon: const Icon(Icons.copy_all_rounded, size: 18),
                    label: Text(
                      isArabic
                          ? 'نسخ كامل النطاق المختار (${activeQuranPayload.verseList!.length} آيات)'
                          : 'Copy Full Selected Range (${activeQuranPayload.verseList!.length} verses)',
                      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.sm),

                // Privacy guarantee note
                Text(
                  isArabic
                      ? '🔒 جميع البطاقات والصور مولدة محلياً 100% بدون أي تتبع أو أذونات خارجية.'
                      : '🔒 All cards and images are generated 100% locally on device with zero tracking.',
                  style: AppTypography.caption(context).copyWith(fontSize: 10),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
    );
  }

  Widget _buildThemeButton({
    required ShareCardTheme theme,
    required Color color,
    required String label,
    Color? borderColor,
  }) {
    final isSelected = _selectedTheme == theme;

    return AccessibleTapTarget(
      semanticLabel: label,
      onTap: () => setState(() => _selectedTheme = theme),
      customBorder: const CircleBorder(),
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? AppColors.gold : (borderColor ?? Colors.transparent),
            width: isSelected ? 2.5 : 1.0,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.gold.withValues(alpha: 0.5),
                    blurRadius: 6,
                    spreadRadius: 1,
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _buildShareCard(ShareableCardItem item, BuildContext context, bool isArabic) {
    Color cardBg;
    Color textColor;
    Color subtextColor;
    Color accentColor;
    Color borderColor;

    switch (_selectedTheme) {
      case ShareCardTheme.teal:
        cardBg = AppColors.tealPrimary;
        textColor = Colors.white;
        subtextColor = Colors.white.withValues(alpha: 0.85);
        accentColor = AppColors.gold;
        borderColor = AppColors.gold.withValues(alpha: 0.5);
        break;
      case ShareCardTheme.obsidian:
        cardBg = AppColors.darkBackground;
        textColor = Colors.white;
        subtextColor = AppColors.darkTextSecondary;
        accentColor = AppColors.gold;
        borderColor = AppColors.gold.withValues(alpha: 0.4);
        break;
      case ShareCardTheme.gold:
        cardBg = AppColors.gold;
        textColor = const Color(0xFF1E1E1E);
        subtextColor = const Color(0xFF333333);
        accentColor = AppColors.tealPrimary;
        borderColor = Colors.black.withValues(alpha: 0.15);
        break;
      case ShareCardTheme.ivory:
        cardBg = AppColors.lightBackground;
        textColor = AppColors.lightTextPrimary;
        subtextColor = AppColors.lightTextSecondary;
        accentColor = AppColors.tealPrimary;
        borderColor = AppColors.gold.withValues(alpha: 0.6);
        break;
    }

    final arLen = item.arabicText.length;
    final double arFontSize = arLen > 800
        ? 12.5
        : (arLen > 500 ? 13.5 : (arLen > 300 ? 15.0 : (arLen > 150 ? 17.0 : 19.5)));
    final double arLineHeight = arLen > 800
        ? 1.5
        : (arLen > 500 ? 1.6 : (arLen > 300 ? 1.65 : (arLen > 150 ? 1.75 : 1.9)));

    final enLen = item.englishText.length;
    final double enFontSize = enLen > 800
        ? 10.0
        : (enLen > 500 ? 11.0 : (enLen > 300 ? 11.5 : (enLen > 150 ? 12.0 : 13.0)));
    final double enLineHeight = enLen > 800
        ? 1.3
        : (enLen > 500 ? 1.35 : (enLen > 300 ? 1.4 : 1.5));

    final narrator = (!isArabic && item.narratorEnglish != null && item.narratorEnglish!.isNotEmpty)
        ? item.narratorEnglish!
        : (item.narratorArabic ?? '');

    return AppCard(
      padding: EdgeInsets.zero,
      borderColor: borderColor,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: borderColor, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header Ornament & Bismillah (suppressed for Al-Fatihah 1 and Surah 9)
            if (_shouldShowHeaderBasmala(item)) ...[
              Center(
                child: Text(
                  '﷽',
                  style: TextStyle(
                    fontFamily: 'AmiriQuran',
                    fontSize: 20,
                    color: accentColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],

            // Narrator / Surah reference if present (localized)
            if (narrator.isNotEmpty) ...[
              Text(
                narrator,
                style: TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: accentColor,
                ),
                textAlign: TextAlign.center,
                textDirection: (!isArabic && item.narratorEnglish != null && item.narratorEnglish!.isNotEmpty)
                    ? TextDirection.ltr
                    : TextDirection.rtl,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],

            // Arabic Text
            if (item.isQuran)
              _buildQuranVerseContent(item, textColor, accentColor, arFontSize, arLineHeight)
            else
              Text(
                '«${item.arabicText}»',
                style: TextStyle(
                  fontFamily: 'AmiriQuran',
                  fontSize: arFontSize,
                  height: arLineHeight,
                  color: textColor,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
              ),
            const SizedBox(height: AppSpacing.md),

            // English Translation or Dignified Review Badge
            if (item.englishText.trim().isNotEmpty) ...[
              Text(
                '"${item.englishText.trim()}"',
                style: TextStyle(
                  fontSize: enFontSize,
                  fontStyle: FontStyle.italic,
                  height: enLineHeight,
                  color: subtextColor,
                ),
                textAlign: TextAlign.center,
                textDirection: TextDirection.ltr,
              ),
            ],
            const SizedBox(height: AppSpacing.md),

            // Divider with Gold Accent
            Divider(color: accentColor.withValues(alpha: 0.3)),
            const SizedBox(height: AppSpacing.xs),

            // Bottom Attribution & App Branding
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.reference,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: accentColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.spa, size: 12, color: accentColor),
                    const SizedBox(width: 4),
                    Text(
                      'NOOR • تطبيق نور الرحمن',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                        color: textColor.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuranVerseContent(
    ShareableCardItem item,
    Color textColor,
    Color accentColor,
    double arFontSize,
    double arLineHeight,
  ) {
    final verses = item.verses;
    if (verses != null && verses.isNotEmpty) {
      final spans = <InlineSpan>[];
      for (int i = 0; i < verses.length; i++) {
        final v = verses[i];
        final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
          v.arabicText,
          surahNumber: item.surahNumber ?? 0,
          ayahNumber: v.ayahNumber,
        );
        final cleanText = _stripDecorations(textWithoutBasmala);
        spans.add(TextSpan(text: cleanText));
        spans.add(const TextSpan(text: ' '));
        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: AyahRosette(
                ayahNumber: v.ayahNumber,
                size: 26,
                color: accentColor,
                style: AyahRosetteStyle.circular,
              ),
            ),
          ),
        );
        if (i < verses.length - 1) {
          spans.add(const TextSpan(text: ' '));
        }
      }

      return Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: TextStyle(
          fontFamily: 'AmiriQuran',
          fontSize: arFontSize,
          height: arLineHeight,
          color: textColor,
          fontWeight: FontWeight.bold,
        ),
      );
    }

    // Fallback if verses list not populated: render clean text with single medallion
    final textWithoutBasmala = QuranTextUtils.stripOpeningBasmalaIfNeeded(
      item.arabicText,
      surahNumber: item.surahNumber ?? 0,
      ayahNumber: item.startAyah ?? 1,
    );
    final cleanText = _stripDecorations(textWithoutBasmala);
    final ayahNum = item.startAyah ?? int.tryParse(item.hadithNumber?.toString() ?? '') ?? 1;

    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: cleanText),
          const TextSpan(text: ' '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: AyahRosette(
                ayahNumber: ayahNum,
                size: 26,
                color: accentColor,
                style: AyahRosetteStyle.circular,
              ),
            ),
          ),
        ],
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      style: TextStyle(
        fontFamily: 'AmiriQuran',
        fontSize: arFontSize,
        height: arLineHeight,
        color: textColor,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
