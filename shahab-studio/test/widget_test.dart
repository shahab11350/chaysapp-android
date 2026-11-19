import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahab_studio/app/shahab_studio_app.dart';

Future<void> pumpWithStorageIo(WidgetTester tester) async {
  // Filesystem work must run outside the widget test's fake-async zone.
  await tester.runAsync(() async {
    await Future<void>.delayed(const Duration(seconds: 2));
  });
  // Do not use pumpAndSettle here: an indeterminate loading indicator may
  // still be animating if initialization has failed or stalled.
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory testDirectory;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp('shahab_widget_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
      if (call.method == 'getApplicationSupportPath' ||
          call.method == 'getApplicationDocumentsPath') {
        return testDirectory.path;
      }
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
    if (await testDirectory.exists()) {
      await testDirectory.delete(recursive: true);
    }
  });

  testWidgets('studio shell opens with the dashboard', (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());
    await pumpWithStorageIo(tester);

    expect(find.text('SHAHAB STUDIO'), findsOneWidget);
    expect(find.text('فضای کاری شما'), findsOneWidget);
    expect(find.text('شروع یک محتوای جدید'), findsOneWidget);
  });

  testWidgets('navigation opens editor, library, destinations and settings',
      (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());
    await pumpWithStorageIo(tester);

    await tester.tap(find.text('ویرایشگر'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('ساخت محتوای جدید'), findsOneWidget);
    expect(find.text('عنوان محتوا'), findsOneWidget);

    final editorScrollable = find.descendant(
      of: find.byType(Form),
      matching: find.byType(Scrollable),
    );
    expect(editorScrollable, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('پیش‌نمایش محتوا'),
      400,
      scrollable: editorScrollable,
    );
    expect(find.text('پیش‌نمایش محتوا'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('آماده‌سازی و اشتراک‌گذاری دستی'),
      400,
      scrollable: editorScrollable,
    );
    expect(find.text('آماده‌سازی و اشتراک‌گذاری دستی'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('ورود به استودیوی طراحی و خروجی گرافیکی'),
      400,
      scrollable: editorScrollable,
    );
    await tester.tap(find.text('ورود به استودیوی طراحی و خروجی گرافیکی'));
    await pumpWithStorageIo(tester);
    expect(find.text('استودیوی طراحی'), findsOneWidget);
    expect(find.text('خروجی تصویر'), findsOneWidget);
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.scrollUntilVisible(
      find.text('مدیریت و فشرده‌سازی ویدئو'),
      400,
      scrollable: editorScrollable,
    );
    await tester.tap(find.text('مدیریت و فشرده‌سازی ویدئو'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('انتخاب چند ویدئو از گالری'), findsOneWidget);
    expect(find.text('فشرده‌سازی خودکار پس از انتخاب'), findsOneWidget);
    await tester.pageBack();
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('آرشیو'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );

    await tester.tap(find.text('مقصدها'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('هنوز مقصدی ثبت نشده است'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      3,
    );

    await tester.tap(find.text('تنظیمات'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('تنظیمات استودیو'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      4,
    );
  });
}
