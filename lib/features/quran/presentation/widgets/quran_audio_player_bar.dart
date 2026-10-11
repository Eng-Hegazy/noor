import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/accessibility/accessible_tap_target.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/quran_audio_controller.dart';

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

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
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
          // Header: Surah title, reciter name, and close button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      surahName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      audioState.reciterName,
                      style: TextStyle(
                        color: AppColors.gold.withValues(alpha: 0.9),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Change reciter button
                  AccessibleTapTarget(
                    semanticLabel: isArabic ? 'تغيير القارئ' : 'Change reciter',
                    onTap: () => _showReciterSheet(context, ref, isArabic),
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.record_voice_over_outlined,
                        size: 20,
                        color: AppColors.gold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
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
            const SizedBox(height: 4),
            Text(
              audioState.errorMessage!,
              style: const TextStyle(color: Colors.amberAccent, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],

          const SizedBox(height: 6),

          // Controls Row: Rewind 10s, Play/Pause, Forward 10s
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'ترجيع 10 ثوان' : 'Rewind 10 seconds',
                onTap: () {
                  final newPos = pos - const Duration(seconds: 10);
                  audioCtrl.seek(newPos < Duration.zero ? Duration.zero : newPos);
                },
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.replay_10, size: 26, color: Colors.white),
                ),
              ),
              const SizedBox(width: 20),
              // Play/Pause circle
              AccessibleTapTarget(
                semanticLabel: audioState.isPlaying
                    ? (isArabic ? 'إيقاف مؤقت' : 'Pause recitation')
                    : (isArabic ? 'تشغيل التلاوة' : 'Play recitation'),
                onTap: () => audioCtrl.togglePlayPause(surahNumber),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: audioState.isLoading
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.tealPrimary,
                            ),
                          )
                        : Icon(
                            audioState.isPlaying ? Icons.pause : Icons.play_arrow,
                            size: 30,
                            color: AppColors.tealPrimary,
                          ),
                  ),
                ),
              ),
              const SizedBox(width: 20),
              AccessibleTapTarget(
                semanticLabel: isArabic ? 'تقديم 10 ثوان' : 'Forward 10 seconds',
                onTap: () {
                  final newPos = pos + const Duration(seconds: 10);
                  audioCtrl.seek(newPos > dur ? dur : newPos);
                },
                child: const Padding(
                  padding: EdgeInsets.all(8),
                  child: Icon(Icons.forward_10, size: 26, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showReciterSheet(BuildContext context, WidgetRef ref, bool isArabic) {
    final audioCtrl = ref.read(quranAudioControllerProvider.notifier);
    final currentId = ref.read(quranAudioControllerProvider).reciterId;

    showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  isArabic ? 'اختر القارئ' : 'Select Reciter',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.mic, color: AppColors.gold),
                  title: const Text('محمود خليل الحصري (مرتل)'),
                  subtitle: const Text('إذاعة القرآن الكريم - النسخة المعتمدة'),
                  trailing: currentId == 'husary'
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    audioCtrl.setReciter('husary', 'Mahmoud Khalil Al-Husary (محمود خليل الحصري)');
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.mic, color: AppColors.gold),
                  title: const Text('مشاري راشد العفاسي'),
                  subtitle: const Text('تلاوة مرتلة عالية الجودة'),
                  trailing: currentId == 'alafasy'
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    audioCtrl.setReciter('alafasy', 'Mishary Rashid Alafasy (مشاري راشد العفاسي)');
                    Navigator.pop(sheetContext);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.mic, color: AppColors.gold),
                  title: const Text('عبد الباسط عبد الصمد (مرتل)'),
                  subtitle: const Text('إذاعة القرآن الكريم - النسخة المعتمدة'),
                  trailing: currentId == 'abdulbaset'
                      ? const Icon(Icons.check, color: AppColors.tealPrimary)
                      : null,
                  onTap: () {
                    audioCtrl.setReciter('abdulbaset', 'AbdulBaset AbdulSamad (عبد الباسط عبد الصمد)');
                    Navigator.pop(sheetContext);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
