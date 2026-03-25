import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:voice_call_assistant/main.dart';

void main() {
  testWidgets('App renders correctly smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MyApp());

    // Verify the title is present
    expect(find.text('Voice Call Assistant'), findsOneWidget);

    // Verify the initial text is correct
    expect(find.text('Tap the microphone and say "Call [number]"'), findsOneWidget);

    // Verify the microphone icon exists
    expect(find.byIcon(Icons.mic_none), findsOneWidget);
  });
}
