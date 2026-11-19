import 'package:flutter/material.dart';

void main() => runApp(const ChaysaApp());

const forest = Color(0xFF173B2B);
const paper = Color(0xFFF7F5EF);

class ChaysaApp extends StatelessWidget {
  const ChaysaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'چایسا',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: forest, primary: forest),
        appBarTheme: const AppBarTheme(
          backgroundColor: forest,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const ChaysaShell(),
    );
  }
}

class ChaysaShell extends StatelessWidget {
  const ChaysaShell({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset(
                'assets/chaysa_logo.png',
                width: 92,
                height: 44,
                fit: BoxFit.contain,
              ),
              const SizedBox(width: 8),
              const Text(
                'چایسا',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        body: const SizedBox.expand(),
      ),
    );
  }
}
