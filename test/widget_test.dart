import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({
      'chaysa_name_prompt_skipped': true,
    });
  });

  testWidgets('home renders the current storefront and compact navigation', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.textContaining('از عطر چای و دمنوش'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('مشاهده محصولات'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 1200)); // Complete the mascot overlay timer started by scroll gestures.
    expect(find.text('مشاهده محصولات'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
  });

  testWidgets('bottom navigation opens the product catalogue', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('محصولات').last);
    // The tab interaction shows a short mascot overlay with a delayed
    // 1150ms cleanup timer. Advance fake time so the timer is completed.
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('محصولات چایسا'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);
    expect(find.text('چای'), findsOneWidget);
    expect(find.text('دمنوش'), findsOneWidget);
    expect(find.text('ادویه'), findsOneWidget);
  });

  testWidgets('persistent bottom navigation switches between home and products', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byKey(const ValueKey('main-nav-home')), findsOneWidget);
    expect(find.byKey(const ValueKey('main-nav-products')), findsOneWidget);
    expect(find.text('محصولات چایسا'), findsNothing);

    await tester.tap(find.byKey(const ValueKey('main-nav-products')));
    await tester.pumpAndSettle();
    expect(find.text('محصولات چایسا'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('main-nav-home')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('مشاهده محصولات'), 300, scrollable: find.byType(Scrollable).first);
    await tester.pump(const Duration(milliseconds: 1200)); // Complete the mascot overlay timer started by scroll gestures.
    expect(find.text('مشاهده محصولات'), findsOneWidget);
  });

  testWidgets('home category shortcut opens the matching product filter', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.scrollUntilVisible(find.byKey(const ValueKey('home-category-herbal')), 250, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const ValueKey('home-category-herbal')));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pumpAndSettle();

    expect(find.text('محصولات چایسا'), findsOneWidget);
    final herbalChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'دمنوش'),
    );
    expect(herbalChip.selected, isTrue);
  });

  test('embedded catalogue contains all 47 store products', () {
    final items = fallbackCatalog();
    expect(items.length, 47);
    expect(items.every((p) => !p.priceVerified), isTrue);
    expect(items.where((p) => p.category == 'چای').length, 24);
    expect(items.where((p) => p.category == 'دمنوش').length, 14);
    expect(items.where((p) => p.category == 'ادویه').length, 9);
  });

test('store API parser accepts active products and rejects invalid or inactive rows', () {
  final products = parseStoreProducts([
    {'name': 'چای نمونه', 'sku': '1001', 'price': 125000, 'category': 'چای', 'active': true},
    {'name': 'محصول غیرفعال', 'sku': '1002', 'price': 90000, 'category': 'چای', 'active': false},
    {'name': 'محصول بدون قیمت', 'sku': '1003', 'price': 0, 'category': 'چای', 'active': true},
    {'name': '', 'sku': '1004', 'price': 90000, 'category': 'چای', 'active': true},
  ]);
  expect(products, hasLength(1));
  expect(products.single.name, 'چای نمونه');
  expect(products.single.price, 125000);
  expect(products.single.priceVerified, isTrue);
});

  test('province and city parser follows the shared website location schema', () {
    final locations = parseIranLocations({
      'provinces': [
        {'id': 100, 'name': 'مرکزی'},
        {'id': 101, 'name': 'گیلان'},
      ],
      'cities': [
        {'id': 1, 'name': 'اراک', 'province_id': 100},
        {'id': 2, 'name': 'ساوه', 'province_id': 100},
        {'id': 3, 'name': 'رشت', 'province_id': 101},
        {'id': 4, 'name': 'شهر نامرتبط', 'province_id': 999},
      ],
    });
    expect(locations['مرکزی'], ['اراک', 'ساوه']);
    expect(locations['گیلان'], ['رشت']);
    expect(locations.containsKey('استان نامعتبر'), isFalse);
    expect(parseIranLocations({'provinces': [], 'cities': []}), isEmpty);
  });

  test('Q&A payload matches the website API contract', () {
    final payload = buildQuestionPayload(
      firstName: '  سارا ',
      lastName: ' رضایی  ',
      question: '  پرسش نمونه  ',
      telegramUsername: ' @sara_test ',
    );
    expect(payload, {
      'firstName': 'سارا',
      'lastName': 'رضایی',
      'question': 'پرسش نمونه',
      'telegramUsername': 'sara_test',
    });
  });


  test('native checkout payload preserves the existing store API contract', () {
    final payload = buildOrderPayload(
      customer: {
        'name': 'سارا',
        'family': 'رضایی',
        'contact': '09120000000',
        'messengerPlatform': 'telegram',
        'messengerId': '123456789',
        'province': 'تهران',
        'city': 'تهران',
        'address': 'نشانی نمونه',
        'postal': '1234567890',
        'notes': 'ندارد',
      },
      cart: {'1401008': 2, '1401029': 1},
      termsAcceptedAt: '2026-11-17T00:00:00.000Z',
    );
    expect(payload['termsAccepted'], isTrue);
    expect(payload['items'], [
      {'sku': '1401008', 'qty': 2},
      {'sku': '1401029', 'qty': 1},
    ]);
    expect((payload['customer'] as Map)['messengerPlatform'], 'telegram');
  });

  test('checkout normalizes Persian and Arabic postal digits', () {
    expect(normalizeOrderDigits('۱۲۳۴۵۶۷۸۹۰'), '1234567890');
    expect(normalizeOrderDigits('١٢٣٤٥٦٧٨٩٠'), '1234567890');
  });


  testWidgets('native cart updates quantity and recalculates its estimate', (tester) async {
    Map<String, int> latest = {'SKU-1': 1};
    await tester.pumpWidget(MaterialApp(
      home: CartPage(
        products: [Product('چای', 'چای نمونه', 'SKU-1', 120000, priceVerified: true)],
        initialCart: latest,
        onCartChanged: (value) => latest = value,
        onCheckout: (_) {},
      ),
    ));
    expect(find.text('چای نمونه'), findsOneWidget);
    await tester.tap(find.byTooltip('افزایش تعداد'));
    await tester.pump();
    expect(latest['SKU-1'], 2);
    expect(find.text(fa('2')), findsOneWidget);
    expect(find.textContaining('240000 تومان'), findsOneWidget);
  });


  test('guide bootstrap parser exposes only supported public categories', () {
    final payload = {
      'categories': [
        {'id': 'services', 'title': 'خدمات'},
        {'id': 'custom', 'title': 'پرسش اختصاصی'},
        {'id': 'medical', 'title': 'پزشکی'},
      ],
      'questionBank': [
        {'category': 'services', 'label': 'پیگیری خرید'},
        {'category': 'custom', 'label': 'پرسش دیگر'},
        {'category': 'medical', 'label': 'درمان'},
      ],
    };
    expect(parseGuideCategories(payload).map((e) => e['id']), ['services', 'custom']);
    expect(parseGuidePrompts(payload).map((e) => e['category']), ['services', 'custom']);
    expect(parseGuideCategories({'categories': 'invalid'}), isEmpty);
  });

  test('guide resolve payload trims text and does not send product or medicine data', () {
    expect(buildGuideResolvePayload(category: 'services', question: '  پرسش نمونه  '), {
      'category': 'services',
      'question': 'پرسش نمونه',
      'productSku': '',
      'medicine': '',
    });
  });

  test('guide accepts only HTTPS Google search URLs without alternate hosts or paths', () {
    expect(isAllowedGuideSearchUrl('https://www.google.com/search?q=chaysa'), isTrue);
    expect(isAllowedGuideSearchUrl('http://www.google.com/search?q=chaysa'), isFalse);
    expect(isAllowedGuideSearchUrl('https://google.com/search?q=chaysa'), isFalse);
    expect(isAllowedGuideSearchUrl('https://www.google.com.evil.example/search?q=x'), isFalse);
    expect(isAllowedGuideSearchUrl('https://www.google.com/url?q=https://evil.example'), isFalse);
    expect(isAllowedGuideSearchUrl('javascript:alert(1)'), isFalse);
  });

  test('Q&A validation rejects missing identity, invalid Telegram ID and links', () {
    expect(validateQuestionInput(firstName: '', lastName: 'رضایی', telegramUsername: 'sara_123', question: 'پرسش'), isNotNull);
    expect(validateQuestionInput(firstName: 'سارا', lastName: 'رضایی', telegramUsername: 'bad id', question: 'پرسش'), isNotNull);
    expect(validateQuestionInput(firstName: 'سارا', lastName: 'رضایی', telegramUsername: 'sara_123', question: 'لینک https://example.com'), contains('لینک'));
    expect(validateQuestionInput(firstName: 'سارا', lastName: 'رضایی', telegramUsername: 'sara_123', question: '  '), contains('خالی'));
  });

  test('Q&A validation accepts a normal question and enforces the server length limit', () {
    expect(validateQuestionInput(firstName: 'سارا', lastName: 'رضایی', telegramUsername: '@sara_123', question: 'زمان ارسال سفارش چقدر است؟'), isNull);
    expect(validateQuestionInput(firstName: 'سارا', lastName: 'رضایی', telegramUsername: 'sara_123', question: 'ا' * 2001), contains('۲۰۰۰'));
  });
}