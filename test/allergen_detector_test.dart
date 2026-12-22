import 'package:flutter_test/flutter_test.dart';
import 'package:recipespellbook/data/allergen_data.dart';
import 'package:recipespellbook/data/allergen_words.dart';
import 'package:recipespellbook/services/allergen_detector.dart';

const languages = ['en', 'de', 'es', 'fr', 'it', 'pt', 'nl', 'pl', 'ru', 'ja', 'ko', 'zh'];

bool has(String text, Allergen allergen, [String language = 'en', String? notes]) =>
    AllergenDetector.allergensIn(text, notes: notes, among: [allergen], language: language).contains(allergen);

/// Texts that must warn, split by a semicolon.
const mustWarn = <String, Map<Allergen, String>>{
  'en': {
    Allergen.milk:
        'whole milk; unsalted butter; sour cream; half & half; half-and-half; grated Parmesan; cheddar cheese; buttermilk; milk chocolate; '
        'peanut butter and milk; milk or coconut milk; milk/coconut milk; butter (or vegan butter); lactose-free milk; ghee; cream cheese; '
        'whey protein; non-dairy creamer; coconut milk chocolate; cream of tartar and butter; almond milk or cream; butter, not vegan; plain yogurts',
    Allergen.eggs:
        'egg; 2 eggs; egg yolks; mayonnaise; free range eggs; eggs, free-range; eggplant and egg; egg noodles; eggs free range',
    Allergen.fish: 'salmon fillets; fish sauce; anchovies; Worcestershire sauce; canned tuna; cod',
    Allergen.shellfish: 'shrimp; king prawns; crab meat; lobster tails; mussels; oyster sauce',
    Allergen.mollusks: 'squid; scallops; clams; oyster sauce',
    Allergen.treeNuts:
        'almonds; chopped walnuts; pine nuts; almond flour; cashew cream; mixed nuts; hazelnut spread; coconut and nuts',
    Allergen.peanuts: 'peanut butter; peanuts; satay sauce',
    Allergen.wheat:
        'all-purpose flour; whole wheat flour; spaghetti; penne; breadcrumbs; flour tortillas; cake flour; bread; pasta; semolina; '
        'rice flour and flour; gluten-free wheat starch; cheesecake',
    Allergen.gluten:
        'flour; bread; pasta; pearl barley; rye bread; rolled oats; beer; soy sauce; malt vinegar; spelt flour; couscous; whole wheat flour; '
        'gluten free oats or flour; gluten-free pasta and bread; flour (gluten-free if needed); oat flour; panko; gluten-free barley',
    Allergen.soy: 'soy sauce; tofu; miso paste; edamame; tamari',
    Allergen.sesame: 'sesame seeds; tahini; hummus',
    Allergen.mustard: 'Dijon mustard',
    Allergen.celery: 'celery stalks; celeriac',
    Allergen.lupin: 'lupin flour',
    Allergen.sulfites: 'raisins; white wine',
    Allergen.corn: 'corn starch; cornstarch; corn tortillas; polenta',
    Allergen.nightshades: 'tomatoes; bell pepper; red peppers; potatoes; eggplant; smoked paprika; pepper, diced; pepper diced',
    Allergen.chocolate: 'dark chocolate; cocoa powder',
    Allergen.caffeine: 'strong coffee; green tea; matcha',
    Allergen.alcohol: 'red wine; gin; rum; white wine or stock; vodka',
    Allergen.citrus: 'lemon juice; limes; orange zest',
    Allergen.stoneFruits: 'cherries; peaches; plums',
    Allergen.coconut: 'coconut milk',
    Allergen.garlic: 'garlic cloves',
    Allergen.onion: 'red onion; leeks; scallions',
    Allergen.mushrooms: 'button mushrooms; shiitake',
    Allergen.avocado: 'avocados',
    Allergen.banana: 'ripe bananas',
    Allergen.kiwi: 'kiwi',
    Allergen.latexFoods: 'banana; avocado; kiwis; chestnuts',
    Allergen.fodmap: 'garlic; onion; honey; wheat bread',
    Allergen.histamine: 'salami; red wine vinegar',
    Allergen.salicylates: 'strawberries; thyme',
    Allergen.msg: 'MSG; bouillon cube',
    Allergen.redMeat: 'ground beef; pork chops; bacon; lamb; turkey bacon or bacon',
    Allergen.gelatin: 'gelatin; marshmallows',
  },
  'de': {
    Allergen.milk:
        'Vollmilch; Schlagsahne; Butter; Frischkäse; Magerquark; Naturjoghurt; Parmesankäse; Buttermilch; laktosefreie Milch; Milchreis; Butterschmalz',
    Allergen.eggs: 'Ei; 2 Eier; Eigelb; Eiweiß; Hühnerei; Eier (Freiland)',
    Allergen.fish: 'Lachsfilet; Thunfisch; Seelachs; Sardellen',
    Allergen.shellfish: 'Garnelen; Nordseekrabben; Flusskrebse; Miesmuscheln',
    Allergen.mollusks: 'Tintenfisch; Miesmuscheln',
    Allergen.treeNuts: 'Haselnüsse; gemahlene Mandeln; Walnusskerne; Cashewkerne; Mandelmilch',
    Allergen.peanuts: 'Erdnussbutter; Erdnüsse',
    Allergen.wheat:
        'Weizenmehl; Mehl; Vollkornbrot; Dinkelmehl; Semmelbrösel; Spaghetti; Bandnudeln; Hartweizengrieß; Blätterteig; Brötchen',
    Allergen.gluten:
        'Weizenmehl; Roggenmehl; Haferflocken; Gerstengraupen; Bier; Weizenmehl (glutenfrei); Paniermehl; Brot oder glutenfreies Mehl',
    Allergen.soy: 'Sojasauce; Räuchertofu',
    Allergen.sesame: 'Sesamöl; Tahin',
    Allergen.mustard: 'Senfkörner; Dijonsenf',
    Allergen.celery: 'Knollensellerie; Staudensellerie',
    Allergen.lupin: 'Süßlupinenmehl',
    Allergen.corn: 'Maisstärke; Mais',
    Allergen.alcohol: 'Weißwein; Rotwein; Rum',
    Allergen.redMeat: 'Rinderhackfleisch; Schweinefilet; Speckwürfel; Lammkeule',
    Allergen.nightshades: 'Kirschtomaten; Kartoffeln; Paprikaschoten',
    Allergen.onion: 'Frühlingszwiebeln; Schnittlauch',
    Allergen.garlic: 'Knoblauchzehen',
  },
  'nl': {
    Allergen.milk:
        'volle melk; roomboter; slagroom; geraspte kaas; karnemelk; room; kookroom; Griekse yoghurt; zure room',
    Allergen.eggs: 'ei; eieren; eidooiers; scharreleieren',
    Allergen.fish: 'zalmfilet; ansjovis; witvis; vissaus; haring',
    Allergen.shellfish: 'garnalen; krab; mosselen',
    Allergen.mollusks: 'inktvis; mosselen',
    Allergen.treeNuts: 'walnoten; amandelen; hazelnoten; cashewnoten',
    Allergen.peanuts: "pindakaas; pinda's",
    Allergen.wheat:
        'tarwebloem; bloem; volkorenmeel; paneermeel; brood; bladerdeeg; zelfrijzend bakmeel; patentbloem',
    Allergen.gluten: 'havermout; roggebrood; parelgort; bier; bloem',
    Allergen.soy: 'sojasaus; ketjap manis; tofu',
    Allergen.sesame: 'sesamzaad',
    Allergen.mustard: 'grove mosterd',
    Allergen.celery: 'bleekselderij; knolselderij',
    Allergen.lupin: 'lupinemeel',
    Allergen.onion: 'uien; rode ui; bosuitjes; prei',
    Allergen.redMeat: 'rundergehakt; varkenshaas; ham; spekblokjes',
    Allergen.alcohol: 'witte wijn; rodewijn',
  },
  'fr': {
    Allergen.milk:
        'lait entier; beurre doux; crème fraîche; fromage râpé; yaourt nature; chocolat au lait; noix de beurre',
    Allergen.eggs: "œufs; jaunes d'œufs; oeuf; blancs en neige",
    Allergen.fish: 'poisson; filets de saumon; thon; anchois; sauce de poisson',
    Allergen.shellfish: 'crevettes; homard; moules',
    Allergen.mollusks: 'moules; noix de Saint-Jacques; calamars',
    Allergen.treeNuts: "noix; poudre d'amandes; noisettes; noix de cajou; pignons de pin",
    Allergen.peanuts: "cacahuètes; beurre d'arachide",
    Allergen.wheat: 'farine de blé; farine; pain de mie; chapelure; pâtes; pâte feuilletée; semoule',
    Allergen.gluten: "flocons d'avoine; seigle; bière; orge perlé; farine; farine de blé sans gluten",
    Allergen.soy: 'sauce soja',
    Allergen.sesame: 'graines de sésame',
    Allergen.mustard: 'moutarde de Dijon',
    Allergen.celery: 'branche de céleri',
    Allergen.garlic: "gousses d'ail",
    Allergen.corn: 'maïs; fécule de maïs',
    Allergen.redMeat: 'bœuf haché; lardons fumés; porc',
  },
  'es': {
    Allergen.milk: 'leche entera; mantequilla; queso rallado; nata para montar; crema agria; leche sin lactosa',
    Allergen.eggs: 'huevos; yemas; claras',
    Allergen.fish: 'atún; salsa de pescado; anchoas; bacalao',
    Allergen.shellfish: 'camarones; gambas; mejillones',
    Allergen.mollusks: 'calamares; mejillones',
    Allergen.treeNuts: 'nueces; almendras molidas; piñones; avellanas',
    Allergen.peanuts: 'cacahuetes; maní; cacahuates',
    Allergen.wheat: 'harina de trigo; harina; pan; pan rallado; fideos; macarrones',
    Allergen.gluten: 'avena; cebada; cerveza; harina; sémola',
    Allergen.soy: 'salsa de soja; salsa de soya',
    Allergen.sesame: 'ajonjolí; semillas de sésamo',
    Allergen.mustard: 'mostaza',
    Allergen.celery: 'apio',
    Allergen.corn: 'maíz; tortillas de maíz; maicena',
    Allergen.garlic: 'dientes de ajo',
    Allergen.redMeat: 'carne de res; jamón; cerdo',
  },
  'it': {
    Allergen.milk:
        'latte; burro; panna fresca; parmigiano; mozzarella; formaggio grattugiato; latte senza lattosio',
    Allergen.eggs: 'uova; uovo; tuorli; albumi',
    Allergen.fish: 'tonno; acciughe; pesce spada',
    Allergen.shellfish: 'gamberi; cozze',
    Allergen.mollusks: 'vongole; calamari',
    Allergen.treeNuts: 'noci; mandorle; pinoli; nocciole tritate',
    Allergen.peanuts: 'arachidi',
    Allergen.wheat: 'farina 00; pane; pangrattato; pasta; semola rimacinata; penne rigate',
    Allergen.gluten: 'orzo; orzo perlato; farro; birra; segale; farina',
    Allergen.soy: 'salsa di soia',
    Allergen.sesame: 'semi di sesamo',
    Allergen.mustard: 'senape',
    Allergen.celery: 'sedano',
    Allergen.redMeat: 'guanciale; carne macinata; manzo',
  },
  'pt': {
    Allergen.milk:
        'leite; manteiga; queijo ralado; creme de leite; requeijão; leite sem lactose; leite condensado',
    Allergen.eggs: 'ovos; gemas; claras',
    Allergen.fish: 'salmão; bacalhau; atum',
    Allergen.shellfish: 'camarão; camarões; mexilhões',
    Allergen.mollusks: 'lulas; polvo',
    Allergen.treeNuts: 'nozes; amêndoas; castanha de caju; avelãs',
    Allergen.peanuts: 'amendoim',
    Allergen.wheat: 'farinha de trigo; farinha; pão; pão ralado; macarrão; massa',
    Allergen.gluten: 'aveia; cevada; cerveja; farinha',
    Allergen.soy: 'soja; molho de soja; shoyu',
    Allergen.sesame: 'gergelim',
    Allergen.mustard: 'mostarda',
    Allergen.celery: 'aipo',
    Allergen.garlic: 'dentes de alho',
  },
  'pl': {
    Allergen.milk: 'mleko; masło; śmietana 18%; twaróg; ser żółty; żółtego sera; jogurt naturalny; mleko bez laktozy',
    Allergen.eggs: 'jajka; jajko; żółtka; białka',
    Allergen.fish: 'łosoś; tuńczyk; śledzie; dorsz',
    Allergen.shellfish: 'krewetki; małże',
    Allergen.mollusks: 'kalmary; małże',
    Allergen.treeNuts: 'orzechy włoskie; migdały; orzechów laskowych',
    Allergen.peanuts: 'orzeszki ziemne; masło orzechowe',
    Allergen.wheat: 'mąka pszenna; mąki pszennej; mąka; mąki; bułka tarta; makaron; chleb; kasza manna',
    Allergen.gluten: 'płatki owsiane; kasza jęczmienna; mąka żytnia; piwo; mąka',
    Allergen.soy: 'sos sojowy',
    Allergen.sesame: 'sezam; nasiona sezamu',
    Allergen.mustard: 'musztarda',
    Allergen.celery: 'seler naciowy',
    Allergen.redMeat: 'wołowina; boczek; mięso mielone',
  },
  'ru': {
    Allergen.milk: 'молоко; сливочное масло; сметана; сыр; творог; сливки 20%; йогурт; молоко без лактозы',
    Allergen.eggs: 'яйца; яйцо; желтки; 2 яичных белка; майонез',
    Allergen.fish: 'лосось; филе трески; сельдь; тунец',
    Allergen.shellfish: 'креветки; мидии',
    Allergen.mollusks: 'кальмары; мидии',
    Allergen.treeNuts: 'грецкие орехи; миндаль; фундук; кешью',
    Allergen.peanuts: 'арахис; арахисовая паста',
    Allergen.wheat: 'мука пшеничная; мука; муки; хлеб; макароны; печенье; манная крупа; слоёное тесто',
    Allergen.gluten: 'овсяные хлопья; перловка; ржаная мука; пиво; мука',
    Allergen.soy: 'соевый соус; тофу',
    Allergen.sesame: 'кунжут',
    Allergen.mustard: 'горчица',
    Allergen.celery: 'сельдерей',
    Allergen.onion: 'лук репчатый; зелёный лук',
    Allergen.redMeat: 'говядина; фарш; печень',
  },
  'ja': {
    Allergen.milk: '牛乳; 無塩バター; 生クリーム; 粉チーズ; プレーンヨーグルト',
    Allergen.eggs: '卵; 溶き卵; たまご; マヨネーズ',
    Allergen.fish: '鮭の切り身; ツナ缶; だし汁; かつお節',
    Allergen.shellfish: 'えび; カニ; あさり',
    Allergen.mollusks: 'いか; たこ; オイスターソース',
    Allergen.treeNuts: 'くるみ; アーモンド; カシューナッツ',
    Allergen.peanuts: 'ピーナッツ; ピーナッツバター',
    Allergen.wheat: '小麦粉; 薄力粉; パン粉; 食パン; うどん; スパゲッティ; 餃子の皮',
    Allergen.gluten: '薄力粉; 醤油; 大麦; オートミール; ビール',
    Allergen.soy: '醤油; しょうゆ; 木綿豆腐; 味噌; 豆乳',
    Allergen.sesame: '白ごま; ごま油',
    Allergen.mustard: '粒マスタード; 練りからし',
    Allergen.celery: 'セロリ',
    Allergen.alcohol: '料理酒; みりん; 酒',
    Allergen.redMeat: '豚バラ肉; 牛薄切り肉; 合いびき肉',
  },
  'ko': {
    Allergen.milk: '우유; 무염버터; 모짜렐라 치즈; 생크림',
    Allergen.eggs: '계란; 달걀 2개; 계란노른자',
    Allergen.fish: '연어; 참치캔; 멸치; 까나리액젓',
    Allergen.shellfish: '새우; 칵테일새우; 꽃게; 바지락',
    Allergen.mollusks: '오징어; 굴소스',
    Allergen.treeNuts: '호두; 아몬드가루; 잣',
    Allergen.peanuts: '땅콩; 땅콩버터',
    Allergen.wheat: '밀가루; 박력분; 빵가루; 스파게티면; 식빵; 소면',
    Allergen.gluten: '밀가루; 간장; 보리; 맥주; 귀리',
    Allergen.soy: '진간장; 두부; 된장; 콩',
    Allergen.sesame: '참깨; 참기름; 통깨',
    Allergen.mustard: '연겨자; 머스타드',
    Allergen.celery: '셀러리',
    Allergen.garlic: '다진마늘; 마늘 3쪽',
    Allergen.onion: '대파; 양파; 파',
    Allergen.redMeat: '소고기; 돼지고기; 삼겹살',
  },
  'zh': {
    Allergen.milk: '牛奶; 黄油; 淡奶油; 马苏里拉奶酪; 酸奶',
    Allergen.eggs: '鸡蛋; 蛋黄; 蛋白',
    Allergen.fish: '三文鱼; 鱼露; 金枪鱼罐头',
    Allergen.shellfish: '虾仁; 螃蟹; 蛤蜊',
    Allergen.mollusks: '鱿鱼; 蚝油; 扇贝',
    Allergen.treeNuts: '核桃; 杏仁; 腰果',
    Allergen.peanuts: '花生; 花生酱',
    Allergen.wheat: '中筋面粉; 低筋麵粉; 面包; 面条; 全麦粉',
    Allergen.gluten: '面粉; 燕麦片; 生抽; 啤酒; 大麦',
    Allergen.soy: '生抽; 豆腐; 黄豆; 酱油',
    Allergen.sesame: '白芝麻; 芝麻油; 香油',
    Allergen.mustard: '芥末',
    Allergen.celery: '芹菜',
    Allergen.alcohol: '料酒; 白葡萄酒',
    Allergen.redMeat: '猪肉末; 牛肉; 五花肉',
  },
};

/// Texts that must stay quiet.
const mustNotWarn = <String, Map<Allergen, String>>{
  'en': {
    Allergen.milk:
        'coconut milk; unsweetened almond milk; peanut butter; cocoa butter; cream of tartar; butternut squash; vegan butter; '
        'dairy-free cheese; oat milk; butter lettuce; dairy free yogurt; butter, vegan; cheese (dairy free); butter beans; plant-based milk; '
        'coconut cream; mushrooms; milk-free chocolate',
    Allergen.eggs: 'eggplant; egg replacer; egg-free mayonnaise; vegan mayonnaise; nutmeg',
    Allergen.fish: 'chicken; char the peppers; vegan fish sauce',
    Allergen.shellfish: 'oyster mushrooms; crab apples',
    Allergen.treeNuts:
        'nutmeg; coconut; butternut squash; water chestnuts; doughnuts; peanut butter; nut-free granola; coconuts',
    Allergen.peanuts: 'coconut; nutmeg; walnuts; butternut',
    Allergen.wheat:
        'buckwheat flour; rice flour; almond flour; corn tortillas; rice noodles; gluten-free flour; bread (gluten free); pasta, gluten free; '
        'glass noodles',
    Allergen.gluten:
        'gluten free flour; gluten-free bread; gluten free all purpose flour; buckwheat; coconut flour; rice; ginger beer; '
        'certified gluten-free oats; tapioca flour; masa harina; beef broth; pecans, toast them',
    Allergen.soy: 'chicken stock; black beans; soy-free margarine',
    Allergen.alcohol:
        'ginger; fresh ginger; virgin olive oil; crumbs; ginger ale; drumsticks; alcohol-free wine; red wine vinegar',
    Allergen.corn: "peppercorns; cornish hen; corned beef",
    Allergen.nightshades: 'black pepper; freshly ground black pepper; sweet potatoes; salt and pepper',
    Allergen.caffeine: 'steak; teaspoon; herbal tea; decaf coffee',
    Allergen.citrus: 'lima beans; lemongrass; orange bell pepper',
    Allergen.onion: 'garlic; rampant',
    Allergen.redMeat:
        'clams; kidney beans; turkey bacon; lemon rind; chicken livers; coconut meat; minced garlic; goat cheese; graham crackers',
    Allergen.fodmap: 'green beans; coconut milk',
    Allergen.mushrooms: 'chocolate truffles',
    Allergen.stoneFruits: 'cherry tomatoes',
  },
  'de': {
    Allergen.milk:
        'Kokosmilch; Mandelmilch; Hafermilch; Butternusskürbis; Erdnussbutter; Kakaobutter; vegane Butter; milchfreie Margarine; pflanzliche Sojamilch',
    Allergen.eggs: 'Eisbergsalat; Reis; Weizen; Eiswürfel',
    Allergen.treeNuts: 'Muskatnuss; Kokosnuss; Erdnüsse; Butternusskürbis',
    Allergen.wheat:
        'Buchweizenmehl; Reismehl; Maismehl; glutenfreies Mehl; Mehl (glutenfrei); Reisnudeln; Johannisbrotkernmehl; Küchenkräuter; Mandelmehl',
    Allergen.fish: 'Tintenfisch; Fleisch',
    Allergen.alcohol: 'Schweinefleisch; Weintrauben; Weinstein; Rumpsteak; alkoholfreies Bier',
    Allergen.redMeat: 'Hähnchenfleisch; Zimtrinde; Fleischtomaten; Wildreis; Butterschmalz',
  },
  'nl': {
    Allergen.milk: 'kokosmelk; amandelmelk; pindakaas; botersla; plantaardige melk; champignons; veganistische boter',
    Allergen.treeNuts: 'nootmuskaat; kokosnoot',
    Allergen.wheat:
        'bloemkool; zonnebloemolie; boekweitmeel; maizena; rijstnoedels; glutenvrij brood; aardappelzetmeel; amandelmeel; tomatenpasta',
    Allergen.eggs: 'prei; eikenbladsla',
    Allergen.alcohol: 'varkensvlees; wijnazijn',
  },
  'fr': {
    Allergen.milk:
        "lait de coco; lait d'amande; beurre de cacahuète; laitue; crème de tartre; beurre vegan; lait de coco sans lactose",
    Allergen.treeNuts: 'noix de coco; noix de muscade; noix de beurre',
    Allergen.wheat:
        "farine de riz; farine de sarrasin; farine sans gluten; pain sans gluten; pâte d'amandes; pâte de curry",
    Allergen.corn: 'maison; jamais',
    Allergen.garlic: 'volaille; ailerons de poulet',
    Allergen.eggs: 'oignons jaunes; boeuf',
  },
  'es': {
    Allergen.milk: 'leche de coco; leche de almendras; mantequilla de maní; crema de cacahuate; queso vegano',
    Allergen.treeNuts: 'nuez moscada',
    Allergen.wheat:
        'harina de maíz; harina de arroz; harina sin gluten; pan sin gluten; tortillas de maíz; pasta de tomate; mostaza en grano; trigo sarraceno',
    Allergen.eggs: 'cebolla; yemas de espárrago',
    Allergen.mollusks: 'ajo en polvo',
  },
  'it': {
    Allergen.milk: 'latte di cocco; latte di mandorla; burro di arachidi; cremor tartaro; lattuga; burro vegano',
    Allergen.treeNuts: 'noce moscata; noce di cocco',
    Allergen.wheat: 'farina di riso; farina di ceci; grano saraceno; pasta senza glutine; farina senza glutine',
  },
  'pt': {
    Allergen.milk: 'leite de coco; manteiga de amendoim; leite de aveia; queijo vegano',
    Allergen.treeNuts: 'noz-moscada',
    Allergen.wheat: 'farinha de arroz; farinha de milho; farinha sem glúten; massa de tomate; trigo sarraceno',
  },
  'pl': {
    Allergen.milk:
        'mleko kokosowe; masło orzechowe; mleczko kokosowe; masło wegańskie; mleka migdałowego; kawałki kurczaka',
    Allergen.treeNuts: 'orzeszki ziemne; gałka muszkatołowa',
    Allergen.wheat:
        'mąka ryżowa; mąki kukurydzianej; mąka bezglutenowa; makaron ryżowy; mąka gryczana; chleb bez glutenu',
    Allergen.fish: 'kawałki; ryż',
    Allergen.soy: 'sok jabłkowy',
  },
  'ru': {
    Allergen.milk:
        'кокосовое молоко; растительное масло; оливковое масло; масло подсолнечное; сырой картофель; сливовое варенье; веганский сыр; миндальное молоко',
    Allergen.treeNuts: 'мускатный орех',
    Allergen.wheat: 'рисовая мука; гречневая мука; мука без глютена; безглютеновая мука; томатная паста; печень',
    Allergen.fish: 'сельдерей; икра кабачковая',
    Allergen.redMeat: 'печенье; печенья; куриный фарш',
  },
  'ja': {
    Allergen.milk: 'ココナッツミルク; ピーナッツバター; 豆乳; ヴィーガンバター',
    Allergen.wheat:
        'パンプキン; フライパン; 米粉; グルテンフリーのパン; マッシュルーム; オリーブオイル; グルテンフリー醤油; フルーツ',
    Allergen.treeNuts: 'ココナッツ; ナツメグ; ピーナッツ',
    Allergen.mollusks: 'すいか; タコス; 甘いかぼちゃ',
    Allergen.redMeat: '牛乳; 鶏ひき肉; ラム酒',
    Allergen.alcohol: 'ニンジン; ジンジャー; 白ワインビネガー',
    Allergen.caffeine: '麦茶',
    Allergen.shellfish: 'なめらかに混ぜる',
  },
  'ko': {
    Allergen.milk: '코코넛밀크; 코코넛 밀크; 땅콩버터; 비건 버터; 두유',
    Allergen.wheat: '쌀국수; 글루텐프리 빵; 메밀; 당면; 밀크',
    Allergen.treeNuts: '코코넛; 도넛; 땅콩',
    Allergen.alcohol: '설탕 1큰술',
    Allergen.shellfish: '맛있게',
    Allergen.onion: '파슬리; 파프리카',
  },
  'zh': {
    Allergen.milk: '椰奶; 豆奶; 牛油果; 植物奶',
    Allergen.eggs: '蛋白质粉; 大豆蛋白',
    Allergen.fish: '鱿鱼; 章鱼',
    Allergen.wheat: '荞麦; 米粉; 无麸质面粉; 玉米淀粉',
    Allergen.caffeine: '茶匙; 大麦茶',
    Allergen.redMeat: '牛奶; 牛油果; 蜗牛; 鸡肉末',
    Allergen.stoneFruits: '核桃; 杏仁; 猕猴桃',
  },
};

List<String> texts(String list) => [for (final t in list.split(';')) t.trim()];

void main() {
  test('every allergen has words in every language', () {
    for (final allergen in Allergen.values) {
      for (final language in languages) {
        expect(allergenWords[allergen]?[language]?.trim(), isNotEmpty, reason: '${allergen.key} in $language');
      }
    }
  });

  mustWarn.forEach((language, byAllergen) {
    test('$language: warns', () {
      final missed = [
        for (final MapEntry(key: allergen, value: list) in byAllergen.entries)
          for (final text in texts(list))
            if (!has(text, allergen, language)) '${allergen.key}: $text',
      ];
      expect(missed, isEmpty);
    });
  });

  mustNotWarn.forEach((language, byAllergen) {
    test('$language: no false alarms', () {
      final wrong = [
        for (final MapEntry(key: allergen, value: list) in byAllergen.entries)
          for (final text in texts(list))
            if (has(text, allergen, language)) '${allergen.key}: $text',
      ];
      expect(wrong, isEmpty);
    });
  });

  test('the core words also count in a recipe the app thinks is English', () {
    for (final language in languages) {
      for (final allergen in [Allergen.milk, Allergen.eggs, Allergen.fish, Allergen.peanuts, Allergen.soy, Allergen.sesame]) {
        final text = texts(mustWarn[language]![allergen]!).first;
        expect(has(text, allergen), isTrue, reason: '$language ${allergen.key}: $text');
      }
    }
  });

  test('gluten includes every wheat word, and wheat every gluten word', () {
    for (final language in languages) {
      for (final text in texts(mustWarn[language]![Allergen.wheat]!)) {
        expect(has(text, Allergen.gluten, language), isTrue, reason: '$language: $text');
      }
      for (final text in texts(mustWarn[language]![Allergen.gluten]!)) {
        expect(has(text, Allergen.wheat, language), isTrue, reason: '$language: $text');
      }
    }
  });

  test('reads the notes of an ingredient', () {
    expect(has('chicken', Allergen.milk, 'en', 'soaked in buttermilk'), isTrue);
    expect(has('flour', Allergen.gluten, 'en', 'gluten-free'), isFalse);
    expect(has('flour', Allergen.gluten, 'en', 'gluten-free if you like'), isTrue);
    expect(has('peppers', Allergen.fish, 'en', 'char them first'), isFalse);
  });

  test('a promise only covers the food it stands with', () {
    expect(has('vegan butter or milk', Allergen.milk), isTrue);
    expect(has('vegan butter and vegan cheese', Allergen.milk), isFalse);
    expect(has('gluten free flour / bread', Allergen.gluten), isTrue);
    expect(has('milk and gluten free flour', Allergen.milk), isTrue);
    expect(has('sugar free milk', Allergen.milk), isTrue);
    expect(has('milk without cream', Allergen.milk), isTrue);
    expect(has('vegan honey mustard', Allergen.mustard), isTrue);
    expect(has('soup without cream', Allergen.milk), isFalse);
    expect(has('mayonnaise free of eggs', Allergen.eggs), isFalse);
  });

  test('text typed on a Mac with separate accents and dots is the same', () {
    expect(has('Ka\u0308se', Allergen.milk, 'de'), isTrue);
    expect(has('\u30cf\u3099\u30bf\u30fc', Allergen.milk, 'ja'), isTrue);
    expect(has('\u110b\u116e\u110b\u1172', Allergen.milk, 'ko'), isTrue);
  });

  test('knows which text it cannot read', () {
    for (final text in ['γάλα', 'حليب', 'mjölk', 'vetemjöl', 'süt', 'นม', 'sữa', 'křen', 'smør']) {
      expect(AllergenDetector.canRead(text), isFalse, reason: text);
    }
    for (final text in ['Weißwein', 'crème brûlée', 'jalapeño', 'żółtka', 'сыр', '醤油', '우유', 'açaí', 'œufs']) {
      expect(AllergenDetector.canRead(text), isTrue, reason: text);
    }
  });
}
