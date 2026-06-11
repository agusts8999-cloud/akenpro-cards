import 'package:flutter/material.dart';

abstract final class AppColors {
  static const Color primary = Color(0xFFD4AF37);
  static const Color accent = Color(0xFFFFD700);
  static const Color background = Color(0xFF0A0A0A);
  static const Color card = Color(0xFF151515);
  static const Color text = Color(0xFFFFFFFF);
  static const Color textMuted = Color(0xFFB0B0B0);
  static const Color divider = Color(0xFF2A2A2A);
  static const Color error = Color(0xFFE53935);

  static const LinearGradient goldGradient = LinearGradient(
    colors: [primary, accent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
