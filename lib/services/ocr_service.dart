import 'dart:math' as math;
import 'dart:ui' show Rect;
import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import '../utils/platform_utils.dart';
import 'ocr_stub.dart' if (dart.library.io) 'ocr_native.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'pdf_recipe_text.dart' show PdfPagePhoto, joinPdfPages;
import 'pdf_text_layer.dart' show PdfTextBox;
import 'pdfx_stub.dart' if (dart.library.io) 'pdfx_native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Result of OCR text recognition with quality metadata.
class OcrResult {
  final String text;
  final double confidence; // 0.0 - 1.0 overall confidence
  final int pageCount;
  final List<String> imagePaths; // original image paths

  /// For PDFs: the photos found on each page. The pages are divided in
  /// [text] by a [pdfPageBreak]. Empty for other sources.
  final List<List<PdfPagePhoto>> pagePhotos;

  /// For PDFs: the temporary folder that holds [pagePhotos]. Saving a
  /// recipe copies the photo it keeps; the folder is the caller's to delete
  /// once the recipes are saved or the import is given up.
  final String? workFolder;

  const OcrResult({
    required this.text,
    required this.confidence,
    this.pageCount = 1,
    this.imagePaths = const [],
    this.pagePhotos = const [],
    this.workFolder,
  });

  bool get isEmpty => text.trim().isEmpty;
  bool get isLowConfidence => confidence < 0.5;
}

class OcrService {
  OcrService._();
  static final instance = OcrService._();

  final _imagePicker = ImagePicker();

  /// Pick a single image from camera.
  Future<File?> pickFromCamera() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.camera,
      imageQuality: 85,
    );
    return image != null ? File(image.path) : null;
  }

  /// Pick a single image from gallery.
  Future<File?> pickFromGallery() async {
    final image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    return image != null ? File(image.path) : null;
  }

  /// Pick multiple images from gallery (for multi-page recipes).
  Future<List<File>> pickMultipleFromGallery() async {
    final images = await _imagePicker.pickMultiImage(imageQuality: 85);
    return images.map((img) => File(img.path)).toList();
  }

  /// Process a single image and return OCR result with confidence.
  Future<OcrResult> processImage(String imagePath) async {
    return processMultipleImages([imagePath]);
  }

  /// Process multiple images (pages) and return combined OCR result.
  Future<OcrResult> processMultipleImages(List<String> imagePaths, {
    void Function(int current, int total)? onProgress,
    bool Function()? isCancelled,
  }) async {
    if (!supportsOcr) {
      return const OcrResult(text: '', confidence: 0);
    }
    final textRecognizer = TextRecognizer();
    try {
      final allLines = <String>[];
      int totalBlocks = 0;
      int confidentBlocks = 0;

      for (var i = 0; i < imagePaths.length; i++) {
        if (isCancelled?.call() ?? false) break;
        onProgress?.call(i + 1, imagePaths.length);

        final inputImage = InputImage.fromFilePath(imagePaths[i]);
        final recognized = await textRecognizer.processImage(inputImage);

        for (final block in recognized.blocks) {
          totalBlocks++;
          // ML Kit provides confidence per element; use block-level heuristic
          // Blocks with >3 lines and reasonable character counts are more trustworthy
          final lineCount = block.lines.length;
          final charCount = block.text.length;
          if (lineCount >= 1 && charCount > 5) {
            confidentBlocks++;
          }
          for (final line in block.lines) {
            allLines.add(line.text);
          }
          allLines.add(''); // spacing between blocks
        }

        // Add page break between pages
        if (i < imagePaths.length - 1) {
          allLines.add('---');
          allLines.add('');
        }
      }

      final text = allLines.join('\n').trim();
      final confidence = totalBlocks > 0 ? (confidentBlocks / totalBlocks).clamp(0.0, 1.0) : 0.0;

      return OcrResult(
        text: text,
        confidence: confidence,
        pageCount: imagePaths.length,
        imagePaths: imagePaths,
      );
    } finally {
      await textRecognizer.close();
    }
  }

  /// Renders the pages of a PDF, reads them with the text recognition and
  /// cuts out their photos.
  ///
  /// [ownText] says where the text the PDF carries itself stands on each
  /// page. That text needs no recognition, so then only the photos are
  /// looked for and the result holds no text.
  ///
  /// Stops between two pages once [isCancelled] says so. The result is then
  /// of no use but for its [OcrResult.workFolder].
  Future<OcrResult> processPdf(String pdfPath, {
    void Function(int current, int total)? onProgress,
    bool Function()? isCancelled,
    List<List<PdfTextBox>>? ownText,
  }) async {
    if (!supportsOcr) {
      return const OcrResult(text: '', confidence: 0);
    }
    final document = await PdfDocument.openFile(pdfPath);

    // Page renders and the photos cut out of them go to a temporary folder
    // of this import. Only the photos the saved recipes keep are copied
    // into the app's storage; the caller deletes the folder after that.
    final tempDir = await getTemporaryDirectory();
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final baseName = p.basenameWithoutExtension(pdfPath).replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final outputDir = Directory(p.join(tempDir.path, 'imported_pdf', '${baseName}_$stamp'));
    await outputDir.create(recursive: true);

    final textRecognizer = ownText == null ? TextRecognizer() : null;

    try {
      final pages = <String>[];
      final pagePhotos = <List<PdfPagePhoto>>[];
      int totalBlocks = 0;
      int confidentBlocks = 0;

      for (int pageNum = 1; pageNum <= document.pagesCount; pageNum++) {
        if (isCancelled?.call() ?? false) break;
        onProgress?.call(pageNum, document.pagesCount);

        final page = await document.getPage(pageNum);
        final scale = pdfRenderScale(page.width, page.height);
        final pageImage = await page.render(
          width: page.width * scale,
          height: page.height * scale,
          format: PdfPageImageFormat.png,
        );
        await page.close();

        if (pageImage != null) {
          // Persist a temporary copy of the full page render — used as input to OCR
          // and as the source for photo extraction (we delete it after).
          final fullPagePath = p.join(outputDir.path, '_full_${pageNum.toString().padLeft(4, '0')}.png');
          final fullFile = File(fullPagePath);
          await fullFile.writeAsBytes(pageImage.bytes);

          // Collect text bounding boxes for photo region detection
          final textBoxes = <PdfTextBox>[];
          final lines = <String>[];
          if (textRecognizer != null) {
            final recognized = await textRecognizer.processImage(InputImage.fromFilePath(fullPagePath));
            for (final block in recognized.blocks) {
              totalBlocks++;
              if (block.lines.isNotEmpty && block.text.length > 5) {
                confidentBlocks++;
              }
              for (final line in block.lines) {
                lines.add(line.text);
              }
              lines.add('');
              final r = block.boundingBox;
              textBoxes.add((r.left.toDouble(), r.top.toDouble(), r.right.toDouble(), r.bottom.toDouble()));
            }
          } else if (pageNum <= ownText!.length) {
            final width = pageImage.width ?? page.width * scale;
            final height = pageImage.height ?? page.height * scale;
            for (final (left, top, right, bottom) in ownText[pageNum - 1]) {
              textBoxes.add((left * width, top * height, right * width, bottom * height));
            }
          }
          pages.add(lines.join('\n'));

          // Try to extract the food photos. We DON'T fall back to the full
          // page render: better to have no cover than show a wall of text.
          // The recipe assignment can look at neighboring pages if this one
          // has no photo. Decoding, cropping and encoding take long on a
          // large page, so they run in the background.
          pagePhotos.add(await compute(
            extractPdfPagePhotos,
            PdfPhotoJob(
              sourcePath: fullPagePath,
              outPath: p.join(outputDir.path, 'page_${pageNum.toString().padLeft(4, '0')}_photo.jpg'),
              textBoxes: textBoxes,
            ),
          ));

          // Clean up the full-page render — we don't keep it as a fallback
          try { await fullFile.delete(); } catch (_) {}
        } else {
          // Render failed: an empty page, so the ones after it keep their number
          pages.add('');
          pagePhotos.add(const []);
        }
      }

      final confidence = totalBlocks > 0 ? (confidentBlocks / totalBlocks).clamp(0.0, 1.0) : 0.0;

      return OcrResult(
        text: joinPdfPages(pages),
        confidence: confidence,
        pageCount: document.pagesCount,
        pagePhotos: pagePhotos,
        workFolder: outputDir.path,
      );
    } catch (_) {
      // Nothing will use the photos of a PDF that could not be read.
      try {
        await outputDir.delete(recursive: true);
      } catch (_) {}
      rethrow;
    } finally {
      await textRecognizer?.close();
      await document.close();
    }
  }
}

/// How much larger than its size in points a PDF page is rendered: twice,
/// for sharp text, but never more than [maxSide] pixels on its longer side.
/// A poster-sized page at twice its size would be a picture of hundreds of
/// megabytes.
@visibleForTesting
double pdfRenderScale(double width, double height, {double maxSide = 2000}) {
  final longest = math.max(width, height);
  if (longest <= 0) return 2;
  return math.min(2.0, maxSide / longest);
}

/// What [extractPdfPagePhoto] works on: the rendered page, where the photo
/// goes, and the boxes of the text recognised on the page, as left, top,
/// right and bottom in its pixels.
class PdfPhotoJob {
  final String sourcePath;
  final String outPath;
  final List<(double, double, double, double)> textBoxes;

  const PdfPhotoJob({required this.sourcePath, required this.outPath, required this.textBoxes});
}

/// How many photos are looked for on one page: a page holds no more recipes
/// than that.
const _maxPagePhotos = 4;

/// Cuts the food photos out of a rendered PDF page. The largest is written to
/// [PdfPhotoJob.outPath], further ones beside it. Top level, so it can run in
/// a background isolate.
///
/// Strategy: find the largest rectangular region NOT covered by any text
/// bounding box. If that region has photographic characteristics (high
/// color variance, not mostly white), crop it. Then the same again for what
/// is left of the page. Empty when no good photo region exists: the caller
/// can look at neighboring pages.
Future<List<PdfPagePhoto>> extractPdfPagePhotos(PdfPhotoJob job) async {
  final found = <PdfPagePhoto>[];
  final textBoxes = [for (final (l, t, r, b) in job.textBoxes) Rect.fromLTRB(l, t, r, b)];
  try {
    final bytes = await File(job.sourcePath).readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return found;

    final width = decoded.width;
    final height = decoded.height;
    const minPhotoArea = 0.08; // photo must be ≥8% of page area (lowered from 10%)
    final pageArea = width * height;

    // Build a coarse grid (32×32 cells) marking which cells are "text-free".
    // This is much faster than pixel-perfect rectangle search.
    const gridW = 32;
    const gridH = 32;
    final cellW = width / gridW;
    final cellH = height / gridH;
    final isTextCell = List.generate(gridH, (_) => List.filled(gridW, false));

    for (final box in textBoxes) {
      // Inflate text boxes slightly so we don't pick up regions adjacent to text
      const padding = 12.0;
      final left = (box.left - padding).clamp(0.0, width.toDouble());
      final top = (box.top - padding).clamp(0.0, height.toDouble());
      final right = (box.right + padding).clamp(0.0, width.toDouble());
      final bottom = (box.bottom + padding).clamp(0.0, height.toDouble());

      final gx0 = (left / cellW).floor().clamp(0, gridW - 1);
      final gy0 = (top / cellH).floor().clamp(0, gridH - 1);
      final gx1 = (right / cellW).ceil().clamp(0, gridW);
      final gy1 = (bottom / cellH).ceil().clamp(0, gridH);

      for (var y = gy0; y < gy1; y++) {
        for (var x = gx0; x < gx1; x++) {
          isTextCell[y][x] = true;
        }
      }
    }

    // What was looked at already: a region beside it is the rest of the same
    // photo, or of the same white space.
    final seen = <(int, int, int, int)>[];
    while (found.length < _maxPagePhotos) {
      final (x0, y0, x1, y1) = _largestGap(isTextCell);
      if ((x1 - x0) * (y1 - y0) < minPhotoArea * gridW * gridH) break; // nothing left of a photo's size
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          isTextCell[y][x] = true;
        }
      }
      final beside = seen.any((r) => x0 <= r.$3 && r.$1 <= x1 && y0 <= r.$4 && r.$2 <= y1);

      // Convert grid coords to pixel coords
      final px0 = (x0 * cellW).round();
      final py0 = (y0 * cellH).round();
      final px1 = (x1 * cellW).round().clamp(0, width);
      final py1 = (y1 * cellH).round().clamp(0, height);
      final cropW = px1 - px0;
      final cropH = py1 - py0;

      if (cropW < 100 || cropH < 100) continue;
      final areaRatio = (cropW * cropH) / pageArea;
      // Tighter aspect ratio: food photos are 0.5 to 2.5, not super wide/tall
      final aspect = cropW / cropH;
      if (aspect < 0.5 || aspect > 2.5) continue;

      // Verify the region is photographic (not blank white or solid color)
      final cropped = img.copyCrop(decoded, x: px0, y: py0, width: cropW, height: cropH);
      final variance = _photoVariance(cropped);
      if (variance < 0) continue; // hard reject (mostly white)
      seen.add((x0, y0, x1, y1));
      // A flat patch is a poor find, and no second one.
      if (beside || (found.isNotEmpty && variance < 120)) continue;

      // Score: combine area ratio (0-1) with normalized variance (0-1),
      // bigger + more colorful = better photo confidence
      final score = areaRatio + (variance / 765.0); // 765 = max possible RGB range sum

      // Encode and save
      final path = found.isEmpty ? job.outPath : '${p.withoutExtension(job.outPath)}_${found.length + 1}.jpg';
      await File(path).writeAsBytes(img.encodeJpg(cropped, quality: 88));
      found.add(PdfPagePhoto(path: path, score: score, middle: (py0 + py1) / 2 / height));
    }
  } catch (_) {
    // What was found until then is kept.
  }
  return found;
}

/// The largest rectangle of cells of [taken] that are all false, as left,
/// top, right and bottom (the last two just past it), found with the
/// maximal-rectangle histogram approach.
(int, int, int, int) _largestGap(List<List<bool>> taken) {
  final gridH = taken.length;
  final gridW = taken.first.length;
  // heights[x] = consecutive empty cells from this row up.
  final heights = List<int>.filled(gridW, 0);
  int bestArea = 0;
  int bestX0 = 0, bestY0 = 0, bestX1 = 0, bestY1 = 0;

  for (var y = 0; y < gridH; y++) {
    // Update histogram
    for (var x = 0; x < gridW; x++) {
      heights[x] = taken[y][x] ? 0 : heights[x] + 1;
    }
    // For this histogram row, find the largest rectangle (Bar-histogram method)
    final stack = <int>[]; // indices
    for (var x = 0; x <= gridW; x++) {
      final h = (x == gridW) ? 0 : heights[x];
      while (stack.isNotEmpty && heights[stack.last] > h) {
        final top = stack.removeLast();
        final w = stack.isEmpty ? x : x - stack.last - 1;
        final area = heights[top] * w;
        if (area > bestArea) {
          bestArea = area;
          bestX0 = stack.isEmpty ? 0 : stack.last + 1;
          bestY0 = y - heights[top] + 1;
          bestX1 = x; // exclusive
          bestY1 = y + 1; // exclusive
        }
      }
      stack.add(x);
    }
  }
  return (bestX0, bestY0, bestX1, bestY1);
}

/// Returns the total RGB channel range of an image as a "photographic-ness"
/// score, or -1 if the image is mostly blank/white space.
///
/// Score interpretation:
///   < 0    → reject (blank or near-white)
///   < 120  → low confidence (solid color / simple graphic)
///   ≥ 120  → likely photographic
///   ≥ 300  → strong photographic signal
///
/// Range is 0-765 (sum of R, G, B channel ranges, each 0-255).
int _photoVariance(img.Image image) {
  int sampleCount = 0;
  int brightSamples = 0;
  final rs = <int>[], gs = <int>[], bs = <int>[];

  final stepX = (image.width / 20).floor().clamp(1, image.width);
  final stepY = (image.height / 20).floor().clamp(1, image.height);

  for (var y = 0; y < image.height; y += stepY) {
    for (var x = 0; x < image.width; x += stepX) {
      final pixel = image.getPixel(x, y);
      final r = pixel.r.toInt();
      final g = pixel.g.toInt();
      final b = pixel.b.toInt();
      rs.add(r); gs.add(g); bs.add(b);
      if (r > 240 && g > 240 && b > 240) brightSamples++;
      sampleCount++;
    }
  }

  if (sampleCount == 0) return -1;
  // Reject if >80% of samples are near-white (was 85% — tightened)
  if (brightSamples / sampleCount > 0.80) return -1;

  int channelRange(List<int> vals) {
    if (vals.isEmpty) return 0;
    var lo = 255, hi = 0;
    for (final v in vals) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    return hi - lo;
  }

  return channelRange(rs) + channelRange(gs) + channelRange(bs);
}
