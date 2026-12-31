/// Safe browser-page recipe extraction helpers for the in-app WebView importer.
///
/// Validates user-entered and navigated URLs against SSRF and unsafe schemes,
/// supplies a read-only DOM extraction script, and parses the returned snapshot
/// through [RecipeImportEngine] without issuing extra network requests.
library;

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/imported_recipe.dart';
import '../utils/clip_request.dart' show isLocalOrPrivateHost;
import '../utils/io_stub.dart' if (dart.library.io) 'dart:io';
import 'recipe_import_engine.dart';

/// Optional test override for [supportsInAppBrowser].
@visibleForTesting
bool? debugSupportsInAppBrowserOverride;

/// Whether this platform supports the in-app WebView browser importer.
bool get supportsInAppBrowser =>
    debugSupportsInAppBrowserOverride ??
    (!kIsWeb && (Platform.isIOS || Platform.isAndroid || Platform.isMacOS));

const _maxBrowserUrlLength = 4096;
const _maxPageTitleLength = 200;
const _maxJsonLdBlocks = 25;
const _maxJsonLdBlockChars = 512 * 1024;
const _maxHtmlChars = 2000000;
const _maxVisibleTextChars = 120000;
const _minAiTextLength = 40;

const _placeholderTitles = {
  'Imported Recipe',
  'Untitled Recipe',
  'Recipe',
};

final _controlOrSpace = RegExp(r'[\s\x00-\x1F\x7F]');
final _explicitHttpScheme = RegExp(r'^https?://', caseSensitive: false);
final _anySchemeWithSlashes = RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://');
final _digitsOnly = RegExp(r'^\d+$');

/// Parses and validates a user-entered browser URL.
///
/// Trims whitespace, adds `https://` only when a bare domain is entered
/// without a scheme, rejects non-http(s) schemes (`javascript:`, `file:`,
/// `data:`, `blob:`, `about:`, `intent:`, `mailto:`, `tel:`, etc.), rejects
/// userinfo credentials, and blocks local or private hosts via
/// [isLocalOrPrivateHost].
Uri? parseAllowedBrowserUrl(String raw) {
  final trimmed = raw.trim();
  if (trimmed.isEmpty || trimmed.length > _maxBrowserUrlLength) return null;
  if (_controlOrSpace.hasMatch(trimmed) || trimmed.contains('\\')) return null;
  if (trimmed.startsWith('//')) return null;

  String candidate;
  if (_explicitHttpScheme.hasMatch(trimmed)) {
    candidate = trimmed;
  } else if (_anySchemeWithSlashes.hasMatch(trimmed)) {
    // Explicit non-http(s) scheme such as file://, ftp://, intent://, etc.
    return null;
  } else {
    final authorityEnd = trimmed.indexOf(RegExp(r'[/?#]'));
    final authorityPart =
        authorityEnd == -1 ? trimmed : trimmed.substring(0, authorityEnd);
    final colonIdx = authorityPart.indexOf(':');
    if (colonIdx != -1) {
      // Allow bare host:port (e.g. example.com:8080/path) only when the part
      // before ':' is a dotted hostname with no '@' and the part after ':' is
      // strictly a valid port number; reject javascript:, data:, about:,
      // mailto:, tel:, blob:, etc.
      final hostPart = authorityPart.substring(0, colonIdx);
      final portPart = authorityPart.substring(colonIdx + 1);
      if (!hostPart.contains('.') ||
          hostPart.contains('@') ||
          !_digitsOnly.hasMatch(portPart)) {
        return null;
      }
      final port = int.tryParse(portPart);
      if (port == null || port < 1 || port > 65535) return null;
    }
    candidate = 'https://$trimmed';
  }

  final uri = Uri.tryParse(candidate);
  if (uri == null || !isAllowedBrowserNavigation(uri)) return null;
  return uri;
}

/// Returns true iff [uri] is a safe public `http` or `https` navigation target.
bool isAllowedBrowserNavigation(Uri uri) {
  final scheme = uri.scheme.toLowerCase();
  if (scheme != 'http' && scheme != 'https') return false;
  if (!uri.hasAuthority || uri.host.isEmpty) return false;
  if (uri.userInfo.isNotEmpty) return false;
  if (uri.hasPort && (uri.port < 1 || uri.port > 65535)) return false;
  final serialized = uri.toString();
  if (_controlOrSpace.hasMatch(serialized) || serialized.contains('\\')) {
    return false;
  }
  if (isLocalOrPrivateHost(uri.host)) return false;
  return true;
}

/// Safe, read-only IIFE JavaScript snippet that extracts public recipe markup,
/// bounded HTML, and visible text from the active WebView document.
///
/// Never reads cookies, storage, passwords, or form input values.
const String browserPageExtractScript = r'''(function() {
  try {
    var jsonLd = [];
    var totalLd = 0;
    var scripts = document.querySelectorAll('script[type]');
    for (var i = 0; i < scripts.length && jsonLd.length < 25; i++) {
      var t = (scripts[i].getAttribute('type') || '').toLowerCase().trim();
      if (t.indexOf('application/ld+json') === 0) {
        var content = scripts[i].textContent || '';
        if (content.length > 524288) {
          content = content.slice(0, 524288);
        }
        if (content.trim().length > 0 && totalLd + content.length <= 1048576) {
          jsonLd.push(content);
          totalLd += content.length;
        }
      }
    }
    var html = document.documentElement ? document.documentElement.outerHTML.slice(0, 2000000) : '';
    var text = (document.body && document.body.innerText ? document.body.innerText : '').slice(0, 120000);
    var url = (typeof location !== 'undefined' && location.href) ? String(location.href) : '';
    var title = (typeof document !== 'undefined' && document.title) ? String(document.title) : '';
    return JSON.stringify({
      url: url,
      title: title,
      jsonLd: jsonLd,
      html: html,
      text: text
    });
  } catch (e) {
    return JSON.stringify({
      url: '',
      title: '',
      jsonLd: [],
      html: '',
      text: ''
    });
  }
})()''';

/// Structured result of extracting recipes from an in-app browser page snapshot.
class BrowserExtractResult {
  final List<ImportedRecipe> recipes;
  final String pageUrl;
  final String pageTitle;
  final String visibleText;

  const BrowserExtractResult({
    required this.recipes,
    required this.pageUrl,
    required this.pageTitle,
    required this.visibleText,
  });

  bool get hasRecipes => recipes.isNotEmpty;

  bool get hasTextForAi => visibleText.trim().length >= _minAiTextLength;
}

/// Parses the value returned by [browserPageExtractScript] into recipes.
///
/// Handles both Map results and JSON String results (including double-encoded
/// JSON strings returned by Android WebView `runJavaScriptReturningResult`)
/// without throwing on malformed input.
BrowserExtractResult extractRecipesFromBrowserResult(
  Object? jsResult, {
  required String fallbackUrl,
}) {
  final safeFallback = fallbackUrl.trim();
  final payload = _decodeJsPayload(jsResult);
  if (payload == null) {
    return BrowserExtractResult(
      recipes: const [],
      pageUrl: safeFallback,
      pageTitle: '',
      visibleText: '',
    );
  }

  final rawUrl = payload['url'] is String ? (payload['url'] as String).trim() : '';
  final validatedUrl = parseAllowedBrowserUrl(rawUrl);
  final pageUrl = validatedUrl?.toString() ?? safeFallback;

  final pageTitle = payload['title'] is String
      ? _cleanPageTitle(payload['title'] as String)
      : '';
  final html = payload['html'] is String
      ? _capString(payload['html'] as String, _maxHtmlChars)
      : '';
  final visibleText = payload['text'] is String
      ? _capString(payload['text'] as String, _maxVisibleTextChars)
      : '';

  final jsonLdBlocks = <String>[];
  final rawJsonLd = payload['jsonLd'];
  if (rawJsonLd is List) {
    for (final item in rawJsonLd) {
      if (jsonLdBlocks.length >= _maxJsonLdBlocks) break;
      if (item is String && item.trim().isNotEmpty) {
        jsonLdBlocks.add(_capString(item, _maxJsonLdBlockChars));
      }
    }
  }

  // 1. Rendered HTML first when present so pages preserve DOM ingredient group
  // headings (_addGroupHeadings), fallback cover images (_findBestImage), and
  // microdata/WPRM/Tasty/Mediavine markup alongside JSON-LD.
  final combined = <ImportedRecipe>[];
  if (html.trim().isNotEmpty) {
    try {
      combined.addAll(
        RecipeImportEngine.parseAllFromWebHtml(html, pageUrl: pageUrl)
            .where(_hasRecipeContent),
      );
    } catch (_) {
      // Continue with direct JSON-LD and plain-text extraction.
    }
  }

  // 2. Direct JSON-LD blocks (handles empty HTML, multi-recipe @graph blocks,
  // and late <script type="application/ld+json"> tags beyond the 2 MB HTML cap).
  for (final block in jsonLdBlocks) {
    try {
      combined.addAll(
        RecipeImportEngine.parseAllFromJsonLd(block, pageUrl: pageUrl)
            .where(_hasRecipeContent),
      );
    } catch (_) {
      // Malformed JSON-LD block must not abort extraction.
    }
  }

  var selected = _finalizeAndDedupe(
    combined,
    pageUrl: pageUrl,
    pageTitle: pageTitle,
  );

  // 3. Visible text fallback.
  if (selected.isEmpty && visibleText.trim().isNotEmpty) {
    try {
      final textRecipes = RecipeImportEngine.parseTextMulti(visibleText)
          .where(_hasRecipeContent)
          .toList();
      selected = _finalizeAndDedupe(
        textRecipes,
        pageUrl: pageUrl,
        pageTitle: pageTitle,
      );
    } catch (_) {
      // Return empty recipe list safely.
    }
  }

  return BrowserExtractResult(
    recipes: List.unmodifiable(selected),
    pageUrl: pageUrl,
    pageTitle: pageTitle,
    visibleText: visibleText,
  );
}

Map<String, dynamic>? _decodeJsPayload(Object? jsResult) {
  if (jsResult == null) return null;
  if (jsResult is Map) {
    return jsResult.map((k, v) => MapEntry(k.toString(), v));
  }
  if (jsResult is! String) return null;
  final trimmed = jsResult.trim();
  if (trimmed.isEmpty || trimmed == 'null' || trimmed == 'undefined') {
    return null;
  }
  try {
    Object? decoded = jsonDecode(trimmed);
    // Android WebView runJavaScriptReturningResult double-encodes string values.
    if (decoded is String) {
      final inner = decoded.trim();
      if (inner.isEmpty) return null;
      decoded = jsonDecode(inner);
    }
    if (decoded is Map) {
      return decoded.map((k, v) => MapEntry(k.toString(), v));
    }
  } catch (_) {
    return null;
  }
  return null;
}

bool _hasRecipeContent(ImportedRecipe recipe) =>
    recipe.ingredients.isNotEmpty || recipe.instructions.isNotEmpty;

bool _isCompleteRecipe(ImportedRecipe recipe) =>
    recipe.ingredients.isNotEmpty && recipe.instructions.isNotEmpty;

List<ImportedRecipe> _finalizeAndDedupe(
  List<ImportedRecipe> recipes, {
  required String pageUrl,
  required String pageTitle,
}) {
  final out = <ImportedRecipe>[];
  final indexByTitle = <String, int>{};
  for (final recipe in recipes) {
    if (!_hasRecipeContent(recipe)) continue;
    if (pageUrl.isNotEmpty) {
      recipe.sourceUrl = pageUrl;
    }
    final currentTitle = recipe.title.trim();
    if (pageTitle.isNotEmpty &&
        (currentTitle.isEmpty || _placeholderTitles.contains(currentTitle))) {
      recipe.title = pageTitle;
    }
    final key = recipe.title.trim().toLowerCase();
    if (key.isNotEmpty) {
      final existingIdx = indexByTitle[key];
      if (existingIdx != null) {
        if (!_isCompleteRecipe(out[existingIdx]) && _isCompleteRecipe(recipe)) {
          out[existingIdx] = recipe;
        }
        continue;
      }
      indexByTitle[key] = out.length;
    }
    out.add(recipe);
  }
  return out;
}

String _cleanPageTitle(String raw) {
  var text = raw
      .replaceAll(_controlOrSpace, ' ')
      .replaceAll(RegExp(r' {2,}'), ' ')
      .trim();
  if (text.length > _maxPageTitleLength) {
    text = text.substring(0, _maxPageTitleLength).trimRight();
  }
  return text;
}

String _capString(String value, int maxChars) =>
    value.length <= maxChars ? value : value.substring(0, maxChars);
