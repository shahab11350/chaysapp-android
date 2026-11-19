import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shahab_studio/features/editor/data/content_store.dart';
import 'package:shahab_studio/features/editor/domain/content_item.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/path_provider');
  late Directory root;

  setUp(() async {
    root = await Directory.systemTemp.createTemp('shahab_store_test_');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      if (call.method == 'getApplicationSupportDirectory' ||
          call.method == 'getApplicationDocumentsDirectory') {
        return root.path;
      }
      return null;
    });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    if (await root.exists()) await root.delete(recursive: true);
  });

  ContentItem item(String id, {String? mediaPath}) => ContentItem(
        id: id,
        title: 'عنوان $id',
        body: 'متن آزمایشی',
        description: '',
        hashtags: '',
        link: '',
        createdAt: DateTime.utc(2026, 11, 19),
        mediaPath: mediaPath,
        mediaName: mediaPath == null ? null : 'source.mp4',
        originalSizeBytes: mediaPath == null ? null : 1200,
      );

  test('saved content survives store recreation and media is copied safely', () async {
    final source = File('${root.path}/source.mp4');
    await source.writeAsBytes(List<int>.generate(4096, (i) => i % 251));
    final store = ContentStore();
    await store.initialize();
    final copiedPath = await store.copyMedia(XFile(source.path));
    expect(await File(copiedPath).exists(), isTrue);
    await store.save(item('persist-1', mediaPath: copiedPath));

    final reopened = ContentStore();
    await reopened.initialize();
    expect(reopened.storageError, isNull);
    expect(reopened.items, hasLength(1));
    expect(reopened.items.single.id, 'persist-1');
    expect(await File(reopened.items.single.mediaPath!).exists(), isTrue);
  });

  test('corrupt primary archive recovers last known-good backup', () async {
    final store = ContentStore();
    await store.initialize();
    await store.save(item('first'));
    await store.save(item('second'));

    final primary = File('${root.path}/data/shahab_studio_content.json');
    await primary.writeAsString('{broken json');
    final reopened = ContentStore();
    await reopened.initialize();

    expect(reopened.storageError, isNull);
    expect(reopened.recoveryNotice, isNotNull);
    expect(reopened.items, hasLength(1));
    expect(reopened.items.single.id, 'first');

    await reopened.save(item('third'));
    await primary.writeAsString('{corrupted again');
    final recoveredAgain = ContentStore();
    await recoveredAgain.initialize();
    expect(recoveredAgain.items.single.id, 'first');
  });

  test('corrupt archive without backup is reported and never silently reset', () async {
    final data = Directory('${root.path}/data');
    await data.create(recursive: true);
    await File('${data.path}/shahab_studio_content.json').writeAsString('not-json');
    final store = ContentStore();
    await store.initialize();
    expect(store.storageError, contains('آرشیو خالی جایگزین نشد'));
  });

  test('compressed media metadata is backward compatible in JSON', () {
    final value = item('video', mediaPath: '/tmp/original.mp4').copyWith(
      compressedMediaPath: '/tmp/compressed.mp4',
      compressedSizeBytes: 500,
    );
    final restored = ContentItem.fromJson(
      jsonDecode(jsonEncode(value.toJson())) as Map<String, dynamic>,
    );
    expect(restored.mediaPath, '/tmp/original.mp4');
    expect(restored.compressedMediaPath, '/tmp/compressed.mp4');
    expect(restored.originalSizeBytes, 1200);
    expect(restored.compressedSizeBytes, 500);

    final legacy = ContentItem.fromJson({
      'id': 'legacy', 'title': 'قدیمی', 'body': '', 'createdAt': '2026-01-01T00:00:00.000Z'
    });
    expect(legacy.compressedMediaPath, isNull);
  });
}
