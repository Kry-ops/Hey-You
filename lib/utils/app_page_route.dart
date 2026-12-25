import 'package:flutter/material.dart';

Widget _buildSmoothSlideFadeScale({
  required Animation<double> animation,
  required Animation<double> secondaryAnimation,
  required Widget child,
}) {
  final primaryCurve = CurvedAnimation(
    parent: animation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );
  final secondaryCurve = CurvedAnimation(
    parent: secondaryAnimation,
    curve: Curves.easeOutCubic,
    reverseCurve: Curves.easeInCubic,
  );

  return ScaleTransition(
    scale: Tween<double>(begin: 1.0, end: 0.985).animate(secondaryCurve),
    child: FadeTransition(
      opacity: primaryCurve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0.06, 0.0),
          end: Offset.zero,
        ).animate(primaryCurve),
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.97, end: 1.0).animate(primaryCurve),
          child: child,
        ),
      ),
    ),
  );
}

/// Rute halaman dengan animasi transisi yang halus.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute._({
    required Widget page,
    required super.transitionDuration,
    required super.reverseTransitionDuration,
    required super.transitionsBuilder,
  }) : super(pageBuilder: (_, _, _) => page);

  /// Transisi standar antarhalaman: fade + geser ringan + skala halus.
  factory AppPageRoute.smooth({
    required Widget page,
    Duration transitionDuration = const Duration(milliseconds: 360),
    Duration reverseTransitionDuration = const Duration(milliseconds: 300),
  }) {
    return AppPageRoute._(
      page: page,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      transitionsBuilder: (_, animation, secondaryAnimation, child) {
        return _buildSmoothSlideFadeScale(
          animation: animation,
          secondaryAnimation: secondaryAnimation,
          child: child,
        );
      },
    );
  }

  /// Transisi masuk dari splash screen ke halaman utama.
  factory AppPageRoute.fadeScale({
    required Widget page,
    Duration transitionDuration = const Duration(milliseconds: 520),
    Duration reverseTransitionDuration = const Duration(milliseconds: 320),
  }) {
    return AppPageRoute._(
      page: page,
      transitionDuration: transitionDuration,
      reverseTransitionDuration: reverseTransitionDuration,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.95, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }
}

/// Builder transisi global agar rute standar ikut terasa halus.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    return _buildSmoothSlideFadeScale(
      animation: animation,
      secondaryAnimation: secondaryAnimation,
      child: child,
    );
  }
}
