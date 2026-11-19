import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:chaysapp/main.dart';

void main() {
  testWidgets('renders only the branded empty app shell', (tester) async {
    await tester.pumpWidget(const ChaysaApp());

    expect(find.text('چایسا'), findsOneWidget);
    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.byType(AppBar), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);

    expect(find.text('خانه'), findsNothing);
    expect(find.text('محصولات'), findsNothing);
    expect(find.text('پرسش و پاسخ'), findsNothing);
    expect(find.text('موسیقی چایسا'), findsNothing);
    expect(find.text('دعوت دوستان'), findsNothing);
    expect(find.text('مشاهده محصولات'), findsNothing);
  });
}
