import 'text_normalize.dart';

/// Guesses where a recipe belongs from its title, for one-tap filing. Only
/// words that say it outright count, so a recipe can have no suggestion.
abstract final class CategorySuggestions {
  static const _categories = <String, List<String>>{
    'soup': ['soup', 'stew', 'chowder', 'broth', 'bisque', 'ramen', 'suppe', 'eintopf', 'sopa', 'soupe', 'zuppa', 'minestrone', 'zupa'],
    'salad': ['salad', 'slaw', 'salat', 'ensalada', 'salade', 'insalata', 'salada', 'salatka'],
    'pasta': ['pasta', 'spaghetti', 'lasagna', 'lasagne', 'penne', 'macaroni', 'gnocchi', 'ravioli', 'linguine', 'fettuccine', 'carbonara', 'noodle', 'noodles', 'nudeln'],
    'burrito-taco': ['taco', 'tacos', 'burrito', 'burritos', 'quesadilla', 'quesadillas', 'enchilada', 'enchiladas', 'fajita', 'fajitas'],
    'sandwich': ['sandwich', 'sandwiches', 'burger', 'burgers', 'panini', 'wrap', 'wraps', 'toastie', 'bocadillo'],
    'muffin': ['muffin', 'muffins', 'cupcake', 'cupcakes'],
    'bread': ['bread', 'loaf', 'sourdough', 'focaccia', 'baguette', 'naan', 'brioche', 'brot', 'brotchen', 'pane'],
    'dessert': ['cake', 'cookie', 'cookies', 'brownie', 'brownies', 'pie', 'tart', 'pudding', 'cheesecake', 'ice cream', 'tiramisu', 'brulee', 'mousse', 'crumble', 'kuchen', 'torte', 'platzchen', 'tarta', 'gateau', 'torta', 'bolo', 'ciasto', 'sernik'],
    'casserole': ['casserole', 'bake', 'gratin', 'auflauf', 'cazuela', 'zapiekanka'],
    'fish': ['fish', 'salmon', 'tuna', 'cod', 'shrimp', 'prawn', 'prawns', 'seafood', 'lachs', 'fisch', 'garnelen', 'pescado', 'atun', 'poisson', 'saumon', 'pesce', 'salmone', 'peixe', 'ryba'],
    'chicken-steak-meat': ['chicken', 'beef', 'pork', 'steak', 'lamb', 'turkey', 'meatball', 'meatballs', 'meatloaf', 'ribs', 'schnitzel', 'huhn', 'hahnchen', 'rind', 'pollo', 'poulet', 'boeuf', 'porc', 'frango', 'kurczak'],
    'rice': ['rice', 'risotto', 'paella', 'pilaf', 'biryani', 'reis', 'arroz', 'riz', 'riso', 'ryz'],
    'bean': ['bean', 'beans', 'lentil', 'lentils', 'chickpea', 'chickpeas', 'dal', 'hummus', 'linsen', 'bohnen', 'lentejas', 'frijoles', 'lentilles'],
    'sauce': ['sauce', 'pesto', 'gravy', 'dressing', 'marinade', 'salsa', 'dip', 'aioli', 'sosse', 'sos'],
    'beverage': ['smoothie', 'cocktail', 'lemonade', 'latte', 'tea', 'coffee', 'juice', 'punch', 'limonade', 'limonada'],
    'fruit': ['fruit', 'apple', 'apples', 'berry', 'berries', 'banana', 'bananas', 'obst', 'fruta'],
    'vegetable': ['vegetable', 'vegetables', 'veggie', 'broccoli', 'cauliflower', 'zucchini', 'asparagus', 'eggplant', 'gemuse', 'verduras', 'legumes'],
  };

  static const _courses = <String, List<String>>{
    'breakfast': ['breakfast', 'pancake', 'pancakes', 'waffle', 'waffles', 'omelette', 'omelet', 'oatmeal', 'porridge', 'granola', 'french toast', 'scrambled', 'fruhstuck', 'desayuno'],
    'dessert': ['cake', 'cookie', 'cookies', 'brownie', 'brownies', 'pie', 'tart', 'pudding', 'cheesecake', 'ice cream', 'tiramisu', 'brulee', 'mousse', 'crumble', 'cupcake', 'cupcakes', 'kuchen', 'torte', 'tarta', 'gateau', 'torta', 'bolo', 'ciasto', 'sernik'],
    'beverage': ['smoothie', 'cocktail', 'lemonade', 'latte', 'tea', 'coffee', 'juice', 'punch', 'limonade', 'limonada'],
    'sauce': ['sauce', 'pesto', 'gravy', 'dressing', 'marinade', 'aioli', 'sosse', 'sos'],
    'appetizer': ['bruschetta', 'dip', 'hummus', 'canape', 'canapes', 'wings', 'deviled eggs'],
    'side': ['salad', 'slaw', 'mashed', 'fries', 'bread', 'salat', 'ensalada', 'salade', 'insalata', 'salada'],
    'snack': ['popcorn', 'trail mix', 'energy balls', 'snack', 'snacks', 'crackers'],
    'main': ['soup', 'stew', 'pasta', 'spaghetti', 'lasagna', 'lasagne', 'curry', 'chicken', 'beef', 'pork', 'steak', 'salmon', 'risotto', 'paella', 'pizza', 'burger', 'burgers', 'tacos', 'casserole', 'chili', 'roast', 'stir fry', 'ramen', 'suppe', 'pollo', 'poulet', 'kurczak'],
  };

  static final _notWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

  /// Up to [limit] ids for a recipe called [title], the best guess first: the
  /// word that comes last in a title usually names the dish ("Chicken soup").
  static List<String> forTitle(String title, {required bool course, int limit = 2}) {
    final text = ' ${foldAccents(title).toLowerCase().replaceAll(_notWord, ' ').trim()} ';
    final found = <(String, int)>[];
    (course ? _courses : _categories).forEach((id, words) {
      var end = -1;
      for (final w in words) {
        final i = text.lastIndexOf(' $w ');
        if (i >= 0 && i + w.length > end) end = i + w.length;
      }
      if (end >= 0) found.add((id, end));
    });
    found.sort((a, b) => b.$2.compareTo(a.$2));
    return [for (final f in found.take(limit)) f.$1];
  }
}
