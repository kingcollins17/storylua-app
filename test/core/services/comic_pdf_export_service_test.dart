import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:storylua/core/models/models.dart';
import 'package:storylua/core/services/comic_pdf_export_service.dart';

/// Minimal valid 1x1 transparent PNG bytes for PDF embedding in unit tests.
final Uint8List _samplePngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==',
);

void main() {
  group('ComicPdfExportService', () {
    test('extractRenderedSources filters scenes without renderedAssetUrl', () {
      final List<SceneRead> scenes = <SceneRead>[
        const SceneRead(
          id: 's1',
          sceneNumber: 1,
          title: 'Opening',
          page: ComicPageFull(
            id: 'p1',
            pageNumber: 1,
            renderedAssetUrl: 'https://example.com/p1.png',
          ),
        ),
        const SceneRead(
          id: 's2',
          sceneNumber: 2,
          title: 'Unrendered',
        ),
        const SceneRead(
          id: 's3',
          sceneNumber: 3,
          page: ComicPageFull(
            id: 'p3',
            pageNumber: 3,
            renderedAssetUrl: '   ',
          ),
        ),
        const SceneRead(
          id: 's4',
          sceneNumber: 4,
          page: ComicPageFull(
            id: 'p4',
            pageNumber: 4,
            renderedAssetUrl: 'https://example.com/p4.png',
          ),
        ),
      ];

      final List<ComicPdfPageSource> sources =
          ComicPdfExportService.extractRenderedSources(scenes);

      expect(sources, hasLength(2));
      expect(sources[0].imageUrl, 'https://example.com/p1.png');
      expect(sources[0].title, 'Opening');
      expect(sources[0].pageNumber, 1);
      expect(sources[1].imageUrl, 'https://example.com/p4.png');
      expect(sources[1].title, 'Scene 4');
      expect(sources[1].pageNumber, 4);
    });

    test('sanitizeFilename normalizes titles and falls back cleanly', () {
      expect(
        ComicPdfExportService.sanitizeFilename('Space Cats: Issue #1!'),
        'space_cats_issue_1.pdf',
      );
      expect(
        ComicPdfExportService.sanitizeFilename('   '),
        'storylua_comic.pdf',
      );
      expect(
        ComicPdfExportService.sanitizeFilename(null),
        'storylua_comic.pdf',
      );
    });

    test('buildPdf compiles valid PDF bytes for multiple images', () async {
      final ComicPdfExportService service = ComicPdfExportService();

      final Uint8List pdfBytes = await service.buildPdf(
        <ComicPdfPageData>[
          ComicPdfPageData(
            bytes: _samplePngBytes,
            title: 'Scene 1',
            pageNumber: 1,
          ),
          ComicPdfPageData(
            bytes: _samplePngBytes,
            title: 'Scene 2',
            pageNumber: 2,
          ),
        ],
        documentTitle: 'Test Comic',
      );

      expect(pdfBytes.length, greaterThan(100));
      expect(utf8.decode(pdfBytes.sublist(0, 5)), '%PDF-');
    });

    test('exportAndShareScenes loads images and invokes share handler',
        () async {
      Uint8List? sharedBytes;
      String? sharedFilename;

      final ComicPdfExportService service = ComicPdfExportService(
        imageLoader: (String url) async => _samplePngBytes,
        shareHandler: ({
          required Uint8List bytes,
          required String filename,
        }) async {
          sharedBytes = bytes;
          sharedFilename = filename;
          return true;
        },
      );

      final bool result = await service.exportAndShareScenes(
        storyTitle: 'Neon Noir',
        scenes: const <SceneRead>[
          SceneRead(
            id: 's1',
            sceneNumber: 1,
            title: 'Rainy Alley',
            page: ComicPageFull(
              id: 'p1',
              pageNumber: 1,
              renderedAssetUrl: 'https://example.com/alley.png',
            ),
          ),
        ],
      );

      expect(result, isTrue);
      expect(sharedFilename, 'neon_noir.pdf');
      expect(sharedBytes, isNotNull);
      expect(utf8.decode(sharedBytes!.sublist(0, 5)), '%PDF-');
    });

    test('exportAndShareScenes throws ComicPdfExportException when empty',
        () async {
      final ComicPdfExportService service = ComicPdfExportService(
        imageLoader: (_) async => _samplePngBytes,
        shareHandler: ({required Uint8List bytes, required String filename}) async =>
            true,
      );

      await expectLater(
        () => service.exportAndShareScenes(scenes: const <SceneRead>[]),
        throwsA(isA<ComicPdfExportException>()),
      );
    });
  });
}
