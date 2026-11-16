import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'chaysa_name_prompt_skipped': true});
  });

  testWidgets('first visit can save an optional customer name locally', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('سلام! به چایسا خوش اومدی ☕'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'شهاب');
    await tester.tap(find.text('ثبت اسم'));
    await tester.pump(const Duration(milliseconds: 100));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('chaysa_customer_name'), 'شهاب');
  });

  test('music embeds do not request autoplay', () {
    final url = musicEmbedUrl('sample-track');
    expect(url, 'https://suno.com/embed/sample-track');
    expect(url, isNot(contains('autoplay=1')));
  });

  test('the app uses the approved CHAYSA website as its route base', () {
    expect(chaysaSite, 'https://chaysa.up.railway.app/');
  });

  test('every home action maps to its matching existing website page or section', () {
    expect(chaysaRoutes['محصولات'], chaysaSite + 'products.html');
    expect(chaysaRoutes['دعوت دوستان'], chaysaSite + 'invitation.html');
    expect(chaysaRoutes['پرسش و پاسخ'], chaysaSite + 'index.html#questions');
    expect(chaysaRoutes['درباره ما'], chaysaSite + 'index.html#about');
    expect(chaysaRoutes['ویدئوهای آموزشی'], chaysaSite + 'tutorials.html');
    expect(chaysaRoutes['موسیقی چایسا'], chaysaSite + 'index.html#chaysaMusicPlayer');
    expect(chaysaRoutes['خروج از فروشگاه'], chaysaSite + 'exit.html');
  });

  testWidgets('home retains the existing primary controls and navigation', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ChaysaMascot), findsOneWidget);
    expect(find.text('مشاهده محصولات'), findsOneWidget);
    expect(find.text('امکانات بیشتر'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('خروج از فروشگاه'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('خروج از فروشگاه'), findsOneWidget);
    expect(find.byType(ChaysaWebPage), findsNothing);
  });

  testWidgets('products can be selected in app and reviewed before website checkout', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('مشاهده محصولات'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('محصولات چایسا'), findsOneWidget);
    await tester.tap(find.byTooltip('افزودن به سبد خرید').first);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('مشاهده سبد'), findsOneWidget);
    await tester.tap(find.text('مشاهده سبد'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('ثبت سفارش در سایت چایسا'), findsOneWidget);
  });

  test('cart handoff preserves product code, category, and quantity', () {
    final url = buildCartHandoffUrl([
      {'code': '1401008', 'category': 'چای', 'qty': 2},
    ]);
    final uri = Uri.parse(url);
    expect('${uri.scheme}://${uri.host}${uri.path}',
        'https://chaysa.up.railway.app/products.html');
    final token = uri.queryParameters['chaysaAppCart'];
    expect(token, isNotNull);
    final payload = jsonDecode(utf8.decode(base64Url.decode(token!))) as List;
    expect(payload, hasLength(1));
    expect(payload.single['code'], '1401008');
    expect(payload.single['category'], 'چای');
    expect(payload.single['qty'], 2);
  });

  test('website cart import uses the existing invoice and checkout controls', () {
    expect(cartImportScript, contains('.add-to-invoice'));
    expect(cartImportScript, contains('.finish-selection'));
    expect(cartImportScript, contains('.go-checkout'));
  });

}
