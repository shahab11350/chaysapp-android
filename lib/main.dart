import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String chaysaSite = 'https://chaysa.up.railway.app/';
const Map<String, String> chaysaRoutes = {
  'خانه سایت': chaysaSite,
  'محصولات': chaysaSite + 'products.html',
  'دعوت‌نامه': chaysaSite + 'invitation.html',
  'پرسش و پاسخ': chaysaSite + '#questions',
  'درباره ما': chaysaSite + '#about',
  'آموزش‌ها': chaysaSite + 'tutorials.html',
  'موسیقی': chaysaSite + '#chaysaMusicPlayer',
  'خروج': chaysaSite + 'exit.html',
};

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChaysaApp());
}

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
          surface: ivory,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: burgundy,
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const ChaysaHomePage(),
    );
  }
}

class ChaysaHomePage extends StatefulWidget {
  const ChaysaHomePage({super.key});

  @override
  State<ChaysaHomePage> createState() => _ChaysaHomePageState();
}

class _ChaysaHomePageState extends State<ChaysaHomePage> {
  bool _showMore = false;

  void _open(String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChaysaWebPage(title: title, url: url),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Row(
            children: [
              Image.asset('assets/chaysa_logo.png', width: 92, height: 42),
              const SizedBox(width: 8),
              const Text('چایسا', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          actions: [
            IconButton(
              tooltip: 'جست‌وجو در محصولات',
              onPressed: () => _open('محصولات و جست‌وجو', chaysaRoutes['محصولات']!),
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        body: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            const SizedBox(height: 12),
            const Text(
              'فروشگاهی برای طعم‌های تازه',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF48213B),
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ '
              'چایسا همراه انتخاب‌های تازه و آگاهانه است.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, height: 2, color: Color(0xFF654D60)),
            ),
            const SizedBox(height: 24),
            _action(
              icon: Icons.shopping_bag_outlined,
              title: 'مشاهده محصولات',
              subtitle: 'ورود به دسته‌بندی‌ها، انتخاب محصول و ثبت سفارش',
              onTap: () => _open('محصولات چایسا', chaysaRoutes['محصولات']!),
              primary: true,
            ),
            const SizedBox(height: 12),
            _action(
              icon: _showMore ? Icons.expand_less : Icons.expand_more,
              title: 'امکانات بیشتر',
              subtitle: 'دعوت‌نامه، پرسش و پاسخ، درباره ما و بخش‌های دیگر',
              onTap: () => setState(() => _showMore = !_showMore),
            ),
            if (_showMore) ...[
              const SizedBox(height: 8),
              _action(
                icon: Icons.card_giftcard,
                title: 'کارت پستال و دعوت‌نامه',
                onTap: () => _open('کارت پستال و دعوت‌نامه', chaysaRoutes['دعوت‌نامه']!),
              ),
              _action(
                icon: Icons.question_answer_outlined,
                title: 'پرسش و پاسخ',
                onTap: () => _open('پرسش و پاسخ', chaysaRoutes['پرسش و پاسخ']!),
              ),
              _action(
                icon: Icons.storefront_outlined,
                title: 'درباره ما',
                onTap: () => _open('درباره چایسا', chaysaRoutes['درباره ما']!),
              ),
              _action(
                icon: Icons.ondemand_video,
                title: 'ویدئوهای آموزشی',
                onTap: () => _open('ویدئوهای آموزشی', chaysaRoutes['آموزش‌ها']!),
              ),
              _action(
                icon: Icons.music_note,
                title: 'موسیقی چایسا',
                onTap: () => _open('موسیقی چایسا', chaysaRoutes['موسیقی']!),
              ),
            ],
            const SizedBox(height: 18),
            Center(
              child: IconButton(
                tooltip: 'موسیقی چایسا',
                onPressed: () => _open('موسیقی چایسا', chaysaRoutes['موسیقی']!),
                icon: const Icon(Icons.music_note, color: Color(0xFFE85D75), size: 25),
              ),
            ),
            const SizedBox(height: 6),
            OutlinedButton.icon(
              onPressed: () => _open('خروج از فروشگاه', chaysaRoutes['خروج']!),
              icon: const Icon(Icons.exit_to_app),
              label: const Text('خروج از فروشگاه'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF48213B),
                side: const BorderSide(color: Color(0xFFB9A0D8)),
                padding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
            const SizedBox(height: 24),
            const Center(
              child: Text(
                'CHAYSA | چایسا',
                style: TextStyle(
                  color: Color(0xFF48213B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          height: 62,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFF4A6A8),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), label: 'خانه'),
            NavigationDestination(icon: Icon(Icons.shopping_bag_outlined), label: 'محصولات'),
          ],
          selectedIndex: 0,
          onDestinationSelected: (index) {
            if (index == 1) {
              _open('محصولات چایسا', chaysaRoutes['محصولات']!);
            }
          },
        ),
      ),
    );
  }

  Widget _action({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool primary = false,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: primary ? const Color(0xFF48213B) : Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(
          color: primary ? const Color(0xFF48213B) : const Color(0xFFE9DCE6),
        ),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: primary ? Colors.white : const Color(0xFFE85D75)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: primary ? Colors.white : const Color(0xFF48213B),
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: TextStyle(
                  color: primary ? Colors.white70 : const Color(0xFF786A75),
                  fontSize: 11,
                ),
              ),
        trailing: Icon(
          Icons.chevron_left,
          color: primary ? Colors.white : const Color(0xFFB9A0D8),
        ),
      ),
    );
  }
}

class ChaysaWebPage extends StatefulWidget {
  const ChaysaWebPage({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  State<ChaysaWebPage> createState() => _ChaysaWebPageState();
}

class _ChaysaWebPageState extends State<ChaysaWebPage> {
  late final WebViewController _controller;
  int _progress = 0;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0xFFFFF0E8))
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          },
          onPageStarted: (_) {
            if (mounted) {
              setState(() {
                _failed = false;
                _progress = 0;
              });
            }
          },
          onPageFinished: (_) async {
            if (!mounted) return;
            setState(() => _progress = 100);
            await _controller.runJavaScript(
              "document.querySelectorAll('a[target=\"_blank\"]').forEach(function(a){a.target='_self';});"
              "window.open=function(url){window.location.href=url;return null;};",
            );
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == true && mounted) {
              setState(() => _failed = true);
            }
          },
          onNavigationRequest: (request) {
            final uri = Uri.tryParse(request.url);
            if (uri == null) return NavigationDecision.prevent;
            if (uri.scheme == 'http' || uri.scheme == 'https') {
              return NavigationDecision.navigate;
            }
            return NavigationDecision.prevent;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.url));
  }

  Future<bool> _handleBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: WillPopScope(
        onWillPop: _handleBack,
        child: Scaffold(
          appBar: AppBar(
            title: Text(widget.title),
            actions: [
              IconButton(
                tooltip: 'بارگذاری دوباره',
                onPressed: () => _controller.reload(),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_progress < 100)
                Align(
                  alignment: Alignment.topCenter,
                  child: LinearProgressIndicator(
                    value: _progress == 0 ? null : _progress / 100,
                    minHeight: 2,
                    color: const Color(0xFFE85D75),
                    backgroundColor: const Color(0xFFFFF0E8),
                  ),
                ),
              if (_failed)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.wifi_off, size: 42, color: Color(0xFF48213B)),
                        const SizedBox(height: 12),
                        const Text(
                          'این صفحه فعلاً بارگذاری نشد. اتصال اینترنت یا دسترسی سایت را بررسی کن.',
                          textAlign: TextAlign.center,
                          style: TextStyle(height: 1.8),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: () => _controller.reload(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('تلاش دوباره'),
                        ),
                      ],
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
