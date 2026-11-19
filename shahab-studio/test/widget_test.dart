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

  testWidgets('home page opens editor, library, destinations and settings',
      (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());
    await pumpWithStorageIo(tester);

    expect(find.byKey(const ValueKey('home-navigation-button')), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.scrollUntilVisible(
      find.text('ویرایشگر محتوا'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('ویرایشگر محتوا'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('ساخت محتوای جدید'), findsOneWidget);
    expect(find.text('عنوان محتوا'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-navigation-button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.text('آرشیو محتوا'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('آرشیو محتوا'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('هنوز محتوایی ذخیره نشده است.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-navigation-button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.text('مقصدهای انتشار'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('مقصدهای انتشار'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('هنوز مقصدی ثبت نشده است'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('home-navigation-button')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.scrollUntilVisible(
      find.text('تنظیمات'),
      250,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('تنظیمات'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('تنظیمات استودیو'), findsOneWidget);
  });
}
