import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';

void main() => runApp(const ChaysaApp());

const burgundy = Color(0xFF65091C);
const paper = Color(0xFFFFF1D5);
const chaysaGold = Color(0xFFD8A94E);
const chaysaWebsiteUrl = 'https://chaysa.up.railway.app/';

const _visitorNameKey = 'chaysa_visitor_name';
const _welcomeDismissedKey = 'chaysa_welcome_dismissed';

const _tehranOffset = Duration(hours: 3, minutes: 30);

/// Tehran's official civil time. Iran has used UTC+03:30 without seasonal
/// clock changes since 2023; UTC-based calculation ignores the device zone.
DateTime chaysaTehranTime(DateTime utcNow) =>
    utcNow.toUtc().add(_tehranOffset);

/// Converts a Gregorian calendar date to the Jalali calendar.
List<int> gregorianToJalali(int gy, int gm, int gd) {
  const monthOffsets = <int>[
    0, 31, 59, 90, 120, 151, 181, 212, 243, 273, 304, 334,
  ];
  final gy2 = gm > 2 ? gy + 1 : gy;
  var days = 355666 +
      365 * gy +
      ((gy2 + 3) ~/ 4) -
      ((gy2 + 99) ~/ 100) +
      ((gy2 + 399) ~/ 400) +
      gd +
      monthOffsets[gm - 1];
  var jy = -1595 + 33 * (days ~/ 12053);
  days %= 12053;
  jy += 4 * (days ~/ 1461);
  days %= 1461;
  if (days > 365) {
    jy += (days - 1) ~/ 365;
    days = (days - 1) % 365;
  }
  final int jm;
  final int jd;
  if (days < 186) {
    jm = 1 + days ~/ 31;
    jd = 1 + days % 31;
  } else {
    jm = 7 + (days - 186) ~/ 30;
    jd = 1 + (days - 186) % 30;
  }
  return <int>[jy, jm, jd];
}

String _twoDigits(int value) => value.toString().padLeft(2, '0');
String _threeDigits(int value) => value.toString().padLeft(3, '0');

class ChaysaClock extends StatefulWidget {
  const ChaysaClock({super.key, DateTime Function()? nowUtc})
      : _nowUtc = nowUtc;

  final DateTime Function()? _nowUtc;

  @override
  State<ChaysaClock> createState() => _ChaysaClockState();
}

class _ChaysaClockState extends State<ChaysaClock>
    with WidgetsBindingObserver {
  Timer? _timer;
  late DateTime _tehranNow;

  DateTime _readTime() =>
      chaysaTehranTime(widget._nowUtc?.call() ?? DateTime.now().toUtc());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _tehranNow = _readTime();
    _startClock();
  }

  void _startClock() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (mounted) setState(() => _tehranNow = _readTime());
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      setState(() => _tehranNow = _readTime());
      _startClock();
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final jalali = gregorianToJalali(
      _tehranNow.year, _tehranNow.month, _tehranNow.day,
    );
    final dateText =
        '${_twoDigits(jalali[2])} / ${_twoDigits(jalali[1])} / ${jalali[0]}';
    final timeText =
        '${_twoDigits(_tehranNow.hour)}:${_twoDigits(_tehranNow.minute)}:${_twoDigits(_tehranNow.second)}';

    return Semantics(
      label: 'CHAYSA CLOCK، ساعت رسمی تهران، تاریخ شمسی $dateText، ساعت $timeText',
      child: SizedBox(
        width: 200,
        height: 200,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: burgundy,
            shape: BoxShape.circle,
            border: Border.all(color: chaysaGold, width: 4),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 17),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'CHAYSA CLOCK',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: chaysaGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.9,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  dateText,
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: paper,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 9),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    timeText,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.w700,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _threeDigits(_tehranNow.millisecond),
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    color: chaysaGold,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}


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

class ChaysaShell extends StatefulWidget {
  const ChaysaShell({super.key});

  @override
  State<ChaysaShell> createState() => _ChaysaShellState();
}

class _ChaysaShellState extends State<ChaysaShell> {
  final TextEditingController _nameController = TextEditingController();

  bool _preferencesLoaded = false;
  bool _showFirstWelcome = false;
  bool _showThankYou = false;
  bool _showReturningWelcome = false;
  bool _cardVisible = true;
  String? _visitorName;

  @override
  void initState() {
    super.initState();
    _loadVisitorPreferences();
  }

  Future<void> _loadVisitorPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    final savedName = preferences.getString(_visitorNameKey)?.trim();
    final dismissed = preferences.getBool(_welcomeDismissedKey) ?? false;

    if (!mounted) return;
    setState(() {
      _visitorName = savedName == null || savedName.isEmpty ? null : savedName;
      _showReturningWelcome = _visitorName != null;
      _showFirstWelcome = _visitorName == null && !dismissed;
      _preferencesLoaded = true;
    });

    if (_showReturningWelcome) {
      _fadeReturningWelcome();
    }
  }

  Future<void> _saveVisitorName() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_visitorNameKey, name);
    if (!mounted) return;

    setState(() {
      _visitorName = name;
      _showFirstWelcome = false;
      _showThankYou = true;
      _cardVisible = true;
    });
    _fadeThankYou();
  }

  Future<void> _dismissFirstWelcome() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_welcomeDismissedKey, true);
    if (!mounted) return;
    setState(() => _showFirstWelcome = false);
  }

  Future<void> _fadeThankYou() async {
    await Future<void>.delayed(const Duration(seconds: 3));
    if (!mounted) return;
    setState(() => _cardVisible = false);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _showThankYou = false);
  }

  Future<void> _fadeReturningWelcome() async {
    await Future<void>.delayed(const Duration(seconds: 5));
    if (!mounted) return;
    setState(() => _cardVisible = false);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _showReturningWelcome = false);
  }

  void _openGames() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const ChaysaGamesPage(),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final showCard = _showFirstWelcome || _showThankYou || _showReturningWelcome;

    return Scaffold(
      backgroundColor: paper,
      body: Column(
        children: [
          const ChaysaHeader(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) => Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 12, bottom: 4),
                    child: ChaysaClock(),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 8),
                    child: ChaysaActionButton(
                      key: const Key('games-entry-button'),
                      label: 'بیا تو بازی کن',
                      onPressed: _openGames,
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: !_preferencesLoaded
                          ? const SizedBox.shrink()
                          : AnimatedOpacity(
                              opacity: showCard && _cardVisible ? 1 : 0,
                              duration: const Duration(milliseconds: 1200),
                              curve: Curves.easeInOut,
                              child: IgnorePointer(
                                ignoring: !showCard || !_cardVisible,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.center,
                                    child: SizedBox(
                                      width: 380,
                                      child: _buildWelcomeCard(),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeCard() {
    if (_showFirstWelcome) {
      return ChaysaWelcomeCard(
        key: const Key('welcome-card'),
        onClose: _dismissFirstWelcome,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'دوست عزیز!',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: paper,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'به چایسا اپ خوش آمدی',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'اسمت چیه؟',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: paper,
                fontSize: 17,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'اگه دلت خواست این پایین اسمتو بنویس',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(color: paper, fontSize: 14),
            ),
            const SizedBox(height: 10),
            TextField(
              key: const Key('visitor-name-field'),
              controller: _nameController,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _saveVisitorName(),
              decoration: InputDecoration(
                hintText: 'اسم خودتو بنویس...',
                hintTextDirection: TextDirection.rtl,
                filled: true,
                fillColor: paper,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: ElevatedButton(
                key: const Key('save-visitor-name'),
                onPressed: _saveVisitorName,
                style: ElevatedButton.styleFrom(
                  backgroundColor: chaysaGold,
                  foregroundColor: burgundy,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                ),
                child: const Text('ثبت نام'),
              ),
            ),
          ],
        ),
      );
    }

    if (_showThankYou) {
      return ChaysaWelcomeCard(
        key: const Key('welcome-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'چه اسم زیبایی!',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: paper,
                fontSize: 23,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'ممنون ${_visitorName ?? ''} جان',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'خوشحالیم که در چایسا همراه ما هستی.',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(color: paper, fontSize: 14),
            ),
          ],
        ),
      );
    }

    if (_showReturningWelcome) {
      return ChaysaWelcomeCard(
        key: const Key('welcome-card'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${_visitorName ?? ''} عزیز!',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: paper,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 9),
            const Text(
              'خوش برگشتی به چایسا',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: Colors.white,
                fontSize: 19,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'امیدواریم اینجا انتخاب خوبی داشته باشی.',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              style: TextStyle(color: paper, fontSize: 14),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class ChaysaWelcomeCard extends StatelessWidget {
  const ChaysaWelcomeCard({
    required this.child,
    this.onClose,
    super.key,
  });

  final Widget child;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: burgundy,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: burgundy.withValues(alpha: 0.16),
            blurRadius: 22,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(15, 8, 15, 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              if (onClose != null)
                IconButton(
                  key: const Key('dismiss-welcome'),
                  tooltip: 'بستن',
                  onPressed: onClose,
                  icon: const Icon(Icons.close_rounded),
                  color: paper,
                  visualDensity: VisualDensity.compact,
                )
              else
                const SizedBox(width: 44),
              const Spacer(),
              Container(
                width: 76,
                height: 44,
                padding: const EdgeInsets.all(5),
                decoration: BoxDecoration(
                  color: paper,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Image.asset(
                  'assets/chaysa_logo.png',
                  fit: BoxFit.contain,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          child,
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
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SafeArea(
          bottom: false,
          child: ClipPath(
            key: const Key('header-curve'),
            clipper: _HeaderCurveClipper(),
            child: Container(
              width: double.infinity,
              height: 224,
              color: burgundy,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Center(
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
                  const Positioned(
                    top: 10,
                    left: 12,
                    child: ChaysaWebsiteEntryButton(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Compact gold website-entry control inside the upper-left of the header.
/// It remains intentionally inactive until explicitly authorized.
class ChaysaWebsiteEntryButton extends StatelessWidget {
  const ChaysaWebsiteEntryButton({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 148,
      height: 38,
      child: ElevatedButton(
        key: const Key('website-entry-button'),
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: chaysaGold,
          disabledBackgroundColor: chaysaGold,
          foregroundColor: burgundy,
          disabledForegroundColor: burgundy,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(9),
          ),
        ),
        child: const Text(
          'ورود به سایت چایسا',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 12,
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


/// Expandable catalog of CHAYSA games. Add future game entries to this page;
/// each entry navigates to its own dedicated screen.
class ChaysaGamesPage extends StatelessWidget {
  const ChaysaGamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        title: const Text('بازی‌های چایسا', textDirection: TextDirection.rtl),
        centerTitle: true,
        backgroundColor: burgundy,
        foregroundColor: paper,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Wrap(
              alignment: WrapAlignment.center,
              spacing: 16,
              runSpacing: 16,
              children: [
                ChaysaActionButton(
                  key: const Key('kindness-wheel-entry-button'),
                  label: 'چرخ مهربانی',
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const ChaysaKindnessWheelPage(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Initial offline prototype of the approved CHAYSA kindness wheel.
/// Prize names and real reward rules are intentionally not assigned yet.
class ChaysaKindnessWheelPage extends StatefulWidget {
  const ChaysaKindnessWheelPage({super.key});

  @override
  State<ChaysaKindnessWheelPage> createState() => _ChaysaKindnessWheelPageState();
}

class _ChaysaKindnessWheelPageState extends State<ChaysaKindnessWheelPage> {
  static const _sliceColors = <Color>[
    Color(0xFF8B1732),
    Color(0xFFB84B62),
    Color(0xFF7A1029),
    Color(0xFFD08A91),
    Color(0xFF9A2440),
    Color(0xFF6B0B22),
    Color(0xFFC46A79),
    Color(0xFF8A3045),
  ];

  final StreamController<int> _selection = StreamController<int>();
  final math.Random _random = math.Random.secure();
  bool _spinning = false;
  int? _lastSection;

  void _spin() {
    if (_spinning) return;
    final selected = _random.nextInt(8);
    setState(() {
      _spinning = true;
      _lastSection = null;
    });
    _selection.add(selected);

    // The package's default wheel animation is five seconds.
    Future<void>.delayed(const Duration(seconds: 5), () {
      if (!mounted) return;
      setState(() {
        _spinning = false;
        _lastSection = selected + 1;
      });
    });
  }

  @override
  void dispose() {
    _selection.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final wheelSize = math.min(screenWidth - 44, 340.0);

    return Scaffold(
      key: const Key('kindness-wheel-page'),
      backgroundColor: burgundy,
      appBar: AppBar(
        title: const Text('چرخ مهربانی', textDirection: TextDirection.rtl),
        centerTitle: true,
        backgroundColor: burgundy,
        foregroundColor: paper,
        elevation: 0,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'CHAYSA · KINDNESS WHEEL',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                    color: chaysaGold,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: wheelSize,
                  height: wheelSize,
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFFFFDF7),
                    border: Border.all(color: chaysaGold, width: 5),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      ClipOval(
                        child: FortuneWheel(
                          key: const Key('kindness-fortune-wheel'),
                          selected: _selection.stream,
                          animateFirst: false,
                          physics: NoPanPhysics(),
                          items: List<FortuneItem>.generate(
                            8,
                            (index) => FortuneItem(
                              style: FortuneItemStyle(
                                color: _sliceColors[index],
                                borderColor: chaysaGold,
                                borderWidth: 2,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.only(left: 28),
                                child: Text(
                                  'بخش ${index + 1}',
                                  textDirection: TextDirection.rtl,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Semantics(
                        button: true,
                        label: 'شروع چرخ مهربانی',
                        child: GestureDetector(
                          key: const Key('kindness-wheel-spin-center'),
                          onTap: _spin,
                          child: Container(
                            width: wheelSize * 0.25,
                            height: wheelSize * 0.25,
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFDF7),
                              shape: BoxShape.circle,
                              border: Border.all(color: chaysaGold, width: 3),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.22),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/chaysa_logo.png',
                              key: const Key('kindness-wheel-center-logo'),
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  _spinning
                      ? 'چرخ در حال حرکت است...'
                      : _lastSection == null
                          ? 'برای شروع، لوگوی چایسا را لمس کن'
                          : 'بخش ${_lastSection!} انتخاب شد',
                  key: const Key('kindness-wheel-status'),
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: paper,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'این نسخه، نمونه آزمایشی است؛ جوایز و قوانین نهایی هنوز تعریف نشده‌اند.',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: paper, fontSize: 12),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Approved CHAYSA action-button treatment: gold fill, thick burgundy outline,
/// rounded corners, bold burgundy label, and intrinsic width.
class ChaysaActionButton extends StatelessWidget {
  const ChaysaActionButton({
    required this.label,
    required this.onPressed,
    super.key,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: chaysaGold,
        foregroundColor: burgundy,
        elevation: 0,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: burgundy, width: 3),
        ),
      ),
      child: Text(
        label,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
