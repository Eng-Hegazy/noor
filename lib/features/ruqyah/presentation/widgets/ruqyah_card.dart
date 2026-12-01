import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../data/models/ruqyah_item.dart';

/// Interactive card presenting an authentic Ruqyah passage or Prophetic supplication.
class RuqyahCard extends StatefulWidget {
  const RuqyahCard({
    super.key,
    required this.item,
    required this.isArabic,
    required this.isDark,
    this.onPlayAudio,
    this.initialCounter = 0,
    this.onCounterChanged,
    this.isAudioPlaying = false,
    this.isAudioPaused = false,
  });

  final RuqyahItem item;
  final bool isArabic;
  final bool isDark;
  final void Function(RuqyahItem item)? onPlayAudio;
  final int initialCounter;
  final ValueChanged<int>? onCounterChanged;
  final bool isAudioPlaying;
  final bool isAudioPaused;

  @override
  State<RuqyahCard> createState() => _RuqyahCardState();
}

class _RuqyahCardState extends State<RuqyahCard> {
  late int _counter;

  @override
  void initState() {
    super.initState();
    _counter = widget.initialCounter;
  }

  @override
  void didUpdateWidget(covariant RuqyahCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialCounter != oldWidget.initialCounter) {
      _counter = widget.initialCounter;
    }
  }

  void _handleTap() {
    HapticFeedback.lightImpact();
    setState(() {
      if (_counter >= widget.item.recommendedRepetitions) {
        // Already completed: tap to uncheck / reset
        _counter = 0;
      } else {
        _counter++;
      }
    });
    widget.onCounterChanged?.call(_counter);
  }

  void _decrement() {
    if (_counter > 0) {
      HapticFeedback.lightImpact();
      setState(() {
        _counter--;
      });
      widget.onCounterChanged?.call(_counter);
    }
  }

  void _reset() {
    HapticFeedback.selectionClick();
    setState(() {
      _counter = 0;
    });
    widget.onCounterChanged?.call(0);
  }

  @override
  Widget build(BuildContext context) {
    final isDone = _counter >= widget.item.recommendedRepetitions;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: widget.isDark ? AppColors.darkSurface : AppColors.lightSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(
          color: isDone
              ? AppColors.gold
              : (widget.isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
          width: isDone ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: widget.isDark ? 0.25 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          onTap: _handleTap,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top header: Category badge, title & reset
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: (widget.isDark ? AppColors.gold : AppColors.tealPrimary)
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        widget.item.category == RuqyahCategory.quran
                            ? (widget.isArabic ? 'من القرآن الكريم' : 'From the Quran')
                            : (widget.isArabic ? 'من السنة النبوية' : 'From the Sunnah'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                        ),
                      ),
                    ),
                    Row(
                      children: [
                        if (widget.item.hasAudio && widget.onPlayAudio != null)
                          IconButton(
                            icon: Icon(
                              widget.isAudioPlaying
                                  ? Icons.pause_circle_filled
                                  : (widget.isAudioPaused
                                      ? Icons.play_circle_filled
                                      : Icons.play_circle_outline),
                              color: widget.isAudioPlaying
                                  ? AppColors.gold
                                  : (widget.isDark ? AppColors.gold : AppColors.tealPrimary),
                              size: 24,
                            ),
                            tooltip: widget.isAudioPlaying
                                ? (widget.isArabic ? 'إيقاف مؤقت' : 'Pause Recitation')
                                : (widget.isAudioPaused
                                    ? (widget.isArabic ? 'استئناف' : 'Resume')
                                    : (widget.isArabic ? 'استماع للتلاوة' : 'Play Recitation')),
                            onPressed: () => widget.onPlayAudio!(widget.item),
                          ),
                        if (_counter > 0)
                          IconButton(
                            icon: const Icon(Icons.refresh, size: 18),
                            tooltip: widget.isArabic ? 'إعادة العداد' : 'Reset Counter',
                            onPressed: _reset,
                          ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  widget.isArabic ? widget.item.titleArabic : widget.item.titleEnglish,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? AppColors.gold : AppColors.tealPrimary,
                  ),
                ),
                const SizedBox(height: 14),

                // Arabic Text
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    widget.item.arabicText,
                    style: AppTypography.quranVerse(context, fontSize: 21).copyWith(
                      fontFamily: widget.item.category == RuqyahCategory.quran ? 'AmiriQuran' : 'Amiri',
                      height: 2.2,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 14),

                // English Translation
                Text(
                  widget.item.englishTranslation,
                  style: AppTypography.translation(context).copyWith(
                    fontSize: 13.5,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                const Divider(height: 1, thickness: 0.5),
                const SizedBox(height: 12),

                // Bottom row: Source Citation & Interactive Repetition Counter
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        widget.item.sourceReference,
                        style: AppTypography.caption(context).copyWith(
                          fontSize: 11,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),

                    // Counter Button Pill (Tap to increment / toggle uncheck, Long press to decrement)
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _handleTap,
                        onLongPress: _counter > 0 ? _decrement : null,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: isDone
                                ? AppColors.gold
                                : (widget.isDark ? AppColors.darkSurfaceSubtle : AppColors.lightSurfaceSubtle),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isDone
                                  ? AppColors.gold
                                  : (widget.isDark ? AppColors.darkCardBorder : AppColors.lightCardBorder),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isDone ? Icons.check_circle : Icons.touch_app_outlined,
                                size: 15,
                                color: isDone
                                    ? AppColors.tealPrimary
                                    : (widget.isDark ? AppColors.gold : AppColors.tealPrimary),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$_counter / ${widget.item.recommendedRepetitions}',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isDone
                                      ? AppColors.tealPrimary
                                      : (widget.isDark ? Colors.white : Colors.black87),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
