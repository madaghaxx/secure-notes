import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Replace 'your_project_name' with your actual package name (likely secure_notes)
import '../lib/main.dart';

void main() {
  testWidgets('Counter increments smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    // CHANGE THIS LINE:
    await tester.pumpWidget(const SecureNotesApp());

    // Note: The rest of the default test code might still fail 
    // because your app doesn't have a counter '0' or '1' anymore.
    // You can delete or comment out the lines below if you just want the error to go away.
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pump();

    expect(find.text('0'), findsNothing);
    expect(find.text('1'), findsOneWidget);
  });
}