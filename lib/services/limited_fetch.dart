import 'dart:async';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../utils/clip_request.dart' show isLocalOrPrivateHost;
import '../utils/host_lookup.dart' if (dart.library.io) '../utils/host_lookup_io.dart';

/// A GET that reads no more of the answer than [maxBytes].
///
/// `http.get` reads the whole body before anyone can look at it: a link to
/// a film or a disk image is downloaded in full before the import says it is
/// no recipe page. Here the headers come first. When [skipBody] turns the
/// Content-Type down, or the Content-Length is over [maxBytes], the body is
/// not read at all and the answer comes back with an empty one (its headers
/// still say what it was). Otherwise the body is read until it ends or goes
/// past [maxBytes]; then reading stops, and the answer holds the first
/// `maxBytes + 1` bytes, so the caller can tell that it was too large.
///
/// Redirects are followed manually (up to 5 hops) so every hop is re-checked
/// for http/https scheme and non-private host, preventing SSRF via 3xx.
///
/// [timeout] is for the answer to start and for each part of the body
/// after that. [client] is used when given; otherwise one is opened and
/// closed here (`http.runWithClient` still decides which).
Future<http.Response> getLimited(
  Uri url, {
  Map<String, String>? headers,
  required int maxBytes,
  Duration timeout = const Duration(seconds: 20),
  http.Client? client,
  bool Function(String contentType)? skipBody,
  bool allowPrivateHost = false,
}) async {
  final own = client == null ? http.Client() : null;
  final c = client ?? own!;
  try {
    var current = url;
    http.StreamedResponse? streamed;
    const maxHops = 5;
    for (var hop = 0; hop <= maxHops; hop++) {
      if ((current.scheme != 'http' && current.scheme != 'https') ||
          current.host.isEmpty ||
          (!allowPrivateHost && isLocalOrPrivateHost(current.host)) ||
          // The first address is the one the person gave. One a site sends the
          // app on to must not lead into the home network by a public name.
          (!allowPrivateHost && hop > 0 && await leadsToPrivateNetwork(c, current.host))) {
        throw http.ClientException('Blocked unsafe redirect or host', current);
      }
      final request = http.Request('GET', current)..followRedirects = false;
      if (headers != null) request.headers.addAll(headers);
      final resp = await c.send(request).timeout(timeout);
      if (resp.statusCode >= 300 && resp.statusCode < 400) {
        final loc = resp.headers['location'];
        unawaited(resp.stream.listen(null).cancel());
        if (loc == null || loc.isEmpty || hop == maxHops) {
          streamed = resp;
          break;
        }
        current = current.resolve(loc);
        continue;
      }
      streamed = resp;
      break;
    }
    final finalStreamed = streamed!;
    final declared = finalStreamed.contentLength;
    http.Response answer(List<int> bytes) => http.Response.bytes(
          bytes,
          finalStreamed.statusCode,
          // The length the answer stated, also when its body was not read.
          headers: {
            ...finalStreamed.headers,
            if (declared != null && !finalStreamed.headers.containsKey('content-length')) 'content-length': '$declared',
          },
          request: finalStreamed.request,
          reasonPhrase: finalStreamed.reasonPhrase,
          isRedirect: finalStreamed.isRedirect,
          persistentConnection: finalStreamed.persistentConnection,
        );

    final type = (finalStreamed.headers['content-type'] ?? '').toLowerCase();
    if ((skipBody?.call(type) ?? false) || (declared != null && declared > maxBytes)) {
      // Not read: cancelling the body closes the connection.
      unawaited(finalStreamed.stream.listen(null).cancel());
      return answer(const []);
    }

    final body = BytesBuilder(copy: false);
    await for (final chunk in finalStreamed.stream.timeout(timeout)) {
      if (body.length + chunk.length > maxBytes) {
        body.add(Uint8List.sublistView(Uint8List.fromList(chunk), 0, maxBytes + 1 - body.length));
        break; // leaving the loop cancels the rest of the body
      }
      body.add(chunk);
    }
    return answer(body.takeBytes());
  } finally {
    own?.close();
  }
}

/// Whether the public name [host] resolves to an address on this device or in
/// a private network. Only looked up for a [client] that really goes online.
Future<bool> leadsToPrivateNetwork(http.Client client, String host) async =>
    usesRealNetwork(client) && await resolvesToPrivateAddress(host);

/// Whether [response] is larger than [maxBytes] by what [getLimited] read
/// of it or by the length its headers state.
bool isOverLimit(http.Response response, int maxBytes) {
  if (response.bodyBytes.length > maxBytes) return true;
  final declared = int.tryParse(response.headers['content-length'] ?? '');
  return declared != null && declared > maxBytes;
}
