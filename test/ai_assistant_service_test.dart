// The built-in AI as the app sees it: what is sent to our server, and what
// each of its answers means. The server is stood in for.
import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:recipespellbook/services/ai_assistant_service.dart';
import 'package:recipespellbook/services/auth_service.dart';

http.Response json(Object body, [int status = 200]) => http.Response.bytes(utf8.encode(jsonEncode(body)), status,
    headers: {'content-type': 'application/json; charset=utf-8'});

const _quota = {'available': true, 'unlimited': false, 'freeLimit': 2, 'freeUsesRemaining': 1};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = AiAssistantService();

  setUp(() => AuthService.instance.debugSetSession(
      AuthUser(id: 'u1', email: 'cook@example.com', tier: 'free', createdAt: DateTime(2026)), 'the-token'));
  tearDown(() => AuthService.instance.debugSetSession(null, null));

  /// Runs [body] with a server that answers with [answer].
  Future<T> withServer<T>(Future<http.Response> Function(http.Request request) answer, Future<T> Function() body) =>
      http.runWithClient(body, () => MockClient(answer));

  Future<AiAssistProblem> problemOf(Future<Object?> Function() body) async {
    try {
      await body();
    } on AiAssistException catch (e) {
      return e.problem;
    }
    fail('it worked');
  }

  test('a text goes out signed in, and the recipes come back as JSON', () async {
    late http.Request sent;
    final answer = await withServer((request) async {
      sent = request;
      return json({
        'recipes': [
          {'title': 'Crème brûlée'},
        ],
        'quota': _quota,
      });
    }, () => service.importText('cream, eggs'));

    expect(sent.url.path, '/v1/ai/recipe');
    expect(sent.headers['Authorization'], 'Bearer the-token');
    expect(jsonDecode(sent.body), {'mode': 'import', 'text': 'cream, eggs'});
    expect(jsonDecode(answer.recipes), [
      {'title': 'Crème brûlée'},
    ]);
    expect((answer.quota.unlimited, answer.quota.freeUsesRemaining), (false, 1));
  });

  test('a recipe goes out with the wish, when there is one', () async {
    final sent = <Object?>[];
    await withServer((request) async {
      sent.add(jsonDecode(request.body));
      return json({'recipes': [], 'quota': _quota});
    }, () async {
      await service.enhance({'title': 'Soup'}, instruction: ' for two ');
      await service.enhance({'title': 'Soup'}, instruction: '  ');
    });
    expect(sent, [
      {
        'mode': 'enhance',
        'recipe': {'title': 'Soup'},
        'instruction': 'for two',
      },
      {
        'mode': 'enhance',
        'recipe': {'title': 'Soup'},
      },
    ]);
  });

  test('every answer of the server has its meaning', () async {
    final meanings = {
      (402, 'upgrade_required'): AiAssistProblem.upgradeRequired,
      (429, 'rate_limited'): AiAssistProblem.rateLimited,
      (422, 'no_recipe'): AiAssistProblem.noRecipe,
      (422, 'ai_refused'): AiAssistProblem.refused,
      (422, 'ai_too_long'): AiAssistProblem.tooLong,
      (413, 'too_large'): AiAssistProblem.tooLarge,
      (503, 'ai_busy'): AiAssistProblem.busy,
      (503, 'ai_unavailable'): AiAssistProblem.unavailable,
      (500, 'internal'): AiAssistProblem.busy,
      (404, 'not_found'): AiAssistProblem.unavailable,
    };
    for (final MapEntry(key: (status, code), value: problem) in meanings.entries) {
      final got = await problemOf(() =>
          withServer((_) async => json({'error': code, 'message': 'x'}, status), () => service.importText('soup')));
      expect(got, problem, reason: '$status $code');
    }
  });

  test('a page of a proxy is a failure, not a crash', () async {
    for (final status in [502, 200]) {
      final got = await problemOf(() =>
          withServer((_) async => http.Response('<html>Hello</html>', status), () => service.importText('soup')));
      expect(got, AiAssistProblem.busy, reason: '$status');
    }
  });

  test('without a connection, without an account and with too much text it says which', () async {
    expect(
        await problemOf(
            () => withServer((_) async => throw http.ClientException('no route'), () => service.importText('soup'))),
        AiAssistProblem.offline);

    // The limit counts bytes: letters of other scripts take more than one.
    expect(AiAssistantService.fits('a' * AiAssistantService.maxInputBytes), isTrue);
    expect(AiAssistantService.fits('粉' * (AiAssistantService.maxInputBytes ~/ 2)), isFalse);

    var asked = 0;
    Future<http.Response> count(http.Request _) async {
      asked++;
      return json({});
    }

    expect(await problemOf(() => withServer(count, () => service.importText('粉' * 20000))), AiAssistProblem.tooLarge);
    AuthService.instance.debugSetSession(null, null);
    expect(await problemOf(() => withServer(count, () => service.importText('soup'))), AiAssistProblem.signedOut);
    expect(await problemOf(() => withServer(count, () => service.quota())), AiAssistProblem.signedOut);
    expect(asked, 0);
  });

  test('stopping it is not a failure', () async {
    final answer = Completer<http.Response>();
    final cancel = AiCancellation();
    final problem = withServer((_) => answer.future, () => problemOf(() => service.importText('soup', cancel: cancel)));
    await Future<void>.delayed(Duration.zero);
    cancel.cancel();
    answer.complete(json({'recipes': [], 'quota': _quota}));
    expect(await problem, AiAssistProblem.cancelled);
  });

  test('stopping one request leaves the other alone, and a stopped one never goes out', () async {
    final answers = [Completer<http.Response>(), Completer<http.Response>()];
    var asked = 0;
    await withServer((_) => answers[asked++].future, () async {
      final first = AiCancellation();
      final second = AiCancellation();
      final stopped = problemOf(() => service.importText('soup', cancel: first));
      await Future<void>.delayed(Duration.zero);
      final kept = service.enhance({'title': 'Soup'}, cancel: second);
      await Future<void>.delayed(Duration.zero);
      expect(asked, 2);
      first.cancel();
      for (final answer in answers) {
        answer.complete(json({'recipes': [], 'quota': _quota}));
      }
      expect(await stopped, AiAssistProblem.cancelled);
      expect((await kept).recipes, '[]');
      expect(second.isCancelled, isFalse);

      expect(await problemOf(() => service.importText('soup', cancel: first)), AiAssistProblem.cancelled);
      expect(asked, 2);
    });
  });

  test('a server without the AI, or from before it, is not available', () async {
    expect((await withServer((_) async => json({'error': 'not_found'}, 404), service.quota)).available, isFalse);
    final off = await withServer(
        (_) async => json({'available': false, 'unlimited': false, 'freeLimit': 2, 'freeUsesRemaining': 2}),
        service.quota);
    expect(off.available, isFalse);
  });

  test('with a purchase the server has not heard of, it looks again', () async {
    final asked = <String>[];
    Future<http.Response> answer(http.Request request) async {
      asked.add(request.url.path);
      if (request.url.path == '/v1/subscription/verify') return json({'tier': 'free'});
      return asked.contains('/v1/subscription/verify')
          ? json({'available': true, 'unlimited': true, 'freeLimit': 2, 'freeUsesRemaining': null})
          : json(_quota);
    }

    expect((await withServer(answer, () => service.quota(paidHere: true))).unlimited, isTrue);
    expect(asked, ['/v1/ai/quota', '/v1/subscription/verify', '/v1/ai/quota']);

    asked.clear();
    expect((await withServer(answer, () => service.quota())).freeUsesRemaining, 1);
    expect(asked, ['/v1/ai/quota']);
  });
}
