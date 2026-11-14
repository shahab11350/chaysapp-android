import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('home has a clean layout and only two bottom destinations', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('از عطر چای و دمنوش'), findsOneWidget);
    expect(find.text('امکانات بیشتر'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    final navigation = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(navigation.destinations.length, 2);
    expect(find.text('بیشتر'), findsNothing);
    expect(find.text('دسته‌بندی محصولات'), findsNothing);
    expect(find.text('پیشنهادهای چایسا'), findsNothing);
  });

  test('embedded catalogue contains all 47 store products', () {
    final items = fallbackCatalog();
    expect(items.length, 47);
    expect(items.where((p) => p.category == 'چای').length, 24);
    expect(items.where((p) => p.category == 'دمنوش').length, 14);
    expect(items.where((p) => p.category == 'ادویه').length, 9);
  });
}
