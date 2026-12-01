import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../services/audio/default_audio_provider.dart';
import '../../application/quran_audio_controller.dart';
import '../screens/reciters_downloads_screen.dart';
import 'reciter_selector_sheet.dart';

class QuranAudioPlayerBar extends ConsumerWidget {
  const QuranAudioPlayerBar({
    super.key,
    required this.surahNumber,
    required this.surahName,
  });

  final int surahNumber;
  final String surahName;

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    if (d.inHours > 0) {
      final hours = d.inHours.toString();
      return '$hours:$minutes:$seconds';
    }
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final audioState = ref.watch(quranAudioControllerProvider);
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isArabic = Localizations.localeOf(context).languageCode.startsWith('ar');

    if (!audioState.isPanelVisible) {
      return const SizedBox.shrink();
    }

    final pos = audioState.position;
    final dur = audioState.duration;
    final maxSeconds = dur.inSeconds > 0 ? dur.inSeconds.toDouble() : 1.0;
    final currentSeconds = pos.inSeconds.toDouble().clamp(0.0, maxSeconds);

    final currentAyah = audioState.currentAyahNumber ?? 1;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurfaceSubtle : AppColors.tealPrimary,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header: Surah title & Ayah number, reciter name, and action buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            audioState.isFullSurahPlayback
                                ? '$surahName • ${isArabic ? "السورة كاملة" : "Full Surah"}'
                                : '$surahName • ${isArabic ? "الآية $currentAyah" : "Ayah $currentAyah"}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (audioState.isOffline)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                            decoration: BoxDecoration(
                              color: Colors.green.withValues(alpha: 0.25),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.offline_pin, size: 11, color: Colors.greenAccent),
                                const SizedBox(width: 2),
                                Text(
                                  isArabic ? 'محلي' : 'Offline',
                                  style: const TextStyle(
                                    color: Colors.greenAccent,
                                    fontSize: 9,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    AccessibleTapTarget(
                      semanticLabel: isArabic ? 'تغيير القارئ' : 'Change reciter',
                      onTap: () => showReciterSelectorBottomSheet(context, ref),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              isArabic ? audioState.reciterNameArabic : audioState.reciterName,
                              style: TextStyle(
                                color: AppColors.gold.withValues(alpha: 0.9),
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(
                            Icons.arrow_drop_down,
                            size: 16,
                            color: AppColors.gold,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Builder(
                          builder: (context) {
                            String reciterLicense;
                            Color badgeColor;
                            if (audioState.reciterId.startsWith('qf_')) {
                              reciterLicense = isArabic ? 'تلاوة معتمدة' : 'Official Recitation';
                              badgeColor = Colors.teal;
                            } else if (audioState.reciterId == 'anas_adam_cc_by_sa') {
                              reciterLicense = 'CC BY-SA 4.0';
                              badgeColor = Colors.teal;
                            } else if (audioState.reciterId == 'aaqib_azeez_cc0') {
                              reciterLicense = DefaultAudioProvider.aaqibAzeezReciter.getSurahLicense(surahNumber);
                              badgeColor = Colors.teal;
                            } else {
                              reciterLicense = isArabic ? 'تلاوة معتمدة' : 'Official Recitation';
                              badgeColor = Colors.teal;
                            }

                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                color: badgeColor.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: badgeColor.withValues(alpha: 0.5),
                                  width: 0.8,
                                ),
                              ),
                              child: Text(
                                reciterLicense,
                                style: TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.bold,
                                  color: badgeColor == Colors.teal ? Colors.tealAccent : Colors.amberAccent,
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Change Reciter Button
                  AccessibleTapTarget(
                    semanticLabel: isArabic ? 'تغيير القارئ' : 'Change Reciter',
                    onTap: () => showReciterSelectorBottomSheet(context, ref),
                    child: Tooltip(
                      message: isArabic ? 'تغيير القارئ' : 'Change Reciter',
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.record_voice_over_outlined,
                          size: 20,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  // Open Reciters & Downloads Screen
                  AccessibleTapTarget(
                    semanticLabel: isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => const RecitersDownloadsScreen(),
                        ),
                      );
                    },
                    child: Tooltip(
                      message: isArabic ? 'القرّاء والتنزيلات' : 'Reciters & Downloads',
                      child: const Padding(
                        padding: EdgeInsets.all(6),
                        child: Icon(
                          Icons.download_for_offline_outlined,
                          size: 21,
                          color: AppColors.gold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 2),
                  // Close panel button
                  AccessibleTapTarget(
                    semanticLabel: isArabic ? 'إغلاق مشغل الصوت' : 'Close player',
                    onTap: () => audioCtrl.hidePanel(),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(Icons.close, size: 18, color: Colors.white70),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Slider & Time row
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 3,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
              activeTrackColor: AppColors.gold,
              inactiveTrackColor: Colors.white24,
              thumbColor: AppColors.gold,
            ),
            child: Slider(
              value: currentSeconds,
              min: 0.0,
              max: maxSeconds,
              onChanged: (val) {
                audioCtrl.seek(Duration(seconds: val.round()));
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _formatDuration(pos),
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
                Text(
                  dur.inSeconds > 0 ? _formatDuration(dur) : '--:--',
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),

          if (audioState.errorMessage != null) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.red.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, size: 16, color: Colors.amberAccent),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      audioState.errorMessage!,
                      style: const TextStyle(color: Colors.amberAccent, fontSize: 11),
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      audioCtrl.playAyah(surahNumber, currentAyah);
                    },
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    child: Text(
                      isArabic ? 'إعادة' : 'Retry',
                      style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 6),

          // Main Controls Row: Repeat, Prev Ayah, Play/Pause, Next Ayah, Speed
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // Repeat Ayah Toggle (for pronunciation practice)
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'تكرار الآية للتعلم' : 'Repeat verse',
                onTap: () {
                  final nextCount = audioState.repeatCount == 1
                      ? 3
                      : (audioState.repeatCount == 3
                          ? 5
                          : (audioState.repeatCount == 5 ? 10 : 1));
                  audioCtrl.setRepeatCount(nextCount);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: audioState.repeatCount > 1
                        ? AppColors.gold.withValues(alpha: 0.3)
                        : Colors.transparent,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.repeat,
                        size: 18,
                        color: audioState.repeatCount > 1 ? AppColors.gold : Colors.white70,
                      ),
                      if (audioState.repeatCount > 1) ...[
                        const SizedBox(width: 2),
                        Text(
                          '${audioState.repeatCount}x',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppColors.gold,
                          ),
                        ),
                        if (audioState.repeatDelaySeconds > 0) ...[
                          const SizedBox(width: 2),
                          Text(
                            '+${audioState.repeatDelaySeconds}s',
                            style: TextStyle(
                              fontSize: 9,
                              color: Colors.white.withValues(alpha: 0.85),
                            ),
                          ),
                        ],
                      ],
                      if (audioState.isWaitingRepeatDelay) ...[
                        const SizedBox(width: 2),
                        const Icon(Icons.pause, size: 10, color: Colors.amberAccent),
                      ],
                    ],
                  ),
                ),
              ),

              // Previous Ayah Button
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'الآية السابقة' : 'Previous Ayah',
                onTap: () => audioCtrl.previousAyah(),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.skip_previous, size: 24, color: Colors.white),
                ),
              ),

              // Play / Pause Circle Button
              AccessibleTapTarget(
                semanticLabel: audioState.isPlaying
                    ? (isArabic ? 'إيقاف مؤقت' : 'Pause recitation')
                    : (isArabic ? 'تشغيل التلاوة' : 'Play recitation'),
                onTap: () {
                  if (audioState.reciterId == 'anas_adam_cc_by_sa' || audioState.isFullSurahPlayback) {
                    audioCtrl.togglePlayPauseSurah(surahNumber);
                  } else {
                    audioCtrl.togglePlayPauseAyah(surahNumber, currentAyah);
                  }
                },
                child: Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: audioState.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.2,
                              color: AppColors.tealPrimary,
                            ),
                          )
                        : Icon(
                            audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 28,
                            color: AppColors.tealPrimary,
                          ),
                  ),
                ),
              ),

              // Next Ayah Button
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'الآية التالية' : 'Next Ayah',
                onTap: () => audioCtrl.nextAyah(),
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(Icons.skip_next, size: 24, color: Colors.white),
                ),
              ),

              // Playback Speed Toggle (0.75x, 1.0x, 1.25x)
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'سرعة التلاوة' : 'Playback Speed',
                onTap: () {
                  final nextSpeed = audioState.speed == 1.0
                      ? 0.75
                      : (audioState.speed == 0.75 ? 1.25 : 1.0);
                  audioCtrl.setSpeed(nextSpeed);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    color: audioState.speed != 1.0
                        ? AppColors.gold.withValues(alpha: 0.3)
                        : Colors.transparent,
                  ),
                  child: Text(
                    '${audioState.speed}x',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: audioState.speed != 1.0 ? AppColors.gold : Colors.white70,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
