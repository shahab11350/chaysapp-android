import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chaysapp/main.dart';

DateTime _fixedClockTime() => DateTime.utc(2026, 11, 19, 17, 0, 0, 123);


void main() {

  test('converts UTC to Tehran civil time independently of device timezone', () {
    final tehran = chaysaTehranTime(DateTime.utc(2026, 11, 19, 17, 0));
    expect(tehran.hour, 20);
    expect(tehran.minute, 30);
    expect(tehran.day, 19);
  });

  test('converts Gregorian date to the correct Jalali date', () {
    expect(gregorianToJalali(2026, 11, 19), <int>[1405, 8, 28]);
  });

  testWidgets('shows the live Tehran clock and Jalali date in English digits',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChaysaClock(nowUtc: _fixedClockTime),
        ),
      ),
    );

    expect(find.text('CHAYSA CLOCK'), findsOneWidget);
    expect(find.text('28 / 08 / 1405'), findsOneWidget);
    expect(find.text('20:30:00'), findsOneWidget);
    expect(find.text('123'), findsOneWidget);
    expect(tester.getSize(find.byType(ChaysaClock)), const Size(200, 200));
    await tester.pumpWidget(const SizedBox.shrink());
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows the first welcome card with the approved copy and logo',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    expect(find.text('دوست عزیز!'), findsOneWidget);
    expect(find.text('به چایسا اپ خوش آمدی'), findsOneWidget);
    expect(find.text('اسمت چیه؟'), findsOneWidget);
    expect(find.text('اگه دلت خواست این پایین اسمتو بنویس'), findsOneWidget);
    expect(find.byKey(const Key('visitor-name-field')), findsOneWidget);
    final welcomeCardRect = tester.getRect(find.byKey(const Key('welcome-card')));
    final clockRect = tester.getRect(find.byType(ChaysaClock));
    final gamesButtonRect = tester.getRect(find.byKey(const Key('games-entry-button')));
    final pageRect = tester.getRect(find.byType(Scaffold));
    expect(welcomeCardRect.width, lessThanOrEqualTo(380));
    expect(gamesButtonRect.top, greaterThanOrEqualTo(clockRect.bottom));
    expect(
      welcomeCardRect.center.dy,
      closeTo((gamesButtonRect.bottom + 8 + pageRect.bottom) / 2, 2),
    );
    expect(find.byKey(const Key('dismiss-welcome')), findsOneWidget);
    expect(find.byType(Image), findsNWidgets(2));

    final websiteButtonFinder = find.byKey(const Key('website-entry-button'));
    final websiteButton = tester.widget<ElevatedButton>(websiteButtonFinder);
    expect(websiteButton.onPressed, isNull);
    expect(
      websiteButton.style?.backgroundColor?.resolve(<WidgetState>{}),
      chaysaGold,
    );
    expect(
      find.descendant(
        of: find.byType(ChaysaHeader),
        matching: find.text('ورود به سایت چایسا'),
      ),
      findsOneWidget,
    );
    final headerRect = tester.getRect(find.byKey(const Key('header-curve')));
    final buttonRect = tester.getRect(websiteButtonFinder);
    expect(buttonRect.left, lessThan(headerRect.center.dx));
    expect(buttonRect.top, greaterThanOrEqualTo(headerRect.top));
    expect(buttonRect.bottom, lessThan(headerRect.bottom));
    expect(tester.getSize(websiteButtonFinder), const Size(148, 38));
  });


  testWidgets('navigates from the home games button to the game hub and kindness wheel page',
      (tester) async {
    SharedPreferences.setMockInitialValues({'chaysa_welcome_dismissed': true});

    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('games-entry-button')), findsOneWidget);
    await tester.tap(find.byKey(const Key('games-entry-button')));
    await tester.pumpAndSettle();

    expect(find.text('بازی‌های چایسا'), findsOneWidget);
    expect(find.byKey(const Key('kindness-wheel-entry-button')), findsOneWidget);

    await tester.tap(find.byKey(const Key('kindness-wheel-entry-button')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('kindness-wheel-page')), findsOneWidget);
    expect(find.byKey(const Key('kindness-fortune-wheel')), findsOneWidget);
    expect(find.byKey(const Key('kindness-wheel-center-logo')), findsOneWidget);
    expect(find.byKey(const Key('kindness-wheel-spin-center')), findsOneWidget);
    final wheel = tester.widget<FortuneWheel>(
      find.byKey(const Key('kindness-fortune-wheel')),
    );
    expect(wheel.animateFirst, isFalse);
    // FortuneWheel paints item labels on a canvas; the labels are not
    // independent Text widgets discoverable by the widget-test finder.
    expect(wheel.items, hasLength(8));
    expect(find.text('برای شروع، لوگوی چایسا را لمس کن'), findsOneWidget);

    await tester.tap(find.byKey(const Key('kindness-wheel-spin-center')));
    await tester.pump();
    expect(find.text('چرخ در حال حرکت است...'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
    expect(find.textContaining('بخش '), findsWidgets);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('بازی‌های چایسا'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('games-entry-button')), findsOneWidget);
  });

  testWidgets('keeps the welcome card centered and fitted on a compact screen',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    final cardRect = tester.getRect(find.byKey(const Key('welcome-card')));
    final clockRect = tester.getRect(find.byType(ChaysaClock));
    final gamesButtonRect = tester.getRect(find.byKey(const Key('games-entry-button')));
    final pageRect = tester.getRect(find.byType(Scaffold));

    expect(cardRect.left, greaterThanOrEqualTo(pageRect.left));
    expect(cardRect.right, lessThanOrEqualTo(pageRect.right));
    expect(gamesButtonRect.top, greaterThanOrEqualTo(clockRect.bottom));
    expect(cardRect.top, greaterThanOrEqualTo(gamesButtonRect.bottom));
    expect(cardRect.bottom, lessThanOrEqualTo(pageRect.bottom));
    expect(
      cardRect.center.dy,
      closeTo((gamesButtonRect.bottom + 8 + pageRect.bottom) / 2, 2),
    );
  });

  testWidgets('stores an entered name and shows the thank-you message',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('visitor-name-field')),
      'شهاب',
    );
    await tester.ensureVisible(find.byKey(const Key('save-visitor-name')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('save-visitor-name')));
    // Flush the async preference write and start the thank-you timer without
    // pumpAndSettle, which cannot advance a delayed timer.
    await tester.pump();

    expect(find.text('چه اسم زیبایی!'), findsOneWidget);
    expect(find.text('ممنون شهاب جان'), findsOneWidget);
    expect(
      (await SharedPreferences.getInstance()).getString('chaysa_visitor_name'),
      'شهاب',
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump();
    expect(find.text('چه اسم زیبایی!'), findsNothing);
  });

  testWidgets('shows the saved name on the next visit and fades away',
      (tester) async {
    SharedPreferences.setMockInitialValues({'chaysa_visitor_name': 'شهاب'});

    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    expect(find.text('شهاب عزیز!'), findsOneWidget);
    expect(find.text('خوش برگشتی به چایسا'), findsOneWidget);
    expect(find.text('امیدواریم اینجا انتخاب خوبی داشته باشی.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('خوش برگشتی به چایسا'), findsNothing);
  });

  testWidgets('remembering the close choice prevents the first prompt returning',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('dismiss-welcome')));
    await tester.pumpAndSettle();

    expect(find.text('دوست عزیز!'), findsNothing);
    expect(
      (await SharedPreferences.getInstance()).getBool('chaysa_welcome_dismissed'),
      isTrue,
    );

    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();
    expect(find.text('دوست عزیز!'), findsNothing);
  });

  testWidgets('keeps the approved burgundy shell and inactive website button',
      (tester) async {
    SharedPreferences.setMockInitialValues({'chaysa_welcome_dismissed': true});

    await tester.pumpWidget(const ChaysaApp());
    await tester.pumpAndSettle();

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byKey(const Key('header-curve')), findsOneWidget);
    expect(find.byType(AppBar), findsNothing);
    expect(find.text('خانه'), findsNothing);
    expect(find.text('محصولات'), findsNothing);
    expect(find.text('پرسش و پاسخ'), findsNothing);
    expect(find.text('موسیقی چایسا'), findsNothing);
    expect(find.text('دعوت دوستان'), findsNothing);
  });
}
