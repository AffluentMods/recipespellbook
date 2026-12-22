import '../l10n/app_localizations.dart';

/// Allergen enum - Big 9 + EU allergens + Extended
enum Allergen {
  // Big 9 (US FDA)
  milk('milk', '🥛', 'Milk & Dairy'),
  eggs('eggs', '🥚', 'Eggs'),
  fish('fish', '🐟', 'Fish'),
  shellfish('shellfish', '🦐', 'Shellfish'),
  treeNuts('tree_nuts', '🌰', 'Tree Nuts'),
  peanuts('peanuts', '🥜', 'Peanuts'),
  wheat('wheat', '🌾', 'Wheat'),
  soy('soy', '🫘', 'Soy'),
  sesame('sesame', '⚪', 'Sesame'),

  // EU Additional
  mustard('mustard', '🟡', 'Mustard'),
  celery('celery', '🥬', 'Celery'),
  lupin('lupin', '🌸', 'Lupin'),
  mollusks('mollusks', '🦪', 'Mollusks'),
  sulfites('sulfites', '🍷', 'Sulfites'),

  // Extended
  gluten('gluten', '🍞', 'Gluten'),
  corn('corn', '🌽', 'Corn'),
  nightshades('nightshades', '🍅', 'Nightshades'),
  chocolate('chocolate', '🍫', 'Chocolate & Cocoa'),
  caffeine('caffeine', '☕', 'Caffeine'),
  alcohol('alcohol', '🍺', 'Alcohol'),
  citrus('citrus', '🍊', 'Citrus'),
  stoneFruits('stone_fruits', '🍑', 'Stone Fruits'),
  coconut('coconut', '🥥', 'Coconut'),
  garlic('garlic', '🧄', 'Garlic'),
  onion('onion', '🧅', 'Onion'),
  mushrooms('mushrooms', '🍄', 'Mushrooms'),
  avocado('avocado', '🥑', 'Avocado'),
  banana('banana', '🍌', 'Banana'),
  kiwi('kiwi', '🥝', 'Kiwi'),
  latexFoods('latex_foods', '🧤', 'Latex Cross-Reactive'),
  fodmap('fodmap', '🫃', 'High FODMAP'),
  histamine('histamine', '🔴', 'High Histamine'),
  salicylates('salicylates', '💊', 'Salicylates'),
  msg('msg', '🧂', 'MSG'),
  redMeat('red_meat', '🥩', 'Red Meat (Alpha-gal)'),
  gelatin('gelatin', '🍮', 'Gelatin');

  final String key;
  final String emoji;
  final String displayName;

  const Allergen(this.key, this.emoji, this.displayName);

  /// Get allergen from key string
  static Allergen? fromKey(String key) {
    try {
      return Allergen.values.firstWhere((a) => a.key == key);
    } catch (_) {
      return null;
    }
  }

  /// Get localized name
  String getLocalizedName(AppLocalizations l10n) {
    switch (this) {
      case Allergen.milk: return l10n.allergenMilk;
      case Allergen.eggs: return l10n.allergenEggs;
      case Allergen.fish: return l10n.allergenFish;
      case Allergen.shellfish: return l10n.allergenShellfish;
      case Allergen.treeNuts: return l10n.allergenTreeNuts;
      case Allergen.peanuts: return l10n.allergenPeanuts;
      case Allergen.wheat: return l10n.allergenWheat;
      case Allergen.soy: return l10n.allergenSoy;
      case Allergen.sesame: return l10n.allergenSesame;
      case Allergen.mustard: return l10n.allergenMustard;
      case Allergen.celery: return l10n.allergenCelery;
      case Allergen.lupin: return l10n.allergenLupin;
      case Allergen.mollusks: return l10n.allergenMollusks;
      case Allergen.sulfites: return l10n.allergenSulfites;
      case Allergen.gluten: return l10n.allergenGluten;
      case Allergen.corn: return l10n.allergenCorn;
      case Allergen.nightshades: return l10n.allergenNightshades;
      case Allergen.chocolate: return l10n.allergenChocolate;
      case Allergen.caffeine: return l10n.allergenCaffeine;
      case Allergen.alcohol: return l10n.allergenAlcohol;
      case Allergen.citrus: return l10n.allergenCitrus;
      case Allergen.stoneFruits: return l10n.allergenStoneFruits;
      case Allergen.coconut: return l10n.allergenCoconut;
      case Allergen.garlic: return l10n.allergenGarlic;
      case Allergen.onion: return l10n.allergenOnion;
      case Allergen.mushrooms: return l10n.allergenMushrooms;
      case Allergen.avocado: return l10n.allergenAvocado;
      case Allergen.banana: return l10n.allergenBanana;
      case Allergen.kiwi: return l10n.allergenKiwi;
      case Allergen.latexFoods: return l10n.allergenLatexFoods;
      case Allergen.fodmap: return l10n.allergenFodmap;
      case Allergen.histamine: return l10n.allergenHistamine;
      case Allergen.salicylates: return l10n.allergenSalicylates;
      case Allergen.msg: return l10n.allergenMsg;
      case Allergen.redMeat: return l10n.allergenRedMeat;
      case Allergen.gelatin: return l10n.allergenGelatin;
    }
  }

  /// Get description
  String get description {
    switch (this) {
      case Allergen.milk: return 'Includes all dairy products like cheese, yogurt, butter, and cream';
      case Allergen.eggs: return 'Includes whole eggs and any products containing eggs';
      case Allergen.fish: return 'Includes all fin fish like salmon, tuna, cod, and fish-based sauces';
      case Allergen.shellfish: return 'Includes crustaceans (shrimp, crab, lobster) and mollusks';
      case Allergen.treeNuts: return 'Includes almonds, cashews, walnuts, pecans, and other tree nuts';
      case Allergen.peanuts: return 'Includes peanuts and peanut-derived products';
      case Allergen.wheat: return 'Includes wheat flour and wheat-based products';
      case Allergen.soy: return 'Includes soybeans and soy-derived products like tofu and soy sauce';
      case Allergen.sesame: return 'Includes sesame seeds, tahini, and sesame oil';
      case Allergen.mustard: return 'Includes mustard seeds, powder, and prepared mustard';
      case Allergen.celery: return 'Includes celery stalks, leaves, seeds, and celeriac';
      case Allergen.lupin: return 'Includes lupin seeds and lupin flour';
      case Allergen.mollusks: return 'Includes squid, octopus, snails, clams, mussels, oysters';
      case Allergen.sulfites: return 'Includes sulfur dioxide and sulfite preservatives';
      case Allergen.gluten: return 'Includes wheat, barley, rye, and related grains';
      case Allergen.corn: return 'Includes corn and corn-derived products like corn syrup';
      case Allergen.nightshades: return 'Includes tomatoes, potatoes, peppers, and eggplant';
      case Allergen.chocolate: return 'Includes cocoa, cacao, and all chocolate products';
      case Allergen.caffeine: return 'Includes coffee, tea, and caffeinated beverages';
      case Allergen.alcohol: return 'Includes wine, beer, spirits, and cooking alcohol';
      case Allergen.citrus: return 'Includes lemons, limes, oranges, and other citrus fruits';
      case Allergen.stoneFruits: return 'Includes peaches, plums, cherries, and apricots';
      case Allergen.coconut: return 'Includes coconut meat, milk, oil, and flour';
      case Allergen.garlic: return 'Includes fresh garlic and garlic powder';
      case Allergen.onion: return 'Includes onions, shallots, leeks, and related alliums';
      case Allergen.mushrooms: return 'Includes all types of edible fungi';
      case Allergen.avocado: return 'Includes avocado and guacamole';
      case Allergen.banana: return 'Includes bananas and plantains';
      case Allergen.kiwi: return 'Includes kiwifruit';
      case Allergen.latexFoods: return 'Foods that cross-react with latex allergy';
      case Allergen.fodmap: return 'High FODMAP foods that may cause digestive issues';
      case Allergen.histamine: return 'Foods high in histamine or that trigger histamine release';
      case Allergen.salicylates: return 'Foods high in salicylates';
      case Allergen.msg: return 'Monosodium glutamate and related glutamates';
      case Allergen.redMeat: return 'For alpha-gal syndrome: beef, pork, lamb, and mammalian meat';
      case Allergen.gelatin: return 'Animal-derived gelatin in foods and supplements';
    }
  }
}

/// Match type for allergen detection
enum AllergenMatchType {
  definite, // Direct match (e.g., "milk" in ingredients)
  possible, // Indirect match (e.g., "may contain" or derivative)
}
