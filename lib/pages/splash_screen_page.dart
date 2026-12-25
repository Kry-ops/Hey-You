import 'dart:async';

import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

import '../core/app_assets.dart';
import '../core/app_theme.dart';
import '../utils/app_page_route.dart';
import '../widgets/asset_or_icon.dart';
import 'home_page.dart';

/// Splash screen pembuka dengan animasi berurutan sebelum masuk ke HomePage.
class SplashScreenPage extends StatefulWidget {
  const SplashScreenPage({
    super.key,
    this.splashDuration = const Duration(milliseconds: 2800),
  });

  final Duration splashDuration;

  @override
  State<SplashScreenPage> createState() => _SplashScreenPageState();
}

class _SplashScreenPageState extends State<SplashScreenPage>
    with TickerProviderStateMixin {
  late final AnimationController _introController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  )..forward();

  late final AnimationController _ambientController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  )..repeat(reverse: true);

  late final Animation<double> _logoScale = Tween<double>(
    begin: 0.55,
    end: 1.0,
  ).animate(
    CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.0, 0.55, curve: Curves.easeOutBack),
    ),
  );

  late final Animation<double> _logoFade = CurvedAnimation(
    parent: _introController,
    curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
  );

  late final Animation<double> _haloScale = Tween<double>(
    begin: 0.72,
    end: 1.18,
  ).animate(
    CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.05, 0.65, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _haloFade = CurvedAnimation(
    parent: _introController,
    curve: const Interval(0.05, 0.65, curve: Curves.easeOutCubic),
  );

  late final Animation<Offset> _titleSlide = Tween<Offset>(
    begin: const Offset(0, 0.35),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.28, 0.72, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _titleFade = CurvedAnimation(
    parent: _introController,
    curve: const Interval(0.28, 0.72, curve: Curves.easeOut),
  );

  late final Animation<Offset> _subtitleSlide = Tween<Offset>(
    begin: const Offset(0, 0.35),
    end: Offset.zero,
  ).animate(
    CurvedAnimation(
      parent: _introController,
      curve: const Interval(0.46, 0.85, curve: Curves.easeOutCubic),
    ),
  );

  late final Animation<double> _subtitleFade = CurvedAnimation(
    parent: _introController,
    curve: const Interval(0.46, 0.85, curve: Curves.easeOut),
  );

  late final Animation<double> _footerFade = CurvedAnimation(
    parent: _introController,
    curve: const Interval(0.62, 1.0, curve: Curves.easeOut),
  );

  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();
    _navigationTimer = Timer(widget.splashDuration, _navigateToHome);
  }

  void _navigateToHome() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      AppPageRoute.fadeScale(page: const HomePage()),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    _ambientController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final ringColor = palette.isFestiveChristmas
        ? palette.festiveGold
        : palette.primaryAccent;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              palette.splashGradientStart,
              palette.splashGradientEnd,
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Latar dekoratif lembut.
              Positioned(
                top: -55,
                right: -40,
                child: _AmbientBlob(
                  size: 190,
                  color: palette.primaryAccent.withValues(alpha: 0.14),
                ),
              ),
              Positioned(
                bottom: -65,
                left: -50,
                child: _AmbientBlob(
                  size: 220,
                  color: palette.secondaryAccent.withValues(alpha: 0.14),
                ),
              ),
              if (palette.isFestiveChristmas) ...[
                Positioned(
                  top: 72,
                  left: 34,
                  child: _TwinklingSparkle(
                    animation: _ambientController,
                    color: palette.festiveGold,
                    size: 20,
                  ),
                ),
                Positioned(
                  top: 130,
                  right: 42,
                  child: _TwinklingSparkle(
                    animation: _ambientController,
                    color: palette.festiveGold,
                    size: 16,
                    invert: true,
                  ),
                ),
              ],

              // Konten utama di tengah layar.
              Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: 150,
                        height: 150,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            FadeTransition(
                              opacity: _haloFade,
                              child: ScaleTransition(
                                scale: _haloScale,
                                child: Container(
                                  width: 132,
                                  height: 132,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: ringColor.withValues(alpha: 0.35),
                                      width: 2,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            AnimatedBuilder(
                              animation: _ambientController,
                              builder: (context, child) {
                                final dy =
                                    (Curves.easeInOut.transform(
                                              _ambientController.value,
                                            ) -
                                            0.5) *
                                        10;
                                return Transform.translate(
                                  offset: Offset(0, dy),
                                  child: child,
                                );
                              },
                              child: FadeTransition(
                                opacity: _logoFade,
                                child: ScaleTransition(
                                  scale: _logoScale,
                                  child: Container(
                                    width: 116,
                                    height: 116,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: palette.surface,
                                      shape: BoxShape.circle,
                                      border: Border.all(
                                        color: ringColor,
                                        width: 3,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: ringColor.withValues(
                                            alpha: 0.28,
                                          ),
                                          blurRadius: 22,
                                          offset: const Offset(0, 8),
                                        ),
                                      ],
                                    ),
                                    child: const AssetOrIcon(
                                      assetPath: AppAssets.logo,
                                      fallbackIcon: Icons.pets,
                                      size: 68,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (palette.isFestiveChristmas) ...[
                        FadeTransition(
                          opacity: _titleFade,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: palette.primaryAccent,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: palette.festiveGold,
                                width: 1.1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.ac_unit_rounded,
                                  size: 13,
                                  color: palette.festiveGold,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'EDISI SPESIAL NATAL',
                                  style: TextStyle(
                                    color: palette.onAccent,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      FadeTransition(
                        opacity: _titleFade,
                        child: SlideTransition(
                          position: _titleSlide,
                          child: Text(
                            'HeYou',
                            style: TextStyle(
                              color: palette.onBackground,
                              fontSize: 38,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 2.2,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      FadeTransition(
                        opacity: _subtitleFade,
                        child: SlideTransition(
                          position: _subtitleSlide,
                          child: Text(
                            palette.isFestiveChristmas
                                ? 'Merry Christmas · Edisi Spesial Natal'
                                : 'Teman seru-seruan & tes MBTI',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color:
                                  palette.onBackground.withValues(alpha: 0.78),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Indikator loading di bagian bawah.
              Positioned(
                left: 0,
                right: 0,
                bottom: 36,
                child: FadeTransition(
                  opacity: _footerFade,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      LoadingAnimationWidget.discreteCircle(
                        color: palette.primaryAccent,
                        secondRingColor: palette.tertiaryAccent,
                        thirdRingColor: palette.secondaryAccent,
                        size: 42,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Menyiapkan keseruan...',
                        style: TextStyle(
                          color: palette.onBackground.withValues(alpha: 0.6),
                          fontSize: 12,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmbientBlob extends StatelessWidget {
  const _AmbientBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _TwinklingSparkle extends StatelessWidget {
  const _TwinklingSparkle({
    required this.animation,
    required this.color,
    required this.size,
    this.invert = false,
  });

  final Animation<double> animation;
  final Color color;
  final double size;
  final bool invert;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final raw = invert ? 1.0 - animation.value : animation.value;
        final opacity = 0.35 + 0.65 * Curves.easeInOut.transform(raw);
        final scale = 0.85 + 0.25 * Curves.easeInOut.transform(raw);
        return Opacity(
          opacity: opacity,
          child: Transform.scale(scale: scale, child: child),
        );
      },
      child: AssetOrIcon(
        assetPath: AppAssets.sparkle,
        fallbackIcon: Icons.auto_awesome,
        size: size,
        color: color,
      ),
    );
  }
}
