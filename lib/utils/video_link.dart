/// The video link of a recipe, as typed: "youtu.be/abc" is one too.
library;

final _scheme = RegExp(r'^[a-z][a-z0-9+.-]*:', caseSensitive: false);

/// The web address [text] holds, or null when it is none. Only http and
/// https: a link can come from a shared recipe, so it must never start
/// anything else on the device.
Uri? videoLinkOf(String? text) {
  var s = text?.trim() ?? '';
  if (s.isEmpty || RegExp(r'\s').hasMatch(s)) return null;
  if (!_scheme.hasMatch(s) || RegExp(r'^[^/:]+:\d+(?:/|$)').hasMatch(s)) s = 'https://$s';
  final uri = Uri.tryParse(s);
  if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) return null;
  if (!RegExp(r'^[^.\s]+(?:\.[^.\s]+)+$').hasMatch(uri.host)) return null;
  return uri;
}

/// The site to name on the button: "youtube.com".
String videoSiteOf(Uri uri) {
  final host = uri.host.toLowerCase();
  return host.startsWith('www.') ? host.substring(4) : host;
}
