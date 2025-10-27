import 'package:flutter/material.dart';

Route createPlatformTransition(BuildContext context, Widget page) {
  final reduceMotion = MediaQuery.of(context).accessibleNavigation;

  if (reduceMotion) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
    );
  }

  return PageRouteBuilder(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final fade = FadeTransition(opacity: animation, child: child);
      final slide = SlideTransition(
        position: Tween<Offset>(begin: const Offset(0.0, 0.04), end: Offset.zero).animate(animation),
        child: fade,
      );
      return slide;
    },
  );
}
