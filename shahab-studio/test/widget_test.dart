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
    await tester.pumpAndSettle();
    expect(
      find.text(
        'محیط اصلی نوشتن متن، افزودن تصویر و ویدئو و آماده‌سازی انتشار در مرحله‌های بعد ساخته می‌شود.',
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('آرشیو'));
    await tester.pumpAndSettle();
    expect(find.text('آرشیو محتوا'), findsOneWidget);

    await tester.tap(find.text('تنظیمات'));
    await tester.pumpAndSettle();
    expect(find.text('تنظیمات استودیو'), findsOneWidget);
  });
}
