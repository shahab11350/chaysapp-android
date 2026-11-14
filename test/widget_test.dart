import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('home has a clean layout and only two bottom destinations', (tester) async {
    SharedPreferences.setMockInitialValues({'chaysa_name_prompt_skipped': true});
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('از عطر چای و دمنوش'), findsOneWidget);
    expect(find.text('امکانات بیشتر'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('محصولات'), findsOneWidget);
    expect(find.byType(CompactBottomBar), findsOneWidget);
    final bar = tester.widget<CompactBottomBar>(find.byType(CompactBottomBar));
    expect(bar.selected, 0);
    expect(find.text('بیشتر'), findsNothing);
    expect(find.text('دسته‌بندی محصولات'), findsNothing);
    expect(find.text('پیشنهادهای چایسا'), findsNothing);
  });


  testWidgets('compact bottom navigation remains visible on secondary pages', (tester) async {
    await tester.pumpWidget(const ChaysaApp());
    await tester.pump(const Duration(milliseconds: 100));
    await tester.ensureVisible(find.text('امکانات بیشتر'));
    await tester.tap(find.text('امکانات بیشتر'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('دعوت دوستان'));
    await tester.pumpAndSettle();
    expect(find.byType(CompactBottomBar), findsOneWidget);
    expect(find.text('ساخت دعوت‌نامه اختصاصی'), findsOneWidget);
    await tester.tap(find.text('محصولات'));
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
