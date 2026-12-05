import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const navy = Color(0xFF0B3B4F);
  static const orange = Color(0xFFF1A93B);
  static const teal = Color(0xFF1B6F7A);
  static const bg = Color(0xFFF7F6F2);
  static const border = Color(0xFFC9D3D5);
  static const muted = Color(0xFF5B6F7A);
}
ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.navy,
      primary: AppColors.navy,
      secondary: AppColors.orange,
    ),
  );
  return base.copyWith(
    textTheme: GoogleFonts.readexProTextTheme(base.textTheme)
        .apply(bodyColor: AppColors.navy, displayColor: AppColors.navy),
  );
}

/// Helper for smooth slide & fade route animations between screens
Route<T> slideRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      const begin = Offset(1.0, 0.0);
      const end = Offset.zero;
      const curve = Curves.easeInOutCubic;

      var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
      var offsetAnimation = animation.drive(tween);

      return FadeTransition(
        opacity: animation,
        child: SlideTransition(
          position: offsetAnimation,
          child: child,
        ),
      );
    },
    transitionDuration: const Duration(milliseconds: 350),
    reverseTransitionDuration: const Duration(milliseconds: 300),
  );
}
