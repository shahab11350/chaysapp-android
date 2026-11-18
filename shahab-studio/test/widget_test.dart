import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahab_studio/app/shahab_studio_app.dart';

void main() {
  testWidgets('studio shell opens with the dashboard', (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());

    expect(find.text('SHAHAB STUDIO'), findsOneWidget);
    expect(find.text('فضای کاری شما'), findsOneWidget);
    expect(find.text('شروع یک محتوای جدید'), findsOneWidget);
  });

  testWidgets('bottom navigation opens editor, library and settings',
      (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());

    await tester.tap(find.text('ویرایشگر'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('ساخت محتوای جدید'), findsOneWidget);
    expect(find.text('عنوان محتوا'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ذخیره در آرشیو'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('ذخیره در آرشیو'), findsOneWidget);

    await tester.tap(find.text('آرشیو'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(find.text('تنظیمات'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('تنظیمات استودیو'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );
  });
}
