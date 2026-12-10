import 'package:flutter/material.dart';
import 'screens/survey_screen.dart';
import 'screens/result_screen.dart';

void main() {
  runApp(const WatchMatchApp());
}

/// Colores tomados del icono de la app (claqueta negra con el "play" y el
/// anillo en rojo), para que el resto de la interfaz vaya a juego.
const Color _watchMatchRed = Color(0xFFE50914);
const Color _watchMatchBackground = Color(0xFF0D0D0D);

class WatchMatchApp extends StatelessWidget {
  const WatchMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WatchMatch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: _watchMatchBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _watchMatchRed,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: _watchMatchBackground,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: _watchMatchRed,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: _watchMatchRed,
            side: const BorderSide(color: _watchMatchRed),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
        checkboxTheme: CheckboxThemeData(
          fillColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? _watchMatchRed
                : null,
          ),
        ),
      ),
      home: Builder(
        builder: (context) => SurveyScreen(
          onFinished: (answer) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ResultScreen(answer: answer)),
            );
          },
        ),
      ),
    );
  }
}
