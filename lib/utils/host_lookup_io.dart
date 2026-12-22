import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Whether [client] sends its requests over the network of this device.
bool usesRealNetwork(http.Client client) => client is IOClient;

/// Whether [host] resolves to an address of this device or of a private
/// network. A public name can point at one, which a check of the name alone
/// does not show. A name that cannot be looked up is left to the request to
/// fail on.
Future<bool> resolvesToPrivateAddress(String host) async {
  try {
    final addresses = await InternetAddress.lookup(host).timeout(const Duration(seconds: 5));
    return addresses.any(isPrivateAddress);
  } catch (_) {
    return false;
  }
}

bool isPrivateAddress(InternetAddress address) {
  if (address.isLoopback || address.isLinkLocal || address.isMulticast) return true;
  var bytes = address.rawAddress;
  if (bytes.length == 16) {
    // An IPv4 address written as an IPv6 one (::ffff:192.168.0.1).
    final mapped = bytes.take(10).every((b) => b == 0) && bytes[10] == 0xFF && bytes[11] == 0xFF;
    if (!mapped) {
      // Unique local addresses (fc00::/7) and the unspecified one.
      return (bytes[0] & 0xFE) == 0xFC || bytes.every((b) => b == 0);
    }
    bytes = bytes.sublist(12);
  }
  final a = bytes[0], b = bytes[1];
  return a == 0 ||
      a == 10 ||
      a == 127 ||
      (a == 192 && b == 168) ||
      (a == 169 && b == 254) ||
      (a == 172 && b >= 16 && b <= 31) ||
      (a == 100 && b >= 64 && b <= 127);
}
