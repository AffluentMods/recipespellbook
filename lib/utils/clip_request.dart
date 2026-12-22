/// A recipe page sent over from the browser extension (the web clipper in
/// `web_clipper/`), which opens the app with
///
/// ```text
/// recipespellbook://clip?url=<page>[&title=<title>][&data=<recipe>][&z=1][&cb=1]
/// ```
///
/// * `url`: the page, http or https only. Required.
/// * `title`: what the page is called, shown while the recipe loads and used
///   when the recipe itself has no name.
/// * `data`: the schema.org Recipe JSON-LD the browser read off the page, as
///   base64url. The browser sends it only when the whole link stays short
///   enough for the system to pass it on.
/// * `z=1`: `data` was raw DEFLATE compressed before it was encoded.
/// * `cb=1`: the recipe was too long for a link and is on the clipboard, for
///   the user to paste (see [withClipboard]).
///
/// The link can come from any page in the browser, so everything in it is
/// checked and bounded: a link without a usable page address is no clip at
/// all, and data that cannot be read is dropped (the page is then fetched).
library;

import 'dart:convert';

import 'package:archive/archive.dart';

class ClipRequest {
  /// In-app route of the screen that imports a clip.
  static const path = '/clip';

  /// Longest page address accepted. Browsers on Windows will not hand on a
  /// longer link to an app anyway.
  static const maxUrlLength = 2048;

  /// Longest title kept. A longer one is cut.
  static const maxTitleLength = 200;

  /// Longest `data` accepted, in characters of base64url.
  static const maxDataLength = 16384;

  /// Most bytes of JSON the data may unpack to.
  static const maxJsonBytes = 256 * 1024;

  /// The page the recipe is on.
  final String url;

  /// What the page is called, when the browser said.
  final String? title;

  /// The `data` parameter as it came, when it could be read.
  final String? data;

  /// Whether [data] is compressed.
  final bool compressed;

  /// The JSON-LD the browser read off the page, when it sent some that reads
  /// as JSON.
  final String? jsonLd;

  /// Whether the browser put the recipe on the clipboard instead.
  final bool onClipboard;

  const ClipRequest._(this.url, this.title, this.data, this.compressed, this.jsonLd, {this.onClipboard = false});

  /// Reads the query parameters of a clip link (or of its in-app route).
  /// Null when there is no usable http(s) page address.
  static ClipRequest? fromParameters(Map<String, String> params) {
    final url = _pageUrl(params['url']);
    if (url == null) return null;
    final title = _title(params['title']);
    final compressed = params['z'] == '1';
    final data = params['data']?.trim();
    final json = data == null ? null : _decodeData(data, compressed: compressed);
    return json == null
        ? ClipRequest._(url, title, null, false, null, onClipboard: params['cb'] == '1')
        : ClipRequest._(url, title, data, compressed, json);
  }

  /// This clip with the recipe the browser copied, when [text] from the
  /// clipboard is that recipe and it is for this page. Null for anything else.
  ClipRequest? withClipboard(String? text) {
    if (text == null || text.length > maxJsonBytes || !text.contains('"recipeSpellbookClip"')) return null;
    try {
      final copied = jsonDecode(text);
      if (copied is! Map || copied['recipeSpellbookClip'] != 1 || copied['recipe'] is! Map) return null;
      final page = copied['url'];
      if (page is! String || _pageUrl(page) != url) return null;
      return ClipRequest._(url, title, null, false, jsonEncode(copied['recipe']));
    } on FormatException {
      return null;
    }
  }

  /// In-app route that imports this clip.
  String get route => Uri(path: path, queryParameters: {
        'url': url,
        if (title != null) 'title': title!,
        if (data != null) 'data': data!,
        if (data != null && compressed) 'z': '1',
        if (onClipboard) 'cb': '1',
      }).toString();

  @override
  bool operator ==(Object other) =>
      other is ClipRequest &&
      other.url == url &&
      other.title == title &&
      other.data == data &&
      other.compressed == compressed &&
      other.onClipboard == onClipboard;

  @override
  int get hashCode => Object.hash(url, title, data, compressed, onClipboard);

  @override
  String toString() => 'ClipRequest($url, title: $title, data: ${data?.length ?? 0} chars)';

  // ── Internals ────────────────────────────────────────────────────────

  static final _controlOrSpace = RegExp(r'[\s\x00-\x1F\x7F]');
  static final _base64Url = RegExp(r'^[A-Za-z0-9_-]+={0,2}$');

  static String? _pageUrl(String? raw) {
    if (raw == null) return null;
    final text = raw.trim();
    if (text.isEmpty || text.length > maxUrlLength) return null;
    // An address has no spaces or control characters in it; one that does is
    // something else dressed up as a link.
    if (_controlOrSpace.hasMatch(text)) return null;
    final uri = Uri.tryParse(text);
    if (uri == null) return null;
    final scheme = uri.scheme.toLowerCase();
    if (scheme != 'http' && scheme != 'https') return null;
    if (uri.host.isEmpty || uri.userInfo.isNotEmpty) return null;
    if (isLocalOrPrivateHost(uri.host)) return null;
    return uri.toString();
  }

  static String? _title(String? raw) {
    if (raw == null) return null;
    var text = raw.replaceAll(_controlOrSpace, ' ').replaceAll(RegExp(r' {2,}'), ' ').trim();
    if (text.isEmpty) return null;
    if (text.length > maxTitleLength) {
      text = text.substring(0, maxTitleLength).trimRight();
    }
    return text;
  }

  static String? _decodeData(String data, {required bool compressed}) {
    if (data.isEmpty || data.length > maxDataLength || !_base64Url.hasMatch(data)) {
      return null;
    }
    try {
      List<int> bytes = base64Url.decode(base64Url.normalize(data));
      if (compressed) {
        final output = _BoundedInflateOutput(maxJsonBytes);
        Inflate.stream(InputStream(bytes), output);
        bytes = output.getBytes();
      }
      if (bytes.isEmpty || bytes.length > maxJsonBytes) return null;
      final text = utf8.decode(bytes);
      final decoded = jsonDecode(text);
      if (decoded is! Map && decoded is! List) return null;
      return text;
    } catch (_) {
      // Not base64url, not DEFLATE, not UTF-8 or not JSON: the page itself
      // is read instead.
      return null;
    }
  }
}

/// Output stream that stops DEFLATE inflation as soon as it passes [_limit]
/// bytes, so a small crafted payload cannot expand into tens of megabytes.
class _BoundedInflateOutput extends OutputStream {
  _BoundedInflateOutput(this._limit) : super(size: _limit < 65536 ? _limit + 1 : 65536);

  final int _limit;

  @override
  void writeByte(int value) {
    if (length + 1 > _limit) throw const FormatException('Clip payload exceeds limit');
    super.writeByte(value);
  }

  @override
  void writeBytes(List<int> bytes, [int? len]) {
    final count = len ?? bytes.length;
    if (length + count > _limit) throw const FormatException('Clip payload exceeds limit');
    super.writeBytes(bytes, len);
  }
}

/// Whether [host] names this device or a private network: such an address
/// is never fetched for a link that came from outside the app.
bool isLocalOrPrivateHost(String host) {
  // Strip trailing DNS root dot(s) so "localhost." / "127.0.0.1." cannot bypass checks.
  var h = host.trim().toLowerCase();
  while (h.endsWith('.')) {
    h = h.substring(0, h.length - 1);
  }
  if (h.isEmpty) return true;
  if (h == 'localhost' || h.endsWith('.localhost')) return true;
  if (h.endsWith('.local') || h.endsWith('.internal') || h.endsWith('.lan')) return true;
  // IPv6 literals (the loopback among them) are not recipe sites.
  if (h.contains(':') || h.startsWith('[')) return true;
  final m = RegExp(r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$').firstMatch(h);
  if (m != null) {
    final a = int.parse(m.group(1)!);
    final b = int.parse(m.group(2)!);
    if (a == 0 || a == 127 || a == 10) return true; // this host, loopback, private
    if (a == 192 && b == 168) return true; // private
    if (a == 169 && b == 254) return true; // link-local
    if (a == 172 && b >= 16 && b <= 31) return true; // private
    if (a == 100 && b >= 64 && b <= 127) return true; // carrier-grade NAT
  }
  // Reject shorthand / octal / hex IPv4 forms (e.g. 127.1, 0177.0.0.1, 0x7f.1, 2130706433)
  // whose labels are all numeric/hex so OS resolvers cannot map them to loopback/LAN.
  final labels = h.split('.');
  if (labels.every((l) => RegExp(r'^(0x[0-9a-f]+|\d+)$').hasMatch(l))) {
    // Allow only already-checked standard non-private 4-octet decimal IPv4 without leading zeros.
    if (m == null || labels.any((l) => l.length > 1 && l.startsWith('0'))) return true;
  }
  // A host name without a dot is a machine on the local network.
  return !h.contains('.');
}
