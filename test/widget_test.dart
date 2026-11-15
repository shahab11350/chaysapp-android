import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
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
    await tester.pump(const Duration(milliseconds: 100));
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
}
