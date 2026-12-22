/// Recipe text read out of a PDF (its own text, see PdfTextLayer), tidied
/// the way recipe sites' print pages lay it out, before the import engine
/// reads it:
///
/// * "Author: … Prep Time: 45 minutes Cook Time: 10 minutes" on one line
///   becomes a line per label, so each time is read for itself;
/// * an author byline and a star rating ("4.6 from 343 reviews") go;
/// * list numbers printed apart from their text ("2 Preheat the oven") get
///   the full stop the engine knows step numbers by, under a method or
///   notes heading and only while they count up from 1.
library;

/// Stands on a line of its own where one page of a PDF ends and the next
/// begins. It travels in the text, so whatever is tidied away or added on
/// the way to the import engine, a line is still known by its page.
const pdfPageBreak = '\f';

/// The text of the [pages] of a PDF as one, with a [pdfPageBreak] between.
String joinPdfPages(Iterable<String> pages) => pages.join('\n$pdfPageBreak\n');

/// [text] without its page breaks, to show or to keep.
String withoutPageBreaks(String text) => text.replaceAll(pdfPageBreak, '');

/// A photo cut out of a page of a PDF.
class PdfPagePhoto {
  final String path;

  /// How much it looks like a photo. Higher is better.
  final double score;

  /// Where its middle is on the page: 0 at the top, 1 at the bottom.
  final double middle;

  const PdfPagePhoto({required this.path, required this.score, required this.middle});
}

final _labels = RegExp(
  r'\s+(?=(?:Prep(?:aration)? Time|Cook(?:ing)? Time|Total Time|Additional Time|Rest(?:ing)? Time|'
  r'Chill(?:ing)? Time|Yield|Servings|Serves|Category|Method|Cuisine|Diet|Course|Keyword|Author)\s*:)',
  caseSensitive: false,
);

final _byline = RegExp(r'^(?:author|by|recipe by|posted by|written by)\s*:?\s+\S.{0,60}$', caseSensitive: false);

final _rating = RegExp(
  r'^(?:[★☆✩✪⭐]+\s*)?(?:\d(?:[.,]\d{1,2})?\s*(?:from|out of|/)\s*\d{1,6}\s*(?:reviews?|ratings?|votes?)|'
  r'\(?\d{1,6}\s*(?:reviews?|ratings?|votes?)\)?|[★☆✩✪⭐\s]+|\d(?:[.,]\d)?\s*stars?)$',
  caseSensitive: false,
);

final _methodHeading = RegExp(
  r'^(?:instructions?|directions?|method|preparation|steps|how to make it|notes?|tips|recipe notes)\s*:?$',
  caseSensitive: false,
);

final _anyHeading = RegExp(
  r'^(?:ingredients?|equipment|nutrition(?: information| facts)?|video)\s*:?$',
  caseSensitive: false,
);

/// A list number standing apart from its text: "2 Preheat", "10 Bake".
final _bareNumber = RegExp(r'^(\d{1,2})\s+(?=\p{Lu})', unicode: true);

String tidyPdfRecipeText(String text) {
  final out = <String>[];
  var inMethod = false;
  var expected = 1;
  for (final raw in text.split('\n')) {
    if (raw == pdfPageBreak) {
      out.add(raw);
      continue;
    }
    for (final part in raw.split(_labels)) {
      final line = part.trim();
      if (line.isEmpty) {
        out.add('');
        continue;
      }
      if (_byline.hasMatch(line) || _rating.hasMatch(line)) continue;
      if (_methodHeading.hasMatch(line)) {
        inMethod = true;
        expected = 1;
        out.add(line);
        continue;
      }
      if (_anyHeading.hasMatch(line)) {
        inMethod = false;
        out.add(line);
        continue;
      }
      final number = inMethod ? _bareNumber.firstMatch(line) : null;
      if (number != null) {
        final n = int.parse(number.group(1)!);
        if (n == expected || (n == 1 && expected > 1)) {
          expected = n + 1;
          out.add('$n. ${line.substring(number.end)}');
          continue;
        }
      }
      out.add(line);
    }
  }
  return out.join('\n');
}

/// The web page a printed recipe came from, when the PDF names exactly one:
/// a "Find it online:" or "Source:" line, else the only link with a path
/// that is not a shop, a social network or a short link. OCR that broke a
/// link after a dot ("example. com/recipe") is read whole again.
String? recipeLinkIn(String text) {
  final joined = text.replaceAllMapped(
    RegExp(r'(https?://[^\s]+\.)\s+((?:com|net|org|co|uk|de|fr|it|es|nl|ca|au|io|blog|recipes)\b/?\S*)', caseSensitive: false),
    (m) => '${m.group(1)}${m.group(2)}',
  );
  final labelled = RegExp(
    r'(?:find it online|source|original recipe|recipe from|from|url|link)\s*:\s*(https?://\S+)',
    caseSensitive: false,
  ).firstMatch(joined);
  if (labelled != null) return _cleanLink(labelled.group(1)!);

  final links = <String>{};
  for (final m in RegExp(r'https?://\S+', caseSensitive: false).allMatches(joined)) {
    final link = _cleanLink(m.group(0)!);
    final uri = Uri.tryParse(link);
    if (uri == null || uri.host.isEmpty) continue;
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'^www\.'), '');
    const skip = ['amzn.to', 'amazon.', 'pinterest.', 'pin.it', 'facebook.', 'instagram.', 'twitter.', 'x.com', 'tiktok.', 'bit.ly', 'youtu'];
    if (skip.any(host.startsWith) || skip.any((s) => host.contains(s) && s.endsWith('.'))) continue;
    final path = uri.path.replaceAll('/', '');
    if (path.length < 4) continue;
    links.add(link);
  }
  return links.length == 1 ? links.first : null;
}

String _cleanLink(String link) => link.replaceFirst(RegExp(r'[).,;:!?"”’]+$'), '');
