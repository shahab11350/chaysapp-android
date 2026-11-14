import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('home shows the CHAYSA sections and navigation', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('فروشگاهی برای انتخاب‌های تازه'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    expect(find.text('جست‌وجو'), findsOneWidget);
    expect(find.text('بیشتر'), findsOneWidget);
  });

  test('embedded catalogue contains all 47 store products', () {
    final items = fallbackCatalog();
    expect(items.length, 47);
    expect(items.where((p) => p.category == 'چای').length, 24);
    expect(items.where((p) => p.category == 'دمنوش').length, 14);
    expect(items.where((p) => p.category == 'ادویه').length, 9);
  });
}
