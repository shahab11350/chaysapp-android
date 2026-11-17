import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String chaysaSite = 'https://chaysa.up.railway.app/';

const Map<String, String> chaysaRoutes = {
  'خانه': '',
  'محصولات': 'products.html',
  'مشاور سلامت': 'health-advisor.html',
  'راهنمای خرید و خدمات': 'buying-services-guide.html',
  'پرسش و پاسخ': 'questions.html',
  'ویدئوهای آموزشی': 'tutorials.html',
  'دعوت دوستان': 'invite.html',
  'درباره چایسا': 'index.html#about',
  'موسیقی چایسا': 'index.html#chaysaMusicPlayer',
  'خروج از فروشگاه': 'exit.html',
};

Uri chaysaRouteUri(String route) => Uri.parse(chaysaSite).resolve(route);

bool isWebScheme(Uri uri) => uri.scheme == 'https';

void main() => runApp(const ChaysaApp());

class ChaysaApp extends StatelessWidget {
  const ChaysaApp({super.key});

  @override
  Widget build(BuildContext context) {
    const burgundy = Color(0xFF48213B);
    const coral = Color(0xFFE85D75);
    const ivory = Color(0xFFFFF0E8);

    return MaterialApp(
      title: 'چایسا',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: ivory,
        colorScheme: ColorScheme.fromSeed(
          seedColor: burgundy,
          primary: burgundy,
          secondary: coral,
          surface: Colors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const ChaysaWebApp(),
    );
  }
}

class ChaysaWebApp extends StatefulWidget {
  const ChaysaWebApp({super.key});

  @override
  State<ChaysaWebApp> createState() => _ChaysaWebAppState();
}

class _ChaysaWebAppState extends State<ChaysaWebApp> {
  late final WebViewController _controller;
  bool _loading = true;
  bool _failed = false;
  bool _canGoBack = false;
  String _errorMessage = 'ارتباط با فروشگاه برقرار نشد. اتصال اینترنت را بررسی کن.';

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _loading = true;
              _failed = false;
            });
          },
          onPageFinished: (_) => _syncNavigationState(),
          onWebResourceError: (error) {
            if (error.isForMainFrame != true || !mounted) return;
            setState(() {
              _loading = false;
              _failed = true;
              _errorMessage = error.description.isEmpty
                  ? 'بارگذاری صفحه انجام نشد.'
                  : error.description;
            });
          },
          onNavigationRequest: (request) async {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            if (isWebScheme(uri)) return NavigationDecision.navigate;

            try {
              await launchUrl(uri, mode: LaunchMode.externalApplication);
            } catch (_) {
              // Unsupported external schemes must not interrupt the WebView.
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(chaysaSite));
  }

  Future<void> _syncNavigationState() async {
    final canGoBack = await _controller.canGoBack();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = false;
      _canGoBack = canGoBack;
    });
  }

  Future<void> _goBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    await SystemNavigator.pop();
  }

  Future<void> _openRoute(String route) async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    await _controller.loadRequest(chaysaRouteUri(route));
  }

  Future<void> _retry() async {
    setState(() {
      _loading = true;
      _failed = false;
      _errorMessage = 'در حال تلاش دوباره...';
    });
    try {
      await _controller.reload();
    } catch (_) {
      await _controller.loadRequest(Uri.parse(chaysaSite));
    }
  }

  Future<void> _handleSystemBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
    } else {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleSystemBack();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'چایسا',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          leading: IconButton(
            tooltip: 'بازگشت',
            onPressed: _goBack,
            icon: Icon(
              Icons.arrow_back,
              color: _canGoBack ? Colors.white : Colors.white54,
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'بخش‌های چایسا',
              icon: const Icon(Icons.menu),
              onSelected: _openRoute,
              itemBuilder: (context) => chaysaRoutes.entries
                  .map(
                    (entry) => PopupMenuItem<String>(
                      value: entry.value,
                      child: Text(entry.key),
                    ),
                  )
                  .toList(),
            ),
            IconButton(
              tooltip: 'بارگذاری دوباره',
              onPressed: _retry,
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),
        body: Column(
          children: [
            if (_loading) const LinearProgressIndicator(minHeight: 2),
            Expanded(
              child: Stack(
                children: [
                  WebViewWidget(controller: _controller),
                  if (_failed)
                    Positioned.fill(
                      child: ColoredBox(
                        color: const Color(0xFFFFF0E8),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.wifi_off_rounded,
                                  size: 48,
                                  color: Color(0xFF48213B),
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'صفحه بارگذاری نشد',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF48213B),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _errorMessage,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(height: 1.7),
                                ),
                                const SizedBox(height: 18),
                                FilledButton.icon(
                                  onPressed: _retry,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('تلاش دوباره'),
                                ),
                                TextButton(
                                  onPressed: () => _openRoute(''),
                                  child: const Text('بازگشت به صفحه اصلی'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
