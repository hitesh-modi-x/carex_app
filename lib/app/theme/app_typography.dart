import 'package:flutter/material.dart';

abstract final class AppTypography {
  static const TextTheme textTheme = TextTheme(
    displayMedium: TextStyle(
      fontSize: 44,
      height: 1.09,
      letterSpacing: -1.32,
      fontWeight: FontWeight.w700,
    ),
    headlineLarge: TextStyle(
      fontSize: 32,
      height: 1.13,
      letterSpacing: -0.64,
      fontWeight: FontWeight.w600,
    ),
    headlineSmall: TextStyle(
      fontSize: 28,
      height: 1.14,
      letterSpacing: -0.56,
      fontWeight: FontWeight.w600,
    ),
    titleLarge: TextStyle(
      fontSize: 22,
      height: 1.27,
      letterSpacing: -0.33,
      fontWeight: FontWeight.w600,
    ),
    titleMedium: TextStyle(
      fontSize: 17,
      height: 1.41,
      letterSpacing: -0.17,
      fontWeight: FontWeight.w600,
    ),
    bodyLarge: TextStyle(
      fontSize: 17,
      height: 1.41,
      letterSpacing: -0.17,
      fontWeight: FontWeight.w400,
    ),
    bodyMedium: TextStyle(
      fontSize: 15,
      height: 1.33,
      letterSpacing: -0.08,
      fontWeight: FontWeight.w400,
    ),
    bodySmall: TextStyle(
      fontSize: 13,
      height: 1.38,
      letterSpacing: 0,
      fontWeight: FontWeight.w400,
    ),
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.43,
      letterSpacing: 0,
      fontWeight: FontWeight.w600,
    ),
    labelMedium: TextStyle(
      fontSize: 12,
      height: 1.33,
      letterSpacing: 0.24,
      fontWeight: FontWeight.w500,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      height: 1.27,
      letterSpacing: 0.66,
      fontWeight: FontWeight.w600,
    ),
  );
}
