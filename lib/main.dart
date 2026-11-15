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
      home: ChaysaHomePage(),
    );
  }
}

class ChaysaHomePage extends StatefulWidget {
  const ChaysaHomePage({super.key});

  @override
  State<ChaysaHomePage> createState() => _ChaysaHomePageState();
}

class _ChaysaHomePageState extends State<ChaysaHomePage> {
  late final WebViewController _controller;
  bool _showStore = false;
  bool _isLoading = false;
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
      );
  }

  Future<void> _openStore() async {
    setState(() {
      _showStore = true;
      _isLoading = true;
      _loadingProgress = 0;
    });
    await _controller.loadRequest(Uri.parse(chaysaSite));
  }

  Future<bool> _handleBack() async {
    if (_showStore && await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    if (_showStore) {
      setState(() {
        _showStore = false;
        _isLoading = false;
      });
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
          child: _showStore
              ? Stack(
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
                )
              : Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'CHAYSA',
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 3,
                            color: Color(0xFF5D4930),
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'فروشگاهی برای طعم‌های تازه',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 17,
                            color: Color(0xFF6E6253),
                          ),
                        ),
                        const SizedBox(height: 36),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _openStore,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF6D5637),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: const Text(
                              'ورود به فروشگاه',
                              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
