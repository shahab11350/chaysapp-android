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

}