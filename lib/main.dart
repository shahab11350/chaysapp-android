import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

const String chaysaSite = 'https://chaysa.up.railway.app/';
const Map<String, String> chaysaRoutes = {
  'محصولات': chaysaSite + 'products.html',
  'دعوت دوستان': chaysaSite + 'invitation.html',
  'پرسش و پاسخ': chaysaSite + 'index.html#questions',
  'درباره ما': chaysaSite + 'index.html#about',
  'ویدئوهای آموزشی': chaysaSite + 'tutorials.html',
  'موسیقی چایسا': chaysaSite + 'index.html#chaysaMusicPlayer',
  'خروج از فروشگاه': chaysaSite + 'exit.html',
};

const Color appBurgundy = Color(0xFF48213B);
const Color appCoral = Color(0xFFE85D75);
const Color appBlush = Color(0xFFF4A6A8);
const Color appLavender = Color(0xFFB9A0D8);
const Color appIvory = Color(0xFFFFF0E8);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ChaysaApp());
}

class ChaysaApp extends StatelessWidget {
  const ChaysaApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'چایسا',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: appIvory,
          colorScheme: ColorScheme.fromSeed(
            seedColor: appBurgundy,
            primary: appBurgundy,
            secondary: appCoral,
            surface: appIvory,
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: appBurgundy,
            foregroundColor: Colors.white,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        home: const ChaysaHomePage(),
      );
}

class ChaysaHomePage extends StatefulWidget {
  const ChaysaHomePage({super.key});

  @override
  State<ChaysaHomePage> createState() => _ChaysaHomePageState();
}

class _ChaysaHomePageState extends State<ChaysaHomePage> {
  bool _showMore = false;
  DateTime _now = DateTime.now();

  void _open(String title, String url) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ChaysaWebPage(title: title, url: url),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _tick();
  }

  Future<void> _tick() async {
    await Future<void>.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    setState(() => _now = DateTime.now());
    _tick();
  }

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(
          appBar: AppBar(
            titleSpacing: 12,
            title: Row(
              children: [
                Image.asset('assets/chaysa_logo.png', width: 82, height: 42),
                const SizedBox(width: 7),
                const Text('چایسا',
                    style:
                        TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
              ],
            ),
            actions: [
              SizedBox(
                width: 142,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: TextField(
                    textDirection: TextDirection.rtl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) =>
                        _open('محصولات چایسا', chaysaRoutes['محصولات']!),
                    decoration: const InputDecoration(
                      hintText: 'جست‌وجو',
                      prefixIcon: Icon(Icons.search, size: 20),
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 0, horizontal: 8),
                      isDense: true,
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: 'خروج از فروشگاه',
                onPressed: () =>
                    _open('خروج از فروشگاه', chaysaRoutes['خروج از فروشگاه']!),
                icon: const Icon(Icons.exit_to_app),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _calendarFace(),
                  const SizedBox(width: 16),
                  _analogClock(),
                ],
              ),
              const SizedBox(height: 18),
              Image.asset('assets/chaysa_logo.png',
                  height: 78, fit: BoxFit.contain),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  border: Border.all(color: appLavender.withOpacity(.8)),
                  borderRadius: BorderRadius.circular(14),
                  color: Colors.white.withOpacity(.7),
                ),
                child: const Text(
                  'از عطر چای و دمنوش تا طعم دل‌نشین ادویه؛ '
                  'چایسا فروشگاهی برای طعم‌های تازه و انتخابی آگاهانه است.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.9,
                    color: appBurgundy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              _action(
                icon: Icons.shopping_bag_outlined,
                title: 'مشاهده محصولات',
                subtitle: 'ورود به محصولات، انتخاب و ثبت سفارش در سایت چایسا',
                primary: true,
                onTap: () =>
                    _open('محصولات چایسا', chaysaRoutes['محصولات']!),
              ),
              const SizedBox(height: 10),
              _action(
                icon: _showMore ? Icons.expand_less : Icons.expand_more,
                title: 'امکانات بیشتر',
                subtitle: 'دعوت دوستان، پرسش و پاسخ، درباره ما و آموزش‌ها',
                onTap: () => setState(() => _showMore = !_showMore),
              ),
              AnimatedCrossFade(
                duration: const Duration(milliseconds: 220),
                crossFadeState: _showMore
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
                firstChild: Column(
                  children: [
                    _more(Icons.card_giftcard, 'کارت پستال و دعوت‌نامه',
                        () => _open('کارت پستال و دعوت‌نامه',
                            chaysaRoutes['دعوت دوستان']!)),
                    _more(Icons.question_answer_outlined, 'پرسش و پاسخ',
                        () => _open('پرسش و پاسخ',
                            chaysaRoutes['پرسش و پاسخ']!)),
                    _more(Icons.storefront_outlined, 'درباره ما',
                        () => _open('درباره چایسا',
                            chaysaRoutes['درباره ما']!)),
                    _more(Icons.ondemand_video, 'ویدئوهای آموزشی',
                        () => _open('ویدئوهای آموزشی',
                            chaysaRoutes['ویدئوهای آموزشی']!)),
                  ],
                ),
                secondChild: const SizedBox.shrink(),
              ),
              const SizedBox(height: 12),
              Center(
                child: IconButton(
                  tooltip: 'موسیقی چایسا',
                  onPressed: () => _open('موسیقی چایسا',
                      chaysaRoutes['موسیقی چایسا']!),
                  icon: const Icon(Icons.music_note,
                      color: appCoral, size: 24),
                ),
              ),
              const SizedBox(height: 6),
              OutlinedButton.icon(
                onPressed: () =>
                    _open('خروج از فروشگاه', chaysaRoutes['خروج از فروشگاه']!),
                icon: const Icon(Icons.exit_to_app),
                label: const Text('خروج از فروشگاه'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: appBurgundy,
                  side: const BorderSide(color: appLavender),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
              const SizedBox(height: 18),
              const Center(
                child: Text('CHAYSA | چایسا',
                    style: TextStyle(
                        color: appBurgundy, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
          bottomNavigationBar: _bottomBar(),
        ),
      );

  Widget _calendarFace() {
    final gregorian = _now.year.toString() +
        '/' +
        _now.month.toString().padLeft(2, '0') +
        '/' +
        _now.day.toString().padLeft(2, '0');
    return Container(
      width: 116,
      height: 116,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: appBurgundy,
        border: Border.all(color: appLavender, width: 2),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('تقویم', style: TextStyle(color: appBlush, fontSize: 11)),
          Text(_jalaliDate(_now),
              style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 3),
          Text(_fa(gregorian),
              style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _analogClock() => SizedBox(
      width: 116,
      height: 116,
      child: CustomPaint(painter: _ClockFacePainter(_now)));

  Widget _action({
    required IconData icon,
    required String title,
    String? subtitle,
    required VoidCallback onTap,
    bool primary = false,
  }) =>
      Card(
        margin: const EdgeInsets.only(bottom: 8),
        color: primary ? appBurgundy : Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: BorderSide(
              color: primary ? appBurgundy : appLavender.withOpacity(.55)),
        ),
        child: ListTile(
          onTap: onTap,
          leading: Icon(icon, color: primary ? Colors.white : appCoral),
          title: Text(title,
              style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: primary ? Colors.white : appBurgundy)),
          subtitle: subtitle == null
              ? null
              : Text(subtitle,
                  style: TextStyle(
                      color: primary
                          ? Colors.white70
                          : appBurgundy.withOpacity(.7),
                      fontSize: 11)),
          trailing: Icon(Icons.chevron_left,
              color: primary ? Colors.white : appLavender),
        ),
      );

  Widget _more(IconData icon, String title, VoidCallback onTap) => Card(
        color: Colors.white,
        margin: const EdgeInsets.only(top: 6),
        child: ListTile(
          leading: Icon(icon, color: appCoral),
          title: Text(title, style: const TextStyle(color: appBurgundy)),
          trailing: const Icon(Icons.chevron_left, color: appLavender),
          onTap: onTap,
        ),
      );

  Widget _bottomBar() => Material(
        color: Colors.white,
        elevation: 8,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 48,
            child: Row(
              children: [
                _bottomItem(Icons.home_outlined, 'خانه',
                    () => Navigator.of(context).popUntil((r) => r.isFirst),
                    selected: true),
                _bottomItem(Icons.shopping_bag_outlined, 'محصولات',
                    () => _open('محصولات چایسا', chaysaRoutes['محصولات']!)),
              ],
            ),
          ),
        ),
      );

  Widget _bottomItem(IconData icon, String label, VoidCallback onTap,
          {bool selected = false}) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 19, color: selected ? appBurgundy : Colors.grey),
              Text(label,
                  style: TextStyle(
                      fontSize: 10,
                      color: selected ? appBurgundy : Colors.grey,
                      fontWeight:
                          selected ? FontWeight.bold : FontWeight.normal)),
            ],
          ),
        ),
      );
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
      ..setBackgroundColor(appIvory)
      ..setNavigationDelegate(
        NavigationDelegate(
          onProgress: (value) {
            if (mounted) setState(() => _progress = value);
          },
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _failed = false;
              _progress = 0;
            });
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
            if (uri.scheme == 'https' || uri.scheme == 'http') {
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
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.rtl,
        child: WillPopScope(
          onWillPop: _handleBack,
          child: Scaffold(
            appBar: AppBar(
              title: Text(widget.title),
              actions: [
                IconButton(
                  tooltip: 'صفحه اصلی اپ',
                  onPressed: () =>
                      Navigator.of(context).popUntil((r) => r.isFirst),
                  icon: const Icon(Icons.home_outlined),
                ),
                IconButton(
                  tooltip: 'خروج از فروشگاه',
                  onPressed: () {
                    if (widget.url != chaysaRoutes['خروج از فروشگاه']) {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const ChaysaWebPage(
                            title: 'خروج از فروشگاه',
                            url: chaysaSite + 'exit.html',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.exit_to_app),
                ),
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
                      color: appCoral,
                      backgroundColor: appIvory,
                    ),
                  ),
                if (_failed)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.wifi_off,
                              size: 42, color: appBurgundy),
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

String _fa(String value) => value
    .replaceAll('0', '۰')
    .replaceAll('1', '۱')
    .replaceAll('2', '۲')
    .replaceAll('3', '۳')
    .replaceAll('4', '۴')
    .replaceAll('5', '۵')
    .replaceAll('6', '۶')
    .replaceAll('7', '۷')
    .replaceAll('8', '۸')
    .replaceAll('9', '۹');

String _jalaliDate(DateTime date) {
  const monthDays = [0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334];
  var gy = date.year;
  var jy = 0;
  if (gy > 1600) {
    jy = 979;
    gy -= 1600;
  } else {
    gy -= 621;
  }
  final gy2 = date.month > 2 ? gy + 1 : gy;
  var days = 365 * gy +
      (gy2 + 3) ~/ 4 -
      (gy2 + 99) ~/ 100 +
      (gy2 + 399) ~/ 400 -
      80 +
      date.day +
      monthDays[date.month - 1];
  jy += 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final jm = days < 186 ? 1 + days ~/ 31 : 7 + (days - 186) ~/ 30;
  final jd = days < 186 ? 1 + days % 31 : 1 + (days - 186) % 30;
  return _fa(jy.toString() + '/' +
      jm.toString().padLeft(2, '0') + '/' +
      jd.toString().padLeft(2, '0'));
}

class _ClockFacePainter extends CustomPainter {
  const _ClockFacePainter(this.time);
  final DateTime time;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    canvas.drawCircle(center, radius, Paint()..color = appBurgundy);
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = appLavender
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    for (var i = 0; i < 60; i++) {
      final angle = i * math.pi / 30 - math.pi / 2;
      final major = i % 5 == 0;
      final inner = radius - (major ? 13 : 8);
      final outer = radius - 5;
      canvas.drawLine(
        Offset(center.dx + inner * math.cos(angle),
            center.dy + inner * math.sin(angle)),
        Offset(center.dx + outer * math.cos(angle),
            center.dy + outer * math.sin(angle)),
        Paint()
          ..color = major ? appBlush : Colors.white70
          ..strokeWidth = major ? 2 : 1,
      );
    }
    void hand(double angle, double length, double width, Color color) {
      final a = angle - math.pi / 2;
      canvas.drawLine(
        center,
        Offset(center.dx + length * math.cos(a),
            center.dy + length * math.sin(a)),
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    hand((time.hour % 12 + time.minute / 60) * math.pi / 6,
        radius * .48, 4, Colors.white);
    hand((time.minute + time.second / 60) * math.pi / 30,
        radius * .68, 2.5, appBlush);
    hand(time.second * math.pi / 30, radius * .76, 1.2, Colors.white70);
    canvas.drawCircle(center, 3, Paint()..color = appLavender);
  }

  @override
  bool shouldRepaint(covariant _ClockFacePainter oldDelegate) =>
      oldDelegate.time != time;
}
