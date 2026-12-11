import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/extensions/image_extensions.dart';

void main() {
  group('ImageExt & UriImageExt', () {
    testWidgets('renders CachedNetworkImage for valid http/https String URL',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: 'https://example.com/comic-page.png'.image(
              width: 120,
              height: 160,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.black, width: 2),
            ),
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsOneWidget);
      expect(find.byType(ClipRRect), findsOneWidget);
    });

    testWidgets('renders CachedNetworkImage for valid Uri',
        (WidgetTester tester) async {
      final Uri uri = Uri.parse('https://example.com/scene.webp');

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: uri.image(width: 80, height: 80),
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsOneWidget);
    });

    testWidgets('renders fallback error widget for empty or invalid URL',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: 'not-a-valid-url'.image(
              width: 100,
              height: 120,
              errorWidget: const Text('Fallback error'),
            ),
          ),
        ),
      );

      expect(find.byType(CachedNetworkImage), findsNothing);
      expect(find.text('Fallback error'), findsOneWidget);
    });

    testWidgets('renders default error widget when empty URL has no override',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ''.image(width: 140, height: 140),
          ),
        ),
      );

      expect(find.byIcon(Icons.broken_image_rounded), findsOneWidget);
      expect(find.text('Could not load image'), findsOneWidget);
    });
  });
}

