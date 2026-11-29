import 'package:flutter/material.dart';

abstract final class AppColors {
  static const ColorScheme lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF000000),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFF1C1B1B),
    onPrimaryContainer: Color(0xFF858383),
    secondary: Color(0xFF396188),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFABD2FF),
    onSecondaryContainer: Color(0xFF325B81),
    tertiary: Color(0xFF000000),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFF3E0500),
    onTertiaryContainer: Color(0xFFC96852),
    error: Color(0xFFBA1A1A),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFFDAD6),
    onErrorContainer: Color(0xFF93000A),
    surface: Color(0xFFFBF9F9),
    onSurface: Color(0xFF1B1C1C),
    onSurfaceVariant: Color(0xFF444748),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF5F3F3),
    surfaceContainer: Color(0xFFEFEDED),
    surfaceContainerHigh: Color(0xFFE9E8E7),
    surfaceContainerHighest: Color(0xFFE3E2E2),
    surfaceDim: Color(0xFFDBDAD9),
    surfaceBright: Color(0xFFFBF9F9),
    surfaceTint: Color(0xFF5F5E5E),
    outline: Color(0xFF747878),
    outlineVariant: Color(0xFFC4C7C7),
    inverseSurface: Color(0xFF303031),
    onInverseSurface: Color(0xFFF2F0F0),
    inversePrimary: Color(0xFFC8C6C5),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    primaryFixed: Color(0xFFE5E2E1),
    primaryFixedDim: Color(0xFFC8C6C5),
    onPrimaryFixed: Color(0xFF1C1B1B),
    onPrimaryFixedVariant: Color(0xFF474646),
    secondaryFixed: Color(0xFFD0E4FF),
    secondaryFixedDim: Color(0xFFA3CAF6),
    onSecondaryFixed: Color(0xFF001D34),
    onSecondaryFixedVariant: Color(0xFF1E496F),
    tertiaryFixed: Color(0xFFFFDAD3),
    tertiaryFixedDim: Color(0xFFFFB4A4),
    onTertiaryFixed: Color(0xFF3E0500),
    onTertiaryFixedVariant: Color(0xFF7C2D1C),
  );

  static const ColorScheme darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFFFFFFF),
    onPrimary: Color(0xFF000000),
    primaryContainer: Color(0xFF2F2E2E),
    onPrimaryContainer: Color(0xFFE5E2E1),
    secondary: Color(0xFF9FC9F5),
    onSecondary: Color(0xFF003456),
    secondaryContainer: Color(0xFF1E496F),
    onSecondaryContainer: Color(0xFFD0E4FF),
    tertiary: Color(0xFFFFB4A4),
    onTertiary: Color(0xFF5C1908),
    tertiaryContainer: Color(0xFF5C1908),
    onTertiaryContainer: Color(0xFFFFDAD3),
    error: Color(0xFFFFB4AB),
    onError: Color(0xFF690005),
    errorContainer: Color(0xFF93000A),
    onErrorContainer: Color(0xFFFFDAD6),
    surface: Color(0xFF111111),
    onSurface: Color(0xFFE7E5E5),
    onSurfaceVariant: Color(0xFFC4C7C7),
    surfaceContainerLowest: Color(0xFF0C0C0C),
    surfaceContainerLow: Color(0xFF181818),
    surfaceContainer: Color(0xFF1D1D1D),
    surfaceContainerHigh: Color(0xFF242424),
    surfaceContainerHighest: Color(0xFF2B2B2B),
    surfaceDim: Color(0xFF111111),
    surfaceBright: Color(0xFF373737),
    surfaceTint: Color(0xFFC8C6C5),
    outline: Color(0xFF8E9192),
    outlineVariant: Color(0xFF444748),
    inverseSurface: Color(0xFFE7E5E5),
    onInverseSurface: Color(0xFF303031),
    inversePrimary: Color(0xFF000000),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    primaryFixed: Color(0xFFE5E2E1),
    primaryFixedDim: Color(0xFFC8C6C5),
    onPrimaryFixed: Color(0xFF1C1B1B),
    onPrimaryFixedVariant: Color(0xFF474646),
    secondaryFixed: Color(0xFFD0E4FF),
    secondaryFixedDim: Color(0xFFA3CAF6),
    onSecondaryFixed: Color(0xFF001D34),
    onSecondaryFixedVariant: Color(0xFF1E496F),
    tertiaryFixed: Color(0xFF5C1908),
    tertiaryFixedDim: Color(0xFF7C2D1C),
    onTertiaryFixed: Color(0xFFFFDAD3),
    onTertiaryFixedVariant: Color(0xFFFFB4A4),
  );
}

class CarexPalette extends ThemeExtension<CarexPalette> {
  const CarexPalette({required this.brand, required this.onBrand});

  static const CarexPalette light = CarexPalette(
    brand: Color(0xFF0D9488),
    onBrand: Color(0xFFFFFFFF),
  );

  static const CarexPalette dark = CarexPalette(
    brand: Color(0xFF2DD4BF),
    onBrand: Color(0xFF00201C),
  );

  final Color brand;
  final Color onBrand;

  @override
  CarexPalette copyWith({Color? brand, Color? onBrand}) {
    return CarexPalette(
      brand: brand ?? this.brand,
      onBrand: onBrand ?? this.onBrand,
    );
  }

  @override
  CarexPalette lerp(covariant CarexPalette? other, double t) {
    if (other == null) {
      return this;
    }
    return CarexPalette(
      brand: Color.lerp(brand, other.brand, t) ?? brand,
      onBrand: Color.lerp(onBrand, other.onBrand, t) ?? onBrand,
    );
  }
}
