import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_video/return_code.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shahab_studio/features/editor/data/content_store.dart';
import 'package:shahab_studio/features/editor/domain/content_item.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Android app-private storage persists archive records',
      (tester) async {
    final store = ContentStore();
    await store.initialize();
    expect(store.storageError, isNull,
        reason: 'The native Android storage channel must return a valid documents directory.');

    final id = 'android-smoke-${DateTime.now().microsecondsSinceEpoch}';
    final item = ContentItem(
      id: id,
      title: 'Android storage smoke test',
      body: 'temporary integration record',
      description: '',
      hashtags: '',
      link: '',
      createdAt: DateTime.now(),
    );
    await store.save(item);

    final reopened = ContentStore();
    await reopened.initialize();
    expect(reopened.storageError, isNull);
    expect(reopened.items.any((entry) => entry.id == id), isTrue);

    await reopened.delete(id);
    reopened.dispose();
    store.dispose();
  });

  testWidgets('FFmpeg Android native runtime initializes independently',
      (tester) async {
    final session = await FFmpegKit.execute('-version')
        .timeout(const Duration(minutes: 2));
    final returnCode = await session.getReturnCode();
    expect(ReturnCode.isSuccess(returnCode), isTrue,
        reason: 'FFmpegKit must load and execute its native Android runtime.');
  });
}
