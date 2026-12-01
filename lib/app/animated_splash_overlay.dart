import 'package:flutter/material.dart';

/// Brief branded transition shown once when the application first opens.
///
/// This lives inside the existing MaterialApp so the app's theme, locale,
/// router, and startup recovery flow remain the source of truth.
class AnimatedSplashOverlay extends StatefulWidget {
  const AnimatedSplashOverlay({super.key, required this.child});

  final Widget child;

  /// Global flag to ensure the splash animation plays strictly once per app process session.
  static bool hasCompletedOnce = false;

  static void resetForTesting() {
    hasCompletedOnce = false;
  }

  @override
  State<AnimatedSplashOverlay> createState() => _AnimatedSplashOverlayState();
}

class _AnimatedSplashOverlayState extends State<AnimatedSplashOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    );
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        AnimatedSplashOverlay.hasCompletedOnce = true;
      }
    });
    _controller.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final shouldReduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (shouldReduceMotion != _reduceMotion) {
      _reduceMotion = shouldReduceMotion;
      if (_reduceMotion) {
        _controller.value = 1;
        AnimatedSplashOverlay.hasCompletedOnce = true;
      } else if (!_controller.isCompleted && !AnimatedSplashOverlay.hasCompletedOnce) {
        _controller.forward();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion || _controller.isCompleted || AnimatedSplashOverlay.hasCompletedOnce) {
      return widget.child;
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        widget.child,
        AnimatedBuilder(
          animation: _controller,
          builder: (context, mark) {
            if (_controller.isCompleted || AnimatedSplashOverlay.hasCompletedOnce) {
              return const SizedBox.shrink();
            }

            final progress = _controller.value;
            final entrance = Curves.easeOutCubic.transform(
              (progress / .24).clamp(0.0, 1.0),
            );
            final opacity = progress < .84
                ? 1.0
                : 1.0 -
                    Curves.easeIn
                        .transform(((progress - .84) / .16).clamp(0.0, 1.0));

            return AbsorbPointer(
              child: ExcludeSemantics(
                child: Opacity(
                  opacity: opacity,
                  child: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF0F1E36),
                          Color(0xFF0A1424),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Center(
                      child: Transform.scale(
                        scale: .84 + (.16 * entrance),
                        child: AnimatedSwitcher(
                          duration: Duration.zero,
                          transitionBuilder: (child, _) => child,
                          child: progress < .55
                              ? Image.asset(
                                  'assets/images/noor_emblem.png',
                                  key: const ValueKey('icon'),
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                )
                              : Image.asset(
                                  'assets/images/noor_logo.png',
                                  key: const ValueKey('wordmark'),
                                  width: 160,
                                  height: 160,
                                  fit: BoxFit.contain,
                                  filterQuality: FilterQuality.high,
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
