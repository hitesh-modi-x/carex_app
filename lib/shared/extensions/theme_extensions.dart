import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

extension CarexThemeExtension on ThemeData {
  CarexPalette get carexPalette {
    return extension<CarexPalette>() ?? CarexPalette.light;
  }
}
