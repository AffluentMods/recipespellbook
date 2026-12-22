/// Ingredient translations for USDA nutrition lookup
/// Maps ingredient names from various languages to English for USDA matching
library;

/// Translates an ingredient name to English for USDA lookup
/// Returns the original name if no translation found
///
/// The longest name the table knows that the ingredient holds wins, so
/// "salsa de soja oscura" is soy sauce and not the salt of "sal". A name
/// has to stand as whole words: the "ei" (egg) inside "Weißwein" is no egg.
/// A word may carry a plural ending ("tomates", "Zwiebeln"), and German and
/// Dutch name a food at the end of a compound ("Rinderhackfleisch" is
/// Hackfleisch). Chinese and Japanese have no spaces between words, and
/// Korean joins nouns, so there a name is found anywhere in the text.
String translateIngredientToEnglish(String ingredient, String languageCode) {
  if (languageCode == 'en') return ingredient;
  final match = _translationIn(ingredient, languageCode);
  return match?.value ?? ingredient;
}

/// The language the ingredient names of one recipe are written in, for
/// [translateIngredientToEnglish]. A recipe is in the language of the site
/// or the book it came from, not always in the app's: the script tells
/// Russian, Korean, Japanese and Chinese, and among the languages written
/// in Latin letters the one whose food names the recipe uses most. With
/// nothing to tell, it is [appLanguage].
String ingredientLanguageOf(Iterable<String> names, {required String appLanguage}) {
  final list = [for (final n in names) if (n.trim().isNotEmpty) n];
  if (list.isEmpty) return appLanguage;
  final text = list.join(' ');
  if (_hangul.hasMatch(text)) return 'ko';
  if (_kana.hasMatch(text)) return 'ja';
  if (_han.hasMatch(text)) return appLanguage == 'ja' ? 'ja' : 'zh';
  if (_cyrillic.hasMatch(text)) return 'ru';

  // Names that one language's table turns into other English words.
  int known(String language) => list.where((name) {
        final match = _translationIn(name, language);
        return match != null && match.key != match.value;
      }).length;
  final counts = {for (final language in _latinLanguages) language: known(language)};
  final own = counts[appLanguage] ?? 0;
  var best = appLanguage;
  var bestCount = own;
  for (final MapEntry(key: language, value: count) in counts.entries) {
    if (count > bestCount) {
      best = language;
      bestCount = count;
    }
  }
  if (best == appLanguage) return appLanguage;
  // Another language has to say so clearly: an English recipe has the odd
  // word that is also Spanish or Italian ("salsa", "pasta").
  final clear = bestCount >= 2 && bestCount * 3 >= list.length && bestCount > own;
  return clear ? best : appLanguage;
}

const _latinLanguages = ['de', 'es', 'fr', 'it', 'pt', 'nl', 'pl'];
final _hangul = RegExp('[가-힯ᄀ-ᇿ㄰-㆏]');
final _kana = RegExp('[぀-ヿ]');
final _han = RegExp('[一-鿿㐀-䶿]');
final _cyrillic = RegExp('[Ѐ-ӿ]');

/// Words of a name: letters only, in lower case.
final _notLetter = RegExp(r'[^\p{L}\p{M}]+', unicode: true);
List<String> _wordsOf(String text) =>
    [for (final w in text.toLowerCase().split(_notLetter)) if (w.isNotEmpty) w];

/// Endings a plural or a declined word adds to the word in the table.
const _wordEndings = ['s', 'es', 'n', 'en', 'e'];

/// Languages that write a compound as one word with the food at its end.
const _compounding = {'de', 'nl'};

/// Languages whose names are found anywhere in the text.
const _unspaced = {'ja', 'ko', 'zh'};

/// One table's entries, longest name first, with each name's words.
final _sortedTables = <String, List<(MapEntry<String, String>, List<String>)>>{};

List<(MapEntry<String, String>, List<String>)> _sortedTable(String languageCode) =>
    _sortedTables.putIfAbsent(languageCode, () {
      final entries = _tableFor(languageCode).entries.toList()
        ..sort((a, b) => b.key.length.compareTo(a.key.length));
      return [for (final e in entries) (e, _wordsOf(e.key))];
    });

/// Where to look in a sorted table for a word of an ingredient, so a line is
/// not held against every name in it.
class _TableIndex {
  _TableIndex(List<(MapEntry<String, String>, List<String>)> table) {
    for (var i = 0; i < table.length; i++) {
      final words = table[i].$2;
      if (words.isEmpty) continue;
      (byFirstWord[words.first] ??= []).add(i);
      if (words.length == 1) singles.putIfAbsent(words.single, () => i);
    }
  }

  final byFirstWord = <String, List<int>>{};
  final singles = <String, int>{};
}

final _tableIndexes = <String, _TableIndex>{};

/// [word], and what it may be without the ending of a plural.
List<String> _withoutEndings(String word) => [
      word,
      for (final e in _wordEndings)
        if (word.length - e.length >= 3 && word.endsWith(e)) word.substring(0, word.length - e.length),
    ];

/// The entry of [languageCode]'s table that names [ingredient], or null.
MapEntry<String, String>? _translationIn(String ingredient, String languageCode) {
  final table = _sortedTable(languageCode);
  if (table.isEmpty) return null;
  final lower = ingredient.toLowerCase().trim();
  if (_unspaced.contains(languageCode)) {
    for (final (entry, _) in table) {
      if (lower.contains(entry.key)) return entry;
    }
    return null;
  }
  final words = _wordsOf(lower);
  if (words.isEmpty) return null;
  final index = _tableIndexes[languageCode] ??= _TableIndex(table);
  // The first entry of the table that fits, which is the longest name.
  var best = table.length;
  for (var i = 0; i < words.length; i++) {
    for (final start in _withoutEndings(words[i])) {
      for (final at in index.byFirstWord[start] ?? const <int>[]) {
        if (at < best && _hasWordsAt(words, i, table[at].$2)) best = at;
      }
      if (!_compounding.contains(languageCode)) continue;
      final whole = start.length == words[i].length;
      for (var from = whole ? 1 : 0; from < start.length; from++) {
        if (!whole && start.length - from < 3) break;
        final at = index.singles[start.substring(from)];
        if (at != null && at < best) best = at;
      }
    }
  }
  return best < table.length ? table[best].$1 : null;
}

/// Whether [key] is a word of its own, or with a plural ending.
bool _sameWord(String word, String key) =>
    word == key || (key.length >= 3 && _wordEndings.any((e) => word == key + e));

/// Whether [words] hold [keyWords] one after the other from [start] on.
bool _hasWordsAt(List<String> words, int start, List<String> keyWords) {
  if (start + keyWords.length > words.length) return false;
  for (var i = 0; i < keyWords.length; i++) {
    if (!_sameWord(words[start + i], keyWords[i])) return false;
  }
  return true;
}

Map<String, String> _tableFor(String languageCode) => switch (languageCode) {
      'de' => _germanToEnglish,
      'es' => _spanishToEnglish,
      'fr' => _frenchToEnglish,
      'it' => _italianToEnglish,
      'pt' => _portugueseToEnglish,
      'nl' => _dutchToEnglish,
      'pl' => _polishToEnglish,
      'ru' => _russianToEnglish,
      'ja' => _japaneseToEnglish,
      'ko' => _koreanToEnglish,
      'zh' => _chineseToEnglish,
      _ => const <String, String>{},
    };

/// Get all supported translation language codes
List<String> getSupportedTranslationLanguages() {
  return ['de', 'es', 'fr', 'it', 'pt', 'nl', 'pl', 'ru', 'ja', 'ko', 'zh'];
}

/// Check if a language has ingredient translations
bool hasIngredientTranslations(String languageCode) {
  return getSupportedTranslationLanguages().contains(languageCode);
}

// ============================================================
// GERMAN → ENGLISH
// ============================================================
const _germanToEnglish = <String, String>{
  // Flours & Grains
  'mehl': 'flour',
  'weizenmehl': 'all-purpose flour',
  'vollkornmehl': 'whole wheat flour',
  'dinkelmehl': 'spelt flour',
  'roggenmehl': 'rye flour',
  'maismehl': 'cornmeal',
  'hafermehl': 'oat flour',
  'mandelmehl': 'almond flour',
  'kokosmehl': 'coconut flour',
  'reismehl': 'rice flour',
  'buchweizenmehl': 'buckwheat flour',
  'speisestärke': 'cornstarch',
  'kartoffelstärke': 'potato starch',
  'reis': 'rice',
  'haferflocken': 'oats',
  'quinoa': 'quinoa',
  'couscous': 'couscous',
  'bulgur': 'bulgur',
  'grieß': 'semolina',
  'polenta': 'polenta',

  // Dairy
  'milch': 'milk',
  'vollmilch': 'whole milk',
  'magermilch': 'skim milk',
  'buttermilch': 'buttermilk',
  'sahne': 'cream',
  'schlagsahne': 'heavy cream',
  'saure sahne': 'sour cream',
  'schmand': 'sour cream',
  'crème fraîche': 'creme fraiche',
  'joghurt': 'yogurt',
  'griechischer joghurt': 'greek yogurt',
  'butter': 'butter',
  'margarine': 'margarine',
  'käse': 'cheese',
  'parmesan': 'parmesan',
  'mozzarella': 'mozzarella',
  'cheddar': 'cheddar',
  'gouda': 'gouda',
  'feta': 'feta',
  'frischkäse': 'cream cheese',
  'ricotta': 'ricotta',
  'mascarpone': 'mascarpone',
  'quark': 'quark',
  'hüttenkäse': 'cottage cheese',
  'ei': 'egg',
  'eier': 'eggs',
  'eigelb': 'egg yolk',
  'eiweiß': 'egg white',

  // Meats
  'fleisch': 'meat',
  'rindfleisch': 'beef',
  'hackfleisch': 'ground beef',
  'rinderhack': 'ground beef',
  'schweinefleisch': 'pork',
  'schwein': 'pork',
  'schweinehack': 'ground pork',
  'schweinefilet': 'pork tenderloin',
  'rinderfilet': 'beef tenderloin',
  'lammfleisch': 'lamb',
  'kalbfleisch': 'veal',
  'hühnchen': 'chicken',
  'hähnchen': 'chicken',
  'hühnerbrust': 'chicken breast',
  'hähnchenbrust': 'chicken breast',
  'hähnchenkeule': 'chicken thigh',
  'pute': 'turkey',
  'putenbrust': 'turkey breast',
  'ente': 'duck',
  'gans': 'goose',
  'speck': 'bacon',
  'schinken': 'ham',
  'wurst': 'sausage',
  'bratwurst': 'bratwurst',

  // Seafood
  'fisch': 'fish',
  'lachs': 'salmon',
  'thunfisch': 'tuna',
  'kabeljau': 'cod',
  'forelle': 'trout',
  'heilbutt': 'halibut',
  'garnelen': 'shrimp',
  'krabben': 'shrimp',
  'muscheln': 'mussels',
  'tintenfisch': 'squid',
  'oktopus': 'octopus',

  // Vegetables
  'gemüse': 'vegetables',
  'zwiebel': 'onion',
  'zwiebeln': 'onions',
  'knoblauch': 'garlic',
  'knoblauchzehe': 'garlic clove',
  'kartoffel': 'potato',
  'kartoffeln': 'potatoes',
  'süßkartoffel': 'sweet potato',
  'karotte': 'carrot',
  'karotten': 'carrots',
  'möhre': 'carrot',
  'möhren': 'carrots',
  'sellerie': 'celery',
  'staudensellerie': 'celery',
  'knollensellerie': 'celeriac',
  'paprika': 'bell pepper',
  'tomate': 'tomato',
  'tomaten': 'tomatoes',
  'gurke': 'cucumber',
  'zucchini': 'zucchini',
  'aubergine': 'eggplant',
  'brokkoli': 'broccoli',
  'blumenkohl': 'cauliflower',
  'kohl': 'cabbage',
  'rotkohl': 'red cabbage',
  'weißkohl': 'white cabbage',
  'rosenkohl': 'brussels sprouts',
  'spinat': 'spinach',
  'grünkohl': 'kale',
  'mangold': 'swiss chard',
  'salat': 'lettuce',
  'kopfsalat': 'lettuce',
  'eisbergsalat': 'iceberg lettuce',
  'rucola': 'arugula',
  'feldsalat': 'lamb lettuce',
  'mais': 'corn',
  'erbsen': 'peas',
  'bohnen': 'beans',
  'grüne bohnen': 'green beans',
  'kidneybohnen': 'kidney beans',
  'schwarze bohnen': 'black beans',
  'weiße bohnen': 'white beans',
  'kichererbsen': 'chickpeas',
  'linsen': 'lentils',
  'pilze': 'mushrooms',
  'champignons': 'button mushrooms',
  'spargel': 'asparagus',
  'lauch': 'leek',
  'porree': 'leek',
  'frühlingszwiebeln': 'green onions',
  'schalotten': 'shallots',
  'radieschen': 'radish',
  'rote bete': 'beet',
  'kürbis': 'pumpkin',
  'butternut-kürbis': 'butternut squash',
  'hokkaido': 'red kuri squash',
  'avocado': 'avocado',
  'artischocke': 'artichoke',
  'fenchel': 'fennel',
  'ingwer': 'ginger',

  // Fruits
  'obst': 'fruit',
  'apfel': 'apple',
  'äpfel': 'apples',
  'birne': 'pear',
  'birnen': 'pears',
  'banane': 'banana',
  'bananen': 'bananas',
  'orange': 'orange',
  'orangen': 'oranges',
  'zitrone': 'lemon',
  'zitronen': 'lemons',
  'limette': 'lime',
  'grapefruit': 'grapefruit',
  'mandarine': 'mandarin',
  'erdbeere': 'strawberry',
  'erdbeeren': 'strawberries',
  'himbeere': 'raspberry',
  'himbeeren': 'raspberries',
  'blaubeere': 'blueberry',
  'blaubeeren': 'blueberries',
  'heidelbeeren': 'blueberries',
  'brombeere': 'blackberry',
  'brombeeren': 'blackberries',
  'kirsche': 'cherry',
  'kirschen': 'cherries',
  'pflaume': 'plum',
  'pflaumen': 'plums',
  'pfirsich': 'peach',
  'aprikose': 'apricot',
  'nektarine': 'nectarine',
  'mango': 'mango',
  'ananas': 'pineapple',
  'kiwi': 'kiwi',
  'melone': 'melon',
  'wassermelone': 'watermelon',
  'honigmelone': 'honeydew melon',
  'weintraube': 'grape',
  'weintrauben': 'grapes',
  'rosinen': 'raisins',
  'datteln': 'dates',
  'feigen': 'figs',
  'granatapfel': 'pomegranate',
  'kokosnuss': 'coconut',

  // Herbs & Spices
  'kräuter': 'herbs',
  'petersilie': 'parsley',
  'basilikum': 'basil',
  'oregano': 'oregano',
  'thymian': 'thyme',
  'rosmarin': 'rosemary',
  'salbei': 'sage',
  'minze': 'mint',
  'dill': 'dill',
  'schnittlauch': 'chives',
  'koriander': 'cilantro',
  'lorbeerblatt': 'bay leaf',
  'lorbeerblätter': 'bay leaves',
  'salz': 'salt',
  'pfeffer': 'pepper',
  'schwarzer pfeffer': 'black pepper',
  'weißer pfeffer': 'white pepper',
  'paprikapulver': 'paprika',
  'chilipulver': 'chili powder',
  'cayennepfeffer': 'cayenne pepper',
  'kurkuma': 'turmeric',
  'kreuzkümmel': 'cumin',
  'kümmel': 'caraway',
  'zimt': 'cinnamon',
  'muskatnuss': 'nutmeg',
  'nelken': 'cloves',
  'kardamom': 'cardamom',
  'anis': 'anise',
  'sternanis': 'star anise',
  'vanille': 'vanilla',
  'vanilleschote': 'vanilla bean',
  'safran': 'saffron',
  'currypulver': 'curry powder',

  // Oils & Fats
  'öl': 'oil',
  'olivenöl': 'olive oil',
  'sonnenblumenöl': 'sunflower oil',
  'rapsöl': 'canola oil',
  'sesamöl': 'sesame oil',
  'kokosöl': 'coconut oil',
  'erdnussöl': 'peanut oil',
  'pflanzenöl': 'vegetable oil',
  'schmalz': 'lard',

  // Sweeteners
  'zucker': 'sugar',
  'puderzucker': 'powdered sugar',
  'brauner zucker': 'brown sugar',
  'honig': 'honey',
  'ahornsirup': 'maple syrup',
  'agavensirup': 'agave syrup',
  'melasse': 'molasses',
  'stevia': 'stevia',

  // Baking
  'backpulver': 'baking powder',
  'natron': 'baking soda',
  'hefe': 'yeast',
  'trockenhefe': 'dry yeast',
  'gelatine': 'gelatin',
  'kakaopulver': 'cocoa powder',
  'schokolade': 'chocolate',
  'zartbitterschokolade': 'dark chocolate',
  'vollmilchschokolade': 'milk chocolate',
  'weiße schokolade': 'white chocolate',
  'schokoladenchips': 'chocolate chips',

  // Nuts & Seeds
  'nüsse': 'nuts',
  'mandeln': 'almonds',
  'walnüsse': 'walnuts',
  'haselnüsse': 'hazelnuts',
  'cashewkerne': 'cashews',
  'erdnüsse': 'peanuts',
  'pistazien': 'pistachios',
  'pinienkerne': 'pine nuts',
  'paranüsse': 'brazil nuts',
  'pekannüsse': 'pecans',
  'macadamianüsse': 'macadamia nuts',
  'samen': 'seeds',
  'sesam': 'sesame seeds',
  'sonnenblumenkerne': 'sunflower seeds',
  'kürbiskerne': 'pumpkin seeds',
  'leinsamen': 'flax seeds',
  'chiasamen': 'chia seeds',
  'mohnsamen': 'poppy seeds',

  // Condiments & Sauces
  'senf': 'mustard',
  'ketchup': 'ketchup',
  'mayonnaise': 'mayonnaise',
  'sojasoße': 'soy sauce',
  'essig': 'vinegar',
  'balsamico': 'balsamic vinegar',
  'weißweinessig': 'white wine vinegar',
  'apfelessig': 'apple cider vinegar',
  'worcestersoße': 'worcestershire sauce',
  'tabasco': 'hot sauce',
  'sriracha': 'sriracha',
  'tahini': 'tahini',
  'erdnussbutter': 'peanut butter',
  'mandelbutter': 'almond butter',
  'marmelade': 'jam',
  'tomatenmark': 'tomato paste',
  'passierte tomaten': 'tomato puree',
  'tomatensauce': 'tomato sauce',
  'pesto': 'pesto',

  // Beverages & Liquids
  'wasser': 'water',
  'brühe': 'broth',
  'gemüsebrühe': 'vegetable broth',
  'hühnerbrühe': 'chicken broth',
  'rinderbrühe': 'beef broth',
  'wein': 'wine',
  'weißwein': 'white wine',
  'rotwein': 'red wine',
  'bier': 'beer',
  'kaffee': 'coffee',
  'tee': 'tea',
  'kokosmilch': 'coconut milk',
  'mandelmilch': 'almond milk',
  'hafermilch': 'oat milk',
  'sojamilch': 'soy milk',

  // Tofu & Plant-Based
  'tofu': 'tofu',
  'seitan': 'seitan',
  'tempeh': 'tempeh',

  // Bread & Pasta
  'brot': 'bread',
  'weißbrot': 'white bread',
  'vollkornbrot': 'whole grain bread',
  'brötchen': 'bread roll',
  'baguette': 'baguette',
  'ciabatta': 'ciabatta',
  'nudeln': 'pasta',
  'spaghetti': 'spaghetti',
  'penne': 'penne',
  'fusilli': 'fusilli',
  'tagliatelle': 'tagliatelle',
  'lasagneplatten': 'lasagna noodles',
  'eiernudeln': 'egg noodles',
  'reisnudeln': 'rice noodles',
};

// ============================================================
// SPANISH → ENGLISH
// ============================================================
const _spanishToEnglish = <String, String>{
  // Flours & Grains
  'harina': 'flour',
  'harina de trigo': 'all-purpose flour',
  'harina integral': 'whole wheat flour',
  'harina de maíz': 'cornmeal',
  'maicena': 'cornstarch',
  'fécula': 'starch',
  'arroz': 'rice',
  'avena': 'oats',
  'quinoa': 'quinoa',
  'cuscús': 'couscous',

  // Dairy
  'leche': 'milk',
  'leche entera': 'whole milk',
  'leche desnatada': 'skim milk',
  'nata': 'cream',
  'crema': 'cream',
  'crema agria': 'sour cream',
  'yogur': 'yogurt',
  'yogur griego': 'greek yogurt',
  'mantequilla': 'butter',
  'margarina': 'margarine',
  'queso': 'cheese',
  'queso parmesano': 'parmesan',
  'mozzarella': 'mozzarella',
  'queso crema': 'cream cheese',
  'queso cottage': 'cottage cheese',
  'huevo': 'egg',
  'huevos': 'eggs',
  'yema': 'egg yolk',
  'clara': 'egg white',

  // Meats
  'carne': 'meat',
  'carne de res': 'beef',
  'carne molida': 'ground beef',
  'carne de cerdo': 'pork',
  'cerdo': 'pork',
  'cordero': 'lamb',
  'ternera': 'veal',
  'pollo': 'chicken',
  'pechuga de pollo': 'chicken breast',
  'muslo de pollo': 'chicken thigh',
  'pavo': 'turkey',
  'pato': 'duck',
  'tocino': 'bacon',
  'jamón': 'ham',
  'salchicha': 'sausage',
  'chorizo': 'chorizo',

  // Seafood
  'pescado': 'fish',
  'salmón': 'salmon',
  'atún': 'tuna',
  'bacalao': 'cod',
  'trucha': 'trout',
  'camarones': 'shrimp',
  'gambas': 'shrimp',
  'langostinos': 'prawns',
  'mejillones': 'mussels',
  'almejas': 'clams',
  'pulpo': 'octopus',
  'calamar': 'squid',
  'mariscos': 'seafood',

  // Vegetables
  'verduras': 'vegetables',
  'cebolla': 'onion',
  'cebollas': 'onions',
  'ajo': 'garlic',
  'diente de ajo': 'garlic clove',
  'papa': 'potato',
  'papas': 'potatoes',
  'patata': 'potato',
  'patatas': 'potatoes',
  'camote': 'sweet potato',
  'batata': 'sweet potato',
  'zanahoria': 'carrot',
  'zanahorias': 'carrots',
  'apio': 'celery',
  'pimiento': 'bell pepper',
  'pimiento rojo': 'red bell pepper',
  'pimiento verde': 'green bell pepper',
  'chile': 'chili pepper',
  'jalapeño': 'jalapeno',
  'tomate': 'tomato',
  'tomates': 'tomatoes',
  'jitomate': 'tomato',
  'pepino': 'cucumber',
  'calabacín': 'zucchini',
  'calabaza': 'squash',
  'berenjena': 'eggplant',
  'brócoli': 'broccoli',
  'coliflor': 'cauliflower',
  'repollo': 'cabbage',
  'col': 'cabbage',
  'espinaca': 'spinach',
  'espinacas': 'spinach',
  'lechuga': 'lettuce',
  'rúcula': 'arugula',
  'maíz': 'corn',
  'elote': 'corn',
  'chícharos': 'peas',
  'guisantes': 'peas',
  'frijoles': 'beans',
  'habichuelas': 'beans',
  'judías': 'beans',
  'judías verdes': 'green beans',
  'ejotes': 'green beans',
  'frijoles negros': 'black beans',
  'frijoles rojos': 'kidney beans',
  'garbanzos': 'chickpeas',
  'lentejas': 'lentils',
  'champiñones': 'mushrooms',
  'hongos': 'mushrooms',
  'setas': 'mushrooms',
  'espárragos': 'asparagus',
  'puerro': 'leek',
  'cebollín': 'green onions',
  'cebolleta': 'green onions',
  'rábano': 'radish',
  'remolacha': 'beet',
  'betabel': 'beet',
  'aguacate': 'avocado',
  'palta': 'avocado',
  'alcachofa': 'artichoke',
  'jengibre': 'ginger',

  // Fruits
  'fruta': 'fruit',
  'frutas': 'fruits',
  'manzana': 'apple',
  'manzanas': 'apples',
  'pera': 'pear',
  'plátano': 'banana',
  'banana': 'banana',
  'naranja': 'orange',
  'naranjas': 'oranges',
  'limón': 'lemon',
  'lima': 'lime',
  'toronja': 'grapefruit',
  'pomelo': 'grapefruit',
  'mandarina': 'mandarin',
  'fresa': 'strawberry',
  'fresas': 'strawberries',
  'frambuesa': 'raspberry',
  'frambuesas': 'raspberries',
  'arándano': 'blueberry',
  'arándanos': 'blueberries',
  'mora': 'blackberry',
  'cereza': 'cherry',
  'cerezas': 'cherries',
  'ciruela': 'plum',
  'durazno': 'peach',
  'melocotón': 'peach',
  'albaricoque': 'apricot',
  'mango': 'mango',
  'piña': 'pineapple',
  'kiwi': 'kiwi',
  'melón': 'melon',
  'sandía': 'watermelon',
  'uva': 'grape',
  'uvas': 'grapes',
  'pasas': 'raisins',
  'dátiles': 'dates',
  'higos': 'figs',
  'granada': 'pomegranate',
  'coco': 'coconut',

  // Herbs & Spices
  'hierbas': 'herbs',
  'perejil': 'parsley',
  'albahaca': 'basil',
  'orégano': 'oregano',
  'tomillo': 'thyme',
  'romero': 'rosemary',
  'salvia': 'sage',
  'menta': 'mint',
  'hierbabuena': 'mint',
  'eneldo': 'dill',
  'cebollino': 'chives',
  'cilantro': 'cilantro',
  'laurel': 'bay leaf',
  'hoja de laurel': 'bay leaf',
  'sal': 'salt',
  'pimienta': 'pepper',
  'pimienta negra': 'black pepper',
  'pimentón': 'paprika',
  'chile en polvo': 'chili powder',
  'cayena': 'cayenne pepper',
  'cúrcuma': 'turmeric',
  'comino': 'cumin',
  'canela': 'cinnamon',
  'nuez moscada': 'nutmeg',
  'clavo': 'cloves',
  'cardamomo': 'cardamom',
  'anís': 'anise',
  'vainilla': 'vanilla',
  'azafrán': 'saffron',
  'curry': 'curry powder',

  // Oils & Fats
  'aceite': 'oil',
  'aceite de oliva': 'olive oil',
  'aceite de girasol': 'sunflower oil',
  'aceite de coco': 'coconut oil',
  'aceite vegetal': 'vegetable oil',
  'manteca': 'lard',

  // Sweeteners
  'azúcar': 'sugar',
  'azúcar glass': 'powdered sugar',
  'azúcar moreno': 'brown sugar',
  'miel': 'honey',
  'jarabe de arce': 'maple syrup',
  'melaza': 'molasses',

  // Baking
  'polvo de hornear': 'baking powder',
  'levadura': 'yeast',
  'bicarbonato': 'baking soda',
  'gelatina': 'gelatin',
  'cacao': 'cocoa powder',
  'chocolate': 'chocolate',
  'chocolate negro': 'dark chocolate',
  'chocolate con leche': 'milk chocolate',
  'chocolate blanco': 'white chocolate',
  'chispas de chocolate': 'chocolate chips',

  // Nuts & Seeds
  'nueces': 'nuts',
  'almendras': 'almonds',
  'nuez': 'walnut',
  'avellanas': 'hazelnuts',
  'anacardos': 'cashews',
  'cacahuetes': 'peanuts',
  'maní': 'peanuts',
  'pistachos': 'pistachios',
  'piñones': 'pine nuts',
  'semillas': 'seeds',
  'semillas de sésamo': 'sesame seeds',
  'ajonjolí': 'sesame seeds',
  'semillas de girasol': 'sunflower seeds',
  'semillas de calabaza': 'pumpkin seeds',
  'linaza': 'flax seeds',
  'semillas de chía': 'chia seeds',

  // Condiments & Sauces
  'mostaza': 'mustard',
  'ketchup': 'ketchup',
  'mayonesa': 'mayonnaise',
  'salsa de soya': 'soy sauce',
  'salsa de soja': 'soy sauce',
  'vinagre': 'vinegar',
  'vinagre balsámico': 'balsamic vinegar',
  'salsa inglesa': 'worcestershire sauce',
  'salsa picante': 'hot sauce',
  'tahini': 'tahini',
  'crema de cacahuete': 'peanut butter',
  'mantequilla de maní': 'peanut butter',
  'mermelada': 'jam',
  'pasta de tomate': 'tomato paste',
  'puré de tomate': 'tomato puree',
  'salsa de tomate': 'tomato sauce',
  'pesto': 'pesto',

  // Beverages & Liquids
  'agua': 'water',
  'caldo': 'broth',
  'caldo de verduras': 'vegetable broth',
  'caldo de pollo': 'chicken broth',
  'caldo de res': 'beef broth',
  'vino': 'wine',
  'vino blanco': 'white wine',
  'vino tinto': 'red wine',
  'cerveza': 'beer',
  'café': 'coffee',
  'té': 'tea',
  'leche de coco': 'coconut milk',
  'leche de almendras': 'almond milk',
  'leche de avena': 'oat milk',
  'leche de soja': 'soy milk',

  // Tofu & Plant-Based
  'tofu': 'tofu',
  'seitán': 'seitan',
  'tempeh': 'tempeh',

  // Bread & Pasta
  'pan': 'bread',
  'pan blanco': 'white bread',
  'pan integral': 'whole grain bread',
  'panecillo': 'bread roll',
  'pasta': 'pasta',
  'fideos': 'noodles',
  'espagueti': 'spaghetti',
  'tallarines': 'noodles',
};

// ============================================================
// FRENCH → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _frenchToEnglish = <String, String>{
  'maïs': 'corn',
  'fécule de maïs': 'cornstarch',
  'farine': 'flour',
  'lait': 'milk',
  'beurre': 'butter',
  'oeuf': 'egg',
  'oeufs': 'eggs',
  'sucre': 'sugar',
  'sel': 'salt',
  'poivre': 'pepper',
  'huile': 'oil',
  'huile d\'olive': 'olive oil',
  'oignon': 'onion',
  'ail': 'garlic',
  'pomme de terre': 'potato',
  'carotte': 'carrot',
  'tomate': 'tomato',
  'poulet': 'chicken',
  'boeuf': 'beef',
  'porc': 'pork',
  'poisson': 'fish',
  'fromage': 'cheese',
  'crème': 'cream',
  'yaourt': 'yogurt',
  'pain': 'bread',
  'riz': 'rice',
  'pâtes': 'pasta',
  'eau': 'water',
  'vin': 'wine',
  'citron': 'lemon',
  'orange': 'orange',
  'pomme': 'apple',
  'banane': 'banana',
  'fraise': 'strawberry',
  'chocolat': 'chocolate',
  'vanille': 'vanilla',
  'cannelle': 'cinnamon',
  'persil': 'parsley',
  'basilic': 'basil',
  'thym': 'thyme',
  'romarin': 'rosemary',
};

// ============================================================
// ITALIAN → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _italianToEnglish = <String, String>{
  'mais': 'corn',
  'amido di mais': 'cornstarch',
  'farina': 'flour',
  'latte': 'milk',
  'burro': 'butter',
  'uovo': 'egg',
  'uova': 'eggs',
  'zucchero': 'sugar',
  'sale': 'salt',
  'pepe': 'pepper',
  'olio': 'oil',
  'olio d\'oliva': 'olive oil',
  'cipolla': 'onion',
  'aglio': 'garlic',
  'patata': 'potato',
  'carota': 'carrot',
  'pomodoro': 'tomato',
  'pollo': 'chicken',
  'manzo': 'beef',
  'maiale': 'pork',
  'pesce': 'fish',
  'formaggio': 'cheese',
  'parmigiano': 'parmesan',
  'mozzarella': 'mozzarella',
  'ricotta': 'ricotta',
  'panna': 'cream',
  'yogurt': 'yogurt',
  'pane': 'bread',
  'riso': 'rice',
  'pasta': 'pasta',
  'spaghetti': 'spaghetti',
  'acqua': 'water',
  'vino': 'wine',
  'limone': 'lemon',
  'arancia': 'orange',
  'mela': 'apple',
  'banana': 'banana',
  'fragola': 'strawberry',
  'cioccolato': 'chocolate',
  'vaniglia': 'vanilla',
  'cannella': 'cinnamon',
  'prezzemolo': 'parsley',
  'basilico': 'basil',
  'timo': 'thyme',
  'rosmarino': 'rosemary',
};

// ============================================================
// PORTUGUESE → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _portugueseToEnglish = <String, String>{
  'milho': 'corn',
  'amido de milho': 'cornstarch',
  'farinha': 'flour',
  'leite': 'milk',
  'manteiga': 'butter',
  'ovo': 'egg',
  'ovos': 'eggs',
  'açúcar': 'sugar',
  'sal': 'salt',
  'pimenta': 'pepper',
  'azeite': 'olive oil',
  'óleo': 'oil',
  'cebola': 'onion',
  'alho': 'garlic',
  'batata': 'potato',
  'cenoura': 'carrot',
  'tomate': 'tomato',
  'frango': 'chicken',
  'carne': 'beef',
  'porco': 'pork',
  'peixe': 'fish',
  'queijo': 'cheese',
  'nata': 'cream',
  'iogurte': 'yogurt',
  'pão': 'bread',
  'arroz': 'rice',
  'massa': 'pasta',
  'água': 'water',
  'vinho': 'wine',
  'limão': 'lemon',
  'laranja': 'orange',
  'maçã': 'apple',
  'banana': 'banana',
  'morango': 'strawberry',
  'chocolate': 'chocolate',
  'baunilha': 'vanilla',
  'canela': 'cinnamon',
  'salsa': 'parsley',
  'manjericão': 'basil',
};

// ============================================================
// DUTCH → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _dutchToEnglish = <String, String>{
  'maïs': 'corn',
  'maïzena': 'cornstarch',
  'bloem': 'flour',
  'melk': 'milk',
  'boter': 'butter',
  'ei': 'egg',
  'eieren': 'eggs',
  'suiker': 'sugar',
  'zout': 'salt',
  'peper': 'pepper',
  'olie': 'oil',
  'olijfolie': 'olive oil',
  'ui': 'onion',
  'uien': 'onions',
  'knoflook': 'garlic',
  'aardappel': 'potato',
  'wortel': 'carrot',
  'tomaat': 'tomato',
  'kip': 'chicken',
  'rundvlees': 'beef',
  'varkensvlees': 'pork',
  'vis': 'fish',
  'kaas': 'cheese',
  'room': 'cream',
  'yoghurt': 'yogurt',
  'brood': 'bread',
  'rijst': 'rice',
  'pasta': 'pasta',
  'water': 'water',
  'wijn': 'wine',
  'citroen': 'lemon',
  'sinaasappel': 'orange',
  'appel': 'apple',
  'banaan': 'banana',
  'aardbei': 'strawberry',
  'chocolade': 'chocolate',
  'vanille': 'vanilla',
  'kaneel': 'cinnamon',
  'peterselie': 'parsley',
  'basilicum': 'basil',
};

// ============================================================
// POLISH → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _polishToEnglish = <String, String>{
  'kukurydza': 'corn',
  'skrobia kukurydziana': 'cornstarch',
  'mąka': 'flour',
  'mleko': 'milk',
  'masło': 'butter',
  'jajko': 'egg',
  'jajka': 'eggs',
  'cukier': 'sugar',
  'sól': 'salt',
  'pieprz': 'pepper',
  'olej': 'oil',
  'oliwa': 'olive oil',
  'cebula': 'onion',
  'czosnek': 'garlic',
  'ziemniak': 'potato',
  'marchew': 'carrot',
  'pomidor': 'tomato',
  'kurczak': 'chicken',
  'wołowina': 'beef',
  'wieprzowina': 'pork',
  'ryba': 'fish',
  'ser': 'cheese',
  'śmietana': 'cream',
  'jogurt': 'yogurt',
  'chleb': 'bread',
  'ryż': 'rice',
  'makaron': 'pasta',
  'woda': 'water',
  'wino': 'wine',
  'cytryna': 'lemon',
  'pomarańcza': 'orange',
  'jabłko': 'apple',
  'banan': 'banana',
  'truskawka': 'strawberry',
  'czekolada': 'chocolate',
  'wanilia': 'vanilla',
  'cynamon': 'cinnamon',
  'pietruszka': 'parsley',
  'bazylia': 'basil',
};

// ============================================================
// RUSSIAN → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _russianToEnglish = <String, String>{
  'кукуруза': 'corn',
  'кукурузный крахмал': 'cornstarch',
  'мука': 'flour',
  'молоко': 'milk',
  'масло': 'butter',
  'яйцо': 'egg',
  'яйца': 'eggs',
  'сахар': 'sugar',
  'соль': 'salt',
  'перец': 'pepper',
  'масло растительное': 'vegetable oil',
  'оливковое масло': 'olive oil',
  'лук': 'onion',
  'чеснок': 'garlic',
  'картофель': 'potato',
  'морковь': 'carrot',
  'помидор': 'tomato',
  'курица': 'chicken',
  'говядина': 'beef',
  'свинина': 'pork',
  'рыба': 'fish',
  'сыр': 'cheese',
  'сливки': 'cream',
  'сметана': 'sour cream',
  'йогурт': 'yogurt',
  'хлеб': 'bread',
  'рис': 'rice',
  'макароны': 'pasta',
  'вода': 'water',
  'вино': 'wine',
  'лимон': 'lemon',
  'апельсин': 'orange',
  'яблоко': 'apple',
  'банан': 'banana',
  'клубника': 'strawberry',
  'шоколад': 'chocolate',
  'ваниль': 'vanilla',
  'корица': 'cinnamon',
  'петрушка': 'parsley',
  'базилик': 'basil',
};

// ============================================================
// JAPANESE → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _japaneseToEnglish = <String, String>{
  'とうもろこし': 'corn',
  'トウモロコシ': 'corn',
  'コーンスターチ': 'cornstarch',
  '小麦粉': 'flour',
  '牛乳': 'milk',
  'バター': 'butter',
  '卵': 'egg',
  '砂糖': 'sugar',
  '塩': 'salt',
  'こしょう': 'pepper',
  '胡椒': 'pepper',
  '油': 'oil',
  'オリーブオイル': 'olive oil',
  '玉ねぎ': 'onion',
  'にんにく': 'garlic',
  'じゃがいも': 'potato',
  'にんじん': 'carrot',
  'トマト': 'tomato',
  '鶏肉': 'chicken',
  '牛肉': 'beef',
  '豚肉': 'pork',
  '魚': 'fish',
  'チーズ': 'cheese',
  'クリーム': 'cream',
  'ヨーグルト': 'yogurt',
  'パン': 'bread',
  '米': 'rice',
  'ご飯': 'rice',
  'パスタ': 'pasta',
  '水': 'water',
  'ワイン': 'wine',
  'レモン': 'lemon',
  'オレンジ': 'orange',
  'りんご': 'apple',
  'バナナ': 'banana',
  'いちご': 'strawberry',
  'チョコレート': 'chocolate',
  'バニラ': 'vanilla',
  'シナモン': 'cinnamon',
  '醤油': 'soy sauce',
  'みそ': 'miso',
  '味噌': 'miso',
  '豆腐': 'tofu',
};

// ============================================================
// KOREAN → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _koreanToEnglish = <String, String>{
  '옥수수': 'corn',
  '옥수수 전분': 'cornstarch',
  '밀가루': 'flour',
  '우유': 'milk',
  '버터': 'butter',
  '계란': 'egg',
  '달걀': 'egg',
  '설탕': 'sugar',
  '소금': 'salt',
  '후추': 'pepper',
  '기름': 'oil',
  '올리브유': 'olive oil',
  '양파': 'onion',
  '마늘': 'garlic',
  '감자': 'potato',
  '당근': 'carrot',
  '토마토': 'tomato',
  '닭고기': 'chicken',
  '소고기': 'beef',
  '돼지고기': 'pork',
  '생선': 'fish',
  '치즈': 'cheese',
  '크림': 'cream',
  '요거트': 'yogurt',
  '빵': 'bread',
  '밥': 'rice',
  '쌀': 'rice',
  '파스타': 'pasta',
  '물': 'water',
  '와인': 'wine',
  '레몬': 'lemon',
  '오렌지': 'orange',
  '사과': 'apple',
  '바나나': 'banana',
  '딸기': 'strawberry',
  '초콜릿': 'chocolate',
  '바닐라': 'vanilla',
  '계피': 'cinnamon',
  '간장': 'soy sauce',
  '된장': 'miso',
  '두부': 'tofu',
  '김치': 'kimchi',
};

// ============================================================
// CHINESE → ENGLISH (Placeholder - expand as needed)
// ============================================================
const _chineseToEnglish = <String, String>{
  '玉米': 'corn',
  '玉米淀粉': 'cornstarch',
  '玉米粉': 'cornmeal',
  '面粉': 'flour',
  '牛奶': 'milk',
  '黄油': 'butter',
  '鸡蛋': 'egg',
  '糖': 'sugar',
  '盐': 'salt',
  '胡椒': 'pepper',
  '油': 'oil',
  '橄榄油': 'olive oil',
  '洋葱': 'onion',
  '大蒜': 'garlic',
  '蒜': 'garlic',
  '土豆': 'potato',
  '马铃薯': 'potato',
  '胡萝卜': 'carrot',
  '番茄': 'tomato',
  '西红柿': 'tomato',
  '鸡肉': 'chicken',
  '牛肉': 'beef',
  '猪肉': 'pork',
  '鱼': 'fish',
  '奶酪': 'cheese',
  '奶油': 'cream',
  '酸奶': 'yogurt',
  '面包': 'bread',
  '米饭': 'rice',
  '米': 'rice',
  '意大利面': 'pasta',
  '水': 'water',
  '葡萄酒': 'wine',
  '柠檬': 'lemon',
  '橙子': 'orange',
  '苹果': 'apple',
  '香蕉': 'banana',
  '草莓': 'strawberry',
  '巧克力': 'chocolate',
  '香草': 'vanilla',
  '肉桂': 'cinnamon',
  '酱油': 'soy sauce',
  '豆腐': 'tofu',
  '姜': 'ginger',
  '葱': 'green onion',
};