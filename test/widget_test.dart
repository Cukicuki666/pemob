// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';

import 'package:my_flutter_app/main.dart';

void main() {
  testWidgets('Waste Classification App loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(WasteClassificationApp());

    // Verify that our app loads with the correct title
    expect(find.text('Sistem Klasifikasi Sampah'), findsOneWidget);
    
    // Verify that navigation bar is present
    expect(find.text('Dashboard'), findsOneWidget);
    expect(find.text('Sensor'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
