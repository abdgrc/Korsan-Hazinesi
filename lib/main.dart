import 'package:flutter/material.dart';

import 'application/game_controller.dart';
import 'presentation/screens/game_screen.dart';
import 'presentation/theme/app_theme.dart';

void main() {
  runApp(const KorsanHazinesiApp());
}

/// Korsan Hazinesi mobil uygulamasının kök widget'ı.
class KorsanHazinesiApp extends StatelessWidget {
  const KorsanHazinesiApp({super.key, this.controller});

  final GameController? controller;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Korsan Hazinesi',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme(),
      themeMode: ThemeMode.dark,
      home: GameScreen(controller: controller),
    );
  }
}
