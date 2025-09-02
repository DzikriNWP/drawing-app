import 'package:drawing_app/features/draw/presentation/drawscreen.dart';
import 'package:drawing_app/features/home/presentation/homescreen.dart';
import 'package:drawing_app/features/splash/presentation/splashscreen.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Paint Your Dreams',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const Splashscreen(),
        '/home': (context) => const Homescreen(),
        '/draw': (context) => const Drawscreen(),
      },
    );
  }
}
