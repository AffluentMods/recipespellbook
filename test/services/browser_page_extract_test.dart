import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/services/browser_page_extract.dart';
import 'package:recipespellbook/services/recipe_import_engine.dart';

void main() {
  group('supportsInAppBrowser', () {
    tearDown(() {
      debugSupportsInAppBrowserOverride = null;
    });

    test('respects debug override', () {
      debugSupportsInAppBrowserOverride = true;
      expect(supportsInAppBrowser, isTrue);

      debugSupportsInAppBrowserOverride = false;
      expect(supportsInAppBrowser, isFalse);
    });
  });

  group('parseAllowedBrowserUrl & isAllowedBrowserNavigation', () {
    test('accepts valid http and https URLs', () {
      final https = parseAllowedBrowserUrl('https://www.seriouseats.com/pasta-recipe?ref=1');
      expect(https, isNotNull);
      expect(https!.scheme, 'https');
      expect(https.host, 'www.seriouseats.com');
      expect(isAllowedBrowserNavigation(https), isTrue);

      final http = parseAllowedBrowserUrl('  http://example.com/recipes/soup  ');
      expect(http, isNotNull);
      expect(http!.scheme, 'http');
      expect(http.host, 'example.com');
      expect(isAllowedBrowserNavigation(http), isTrue);
    });

    test('normalizes bare domain without scheme to https', () {
      final bare = parseAllowedBrowserUrl('allrecipes.com/recipe/12345/chili');
      expect(bare, isNotNull);
      expect(bare.toString(), 'https://allrecipes.com/recipe/12345/chili');

      final withPort = parseAllowedBrowserUrl('example.com:8443/recipe');
      expect(withPort, isNotNull);
      expect(withPort.toString(), 'https://example.com:8443/recipe');
    });

    test('rejects dangerous and non-http(s) schemes', () {
      const blocked = [
        '',
        '   ',
        'javascript:alert(1)',
        'JAVASCRIPT:void(0)',
        'file:///etc/passwd',
        'file://C:/Windows/win.ini',
        'data:text/html,<script>alert(1)</script>',
        'blob:https://example.com/1234',
        'about:blank',
        'intent://scan/#Intent;scheme=zxing;end',
        'mailto:chef@example.com',
        'tel:+15551234567',
        'ftp://example.com/recipe.txt',
        'chrome://settings',
        'view-source:https://example.com',
        '//example.com/protocol-relative',
      ];
      for (final raw in blocked) {
        expect(parseAllowedBrowserUrl(raw), isNull, reason: 'should reject $raw');
      }
    });

    test('rejects localhost, loopback, private IPv4, link-local, and IPv6 hosts', () {
      const blocked = [
        'http://localhost/admin',
        'https://localhost:3000/recipe',
        'https://sub.localhost/recipe',
        'https://localhost./recipe',
        'http://127.0.0.1/recipe',
        'http://127.0.0.1:8080/recipe',
        'http://127.1/recipe',
        'http://0177.0.0.1/recipe',
        'http://0x7f.1/recipe',
        'http://2130706433/recipe',
        'http://10.0.0.1/recipe',
        'http://10.255.255.254/recipe',
        'http://192.168.1.1/recipe',
        'http://172.16.0.1/recipe',
        'http://172.31.255.1/recipe',
        'http://169.254.169.254/latest/meta-data/',
        'http://100.64.0.1/recipe',
        'http://0.0.0.0/recipe',
        'http://[::1]/recipe',
        'http://[::ffff:127.0.0.1]/recipe',
        'https://myrouter.local/recipe',
        'https://db.internal/recipe',
        'http://intranet/recipe',
      ];
      for (final raw in blocked) {
        expect(parseAllowedBrowserUrl(raw), isNull, reason: 'should reject $raw');
        final parsed = Uri.tryParse(raw);
        if (parsed != null) {
          expect(
            isAllowedBrowserNavigation(parsed),
            isFalse,
            reason: 'navigation should reject $raw',
          );
        }
      }
    });

    test('rejects userinfo spoofs, whitespace, and backslash confusion', () {
      const blocked = [
        'https://allrecipes.com@127.0.0.1/recipe',
        'https://user:pass@example.com/recipe',
        'https://trusted.com@evil.com/recipe',
        'allrecipes.com@evil.com/recipe',
        'https://example.com/recipe with spaces',
        'https://example.com\\@127.0.0.1/recipe',
        'https://example.com/recipe\nX-Injected: 1',
      ];
      for (final raw in blocked) {
        expect(parseAllowedBrowserUrl(raw), isNull, reason: 'should reject $raw');
      }
      expect(
        isAllowedBrowserNavigation(Uri.parse('https://user:pass@example.com/a')),
        isFalse,
      );
      expect(
        isAllowedBrowserNavigation(Uri.parse('javascript:alert(1)')),
        isFalse,
      );
    });
  });

  group('browserPageExtractScript safety', () {
    test('does not access cookies, storage, passwords, or form values', () {
      final lower = browserPageExtractScript.toLowerCase();
      expect(lower, isNot(contains('cookie')));
      expect(lower, isNot(contains('localstorage')));
      expect(lower, isNot(contains('sessionstorage')));
      expect(lower, isNot(contains('password')));
      expect(lower, isNot(contains('.value')));
    });
  });

  group('RecipeImportEngine.parseAllFromWebHtml', () {
    test('extracts WPRM / microdata HTML without any network request', () {
      const html = '''
<!doctype html>
<html>
<head>
  <title>Garlic Butter Shrimp - Kitchen Blog</title>
  <meta property="og:image" content="/images/shrimp.jpg">
</head>
<body>
  <div class="wprm-recipe-container">
    <h2 class="wprm-recipe-name">Garlic Butter Shrimp</h2>
    <div class="wprm-recipe-ingredients-container">
      <ul>
        <li class="wprm-recipe-ingredient">1 lb large shrimp, peeled</li>
        <li class="wprm-recipe-ingredient">3 tbsp unsalted butter</li>
        <li class="wprm-recipe-ingredient">4 cloves garlic, minced</li>
      </ul>
    </div>
    <div class="wprm-recipe-instructions-container">
      <ol>
        <li class="wprm-recipe-instruction">Melt butter in a wide skillet over medium-high heat.</li>
        <li class="wprm-recipe-instruction">Saute garlic for 30 seconds, then sear shrimp 2 minutes per side.</li>
      </ol>
    </div>
  </div>
</body>
</html>
''';

      final recipes = RecipeImportEngine.parseAllFromWebHtml(
        html,
        pageUrl: 'https://kitchenblog.example.com/garlic-shrimp?utm_source=test',
      );
      expect(recipes, hasLength(1));
      final r = recipes.first;
      expect(r.title, 'Garlic Butter Shrimp');
      expect(r.ingredients, hasLength(3));
      expect(r.instructions, hasLength(2));
      expect(r.sourceUrl, 'https://kitchenblog.example.com/garlic-shrimp');
      expect(r.imageUrl, 'https://kitchenblog.example.com/images/shrimp.jpg');
    });

    test('extracts multiple JSON-LD recipes from rendered HTML', () {
      const html = '''
<html><head>
<script type="application/ld+json">
{
  "@context": "https://schema.org",
  "@graph": [
    {
      "@type": "Recipe",
      "name": "Tomato Soup",
      "recipeIngredient": ["2 lb ripe tomatoes", "1 tbsp olive oil"],
      "recipeInstructions": [{"@type": "HowToStep", "text": "Roast and blend smooth."}]
    },
    {
      "@type": "Recipe",
      "name": "Garlic Croutons",
      "recipeIngredient": ["2 cups sourdough cubes", "2 tbsp butter"],
      "recipeInstructions": [{"@type": "HowToStep", "text": "Toast until crisp golden."}]
    }
  ]
}
</script>
</head><body></body></html>
''';

      final recipes = RecipeImportEngine.parseAllFromWebHtml(
        html,
        pageUrl: 'https://example.com/soup-night',
      );
      expect(recipes.map((r) => r.title), ['Tomato Soup', 'Garlic Croutons']);
      expect(recipes.every((r) => r.sourceUrl == 'https://example.com/soup-night'), isTrue);
    });

    test('returns empty list for empty or non-recipe HTML', () {
      expect(
        RecipeImportEngine.parseAllFromWebHtml('', pageUrl: 'https://example.com'),
        isEmpty,
      );
      expect(
        RecipeImportEngine.parseAllFromWebHtml(
          '<html><body><p>Access denied</p></body></html>',
          pageUrl: 'https://example.com/blocked',
        ),
        isEmpty,
      );
    });
  });

  group('extractRecipesFromBrowserResult', () {
    test('extracts single and @graph JSON-LD recipes and deduplicates by title', () {
      final singleLd = jsonEncode({
        '@context': 'https://schema.org',
        '@type': 'Recipe',
        'name': 'Classic Carbonara',
        'image': '/photos/carbonara.jpg',
        'recipeIngredient': ['400 g spaghetti', '150 g guanciale', '4 egg yolks'],
        'recipeInstructions': [
          {'@type': 'HowToStep', 'text': 'Boil spaghetti in salted water.'},
          {'@type': 'HowToStep', 'text': 'Toss hot pasta with crisp guanciale and egg yolks off heat.'},
        ],
      });
      final duplicateLd = jsonEncode({
        '@context': 'https://schema.org',
        '@graph': [
          {'@type': 'WebPage', 'name': 'Blog Post'},
          {
            '@type': 'Recipe',
            'name': 'classic carbonara',
            'recipeIngredient': ['400 g spaghetti'],
            'recipeInstructions': ['Boil spaghetti.'],
          },
        ],
      });
      final secondLd = jsonEncode({
        '@context': 'https://schema.org',
        '@graph': [
          {
            '@type': 'Recipe',
            'name': 'Cacio e Pepe',
            'recipeIngredient': ['300 g tonnarelli', '120 g Pecorino Romano', '2 tsp black pepper'],
            'recipeInstructions': ['Emulsify pepper and Pecorino with pasta water.'],
          },
        ],
      });

      final payload = jsonEncode({
        'url': 'https://cooking.example.com/italian-classics',
        'title': 'Italian Classics',
        'jsonLd': [singleLd, duplicateLd, secondLd],
        'html': '<html><body>ignored when jsonLd succeeds</body></html>',
        'text': 'Some visible page text that is longer than forty characters for AI fallback.',
      });

      final result = extractRecipesFromBrowserResult(
        payload,
        fallbackUrl: 'https://fallback.example.com/',
      );

      expect(result.hasRecipes, isTrue);
      expect(result.hasTextForAi, isTrue);
      expect(result.pageUrl, 'https://cooking.example.com/italian-classics');
      expect(result.pageTitle, 'Italian Classics');
      expect(result.recipes.map((r) => r.title), ['Classic Carbonara', 'Cacio e Pepe']);
      expect(result.recipes.first.sourceUrl, 'https://cooking.example.com/italian-classics');
      expect(result.recipes.first.imageUrl, 'https://cooking.example.com/photos/carbonara.jpg');
    });

    test('decodes double-encoded Android WebView JSON string results', () {
      final innerJson = jsonEncode({
        'url': 'https://android-site.example.com/tacos',
        'title': 'Street Tacos',
        'jsonLd': [
          jsonEncode({
            '@context': 'https://schema.org',
            '@type': 'Recipe',
            'name': '',
            'recipeIngredient': ['1 lb flank steak', '12 corn tortillas'],
            'recipeInstructions': ['Grill steak hot and slice thin across the grain.'],
          }),
        ],
        'html': '',
        'text': 'Street Tacos recipe text',
      });
      // Android evaluateJavascript encodes a JS string return value as a JSON string literal.
      final doubleEncoded = jsonEncode(innerJson);

      final result = extractRecipesFromBrowserResult(
        doubleEncoded,
        fallbackUrl: 'https://fallback.example.com/tacos',
      );

      expect(result.hasRecipes, isTrue);
      expect(result.recipes, hasLength(1));
      // Blank recipe title falls back to pageTitle.
      expect(result.recipes.first.title, 'Street Tacos');
      expect(result.recipes.first.sourceUrl, 'https://android-site.example.com/tacos');
    });

    test('falls back to rendered HTML microdata/WPRM when JSON-LD is absent', () {
      const microdataHtml = '''
<html><body>
  <article itemscope itemtype="https://schema.org/Recipe">
    <h1 itemprop="name">Crispy Roast Potatoes</h1>
    <ul>
      <li itemprop="recipeIngredient">2 lb Yukon Gold potatoes, cubed</li>
      <li itemprop="recipeIngredient">3 tbsp duck fat or olive oil</li>
      <li itemprop="recipeIngredient">1 tsp kosher salt</li>
    </ul>
    <div itemprop="recipeInstructions">
      <p>Parboil potatoes in salted water for 8 minutes and rough up edges.</p>
      <p>Roast at 220 C (425 F) for 45 minutes until deeply golden and crisp.</p>
    </div>
  </article>
</body></html>
''';

      final result = extractRecipesFromBrowserResult(
        {
          'url': 'https://potatoes.example.com/roast',
          'title': 'Crispy Roast Potatoes',
          'jsonLd': <String>[],
          'html': microdataHtml,
          'text': 'Crispy Roast Potatoes',
        },
        fallbackUrl: 'https://fallback.example.com',
      );

      expect(result.hasRecipes, isTrue);
      expect(result.recipes, hasLength(1));
      expect(result.recipes.first.title, 'Crispy Roast Potatoes');
      expect(result.recipes.first.ingredients, hasLength(3));
      expect(result.recipes.first.instructions, isNotEmpty);
      expect(result.recipes.first.sourceUrl, 'https://potatoes.example.com/roast');
    });

    test('falls back to visible plain text when neither JSON-LD nor HTML markup yields recipes', () {
      const plainText = '''
Lemon Vinaigrette

Ingredients:
3 tbsp extra-virgin olive oil
2 tbsp fresh lemon juice
1 tsp Dijon mustard
1/2 tsp kosher salt

Instructions:
1. Whisk lemon juice, Dijon mustard, and kosher salt in a small bowl.
2. Stream in olive oil while whisking until thick and emulsified.
''';

      final result = extractRecipesFromBrowserResult(
        jsonEncode({
          'url': 'https://plain.example.com/vinaigrette',
          'title': 'Lemon Vinaigrette',
          'jsonLd': <String>[],
          'html': '<html><body><div>Just plain layout without markup</div></body></html>',
          'text': plainText,
        }),
        fallbackUrl: 'https://fallback.example.com/vinaigrette',
      );

      expect(result.hasRecipes, isTrue);
      expect(result.hasTextForAi, isTrue);
      expect(result.recipes.first.ingredients, hasLength(4));
      expect(result.recipes.first.instructions, hasLength(2));
      expect(result.recipes.first.sourceUrl, 'https://plain.example.com/vinaigrette');
    });

    test('ignores unsafe url from JS and keeps fallbackUrl', () {
      final result = extractRecipesFromBrowserResult(
        jsonEncode({
          'url': 'javascript:alert(1)',
          'title': 'Safe Fallback Title',
          'jsonLd': [
            jsonEncode({
              '@context': 'https://schema.org',
              '@type': 'Recipe',
              'name': 'Imported Recipe',
              'recipeIngredient': ['1 cup rice', '2 cups water'],
              'recipeInstructions': ['Simmer covered 15 minutes.'],
            }),
          ],
          'html': '',
          'text': '',
        }),
        fallbackUrl: 'https://safe.example.com/rice',
      );

      expect(result.pageUrl, 'https://safe.example.com/rice');
      expect(result.recipes.first.sourceUrl, 'https://safe.example.com/rice');
      expect(result.recipes.first.title, 'Safe Fallback Title');
    });

    test('extracts 2 recipes from a single @graph block in jsonLd with empty html', () {
      final graphLd = jsonEncode({
        '@context': 'https://schema.org',
        '@graph': [
          {'@type': 'WebPage', 'name': 'Dinner Duo'},
          {
            '@type': 'Recipe',
            'name': 'Herb Roast Chicken',
            'recipeIngredient': ['1 whole chicken', '2 tbsp olive oil'],
            'recipeInstructions': ['Roast at 220 C until golden and 74 C inside.'],
          },
          {
            '@type': 'Recipe',
            'name': 'Pan Jus',
            'recipeIngredient': ['1 cup chicken stock', '2 tbsp cold butter'],
            'recipeInstructions': ['Simmer drippings with stock and swirl in butter.'],
          },
        ],
      });

      final direct = RecipeImportEngine.parseAllFromJsonLd(
        graphLd,
        pageUrl: 'https://duo.example.com/chicken-dinner',
      );
      expect(direct.map((r) => r.title), ['Herb Roast Chicken', 'Pan Jus']);

      final result = extractRecipesFromBrowserResult(
        jsonEncode({
          'url': 'https://duo.example.com/chicken-dinner',
          'title': 'Dinner Duo',
          'jsonLd': [graphLd],
          'html': '',
          'text': '',
        }),
        fallbackUrl: 'https://fallback.example.com/',
      );

      expect(result.hasRecipes, isTrue);
      expect(result.recipes.map((r) => r.title), ['Herb Roast Chicken', 'Pan Jus']);
      expect(
        result.recipes.every((r) => r.sourceUrl == 'https://duo.example.com/chicken-dinner'),
        isTrue,
      );
    });

    test(
      'preserves WPRM ingredient group headings, og:image fallback, and @graph multi-recipe union',
      () {
        final graphLd = jsonEncode({
          '@context': 'https://schema.org',
          '@graph': [
            {
              '@type': 'Recipe',
              'name': 'Crispy Chicken Tacos',
              'recipeIngredient': [
                '1 lb chicken thighs',
                '1 tsp cumin',
                '1/2 cup crema',
                '1 lime, juiced',
              ],
              'recipeInstructions': [
                {'@type': 'HowToStep', 'text': 'Season and sear the chicken.'},
                {'@type': 'HowToStep', 'text': 'Whisk crema with lime juice and drizzle.'},
              ],
            },
            {
              '@type': 'Recipe',
              'name': 'Pickled Red Onions',
              'recipeIngredient': ['1 red onion, thinly sliced', '1/2 cup lime juice'],
              'recipeInstructions': ['Steep sliced onion in lime juice 20 minutes.'],
            },
          ],
        });

        final lateExtraLd = jsonEncode({
          '@context': 'https://schema.org',
          '@type': 'Recipe',
          'name': 'Charred Tomatillo Salsa',
          'recipeIngredient': ['8 tomatillos', '1 jalapeno'],
          'recipeInstructions': ['Broil tomatillos and blend smooth.'],
        });

        final wprmHtml = '''
<!doctype html>
<html>
<head>
  <title>Crispy Chicken Tacos</title>
  <meta property="og:image" content="/images/tacos-cover.jpg">
  <script type="application/ld+json">$graphLd</script>
</head>
<body>
  <div class="wprm-recipe-container">
    <div class="wprm-recipe-ingredients-container">
      <div class="wprm-recipe-ingredient-group">
        <h4 class="wprm-recipe-group-name">For the Chicken</h4>
        <ul class="wprm-recipe-ingredients">
          <li class="wprm-recipe-ingredient">1 lb chicken thighs</li>
          <li class="wprm-recipe-ingredient">1 tsp cumin</li>
        </ul>
      </div>
      <div class="wprm-recipe-ingredient-group">
        <h4 class="wprm-recipe-group-name">For the Lime Crema</h4>
        <ul class="wprm-recipe-ingredients">
          <li class="wprm-recipe-ingredient">1/2 cup crema</li>
          <li class="wprm-recipe-ingredient">1 lime, juiced</li>
        </ul>
      </div>
    </div>
  </div>
</body>
</html>
''';

        final result = extractRecipesFromBrowserResult(
          jsonEncode({
            'url': 'https://tacos.example.com/crispy-chicken',
            'title': 'Crispy Chicken Tacos',
            // Includes both the in-HTML @graph and a late JSON-LD block not in truncated HTML.
            'jsonLd': [graphLd, lateExtraLd],
            'html': wprmHtml,
            'text': '',
          }),
          fallbackUrl: 'https://fallback.example.com/',
        );

        expect(result.hasRecipes, isTrue);
        expect(
          result.recipes.map((r) => r.title),
          ['Crispy Chicken Tacos', 'Pickled Red Onions', 'Charred Tomatillo Salsa'],
        );
        final primary = result.recipes.first;
        expect(primary.imageUrl, 'https://tacos.example.com/images/tacos-cover.jpg');
        expect(primary.ingredients, contains('For the Chicken:'));
        expect(primary.ingredients, contains('For the Lime Crema:'));
      },
    );

    test('handles null, empty, and malformed JS results safely without throwing', () {
      const inputs = <Object?>[
        null,
        '',
        '   ',
        'null',
        'undefined',
        '{broken json',
        '"also broken',
        '12345',
        '[]',
        42,
      ];
      for (final input in inputs) {
        final result = extractRecipesFromBrowserResult(
          input,
          fallbackUrl: 'https://example.com/page',
        );
        expect(result.hasRecipes, isFalse);
        expect(result.hasTextForAi, isFalse);
        expect(result.pageUrl, 'https://example.com/page');
        expect(result.pageTitle, '');
        expect(result.visibleText, '');
      }
    });
  });
}
