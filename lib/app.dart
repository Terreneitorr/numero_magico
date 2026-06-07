import 'package:flutter/material.dart';
import 'package:numero_magico/shared/theme/app_theme.dart';
import 'package:numero_magico/features/game/views/game_screen.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Numero Magico',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      home: const GameScreen(),
    );
  }
}
