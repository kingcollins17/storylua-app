import 'dart:typed_data';

import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../models/models.dart';

/// Function signature for loading raw image bytes from a network URL.
typedef ImageBytesLoader = Future<Uint8List> Function(String url);

/// Function signature for sharing or saving a compiled PDF document.
typedef PdfShareHandler = Future<bool> Function({
  required Uint8List bytes,
  required String filename,
});

/// Input metadata for a single rendered comic scene to include in a PDF.
class ComicPdfPageSource {
  const ComicPdfPageSource({
    required this.imageUrl,
    this.title,
    this.pageNumber,
  });

  final String imageUrl;
  final String? title;
  final int? pageNumber;
}

/// Resolved image bytes and metadata ready to be drawn onto a PDF page.
class ComicPdfPageData {
  const ComicPdfPageData({
    required this.bytes,
    this.title,
    this.pageNumber,
  });

  final Uint8List bytes;
  final String? title;
  final int? pageNumber;
}

/// Domain exception thrown when PDF export cannot proceed.
class ComicPdfExportException implements Exception {
  const ComicPdfExportException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Compiles rendered comic scene images into a multi-page PDF and triggers
/// the platform share/export sheet.
class ComicPdfExportService {
  ComicPdfExportService({
    ImageBytesLoader? imageLoader,
    PdfShareHandler? shareHandler,
  })  : _imageLoader = imageLoader ?? _defaultImageLoader,
        _shareHandler = shareHandler ?? _defaultShareHandler;

  final ImageBytesLoader _imageLoader;
  final PdfShareHandler _shareHandler;

  static Future<Uint8List> _defaultImageLoader(String url) async {
    final file = await DefaultCacheManager().getSingleFile(url);
    return file.readAsBytes();
  }

  static Future<bool> _defaultShareHandler({
    required Uint8List bytes,
    required String filename,
  }) {
    return Printing.sharePdf(bytes: bytes, filename: filename);
  }

  /// Extracts rendered [ComicPdfPageSource] items from [scenes] in order.
  static List<ComicPdfPageSource> extractRenderedSources(
    List<SceneRead> scenes,
  ) {
    final List<ComicPdfPageSource> sources = <ComicPdfPageSource>[];
    for (final SceneRead scene in scenes) {
      final String? url = scene.page?.renderedAssetUrl?.trim();
      if (url == null || url.isEmpty) continue;

      final String? title = scene.title?.trim().isNotEmpty == true
          ? scene.title!.trim()
          : (scene.sceneNumber != null ? 'Scene ${scene.sceneNumber}' : null);

      sources.add(
        ComicPdfPageSource(
          imageUrl: url,
          title: title,
          pageNumber: scene.page?.pageNumber,
        ),
      );
    }
    return sources;
  }

  /// Sanitizes a story title into a safe `.pdf` filename.
  static String sanitizeFilename(String? title) {
    final String cleaned = (title ?? '')
        .trim()
        .replaceAll(RegExp(r'[^\w\s-]'), '')
        .replaceAll(RegExp(r'\s+'), '_')
        .toLowerCase();

    final String base = cleaned.isEmpty ? 'storylua_comic' : cleaned;
    return '$base.pdf';
  }

  /// Loads images for [sources] and compiles them into PDF bytes.
  Future<Uint8List> buildPdfFromSources(
    List<ComicPdfPageSource> sources, {
    String? documentTitle,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
  }) async {
    if (sources.isEmpty) {
      throw const ComicPdfExportException(
        'No rendered scenes available to export.',
      );
    }

    final List<ComicPdfPageData> resolvedPages = <ComicPdfPageData>[];
    for (final ComicPdfPageSource source in sources) {
      final Uint8List bytes = await _imageLoader(source.imageUrl);
      if (bytes.isEmpty) continue;
      resolvedPages.add(
        ComicPdfPageData(
          bytes: bytes,
          title: source.title,
          pageNumber: source.pageNumber,
        ),
      );
    }

    if (resolvedPages.isEmpty) {
      throw const ComicPdfExportException(
        'Could not load any rendered scene images for PDF export.',
      );
    }

    return buildPdf(
      resolvedPages,
      documentTitle: documentTitle,
      pageFormat: pageFormat,
    );
  }

  /// Compiles already-loaded [pages] into a PDF document.
  Future<Uint8List> buildPdf(
    List<ComicPdfPageData> pages, {
    String? documentTitle,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
  }) async {
    if (pages.isEmpty) {
      throw const ComicPdfExportException('No pages provided for PDF export.');
    }

    final pw.Document pdf = pw.Document(
      title: documentTitle?.trim().isNotEmpty == true
          ? documentTitle!.trim()
          : 'StoryLua Comic',
    );

    for (int index = 0; index < pages.length; index++) {
      final ComicPdfPageData page = pages[index];
      final pw.MemoryImage image = pw.MemoryImage(page.bytes);
      final int displayPageNumber = page.pageNumber ?? (index + 1);
      final String headerLabel = page.title?.isNotEmpty == true
          ? 'Page $displayPageNumber - ${page.title}'
          : 'Page $displayPageNumber';

      pdf.addPage(
        pw.Page(
          pageFormat: pageFormat,
          margin: const pw.EdgeInsets.all(20),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.stretch,
              children: <pw.Widget>[
                pw.Padding(
                  padding: const pw.EdgeInsets.only(bottom: 8),
                  child: pw.Text(
                    headerLabel,
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey700,
                    ),
                  ),
                ),
                pw.Expanded(
                  child: pw.Container(
                    decoration: pw.BoxDecoration(
                      border: pw.Border.all(
                        color: PdfColors.black,
                        width: 1.5,
                      ),
                    ),
                    padding: const pw.EdgeInsets.all(4),
                    child: pw.Center(
                      child: pw.Image(image, fit: pw.BoxFit.contain),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      );
    }

    return pdf.save();
  }

  /// Extracts rendered scenes, builds a PDF, and opens the share/export sheet.
  Future<bool> exportAndShareScenes({
    required List<SceneRead> scenes,
    String? storyTitle,
    PdfPageFormat pageFormat = PdfPageFormat.a4,
  }) async {
    final List<ComicPdfPageSource> sources = extractRenderedSources(scenes);
    final Uint8List pdfBytes = await buildPdfFromSources(
      sources,
      documentTitle: storyTitle,
      pageFormat: pageFormat,
    );

    return _shareHandler(
      bytes: pdfBytes,
      filename: sanitizeFilename(storyTitle),
    );
  }
}

