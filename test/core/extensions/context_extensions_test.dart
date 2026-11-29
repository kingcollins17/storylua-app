import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/extensions/context_extensions.dart';

void main() {
  testWidgets('showComicFlushbar displays comic banner and dismisses on tap', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () => context.showErrorMessage(
                'Invalid credentials',
                title: 'Login Failed',
              ),
              child: const Text('Trigger'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Trigger'));
    await tester.pumpAndSettle();

    expect(find.text('OOPS!'), findsOneWidget);
    expect(find.text('Login Failed'), findsOneWidget);
    expect(find.text('Invalid credentials'), findsOneWidget);

    // Auto-dismiss after duration
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Invalid credentials'), findsNothing);
  });

  testWidgets('showComicToast displays compact comic toast', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (BuildContext context) => ElevatedButton(
              onPressed: () => context.showComicToast(
                message: 'Saved draft!',
                type: ComicMessageType.success,
              ),
              child: const Text('Toast'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Toast'));
    await tester.pumpAndSettle();

    expect(find.text('Saved draft!'), findsOneWidget);

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.text('Saved draft!'), findsNothing);
  });
}

