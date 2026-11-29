import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'theme/app_theme.dart';

class CarexApp extends StatelessWidget {
  const CarexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Carex',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: const AppShell(),
    );
  }
}
