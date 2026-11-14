import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('home screen shows CHAYSA brand and main navigation',
      (tester) async {
    await tester.pumpWidget(const ChaysaApp());

    expect(find.text('CHAYSA'), findsOneWidget);
    expect(find.text('فروشگاهی برای طعم‌های تازه'), findsOneWidget);
    expect(find.text('خانه'), findsOneWidget);
    expect(find.text('دسته‌ها'), findsOneWidget);
  });
}
