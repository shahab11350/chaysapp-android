import 'package:flutter/material.dart';

void main() {
  runApp(const ShahabStudioApp());
}

class ShahabStudioApp extends StatelessWidget {
  const ShahabStudioApp({super.key});

  @override
  Widget build(BuildContext context) {
    const forest = Color(0xFF173B2B);
    const gold = Color(0xFFB99B55);

    return MaterialApp(
      title: 'SHAHAB STUDIO',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: forest,
          primary: forest,
          secondary: gold,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F5EF),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: StudioHomePage(),
      ),
    );
  }
}

class StudioHomePage extends StatelessWidget {
  const StudioHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SHAHAB STUDIO',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.edit_note, size: 64, color: Color(0xFF173B2B)),
              SizedBox(height: 16),
              Text(
                'استودیوی شخصی تولید محتوا',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF173B2B),
                ),
              ),
              SizedBox(height: 8),
              Text(
                'نسخه پایه؛ قابلیت‌ها به‌صورت مرحله‌ای اضافه و آزمایش می‌شوند.',
                textAlign: TextAlign.center,
                style: TextStyle(height: 1.8),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
