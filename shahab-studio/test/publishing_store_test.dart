import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shahab_studio/features/publishing/data/publishing_store.dart';
import 'package:shahab_studio/features/publishing/domain/publishing_destination.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('shahab_destinations_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getApplicationSupportDirectory' ||
          call.method == 'getApplicationDocumentsDirectory') return root.path;
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await root.exists()) await root.delete(recursive: true);
  });

  test('destination survives store recreation', () async {
    final store = PublishingStore();
    await store.initialize();
    await store.save(const PublishingDestination(
      id: 'telegram-1',
      name: 'کانال آزمایشی',
      platform: 'تلگرام',
      address: '@test_channel',
    ));

    final reopened = PublishingStore();
    await reopened.initialize();
    expect(reopened.storageError, isNull);
    expect(reopened.destinations, hasLength(1));
    expect(reopened.destinations.single.address, '@test_channel');
  });

  test('corrupt destinations file is reported instead of silently cleared', () async {
    final directory = Directory('${root.path}/data');
    await directory.create(recursive: true);
    await File('${directory.path}/shahab_studio_destinations.json')
        .writeAsString('broken');
    final store = PublishingStore();
    await store.initialize();
    expect(store.storageError, contains('داده‌ها پاک نشده‌اند'));
    await expectLater(
      store.save(const PublishingDestination(
        id: 'blocked', name: 'مقصد', platform: 'سایر', address: 'x',
      )),
      throwsStateError,
    );
  });
}
