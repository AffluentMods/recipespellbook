import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import 'auth_service.dart';

/// Why the built-in AI gave no recipe. The screens say it in the user's
/// language.
enum AiAssistProblem {
  /// Nobody is signed in, or the server no longer takes the sign-in.
  signedOut,

  /// The free tries are used up.
  upgradeRequired,

  /// Too many requests in a short time.
  rateLimited,

  /// The text holds no recipe.
  noRecipe,

  /// The model would not work on this text.
  refused,

  /// The text is over [AiAssistantService.maxInputBytes].
  tooLarge,

  /// It took too long: less text may work.
  tooLong,

  /// It went wrong this time.
  busy,

  /// The server does not offer it (no key, or an older server).
  unavailable,

  /// No connection to the server.
  offline,

  /// Stopped by the user.
  cancelled,
}

class AiAssistException implements Exception {
  const AiAssistException(this.problem);

  final AiAssistProblem problem;

  @override
  String toString() => 'AiAssistException: ${problem.name}';
}

/// How often the signed-in account may still use the built-in AI.
class AiQuota {
  const AiQuota({required this.available, required this.unlimited, required this.freeUsesRemaining});

  /// False while the server cannot offer it at all.
  final bool available;

  /// On a paid plan.
  final bool unlimited;

  /// Free tries left, 0 when [unlimited].
  final int freeUsesRemaining;

  bool get usedUp => !unlimited && freeUsesRemaining <= 0;

  static const unavailable = AiQuota(available: false, unlimited: false, freeUsesRemaining: 0);

  factory AiQuota.fromJson(Map<String, dynamic> json) => AiQuota(
        available: json['available'] == true,
        unlimited: json['unlimited'] == true,
        freeUsesRemaining: (json['freeUsesRemaining'] as num?)?.toInt() ?? 0,
      );
}

final aiAssistantProvider = Provider<AiAssistantService>((ref) => AiAssistantService());

/// What the built-in AI made: the recipes as JSON that AiImportService reads,
/// and what is left of the free tries.
typedef AiAnswer = ({String recipes, AiQuota quota});

/// Stops one request to the built-in AI. The server then gives the free try
/// back. Every request has its own, so that nobody stops the one of another
/// screen.
class AiCancellation {
  http.Client? _client;
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() {
    _cancelled = true;
    _client?.close();
  }
}

/// The built-in AI: reads recipes out of a text, and improves a recipe that
/// is in the app. The model is called by our server, which also counts the
/// free tries; the app holds no key.
class AiAssistantService {
  AiAssistantService({AuthService? auth}) : _auth = auth ?? AuthService.instance;

  final AuthService _auth;

  /// The most the server takes at a time, in bytes of UTF-8.
  static const maxInputBytes = 30 * 1024;
  static const maxInstructionLength = 500;

  /// A little longer than the server waits for the model.
  static const _timeout = Duration(seconds: 100);

  /// Whether [text] is within [maxInputBytes].
  static bool fits(String text) => utf8.encode(text).length <= maxInputBytes;

  /// Throws an [AiAssistException] when it cannot be asked for.
  ///
  /// With [paidHere] this device knows of a purchase. A server that does not
  /// know of it yet is told to look again first.
  Future<AiQuota> quota({bool paidHere = false}) async {
    final quota = await _quota();
    if (!paidHere || !quota.available || quota.unlimited) return quota;
    await _auth.verifySubscription();
    return _quota();
  }

  Future<AiQuota> _quota() async {
    if (!_auth.isSignedIn) throw const AiAssistException(AiAssistProblem.signedOut);
    final http.Response response;
    try {
      response = await _auth.get('/v1/ai/quota');
    } catch (e) {
      throw const AiAssistException(AiAssistProblem.offline);
    }
    // A server from before this feature.
    if (response.statusCode == 404) return AiQuota.unavailable;
    if (response.statusCode != 200) throw AiAssistException(_problemOf(response));
    return _read(response, AiQuota.fromJson);
  }

  /// The recipes in [text].
  Future<AiAnswer> importText(String text, {AiCancellation? cancel}) =>
      _ask({'mode': 'import', 'text': text}, size: text, cancel: cancel);

  /// [recipe] (AiImportService.serializeRecipeForEnhance) made clearer, or
  /// changed the way [instruction] says.
  Future<AiAnswer> enhance(Map<String, dynamic> recipe, {String instruction = '', AiCancellation? cancel}) => _ask({
        'mode': 'enhance',
        'recipe': recipe,
        if (instruction.trim().isNotEmpty) 'instruction': instruction.trim(),
      }, size: jsonEncode(recipe), cancel: cancel);

  Future<AiAnswer> _ask(Map<String, dynamic> body, {required String size, AiCancellation? cancel}) async {
    if (!_auth.isSignedIn) throw const AiAssistException(AiAssistProblem.signedOut);
    if (!fits(size)) throw const AiAssistException(AiAssistProblem.tooLarge);
    if (cancel?.isCancelled ?? false) throw const AiAssistException(AiAssistProblem.cancelled);
    final client = http.Client();
    cancel?._client = client;
    final http.Response response;
    try {
      response = await _auth.post('/v1/ai/recipe', body, timeout: _timeout, client: client);
    } on TimeoutException {
      throw const AiAssistException(AiAssistProblem.tooLong);
    } catch (e) {
      throw AiAssistException((cancel?.isCancelled ?? false) ? AiAssistProblem.cancelled : AiAssistProblem.offline);
    } finally {
      client.close();
    }
    if (cancel?.isCancelled ?? false) throw const AiAssistException(AiAssistProblem.cancelled);
    if (response.statusCode != 200) throw AiAssistException(_problemOf(response));
    return _read(
      response,
      (json) => (
        recipes: jsonEncode(json['recipes'] as List),
        quota: AiQuota.fromJson(json['quota'] as Map<String, dynamic>),
      ),
    );
  }

  static T _read<T>(http.Response response, T Function(Map<String, dynamic> json) read) {
    try {
      return read(jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>);
    } catch (e) {
      // The page of a proxy in front of the server.
      throw const AiAssistException(AiAssistProblem.busy);
    }
  }

  static AiAssistProblem _problemOf(http.Response response) {
    Object? code;
    try {
      code = (jsonDecode(response.body) as Map)['error'];
    } catch (_) {
      // Not from our server.
    }
    debugPrint('[AI] ${response.statusCode} $code');
    return switch (code) {
      'upgrade_required' => AiAssistProblem.upgradeRequired,
      'rate_limited' => AiAssistProblem.rateLimited,
      'no_recipe' => AiAssistProblem.noRecipe,
      'ai_refused' => AiAssistProblem.refused,
      'ai_too_long' => AiAssistProblem.tooLong,
      'ai_unavailable' => AiAssistProblem.unavailable,
      _ => switch (response.statusCode) {
          401 => AiAssistProblem.signedOut,
          402 => AiAssistProblem.upgradeRequired,
          404 => AiAssistProblem.unavailable,
          413 => AiAssistProblem.tooLarge,
          429 => AiAssistProblem.rateLimited,
          _ => AiAssistProblem.busy,
        },
    };
  }
}
