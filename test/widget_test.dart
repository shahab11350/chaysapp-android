import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('renders the burgundy logo shell with an empty body', (tester) async {
    await tester.pumpWidget(const ChaysaApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(ClipPath), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('چایسا'), findsNothing);
    expect(find.byType(AppBar), findsNothing);

    final header = tester.widget<Container>(
      find.descendant(
        of: find.byType(ClipPath),
        matching: find.byType(Container),
      ),
    );
    expect(header.color, const Color(0xFF65091C));

    expect(find.text('خانه'), findsNothing);
    expect(find.text('محصولات'), findsNothing);
    expect(find.text('پرسش و پاسخ'), findsNothing);
    expect(find.text('موسیقی چایسا'), findsNothing);
    expect(find.text('دعوت دوستان'), findsNothing);
  });
}
