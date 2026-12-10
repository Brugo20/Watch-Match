import 'package:flutter/material.dart';
import 'screens/survey_screen.dart';
import 'screens/result_screen.dart';

void main() {
  runApp(const WatchMatchApp());
}

class WatchMatchApp extends StatelessWidget {
  const WatchMatchApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WatchMatch',
      debugShowCheckedModeBanner: false,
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
