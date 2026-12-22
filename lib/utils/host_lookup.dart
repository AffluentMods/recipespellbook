import 'package:http/http.dart' as http;

/// In a browser the requests are the browser's own.
bool usesRealNetwork(http.Client client) => false;

/// A browser does not let a page look names up, and does its own checks.
Future<bool> resolvesToPrivateAddress(String host) async => false;
