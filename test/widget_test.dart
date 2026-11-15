import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void useTestViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(800, 1200);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('home uses the new clean layout and two bottom destinations',
      (tester) async {
    useTestViewport(tester);
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.textContaining('از عطر چای و دمنوش تا طعم دل‌نشین ادویه'),
      findsOneWidget,
    );
    expect(find.byType(CompactBottomBar), findsOneWidget);
    // "خانه" and "محصولات" each appear in both the side menu and bottom bar.
    expect(find.text('خانه'), findsNWidgets(2));
    expect(find.text('محصولات'), findsNWidgets(2));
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
    useTestViewport(tester);
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.text('امکانات'));
    await tester.pump();
    await tester.tap(find.text('کارت پستال و دعوت‌نامه'));
    await tester.pumpAndSettle();

    expect(find.text('کارت پستال و دعوت‌نامه'), findsOneWidget);
    expect(find.text('ورود به بخش دعوت‌نامه در سایت'), findsOneWidget);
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

  testWidgets('global exit control opens the agreed farewell screen',
      (tester) async {
    useTestViewport(tester);
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));

    await tester.tap(find.byTooltip('خروج'));
    await tester.pumpAndSettle();

    expect(find.text('فعلاً خداحافظ 😢'), findsOneWidget);
    expect(find.text('خدا به همراهت'), findsOneWidget);
    expect(find.text('برگشت به چایسا'), findsNothing);
  });

}
