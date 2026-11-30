import 'package:flutter/material.dart';

@immutable
class ColorConstants {
  const ColorConstants._();
  static Color whiteOpacity = Colors.white.withOpacity(0.8);
  static Color whiteBorder = Colors.white.withOpacity(0.3);
  static Color searchColor = const Color.fromARGB(255, 244, 244, 244);
  static const Color kPrimaryColor = Color(0xff092104);
  static const Color kSecondaryColor = Color(0xff234d1e);
  static const Color kThirdColor = Color(0xffb6f1a7);
  static const Color darkMainColor = Color(0xFF111218);
  static const Color whiteMainColor = Color(0xFFFFFFFF);
  static const Color greenColor = Color(0xFF05B124);
  static const Color redColor = Color(0xFFE95861);
  // Nötrler: görsel yer tutucuları, ikincil metin ve ince çizgiler.
  static const Color surfaceColor = Color(0xFFF4F5F1);
  static const Color mutedTextColor = Color(0xFF6B7268);
  static const Color lineColor = Color(0xFFE6E8E2);
}
