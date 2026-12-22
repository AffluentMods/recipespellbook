import 'dart:convert';

import 'package:http/http.dart' as http;

import 'recipe_translation_service.dart' show RecipeTranslationException;

/// Google Translate's public web endpoint. Several texts go into one request,
/// and what is too long for one is cut into pieces.
///
/// How much fits is counted the way a text travels: a Russian or Japanese
/// letter takes six to nine bytes there, and a length in letters let requests
/// through that the endpoint turns away.
class GoogleWebTranslator {
  GoogleWebTranslator(this._client, {required this.targetLang, this.sourceLang});

  final http.Client _client;
  final String targetLang;
  final String? sourceLang;

  /// Most bytes of encoded text in one request. Small enough for a link too,
  /// should the endpoint take no form.
  static const maxEncodedBytes = 6000;

  static const separator = '[[[RSB_SEP]]]';
  static final _separatorBack = RegExp(r'\s*\[\[\[\s*RSB_SEP\s*\]\]\]\s*', caseSensitive: false);
  static const _timeout = Duration(seconds: 15);

  bool _formRefused = false;

  /// [texts] translated, in the same order.
  Future<List<String>> translate(List<String> texts) async {
    // The pieces of all texts in one row, each with the space that follows it.
    final pieces = <({int text, String words, String gap})>[];
    for (final (index, text) in texts.indexed) {
      for (final (words, gap) in split(text)) {
        pieces.add((text: index, words: words, gap: gap));
      }
    }

    final results = List.generate(texts.length, (_) => StringBuffer());
    var start = 0;
    while (start < pieces.length) {
      var end = start;
      var size = 0;
      while (end < pieces.length) {
        final next = encodedLength(pieces[end].words) + encodedLength('\n$separator\n');
        if (end > start && size + next > maxEncodedBytes) break;
        size += next;
        end++;
      }
      final batch = pieces.sublist(start, end);
      final answers = await _together([for (final piece in batch) piece.words]);
      for (final (i, piece) in batch.indexed) {
        results[piece.text].write('${answers[i]}${piece.gap}');
      }
      start = end;
    }
    return [for (final result in results) result.toString()];
  }

  Future<List<String>> _together(List<String> texts) async {
    if (texts.length == 1) return [(await _request(texts.single)).trim()];
    final parts = (await _request(texts.join('\n$separator\n'))).split(_separatorBack);
    if (parts.length == texts.length) return [for (final part in parts) part.trim()];
    // The translation lost a separator: one by one then.
    return [for (final text in texts) (await _request(text)).trim()];
  }

  Future<String> _request(String text) async {
    final parameters = {'client': 'gtx', 'sl': sourceLang ?? 'auto', 'tl': targetLang, 'dt': 't'};
    Uri address([Map<String, String> more = const {}]) =>
        Uri.https('translate.googleapis.com', '/translate_a/single', {...parameters, ...more});

    // A form keeps the text of the recipe out of the address, where servers
    // on the way write it into their logs.
    http.Response? response;
    if (!_formRefused) {
      response = await _client.post(address(), body: {'q': text}).timeout(_timeout);
      _formRefused = const {400, 404, 405, 411, 413, 415}.contains(response.statusCode);
    }
    if (response == null || _formRefused) {
      response = await _client.get(address({'q': text})).timeout(_timeout);
    }
    if (response.statusCode != 200) {
      throw RecipeTranslationException('Translation service returned HTTP ${response.statusCode}');
    }
    final Object? answer;
    try {
      answer = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const RecipeTranslationException('Unexpected translation response');
    }
    if (answer is! List || answer.isEmpty || answer.first is! List) {
      throw const RecipeTranslationException('Unexpected translation response');
    }
    return [
      for (final part in answer.first as List)
        if (part is List && part.isNotEmpty && part.first is String) part.first as String,
    ].join();
  }

  static int encodedLength(String text) => Uri.encodeQueryComponent(text).length;

  static final _breaks = [RegExp(r'\n+'), RegExp(r'(?<=[.!?。！？])\s*'), RegExp(r'\s+')];

  /// [text] in pieces that fit a request, cut at a line end, else after a
  /// sentence, else between words. Each comes with the space that was after it.
  static List<(String, String)> split(String text) {
    if (encodedLength(text) <= maxEncodedBytes) return [(text, '')];
    final pieces = <(String, String)>[];
    var rest = text;
    while (rest.isNotEmpty) {
      final fits = _fitting(rest);
      if (fits == rest.length) {
        pieces.add((rest, ''));
        break;
      }
      final head = rest.substring(0, fits);
      var cut = fits, next = fits;
      for (final kind in _breaks) {
        // A cut far to the front would only make for many small requests.
        final last = kind.allMatches(head).where((m) => m.start > fits ~/ 3).lastOrNull;
        if (last == null) continue;
        cut = last.start;
        next = last.end;
        break;
      }
      pieces.add((rest.substring(0, cut), rest.substring(cut, next)));
      rest = rest.substring(next);
    }
    return pieces;
  }

  /// How many characters of [text], from its start, fit one request.
  static int _fitting(String text) {
    var size = 0, end = 0;
    for (final rune in text.runes) {
      final letter = String.fromCharCode(rune);
      size += encodedLength(letter);
      if (size > maxEncodedBytes) break;
      end += letter.length;
    }
    return end;
  }
}
