import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('home uses the new clean layout and two bottom destinations',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('از عطر چای و دمنوش تا طعم دل‌نشین ادویه'),
      findsOneWidget,
    );
    expect(find.byType(CompactBottomBar), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    expect(find.text('دسته‌بندی محصولات'), findsNothing);
    expect(find.text('پیشنهادهای چایسا'), findsNothing);
    expect(find.text('بیشتر'), findsNothing);

    await tester.ensureVisible(find.text('امکانات'));
    await tester.tap(find.text('امکانات'));
    await tester.pump();

    expect(find.text('امکانات بیشتر'), findsOneWidget);
    expect(find.text('کارت پستال و دعوت‌نامه'), findsOneWidget);
    expect(find.text('پرسش و پاسخ'), findsOneWidget);
  });

  testWidgets('bottom navigation remains available on secondary pages',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.ensureVisible(find.text('دعوت‌نامه'));
    await tester.tap(find.text('دعوت‌نامه'));
    await tester.pumpAndSettle();

    expect(find.text('ساخت دعوت‌نامه اختصاصی'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);

    await tester.tap(find.text('محصولات').last);
    await tester.pumpAndSettle();

    expect(find.text('محصولات چایسا'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);
  });

  test('embedded catalogue contains all 47 store products', () {
    final items = fallbackCatalog();
    expect(items.length, 47);
    expect(items.where((p) => p.category == 'چای').length, 24);
    expect(items.where((p) => p.category == 'دمنوش').length, 14);
    expect(items.where((p) => p.category == 'ادویه').length, 9);
  });
}
