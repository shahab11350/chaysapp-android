import 'package:flutter_test/flutter_test.dart';
import 'package:shahab_studio/main.dart';

void main() {
  testWidgets('shows the SHAHAB STUDIO home screen', (tester) async {
    await tester.pumpWidget(const ShahabStudioApp());

    expect(find.text('SHAHAB STUDIO'), findsOneWidget);
    expect(find.text('استودیوی شخصی تولید محتوا'), findsOneWidget);
  });
}
