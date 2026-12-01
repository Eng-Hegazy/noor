import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/models/ruqyah_item.dart';
import '../../../../data/repositories/ruqyah_repository.dart';
import '../../../quran/application/quran_audio_controller.dart';
import '../../../quran/presentation/widgets/reciter_selector_sheet.dart';
import '../../../../services/audio/audio_providers.dart';
import '../../../../services/audio/default_audio_provider.dart';
import '../widgets/ruqyah_card.dart';

/// Screen presenting the dedicated, human-verified Authentic Ruqyah section.
class RuqyahHomeScreen extends ConsumerStatefulWidget {
  const RuqyahHomeScreen({super.key});

  @override
  ConsumerState<RuqyahHomeScreen> createState() => _RuqyahHomeScreenState();
}

class _RuqyahHomeScreenState extends ConsumerState<RuqyahHomeScreen> {
  final Map<String, int> _counters = {};
  RuqyahCategory _selectedCategory = RuqyahCategory.all;
  String _searchQuery = '';
  String? _activeRuqyahId;
  AudioPlayer? _duaPlayer;
  StreamSubscription<PlayerState>? _duaPlayerSub;
  bool _isDuaPlaying = false;
  bool _isDuaPaused = false;

  @override
  void initState() {
    super.initState();
    _duaPlayer = AudioPlayer();
    _duaPlayerSub = _duaPlayer!.playerStateStream.listen((playerState) {
      final isPlaying = playerState.playing;
      final processingState = playerState.processingState;
      if (processingState == ProcessingState.completed) {
        _duaPlayer?.stop();
        if (mounted) {
          setState(() {
            _activeRuqyahId = null;
            _isDuaPlaying = false;
            _isDuaPaused = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isDuaPlaying = isPlaying;
            _isDuaPaused = !isPlaying && processingState != ProcessingState.idle;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _duaPlayerSub?.cancel();
    _duaPlayer?.dispose();
    super.dispose();
  }

  void _handlePlayAudio(RuqyahItem item) async {
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final audioState = ref.read(quranAudioControllerProvider);

    // 1. If the exact same item is already active -> toggle Play/Pause
    if (_activeRuqyahId == item.id) {
      if (item.surahNumber != null) {
        if (audioState.isPlaying) {
          await audioCtrl.pause();
        } else {
          await audioCtrl.resume();
        }
      } else if (item.audioAssetPath != null && _duaPlayer != null) {
        if (_isDuaPlaying) {
          await _duaPlayer!.pause();
        } else {
          await _duaPlayer!.play();
        }
      }
      return;
    }

    // 2. Starting Quranic playback for specific verse/range
    if (item.surahNumber != null) {
      if (_duaPlayer != null && (_isDuaPlaying || _isDuaPaused)) {
        await _duaPlayer!.stop();
      }
      setState(() {
        _activeRuqyahId = item.id;
        _isDuaPlaying = false;
        _isDuaPaused = false;
      });

      final audioProv = ref.read(audioProvider);
      final availableReciters = await audioProv.getAvailableReciters();
      final currentReciter = availableReciters.where((r) => r.id == audioState.reciterId).firstOrNull;
      if (currentReciter == null || !currentReciter.supportsAyahPlayback) {
        final fallbackReciter = availableReciters.firstWhere(
          (r) => r.supportsAyahPlayback,
          orElse: () => DefaultAudioProvider.minshawyReciter,
        );
        await audioCtrl.switchReciter(
          fallbackReciter.id,
          fallbackReciter.name,
          fallbackReciter.nameArabic,
        );
      }

      final start = item.startAyah ?? 1;
      final end = item.endAyah;
      await audioCtrl.playAyah(item.surahNumber!, start, maxAyahsInSurah: end);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isArabic
                  ? 'بدء تلاوة ${item.titleArabic}'
                  : 'Starting recitation for ${item.titleEnglish}',
            ),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else if (item.audioAssetPath != null && _duaPlayer != null) {
      // 3. Starting Sunnah Prophetic supplication playback from local asset
      await audioCtrl.stop();
      setState(() {
        _activeRuqyahId = item.id;
      });

      try {
        await _duaPlayer!.setAsset(item.audioAssetPath!);
        await _duaPlayer!.play();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic
                    ? 'تشغيل صوت ${item.titleArabic}'
                    : 'Playing recitation for ${item.titleEnglish}',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                isArabic ? 'تعذر تشغيل الصوت' : 'Failed to play audio',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      }
    }
  }

  void _showRestartDialog(BuildContext context, bool isArabic, bool isDark) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : AppColors.lightSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Icon(Icons.restart_alt_rounded, color: isDark ? AppColors.gold : AppColors.tealPrimary),
            const SizedBox(width: 8),
            Text(isArabic ? 'إعادة بدء جلسة الرقية' : 'Restart Ruqyah Session'),
          ],
        ),
        content: Text(
          isArabic
              ? 'هل ترغب في تصفير جميع العدادات والبدء من جديد؟'
              : 'Do you want to reset all counters and start afresh?',
          style: TextStyle(
            color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(isArabic ? 'إلغاء' : 'Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
              foregroundColor: isDark ? Colors.black : Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: () {
              Navigator.pop(dialogCtx);
              setState(() {
                _counters.clear();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isArabic
                        ? 'تمت إعادة ضبط جلسة الرقية والبدء من جديد'
                        : 'Ruqyah session has been reset',
                  ),
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            child: Text(isArabic ? 'نعم، أعد البدء' : 'Yes, Restart'),
          ),
        ],
      ),
    );
  }

  Widget _buildAudioBottomBar(
    BuildContext context,
    QuranAudioState audioState,
    bool isDark,
    bool isArabic,
    RuqyahRepository repo,
  ) {
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final allItems = repo.getItemsByCategory(RuqyahCategory.all);
    final playingItem = allItems.cast<RuqyahItem?>().firstWhere(
          (i) => i?.id == _activeRuqyahId,
          orElse: () => null,
        );

    final isQuranActive = playingItem?.surahNumber != null;
    final isPlaying = isQuranActive ? audioState.isPlaying : _isDuaPlaying;

    final title = playingItem != null
        ? (isArabic ? playingItem.titleArabic : playingItem.titleEnglish)
        : (isArabic ? 'تلاوة الرقية' : 'Ruqyah Recitation');

    final subtitle = isQuranActive
        ? (isArabic ? audioState.reciterNameArabic : audioState.reciterName)
        : (isArabic
            ? (playingItem?.reciterNameArabic ?? 'صوت الأذكار والأدعية النبوية')
            : (playingItem?.reciterName ?? 'Prophetic Supplication Audio'));

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurfaceSubtle : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.1),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            // Play / Pause Button
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                  size: 26,
                ),
                tooltip: isPlaying
                    ? (isArabic ? 'إيقاف مؤقت' : 'Pause')
                    : (isArabic ? 'استئناف' : 'Resume'),
                onPressed: () async {
                  if (isQuranActive) {
                    if (audioState.isPlaying) {
                      await audioCtrl.pause();
                    } else {
                      await audioCtrl.resume();
                    }
                  } else if (_duaPlayer != null) {
                    if (_isDuaPlaying) {
                      await _duaPlayer!.pause();
                    } else {
                      await _duaPlayer!.play();
                    }
                  }
                },
              ),
            ),
            const SizedBox(width: 12),
            // Title & Reciter Info
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  InkWell(
                    onTap: isQuranActive
                        ? () => showReciterSelectorBottomSheet(context, ref, requireAyahSupport: true)
                        : null,
                    borderRadius: BorderRadius.circular(4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Flexible(
                          child: Text(
                            subtitle,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isQuranActive ? FontWeight.w600 : FontWeight.normal,
                              color: isQuranActive
                                  ? (isDark ? AppColors.gold : AppColors.tealPrimary)
                                  : AppColors.textSecondary(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isQuranActive) ...[
                          const SizedBox(width: 2),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 16,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Stop / Close Audio Button
            IconButton(
              icon: const Icon(Icons.close_rounded, size: 22),
              tooltip: isArabic ? 'إغلاق وإيقاف الصوت' : 'Stop & Close',
              color: isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary,
              onPressed: () async {
                await audioCtrl.stop();
                await _duaPlayer?.stop();
                setState(() {
                  _activeRuqyahId = null;
                  _isDuaPlaying = false;
                  _isDuaPaused = false;
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');
    final repo = ref.watch(ruqyahRepositoryProvider);
    final audioState = ref.watch(quranAudioControllerProvider);

    // Listen to Quran audio completion to automatically reset active ruqyah item
    ref.listen<QuranAudioState>(quranAudioControllerProvider, (prev, next) {
      if (next.status == QuranPlaybackStatus.completed || next.status == QuranPlaybackStatus.idle) {
        final allItems = repo.getItemsByCategory(RuqyahCategory.all);
        final active = allItems.where((i) => i.id == _activeRuqyahId).firstOrNull;
        if (active?.surahNumber != null && mounted) {
          setState(() {
            _activeRuqyahId = null;
          });
        }
      }
    });

    var items = repo.getItemsByCategory(_selectedCategory);
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase().trim();
      items = items.where((item) {
        return item.titleArabic.contains(q) ||
            item.titleEnglish.toLowerCase().contains(q) ||
            item.arabicText.contains(q) ||
            item.englishTranslation.toLowerCase().contains(q);
      }).toList();
    }

    final allItems = repo.getItemsByCategory(RuqyahCategory.all);
    final completedCount = allItems.where((i) => (_counters[i.id] ?? 0) >= i.recommendedRepetitions).length;

    final isBottomBarVisible = _activeRuqyahId != null &&
        ((audioState.currentSurahNumber != null && audioState.status != QuranPlaybackStatus.idle) ||
            _isDuaPlaying ||
            _isDuaPaused);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isArabic ? 'الرقية الشرعية المطهرة' : 'Authentic Ruqyah',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.record_voice_over_outlined),
            tooltip: isArabic ? 'اختيار القارئ للرقية' : 'Select Ruqyah Reciter',
            onPressed: () => showReciterSelectorBottomSheet(context, ref, requireAyahSupport: true),
          ),
          IconButton(
            icon: const Icon(Icons.restart_alt_rounded),
            tooltip: isArabic ? 'إعادة بدء الجلسة' : 'Restart Session',
            onPressed: () => _showRestartDialog(context, isArabic, isDark),
          ),
          IconButton(
            icon: const Icon(Icons.verified_outlined),
            tooltip: isArabic ? 'سجل التوثيق والمصادر' : 'Content Provenance',
            onPressed: () => context.push('/provenance'),
          ),
        ],
      ),
      bottomNavigationBar: isBottomBarVisible
          ? _buildAudioBottomBar(context, audioState, isDark, isArabic, repo)
          : null,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Theological & Medical Ethics Disclaimer Card
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.health_and_safety_outlined,
                          color: isDark ? AppColors.gold : AppColors.tealPrimary,
                          size: 24,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isArabic ? 'تنبيه شرعي وطبي' : 'Theological & Medical Note',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark ? AppColors.gold : AppColors.tealPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isArabic
                                    ? 'الرقية الشرعية هي عبادة ودعاء واستشفاء بآيات القرآن والأدعية النبوية الصحيحة. الرقية لا تُغني عن استشارة الأطباء المختصين وتناول العلاج الطبي الموصوف، ولا يُدّعى فيها علاجٌ حتمي أو مضمون خارج مشيئة الله عز وجل.'
                                    : 'Ruqyah is an act of worship and prayer for healing through authentic Quranic verses and Prophetic supplications. It does not replace competent medical care, nor does it guarantee unconditional healing independent of Allah’s will.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary(context),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Session Progress Banner
                  if (completedCount > 0)
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isDark ? AppColors.gold : AppColors.tealPrimary).withValues(alpha: 0.25),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline_rounded,
                            color: isDark ? AppColors.gold : AppColors.tealPrimary,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isArabic
                                      ? 'تم إكمال $completedCount من ${allItems.length} أذكار ورقى'
                                      : 'Completed $completedCount of ${allItems.length} Ruqyah items',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12.5,
                                    color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: allItems.isEmpty ? 0 : completedCount / allItems.length,
                                    minHeight: 4,
                                    backgroundColor: isDark ? Colors.white12 : Colors.black12,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      isDark ? AppColors.gold : AppColors.tealPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            onPressed: () => _showRestartDialog(context, isArabic, isDark),
                            icon: const Icon(Icons.restart_alt, size: 16),
                            label: Text(isArabic ? 'تصفير' : 'Reset'),
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              foregroundColor: isDark ? AppColors.gold : AppColors.tealPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),

                  // 2. Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ChoiceChip(
                          label: Text(isArabic ? 'الكل' : 'All'),
                          selected: _selectedCategory == RuqyahCategory.all,
                          onSelected: (val) {
                            if (val) setState(() => _selectedCategory = RuqyahCategory.all);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(isArabic ? 'آيات القرآن الكريم' : 'From the Quran'),
                          selected: _selectedCategory == RuqyahCategory.quran,
                          onSelected: (val) {
                            if (val) setState(() => _selectedCategory = RuqyahCategory.quran);
                          },
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(isArabic ? 'الأدعية النبوية' : 'Prophetic Duas'),
                          selected: _selectedCategory == RuqyahCategory.sunnah,
                          onSelected: (val) {
                            if (val) setState(() => _selectedCategory = RuqyahCategory.sunnah);
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Search Bar
                  TextField(
                    onChanged: (val) => setState(() => _searchQuery = val),
                    decoration: InputDecoration(
                      hintText: isArabic
                          ? 'البحث في نصوص الرقية والأدعية...'
                          : 'Search Ruqyah texts and supplications...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () => setState(() => _searchQuery = ''),
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // 4. Items List or Empty state
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      const Icon(Icons.search_off, size: 48, color: Colors.grey),
                      const SizedBox(height: 10),
                      Text(
                        isArabic ? 'لا توجد نتائج مطابقة' : 'No matching Ruqyah items found',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList.builder(
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final currentCount = _counters[item.id] ?? 0;

                  final isThisItemPlaying = _activeRuqyahId == item.id &&
                      ((item.surahNumber != null && audioState.isPlaying) ||
                          (item.audioAssetPath != null && _isDuaPlaying));

                  final isThisItemPaused = _activeRuqyahId == item.id &&
                      ((item.surahNumber != null &&
                              !audioState.isPlaying &&
                              audioState.status == QuranPlaybackStatus.paused) ||
                          (item.audioAssetPath != null && _isDuaPaused));

                  return RepaintBoundary(
                    key: ValueKey('${item.id}_$currentCount'),
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: RuqyahCard(
                        item: item,
                        isArabic: isArabic,
                        isDark: isDark,
                        initialCounter: currentCount,
                        onCounterChanged: (newVal) {
                          setState(() {
                            _counters[item.id] = newVal;
                          });
                        },
                        isAudioPlaying: isThisItemPlaying,
                        isAudioPaused: isThisItemPaused,
                        onPlayAudio: item.hasAudio ? _handlePlayAudio : null,
                      ),
                    ),
                  );
                },
              ),
            ),
          SliverToBoxAdapter(
            child: SizedBox(
              height: isBottomBarVisible ? 80 : 24,
            ),
          ),
        ],
      ),
    );
  }
}
