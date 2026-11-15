import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String chaysaSite = 'https://chaysa.up.railway.app/';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChaysaApp());
}

class ChaysaApp extends StatelessWidget {
  const ChaysaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'چایسا',
      home: ChaysaSiteApp(),
    );
  }
}

class ChaysaSiteApp extends StatefulWidget {
  const ChaysaSiteApp({super.key});

  @override
  State<ChaysaSiteApp> createState() => _ChaysaSiteAppState();
}

class _ChaysaSiteAppState extends State<ChaysaSiteApp> {
  late final WebViewController _controller;
  bool _isLoading = true;
  int _loadingProgress = 0;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFF7F5EF))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (progress) {
            if (!mounted) return;
            setState(() {
              _loadingProgress = progress;
              _isLoading = progress < 100;
            });
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() => _isLoading = true);
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _loadingProgress = 100;
              _isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse(chaysaSite));
  }

  Future<bool> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    await SystemNavigator.pop();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _handleBack,
      child: Scaffold(
        backgroundColor: const Color(0xFFF7F5EF),
        body: SafeArea(
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoading)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    value: _loadingProgress == 0 ? null : _loadingProgress / 100,
                    minHeight: 2,
                    color: const Color(0xFFB99B55),
                    backgroundColor: const Color(0xFFF7F5EF),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
