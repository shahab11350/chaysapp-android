import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahab_studio/app/shahab_studio_app.dart';

Future<void> pumpWithStorageIo(WidgetTester tester) async {
  // Wait for the two app-private stores to finish real filesystem I/O.
  // Keep the existing UI assertions; only make startup synchronization robust.
  for (var attempt = 0; attempt < 24; attempt++) {
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 250));
    });
    await tester.pump();
    if (find.text('SHAHAB STUDIO').evaluate().isNotEmpty) return;
  }
  fail('Studio shell did not finish storage initialization within 6 seconds.');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storageChannel = MethodChannel('com.shahab.shahab_studio/storage');
  late Directory testDirectory;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp('shahab_widget_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, (call) async {
      if (call.method == 'getDocumentsDirectory') {
        return testDirectory.path;
      }
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(storageChannel, null);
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
