import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'pdf_recipe_text.dart' show joinPdfPages;
import 'recipe_file_importers/import_support.dart' show BoundedUnzip;

/// The text a PDF carries itself, read straight from the file: what a
/// browser's "Save as PDF", a word processor or a recipe site's print page
/// wrote, not a picture of it. Far more exact than reading page renders
/// with text recognition, works offline and on every platform. Scans have
/// no text of their own; [usable] is false for them and the pictures are
/// read instead.
///
/// Pure Dart, so it can run in an isolate: [read] takes the file's bytes.
/// It reads what recipe PDFs use (FlateDecode streams, object streams,
/// Type0/TrueType/Type1/Type3 fonts with ToUnicode maps or a standard
/// encoding, form XObjects) and leaves out what it does not understand
/// rather than guessing.
typedef PdfTextBox = (double left, double top, double right, double bottom);

class PdfTextLayer {
  /// Each page's text, lines joined with '\n'.
  final List<String> pages;

  /// Where the text stands on each page: left, top, right and bottom of its
  /// pieces, as parts of the page's width and height, from the top left.
  final List<List<PdfTextBox>> boxes;

  const PdfTextLayer(this.pages, [this.boxes = const []]);

  /// All pages, a page break between them (see [joinPdfPages]).
  String get text => joinPdfPages(pages);

  /// Whether there is enough real text to read instead of page pictures:
  /// some words, mostly letters, little that could not be decoded.
  bool get usable {
    final t = text;
    var letters = 0, visible = 0, unknown = 0;
    for (final rune in t.runes) {
      if (rune == 0xFFFD || (rune >= 0xE000 && rune <= 0xF8FF)) unknown++;
      if (rune <= 32) continue;
      visible++;
      if (_isLetter(rune)) letters++;
    }
    return letters >= 80 && letters >= visible * 0.5 && unknown <= visible * 0.02;
  }

  static bool _isLetter(int rune) {
    final c = String.fromCharCode(rune);
    return c.toLowerCase() != c.toUpperCase() || (rune >= 0x3040 && rune <= 0x9FFF) || (rune >= 0xAC00 && rune <= 0xD7AF);
  }

  /// Reads [bytes]; an empty layer when the file cannot be read.
  static PdfTextLayer read(Uint8List bytes) {
    try {
      return _Reader(bytes).read();
    } catch (_) {
      return const PdfTextLayer([]);
    }
  }
}

// ── PDF objects ──────────────────────────────────────────────────────────

class _Ref {
  final int num;
  const _Ref(this.num);
}

class _Name {
  final String value;
  const _Name(this.value);
  @override
  bool operator ==(Object other) => other is _Name && other.value == value;
  @override
  int get hashCode => value.hashCode;
}

/// A content-stream operator, or a keyword such as `true`.
class _Op {
  final String value;
  const _Op(this.value);
}

/// Bytes of a literal or hex string.
class _Str {
  final List<int> bytes;
  const _Str(this.bytes);
}

class _Obj {
  final Object? value;
  final Uint8List? stream;
  const _Obj(this.value, [this.stream]);
}

/// Tokens and values of PDF syntax, over bytes.
class _Lexer {
  final Uint8List b;
  int i;
  _Lexer(this.b, [this.i = 0]);

  static bool _space(int c) => c == 0 || c == 9 || c == 10 || c == 12 || c == 13 || c == 32;
  static bool _delim(int c) => c == 40 || c == 41 || c == 60 || c == 62 || c == 91 || c == 93 || c == 123 || c == 125 || c == 47 || c == 37;

  bool get atEnd {
    _skip();
    return i >= b.length;
  }

  void _skip() {
    while (i < b.length) {
      final c = b[i];
      if (_space(c)) {
        i++;
      } else if (c == 37) {
        while (i < b.length && b[i] != 10 && b[i] != 13) {
          i++;
        }
      } else {
        break;
      }
    }
  }

  /// The next value (number, name, string, array, dictionary, reference)
  /// or operator; null at the end.
  Object? next() {
    _skip();
    if (i >= b.length) return null;
    final c = b[i];
    if (c == 47) return _Name(_name());
    if (c == 40) return _Str(_literal());
    if (c == 60) {
      if (i + 1 < b.length && b[i + 1] == 60) {
        i += 2;
        return _dict();
      }
      return _Str(_hex());
    }
    if (c == 91) {
      i++;
      final list = <Object?>[];
      while (true) {
        _skip();
        if (i >= b.length) break;
        if (b[i] == 93) {
          i++;
          break;
        }
        list.add(_valueOrRef());
      }
      return list;
    }
    if (c == 93 || c == 62 || c == 41 || c == 123 || c == 125) {
      i++;
      return const _Op('');
    }
    final start = i;
    while (i < b.length && !_space(b[i]) && !_delim(b[i])) {
      i++;
    }
    final word = latin1.decode(b.sublist(start, i));
    final n = num.tryParse(word);
    if (n != null) return n;
    if (word == 'true') return true;
    if (word == 'false') return false;
    if (word == 'null') return null;
    return _Op(word);
  }

  /// A value, reading `n g R` as a reference.
  Object? _valueOrRef() {
    final v = next();
    if (v is int) {
      final save = i;
      final g = next();
      if (g is int) {
        final r = next();
        if (r is _Op && r.value == 'R') return _Ref(v);
      }
      i = save;
    }
    return v;
  }

  Map<String, Object?> _dict() {
    final map = <String, Object?>{};
    while (true) {
      _skip();
      if (i >= b.length) break;
      if (b[i] == 62 && i + 1 < b.length && b[i + 1] == 62) {
        i += 2;
        break;
      }
      final key = next();
      if (key is! _Name) {
        if (key == null) break;
        continue;
      }
      map[key.value] = _valueOrRef();
    }
    return map;
  }

  String _name() {
    i++;
    final out = <int>[];
    while (i < b.length && !_space(b[i]) && !_delim(b[i])) {
      if (b[i] == 35 && i + 2 < b.length) {
        final h = int.tryParse(latin1.decode(b.sublist(i + 1, i + 3)), radix: 16);
        if (h != null) {
          out.add(h);
          i += 3;
          continue;
        }
      }
      out.add(b[i++]);
    }
    return latin1.decode(out);
  }

  List<int> _literal() {
    i++;
    final out = <int>[];
    var depth = 1;
    while (i < b.length) {
      final c = b[i++];
      if (c == 92 && i < b.length) {
        final e = b[i++];
        switch (e) {
          case 110:
            out.add(10);
          case 114:
            out.add(13);
          case 116:
            out.add(9);
          case 98:
            out.add(8);
          case 102:
            out.add(12);
          case 13:
            if (i < b.length && b[i] == 10) i++;
          case 10:
            break;
          default:
            if (e >= 48 && e <= 55) {
              var v = e - 48;
              for (var k = 0; k < 2 && i < b.length && b[i] >= 48 && b[i] <= 55; k++) {
                v = v * 8 + b[i++] - 48;
              }
              out.add(v & 0xFF);
            } else {
              out.add(e);
            }
        }
      } else if (c == 40) {
        depth++;
        out.add(c);
      } else if (c == 41) {
        if (--depth == 0) break;
        out.add(c);
      } else {
        out.add(c);
      }
    }
    return out;
  }

  List<int> _hex() {
    i++;
    final digits = StringBuffer();
    while (i < b.length && b[i] != 62) {
      final c = b[i++];
      if (!_space(c)) digits.writeCharCode(c);
    }
    i++;
    var h = digits.toString();
    if (h.length.isOdd) h += '0';
    return [for (var k = 0; k + 1 < h.length; k += 2) int.tryParse(h.substring(k, k + 2), radix: 16) ?? 0];
  }
}

// ── Fonts ────────────────────────────────────────────────────────────────

class _Font {
  /// Code to text, from ToUnicode or the encoding.
  final Map<int, String> map;

  /// Bytes per character code: 2 for composite (Type0) fonts.
  final int codeBytes;

  /// Code to advance width in text space units per 1 of font size.
  final Map<int, double> widths;
  final double defaultWidth;

  _Font(this.map, this.codeBytes, this.widths, this.defaultWidth);

  static final fallback = _Font({}, 1, {}, 0.5);

  Iterable<int> codes(List<int> bytes) sync* {
    if (codeBytes == 2) {
      for (var k = 0; k + 1 < bytes.length; k += 2) {
        yield bytes[k] << 8 | bytes[k + 1];
      }
    } else {
      yield* bytes;
    }
  }

  String textOf(int code) => map[code] ?? (codeBytes == 1 ? _winAnsi(code) : '');

  double widthOf(int code) => widths[code] ?? defaultWidth;
}

String _winAnsi(int code) {
  if (code < 32) return '';
  if (code < 128 || code >= 160) return String.fromCharCode(code);
  const high = {
    0x80: '€', 0x82: '‚', 0x83: 'ƒ', 0x84: '„', 0x85: '…', 0x86: '†', 0x87: '‡', 0x88: 'ˆ', 0x89: '‰',
    0x8A: 'Š', 0x8B: '‹', 0x8C: 'Œ', 0x8E: 'Ž', 0x91: '‘', 0x92: '’', 0x93: '“', 0x94: '”', 0x95: '•',
    0x96: '–', 0x97: '—', 0x98: '˜', 0x99: '™', 0x9A: 'š', 0x9B: '›', 0x9C: 'œ', 0x9E: 'ž', 0x9F: 'Ÿ',
  };
  return high[code] ?? '';
}

/// Glyph names a /Differences array commonly uses.
String? _glyphName(String name) {
  if (name.length == 1) return name;
  final uni = RegExp(r'^uni([0-9A-Fa-f]{4})').firstMatch(name);
  if (uni != null) return String.fromCharCode(int.parse(uni.group(1)!, radix: 16));
  const names = {
    'space': ' ', 'exclam': '!', 'quotedbl': '"', 'numbersign': '#', 'dollar': r'$', 'percent': '%',
    'ampersand': '&', 'quotesingle': "'", 'parenleft': '(', 'parenright': ')', 'asterisk': '*', 'plus': '+',
    'comma': ',', 'hyphen': '-', 'period': '.', 'slash': '/', 'zero': '0', 'one': '1', 'two': '2',
    'three': '3', 'four': '4', 'five': '5', 'six': '6', 'seven': '7', 'eight': '8', 'nine': '9',
    'colon': ':', 'semicolon': ';', 'less': '<', 'equal': '=', 'greater': '>', 'question': '?', 'at': '@',
    'bracketleft': '[', 'backslash': r'\', 'bracketright': ']', 'underscore': '_', 'quoteleft': '‘',
    'quoteright': '’', 'quotedblleft': '“', 'quotedblright': '”', 'endash': '–', 'emdash': '—',
    'bullet': '•', 'ellipsis': '…', 'degree': '°', 'fraction': '⁄', 'onehalf': '½', 'onequarter': '¼',
    'threequarters': '¾', 'fi': 'fi', 'fl': 'fl', 'ff': 'ff', 'ffi': 'ffi', 'ffl': 'ffl', 'nbspace': ' ',
    'eacute': 'é', 'egrave': 'è', 'agrave': 'à', 'ccedilla': 'ç', 'udieresis': 'ü', 'odieresis': 'ö',
    'adieresis': 'ä', 'germandbls': 'ß', 'ntilde': 'ñ', 'copyright': '©', 'registered': '®', 'trademark': '™',
  };
  return names[name];
}

// ── The reader ───────────────────────────────────────────────────────────

class _Run {
  final double x, y, endX, size;
  final String text;
  _Run(this.x, this.y, this.endX, this.size, this.text);
}

typedef _Matrix = List<double>;

_Matrix _mul(_Matrix a, _Matrix b) => [
      a[0] * b[0] + a[1] * b[2],
      a[0] * b[1] + a[1] * b[3],
      a[2] * b[0] + a[3] * b[2],
      a[2] * b[1] + a[3] * b[3],
      a[4] * b[0] + a[5] * b[2] + b[4],
      a[4] * b[1] + a[5] * b[3] + b[5],
    ];

const _identity = <double>[1, 0, 0, 1, 0, 0];

class _Reader {
  final Uint8List bytes;
  final objects = <int, _Obj>{};
  final _fontCache = <Object, _Font>{};

  _Reader(this.bytes);

  /// The most one stream may unpack to, and all of them together. The text
  /// of a cookbook of a thousand pages stays far below; a small file made
  /// to unpack to gigabytes does not.
  static const _maxStreamBytes = 32 * 1024 * 1024;
  int _roomLeft = 160 * 1024 * 1024;

  /// How many characters the tables of all fonts together may name. A range
  /// takes a few bytes to write and can name 65,536.
  int _codesLeft = 4 * 1024 * 1024;

  PdfTextLayer read() {
    _scanObjects();
    final catalog = objects.values.map((o) => o.value).whereType<Map<String, Object?>>().where((d) => d['Type'] == const _Name('Catalog')).lastOrNull;
    final pages = <Map<String, Object?>>[];
    if (catalog != null) _collectPages(_resolve(catalog['Pages']), null, pages, 0);
    if (pages.isEmpty) {
      for (final o in objects.values) {
        final d = o.value;
        if (d is Map<String, Object?> && d['Type'] == const _Name('Page')) pages.add(d);
      }
    }
    final texts = <String>[];
    final boxes = <List<PdfTextBox>>[];
    for (final page in pages) {
      final runs = _pageRuns(page);
      texts.add(_lines(runs));
      boxes.add(_boxes(runs, page));
    }
    return PdfTextLayer(texts, boxes);
  }

  // Objects: every "n g obj" in the file (later ones win, as incremental
  // updates do), then the objects packed in object streams.
  void _scanObjects() {
    final text = latin1.decode(bytes);
    final header = RegExp(r'(\d+)\s+\d+\s+obj\b');
    for (final m in header.allMatches(text)) {
      final objNum = int.parse(m.group(1)!);
      final lexer = _Lexer(bytes, m.end);
      final value = lexer._valueOrRef();
      Uint8List? stream;
      if (value is Map<String, Object?>) {
        final after = _Lexer(bytes, lexer.i);
        after._skip();
        if (_startsWith(after.i, 'stream')) {
          var start = after.i + 6;
          if (start < bytes.length && bytes[start] == 13) start++;
          if (start < bytes.length && bytes[start] == 10) start++;
          final length = value['Length'];
          var end = length is int && start + length <= bytes.length ? start + length : -1;
          if (end < 0) {
            final found = text.indexOf('endstream', start);
            end = found < 0 ? bytes.length : found;
          }
          stream = Uint8List.sublistView(bytes, start, end);
        }
      }
      objects[objNum] = _Obj(value, stream);
    }
    // Indirect /Length: read again with the length object now known.
    for (final entry in objects.entries.toList()) {
      final d = entry.value.value;
      if (d is Map<String, Object?> && d['Length'] is _Ref && entry.value.stream != null) {
        final length = _resolve(d['Length']);
        final start = entry.value.stream!.offsetInBytes;
        if (length is int && start + length <= bytes.length) {
          objects[entry.key] = _Obj(d, Uint8List.sublistView(bytes, start, start + length));
        }
      }
    }
    for (final entry in objects.entries.toList()) {
      final d = entry.value.value;
      if (d is! Map<String, Object?> || d['Type'] != const _Name('ObjStm')) continue;
      final data = _decode(entry.value);
      final count = d['N'], first = d['First'];
      if (data == null || count is! int || first is! int) continue;
      final head = _Lexer(data);
      final offsets = <(int, int)>[];
      for (var k = 0; k < count; k++) {
        final n = head.next(), off = head.next();
        if (n is int && off is int) offsets.add((n, off));
      }
      for (final (n, off) in offsets) {
        if (objects.containsKey(n) && objects[n]!.value != null) continue;
        if (first + off >= data.length) continue;
        objects[n] = _Obj(_Lexer(data, first + off)._valueOrRef());
      }
    }
  }

  bool _startsWith(int at, String word) {
    if (at + word.length > bytes.length) return false;
    for (var k = 0; k < word.length; k++) {
      if (bytes[at + k] != word.codeUnitAt(k)) return false;
    }
    return true;
  }

  Object? _resolve(Object? v, [int depth = 0]) {
    while (v is _Ref && depth++ < 32) {
      v = objects[v.num]?.value;
    }
    return v;
  }

  _Obj? _objOf(Object? v) => v is _Ref ? objects[v.num] : null;

  /// A stream's data, decompressed; null for filters it does not read.
  Uint8List? _decode(_Obj? obj) {
    if (obj?.stream == null) return null;
    final d = obj!.value as Map<String, Object?>;
    final filter = _resolve(d['Filter']);
    final filters = filter is List ? filter.map(_resolve).toList() : [if (filter != null) filter];
    var data = obj.stream!;
    for (final f in filters) {
      if (f == const _Name('FlateDecode') || f == const _Name('Fl')) {
        try {
          // Behind the two bytes a zlib stream opens with.
          final room = math.min(_maxStreamBytes, _roomLeft);
          data = BoundedUnzip.inflate(Uint8List.sublistView(data, math.min(2, data.length)), room);
        } catch (_) {
          return null;
        }
        // A form is unpacked again wherever it is used, and counts each time.
        _roomLeft -= data.length;
      } else if (f == const _Name('ASCIIHexDecode') || f == const _Name('AHx')) {
        data = Uint8List.fromList(_Lexer(Uint8List.fromList([60, ...data, 62]))._hex());
      } else {
        return null;
      }
    }
    return data;
  }

  /// What a page takes from the nodes above it.
  static const _inherited = ['Resources', 'MediaBox', 'CropBox', 'Rotate'];

  void _collectPages(Object? node, Map<String, Object?>? above, List<Map<String, Object?>> out, int depth) {
    if (node is! Map<String, Object?> || depth > 64) return;
    final passedOn = {for (final key in _inherited) key: node[key] ?? above?[key]};
    final kids = _resolve(node['Kids']);
    if (kids is List) {
      for (final kid in kids) {
        _collectPages(_resolve(kid), passedOn, out, depth + 1);
      }
    } else {
      out.add({...node, ...passedOn});
    }
  }

  List<_Run> _pageRuns(Map<String, Object?> page) {
    final contents = _resolve(page['Contents']);
    final parts = contents is List ? contents : [page['Contents']];
    final data = BytesBuilder(copy: false);
    for (final part in parts) {
      final decoded = _decode(_objOf(part));
      if (decoded != null) {
        data.add(decoded);
        data.addByte(10);
      }
    }
    final runs = <_Run>[];
    _run(data.takeBytes(), _resolve(page['Resources']), _identity, runs, 0);
    return runs;
  }

  /// Where [runs] stand on [page], the way the page is shown.
  List<PdfTextBox> _boxes(List<_Run> runs, Map<String, Object?> page) {
    List<double>? box(String key) {
      final list = _resolve(page[key]);
      if (list is! List || list.length != 4) return null;
      final values = [for (final v in list.map(_resolve)) if (v is num) v.toDouble()];
      if (values.length != 4) return null;
      final [a, b, c, d] = values;
      if (a == c || b == d) return null;
      return [math.min(a, c), math.min(b, d), math.max(a, c), math.max(b, d)];
    }

    final [x0, y0, x1, y1] = box('CropBox') ?? box('MediaBox') ?? const [0.0, 0.0, 612.0, 792.0];
    final rotate = _resolve(page['Rotate']);
    final quarters = rotate is num ? (rotate ~/ 90) % 4 : 0;
    // A quarter turn clockwise puts the left edge at the top.
    PdfTextBox turned(PdfTextBox box) => (1 - box.$4, box.$1, 1 - box.$2, box.$3);

    return [
      for (final run in runs)
        if (run.text.trim().isNotEmpty)
          () {
            PdfTextBox box = (
              (math.min(run.x, run.endX) - x0) / (x1 - x0),
              1 - (run.y + run.size * 0.85 - y0) / (y1 - y0),
              (math.max(run.x, run.endX) - x0) / (x1 - x0),
              1 - (run.y - run.size * 0.25 - y0) / (y1 - y0),
            );
            for (var k = 0; k < quarters; k++) {
              box = turned(box);
            }
            return box;
          }(),
    ];
  }

  Map<String, Object?> _dictIn(Object? resources, String key) {
    final r = _resolve(resources);
    final d = r is Map<String, Object?> ? _resolve(r[key]) : null;
    return d is Map<String, Object?> ? d : const {};
  }

  /// Interprets a content stream, adding the text it shows to [runs].
  void _run(Uint8List content, Object? resources, _Matrix ctmStart, List<_Run> runs, int depth) {
    final lexer = _Lexer(content);
    final operands = <Object?>[];
    var ctm = ctmStart;
    final stack = <_Matrix>[];
    var tm = _identity, tlm = _identity;
    var font = _Font.fallback;
    double size = 12, charSpace = 0, wordSpace = 0, scale = 1, leading = 0;

    double arg(int k) {
      final v = k < operands.length ? operands[k] : null;
      return v is num ? v.toDouble() : 0;
    }

    void nextLine(double tx, double ty) {
      tlm = _mul([1, 0, 0, 1, tx, ty], tlm);
      tm = tlm;
    }

    void show(List<int> stringBytes, {List<Object?>? array}) {
      final items = array ?? [_Str(stringBytes)];
      final start = _mul(tm, ctm);
      final buffer = StringBuffer();
      for (final item in items) {
        if (item is num) {
          final shift = -item / 1000 * size * scale;
          // A large negative kerning is a space between words.
          if (item < -200 && buffer.isNotEmpty) buffer.write(' ');
          tm = _mul([1, 0, 0, 1, shift, 0], tm);
          continue;
        }
        if (item is! _Str) continue;
        for (final code in font.codes(item.bytes)) {
          buffer.write(font.textOf(code));
          final spacing = font.codeBytes == 1 && code == 32 ? wordSpace : 0;
          final advance = (font.widthOf(code) * size + charSpace + spacing) * scale;
          tm = _mul([1, 0, 0, 1, advance, 0], tm);
        }
      }
      final end = _mul(tm, ctm);
      final height = math.sqrt(start[2] * start[2] + start[3] * start[3]) * size;
      if (buffer.isNotEmpty) runs.add(_Run(start[4], start[5], end[4], height.abs(), buffer.toString()));
    }

    while (!lexer.atEnd) {
      final token = lexer._valueOrRef();
      if (token is! _Op) {
        operands.add(token);
        continue;
      }
      switch (token.value) {
        case 'q':
          stack.add(ctm);
        case 'Q':
          if (stack.isNotEmpty) ctm = stack.removeLast();
        case 'cm':
          if (operands.length >= 6) ctm = _mul([for (var k = 0; k < 6; k++) arg(k)], ctm);
        case 'BT':
          tm = _identity;
          tlm = _identity;
        case 'Tf':
          if (operands.length >= 2) {
            final name = operands[0];
            size = arg(1);
            if (name is _Name) font = _fontFor(_dictIn(resources, 'Font')[name.value]);
          }
        case 'Tc':
          charSpace = arg(0);
        case 'Tw':
          wordSpace = arg(0);
        case 'Tz':
          scale = arg(0) / 100;
        case 'TL':
          leading = arg(0);
        case 'Td':
          nextLine(arg(0), arg(1));
        case 'TD':
          leading = -arg(1);
          nextLine(arg(0), arg(1));
        case 'Tm':
          if (operands.length >= 6) {
            tlm = [for (var k = 0; k < 6; k++) arg(k)];
            tm = tlm;
          }
        case 'T*':
          nextLine(0, -leading);
        case 'Tj':
          final s = operands.lastOrNull;
          if (s is _Str) show(s.bytes);
        case "'":
          nextLine(0, -leading);
          final s = operands.lastOrNull;
          if (s is _Str) show(s.bytes);
        case '"':
          if (operands.length >= 3) {
            wordSpace = arg(0);
            charSpace = arg(1);
          }
          nextLine(0, -leading);
          final s = operands.lastOrNull;
          if (s is _Str) show(s.bytes);
        case 'TJ':
          final a = operands.lastOrNull;
          if (a is List) show(const [], array: a);
        case 'Do':
          final name = operands.lastOrNull;
          if (name is _Name && depth < 4) {
            final ref = _dictIn(resources, 'XObject')[name.value];
            final xobj = _objOf(ref);
            final d = xobj?.value;
            if (d is Map<String, Object?> && d['Subtype'] == const _Name('Form')) {
              final data = _decode(xobj);
              final m = _resolve(d['Matrix']);
              final matrix = m is List && m.length == 6 ? [for (final v in m) (v is num ? v.toDouble() : 0.0)] : _identity;
              if (data != null) _run(data, d['Resources'] ?? resources, _mul(matrix, ctm), runs, depth + 1);
            }
          }
        case 'BI':
          // An inline image: skip its data up to EI.
          while (lexer.i + 1 < content.length) {
            if (content[lexer.i] == 69 && content[lexer.i + 1] == 73 && (lexer.i == 0 || _Lexer._space(content[lexer.i - 1])) &&
                (lexer.i + 2 >= content.length || _Lexer._space(content[lexer.i + 2]))) {
              lexer.i += 2;
              break;
            }
            lexer.i++;
          }
      }
      operands.clear();
    }
  }

  _Font _fontFor(Object? ref) {
    final key = ref is _Ref ? ref.num : ref;
    if (key == null) return _Font.fallback;
    return _fontCache[key] ??= _buildFont(_resolve(ref));
  }

  _Font _buildFont(Object? value) {
    if (value is! Map<String, Object?>) return _Font.fallback;
    final subtype = _resolve(value['Subtype']);
    final composite = subtype == const _Name('Type0');
    final map = <int, String>{};
    var codeBytes = composite ? 2 : 1;

    // The encoding first, so ToUnicode can correct it.
    if (!composite) {
      final enc = _resolve(value['Encoding']);
      if (enc is Map<String, Object?>) {
        final diffs = _resolve(enc['Differences']);
        if (diffs is List) {
          var code = 0;
          for (final item in diffs) {
            final v = _resolve(item);
            if (v is int) {
              code = v;
            } else if (v is _Name) {
              final t = _glyphName(v.value);
              if (t != null) map[code] = t;
              code++;
            }
          }
        }
      }
    }
    final toUnicode = _decode(_objOf(value['ToUnicode']));
    if (toUnicode != null) {
      final cmap = _parseCMap(toUnicode);
      map.addAll(cmap.$1);
      if (cmap.$2 != null) codeBytes = cmap.$2!;
    }

    final widths = <int, double>{};
    var defaultWidth = composite ? 1.0 : 0.5;
    if (composite) {
      final descendants = _resolve(value['DescendantFonts']);
      final cid = descendants is List && descendants.isNotEmpty ? _resolve(descendants.first) : null;
      if (cid is Map<String, Object?>) {
        final dw = _resolve(cid['DW']);
        defaultWidth = (dw is num ? dw.toDouble() : 1000) / 1000;
        final w = _resolve(cid['W']);
        if (w is List) {
          var k = 0;
          while (k < w.length) {
            final first = _resolve(w[k]);
            final second = k + 1 < w.length ? _resolve(w[k + 1]) : null;
            if (first is int && second is List) {
              for (var j = 0; j < second.length; j++) {
                final v = _resolve(second[j]);
                if (v is num) widths[first + j] = v / 1000;
              }
              k += 2;
            } else if (first is int && second is int && k + 2 < w.length) {
              final v = _resolve(w[k + 2]);
              if (v is num) {
                for (var c = first; c <= second && c - first < 65536 && _codesLeft-- > 0; c++) {
                  widths[c] = v / 1000;
                }
              }
              k += 3;
            } else {
              k++;
            }
          }
        }
      }
    } else {
      final firstChar = _resolve(value['FirstChar']);
      final list = _resolve(value['Widths']);
      // Type3 widths are in glyph space; the font matrix scales them.
      var unit = 1 / 1000;
      if (subtype == const _Name('Type3')) {
        final fm = _resolve(value['FontMatrix']);
        final a = fm is List && fm.isNotEmpty ? _resolve(fm.first) : null;
        unit = a is num ? a.toDouble() : 1 / 1000;
      }
      if (firstChar is int && list is List) {
        for (var j = 0; j < list.length; j++) {
          final v = _resolve(list[j]);
          if (v is num) widths[firstChar + j] = v * unit;
        }
        final values = widths.values.where((w) => w > 0).toList();
        if (values.isNotEmpty) defaultWidth = values.reduce((a, b) => a + b) / values.length;
      }
    }
    return _Font(map, codeBytes, widths, defaultWidth);
  }

  /// A ToUnicode map: code to text, and the code length its codespace
  /// gives (null when it has none).
  (Map<int, String>, int?) _parseCMap(Uint8List data) {
    final map = <int, String>{};
    int? codeBytes;
    final lexer = _Lexer(data);
    final items = <Object?>[];
    String utf16(List<int> b) {
      final units = [for (var k = 0; k + 1 < b.length; k += 2) b[k] << 8 | b[k + 1]];
      return units.isEmpty && b.length == 1 ? String.fromCharCode(b.first) : String.fromCharCodes(units);
    }

    int code(List<int> b) => b.fold(0, (v, x) => v << 8 | x);
    String mode = '';
    while (!lexer.atEnd) {
      final t = lexer.next();
      if (t is _Op) {
        switch (t.value) {
          case 'begincodespacerange' || 'beginbfchar' || 'beginbfrange':
            mode = t.value;
            items.clear();
          case 'endcodespacerange':
            final first = items.whereType<_Str>().firstOrNull;
            if (first != null) codeBytes = first.bytes.length;
            mode = '';
          case 'endbfchar':
            for (var k = 0; k + 1 < items.length; k += 2) {
              final a = items[k], b = items[k + 1];
              if (a is _Str && b is _Str) map[code(a.bytes)] = utf16(b.bytes);
            }
            mode = '';
          case 'endbfrange':
            for (var k = 0; k + 2 < items.length; k += 3) {
              final lo = items[k], hi = items[k + 1], dst = items[k + 2];
              if (lo is! _Str || hi is! _Str) continue;
              final start = code(lo.bytes), end = code(hi.bytes);
              if (end - start > 65535) continue;
              if (dst is _Str) {
                final base = utf16(dst.bytes);
                if (base.isEmpty) continue;
                final head = base.substring(0, base.length - 1);
                final last = base.codeUnitAt(base.length - 1);
                for (var c = start; c <= end && _codesLeft-- > 0; c++) {
                  map[c] = head + String.fromCharCode(last + c - start);
                }
              } else if (dst is List) {
                for (var c = start; c <= end && c - start < dst.length; c++) {
                  final v = dst[c - start];
                  if (v is _Str) map[c] = utf16(v.bytes);
                }
              }
            }
            mode = '';
        }
      } else if (mode.isNotEmpty) {
        items.add(t);
      }
    }
    return (map, codeBytes);
  }

  /// Runs into lines: a new line where the baseline moves, a space where
  /// the next run starts clearly after the last one ended.
  ///
  /// Most PDFs draw text in reading order (and a two-column page column by
  /// column), so that order is kept. Some draw by style instead: Chrome on
  /// Android puts every heading first, then the body, then the list
  /// numbers. When the drawing keeps jumping back up the page, the runs are
  /// put in page order: top to bottom, left to right on a line.
  String _lines(List<_Run> drawn) {
    // A jump back up the page that lands in the left part of the text is
    // text drawn out of order; one that lands far to the right is the next
    // column of a two-column page, which drawing order already gets right.
    var minX = double.infinity, maxX = -double.infinity;
    for (final r in drawn) {
      minX = math.min(minX, r.x);
      maxX = math.max(maxX, r.x);
    }
    var outOfOrder = false;
    for (var k = 1; k < drawn.length && !outOfOrder; k++) {
      final a = drawn[k - 1], b = drawn[k];
      final up = b.y > a.y + math.max(a.size, 1) * 1.5;
      outOfOrder = up && b.x - minX < (maxX - minX) * 0.3;
    }
    final runs = outOfOrder ? _inPageOrder(drawn) : drawn;
    final lines = <String>[];
    final line = StringBuffer();
    _Run? last;
    for (final run in runs) {
      if (last != null) {
        final size = math.max(last.size, run.size).clamp(1.0, 200.0);
        final newLine = (run.y - last.y).abs() > size * 0.5 || run.x < last.endX - size * 3;
        if (newLine) {
          lines.add(line.toString());
          line.clear();
        } else if (run.x - last.endX > size * 0.15 && !line.toString().endsWith(' ') && !run.text.startsWith(' ')) {
          line.write(' ');
        }
      }
      line.write(run.text);
      last = run;
    }
    lines.add(line.toString());
    return [
      for (final l in lines)
        if (_clean(l).isNotEmpty) _clean(l),
    ].join('\n');
  }

  /// [runs] top to bottom, a line's runs left to right. Runs whose
  /// baselines are within half a line of each other share a line.
  static List<_Run> _inPageOrder(List<_Run> runs) {
    final byY = [...runs]..sort((a, b) => b.y.compareTo(a.y));
    final lines = <List<_Run>>[];
    for (final run in byY) {
      final line = lines.lastOrNull;
      if (line != null && (line.first.y - run.y).abs() <= math.max(line.first.size, run.size) * 0.5) {
        line.add(run);
      } else {
        lines.add([run]);
      }
    }
    return [
      for (final line in lines)
        ...(line..sort((a, b) => a.x.compareTo(b.x))).map((r) => _Run(r.x, line.first.y, r.endX, r.size, r.text)),
    ];
  }

  static String _clean(String s) => s
      .replaceAll('ﬀ', 'ff')
      .replaceAll('ﬁ', 'fi')
      .replaceAll('ﬂ', 'fl')
      .replaceAll('ﬃ', 'ffi')
      .replaceAll('ﬄ', 'ffl')
      .replaceAll('­', '')
      .replaceAll(RegExp(r'[ \t]'), ' ')
      .replaceAll(RegExp(r'[\u0000-\u001F]'), '')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .trim();
}
