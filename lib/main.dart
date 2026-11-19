import 'package:flutter/material.dart';

void main() => runApp(const ChaysaApp());

const burgundy = Color(0xFF65091C);
const paper = Color(0xFFFFF1D5);
const chaysaGold = Color(0xFFD8A94E);
const chaysaWebsiteUrl = 'https://chaysa.up.railway.app/';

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
          const ChaysaHeader(),
          const Expanded(child: SizedBox.expand()),
        ],
      ),
    );
  }
}

/// Shared app header. Future app pages should use this same widget so the
/// website-entry control remains in a consistent place on every page.
/// The control is intentionally disabled until the owner authorizes activation.
class ChaysaHeader extends StatelessWidget {
  const ChaysaHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ClipPath(
        clipper: _HeaderCurveClipper(),
        child: Container(
          width: double.infinity,
          height: 224,
          color: burgundy,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topRight,
                child: ElevatedButton(
                  onPressed: null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: chaysaGold,
                    disabledBackgroundColor: chaysaGold,
                    foregroundColor: burgundy,
                    disabledForegroundColor: burgundy,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 9,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'ورود به سایت چایسا',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Image.asset(
                    'assets/chaysa_logo.png',
                    width: 260,
                    height: 132,
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ],
          ),
        ),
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
