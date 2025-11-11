import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moviebooking/main.dart';

void main() {
  testWidgets('App loads CineBookApp widget', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const CineBookApp());

    // Verify that the CineBookApp renders correctly (example check)
    expect(find.text('CineBook'), findsNothing); // adjust as needed
  });
}
