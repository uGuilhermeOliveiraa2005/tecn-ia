import 'package:flutter/material.dart';
import 'ui/home_screen.dart';

void main() {
  runApp(const TecniMindApp());
}

class TecniMindApp extends StatelessWidget {
  const TecniMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TecniMind AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF121212),
        primaryColor: Colors.blueAccent,
        colorScheme: const ColorScheme.dark(
          primary: Colors.blueAccent,
          secondary: Colors.amber,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}