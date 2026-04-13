import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:securenotes/main.dart';

void main() {
  testWidgets('shows locked screen before authentication', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SecureNotesApp());
    await tester.pump();

    expect(find.text('Secure Notes Locked'), findsOneWidget);
    expect(find.byType(ElevatedButton), findsOneWidget);
  });
}
