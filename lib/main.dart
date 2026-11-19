import 'package:flutter/material.dart';

void main() => runApp(const ChaysaApp());

const burgundy = Color(0xFF65091C);
const paper = Color(0xFFFFF1D5);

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
        colorScheme: ColorScheme.fromSeed(
          seedColor: burgundy,
          primary: burgundy,
          surface: paper,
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
    return Scaffold(
      backgroundColor: paper,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: ClipPath(
              clipper: _HeaderCurveClipper(),
              child: Container(
                width: double.infinity,
                height: 224,
                color: burgundy,
                alignment: Alignment.center,
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 38),
                child: Image.asset(
                  'assets/chaysa_logo.png',
                  width: 260,
                  height: 132,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          const Expanded(child: SizedBox.expand()),
        ],
      ),
    );
  }
}

class _HeaderCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..lineTo(0, size.height - 48)
      ..cubicTo(
        size.width * 0.28,
        size.height + 12,
        size.width * 0.72,
        size.height + 12,
        size.width,
        size.height - 48,
      )
      ..lineTo(size.width, 0)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
