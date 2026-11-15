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
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('محصولات چایسا'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);
    expect(find.text('چای'), findsOneWidget);
    expect(find.text('دمنوش'), findsOneWidget);
    expect(find.text('ادویه'), findsOneWidget);
  });

  test('embedded catalogue contains all 47 store products', () {
    final items = fallbackCatalog();
    expect(items.length, 47);
    expect(items.where((p) => p.category == 'چای').length, 24);
    expect(items.where((p) => p.category == 'دمنوش').length, 14);
    expect(items.where((p) => p.category == 'ادویه').length, 9);
  });
}
