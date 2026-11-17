import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpChaysaAppWithoutNamePrompt(WidgetTester tester) async {
  await tester.pumpWidget(const ChaysaApp(enableFirstLaunchPrompt: false, enable3DCompanion: false));
  await tester.pump(const Duration(milliseconds: 400));
  expect(find.byType(AlertDialog), findsNothing);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({'chaysa_name_prompt_skipped': true});
  });

  testWidgets('first visit can save an optional customer name locally', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const ChaysaApp(enable3DCompanion: false));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('سلام! به چایسا خوش اومدی ☕'), findsOneWidget);
    await tester.enterText(find.byType(TextField).last, 'شهاب');
    await tester.tap(find.text('ثبت اسم'));
    await tester.pump(const Duration(milliseconds: 100));

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('chaysa_customer_name'), 'شهاب');
  });

  test('the bundled 3D companion GLB contains all named animation clips', () async {
    final data = await rootBundle.load(chaysaCompanionAsset);
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'glTF');
    final jsonLength = ByteData.sublistView(bytes).getUint32(12, Endian.little);
    final jsonChunk = utf8.decode(bytes.sublist(20, 20 + jsonLength)).trim();
    final document = jsonDecode(jsonChunk) as Map<String, dynamic>;
    final animations = (document['animations'] as List<dynamic>)
        .map((clip) => (clip as Map<String, dynamic>)['name'] as String)
        .toList();
    expect(animations, chaysaCompanionAnimationNames);
    expect(data.lengthInBytes, lessThan(250 * 1024));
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
    expect(chaysaRoutes.containsKey('خروج از فروشگاه'), isFalse);
  });

  testWidgets('home retains the existing primary controls and navigation', (tester) async {
    await pumpChaysaAppWithoutNamePrompt(tester);
    expect(find.byType(ChaysaMascot), findsOneWidget);
    expect(find.text('مشاهده محصولات'), findsOneWidget);
    expect(find.text('امکانات بیشتر'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    expect(find.byTooltip('خروج از فروشگاه'), findsOneWidget);
    expect(find.byType(ChaysaWebPage), findsNothing);
  });

  testWidgets('products can be selected in app and reviewed before website checkout', (tester) async {
    await pumpChaysaAppWithoutNamePrompt(tester);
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


  test('invitation links use the existing website invitation template', () {
    final uri = Uri.parse(buildInvitationUrl(
      name: 'علی',
      surname: 'رضایی',
      title: 'دوست عزیز',
      style: 'friendly',
    ));
    expect(uri.path, '/invitation.html');
    expect(uri.queryParameters['name'], 'علی');
    expect(uri.queryParameters['surname'], 'رضایی');
    expect(uri.queryParameters['title'], 'دوست عزیز');
    expect(uri.queryParameters['style'], 'friendly');
  });

  test('Q&A validation accepts a clean Persian question', () {
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: 'shahab_1',
        question: 'لطفاً درباره روش دم‌آوری چای سبز توضیح بده.',
      ),
      isNull,
    );
  });

  test('Q&A validation rejects links and spaced abusive words', () {
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: 'shahab_1',
        question: 'این پیوند t . me / sample است.',
      ),
      contains('لینک'),
    );
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: 'shahab_1',
        question: 'ک ی ر',
      ),
      contains('توهین'),
    );
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: '@shahab_1',
        question: 'یک پرسش معمولی درباره چای دارم.',
      ),
      contains('@'),
    );
  });

  test('Q&A validation rejects direct threats and promotional spam', () {
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: 'shahab_1',
        question: 'می کشمت',
      ),
      contains('تهدید'),
    );
    expect(
      validateQuestionForm(
        firstName: 'شهاب',
        lastName: 'رضا',
        telegramUsername: 'shahab_1',
        question: 'درآمد تضمینی، عضو کانال ما شو',
      ),
      contains('تبلیغات'),
    );
    expect(containsChaysaLink('دعوت از طریق bale . ai / share'), isTrue);
  });

  testWidgets('global exit action opens the native farewell screen', (tester) async {
    await pumpChaysaAppWithoutNamePrompt(tester);
    await tester.ensureVisible(find.byTooltip('خروج از فروشگاه'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.byIcon(Icons.exit_to_app));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(ExitPage, skipOffstage: false), findsOneWidget);
    expect(find.text('خدا به همراهت', skipOffstage: false), findsOneWidget);
  });

  testWidgets('invitation composer supports more than one recipient', (tester) async {
    await pumpChaysaAppWithoutNamePrompt(tester);
    await tester.ensureVisible(find.text('امکانات بیشتر'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.ancestor(
      of: find.text('امکانات بیشتر'),
      matching: find.byType(OutlinedButton),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    final homeListScroll = find.descendant(
      of: find.byType(ListView).first,
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('دعوت دوستان'),
      240,
      scrollable: homeListScroll,
    );
    await tester.drag(homeListScroll, const Offset(0, -140));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('دعوت دوستان'), findsOneWidget);
    await tester.tap(find.ancestor(
      of: find.text('دعوت دوستان'),
      matching: find.byType(ListTile),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(InvitePage), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('افزودن مخاطب دیگر'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('افزودن مخاطب دیگر'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('افزودن مخاطب دیگر'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('مخاطب ۲'), findsOneWidget);
  });


}
