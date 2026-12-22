/// The words that name each allergen, in the twelve languages of the app.
///
/// How a word is written here:
///   milk        the whole word, also in the plural (milks, berries)
///   weizen*     a word that starts with it, `*mehl` ends with it, `*senf*`
///               has it anywhere: German and Dutch write compounds as one word
///   fish sauce  words next to each other
///   a|b         either word
///   pepper +diced  a comma may stand between them
///   ~flour      a word for the usual wheat kind of a food. "Gluten free" in
///               front takes it away. A wheat word itself always counts.
///   ?pan        means something else in another language: it only counts in a
///               recipe in its own language, or when it is the whole name.
///               With a star only in its own language.
///   =char       only when it is the whole name
///   !milk chocolate  counts even next to an entry of [allergenSafePhrases]
///
/// Accents and capitals do not matter. Chinese and Japanese are written
/// without spaces, so their words count wherever they stand.
///
/// This is about people's safety. When in doubt, a word belongs here.
library;

import 'allergen_data.dart';

/// Picking the first also means all of the others.
const allergenIncludes = <Allergen, List<Allergen>>{
  // The app calls wheat "Wheat/Gluten", so both cover the same foods.
  Allergen.gluten: [Allergen.wheat],
  Allergen.wheat: [Allergen.gluten],
  Allergen.shellfish: [Allergen.mollusks],
  Allergen.latexFoods: [Allergen.avocado, Allergen.banana, Allergen.kiwi],
  Allergen.fodmap: [Allergen.garlic, Allergen.onion, Allergen.wheat],
};

const allergenWords = <Allergen, Map<String, String>>{
  Allergen.milk: {
    'en':
        'milk, buttermilk, milkshake, milkfat, dairy, cream, creamer, creamed, buttercream, butter, butterfat, butterscotch, margarine, ghee, '
        'cheese, cheesecake, yogurt, yoghurt, yogourt, whey, casein, caseinate, lactose, lactalbumin, lactoglobulin, custard, curd, kefir, '
        'quark, skyr, mascarpone, ricotta, mozzarella, bocconcini, burrata, stracciatella, cheddar, parmesan, parmigiano, reggiano, pecorino, '
        'romano, asiago, brie, camembert, feta, gouda, edam, emmental, emmenthal, emmentaler, swiss, provolone, gruyere, manchego, havarti, '
        'muenster, munster, colby, monterey, pepper jack, gorgonzola, roquefort, stilton, halloumi, paneer, queso, cotija, boursin, '
        'neufchatel, velveeta, taleggio, fontina, half and half, half half, half n half, gelato, toffee, caramel, fudge, ganache, nutella, '
        'white chocolate, chocolate chip|chunk|bar|spread|sauce|syrup, frosting, !milk chocolate, dulce de leche, bechamel, alfredo, tzatziki, raita, lassi, ranch, pesto, tiramisu, panna cotta, '
        'pudding, brioche, crema',
    'de':
        '*milch*, butter*, *butter, margarine*, *sahne*, rahm*, *rahm, kase*, *kase, *quark*, *joghurt*, jogurt*, schmand*, molke*, '
        '*molke, topfen*, obers, schlagobers, creme fraiche, schichtkase*, skyr*, laktose, kasein*, eiscreme*, speiseeis, vanilleeis, schokoeis, '
        'vanillepudding*, *karamell*, weiss* schokolade*, weiss* kuverture*',
    'es':
        'leche, lacteo, lactea, mantequilla, manteca, margarina, nata, crema, queso, requeson, yogur, cuajada, lactosa, caseina, natilla, '
        'helado, cajeta, mantecado, chocolate blanco',
    'fr':
        'lait, laitier, laitiere, laitage, beurre, fromage, creme, yaourt, yogourt, faisselle, petit suisse, babeurre, lactoserum, comte, '
        'reblochon, chevre, cantal, raclette, glace a, boule|boules de glace, =glace, lactose, caseine, chantilly, margarine, chocolat blanc',
    'it':
        'latte, latticello, latticino, latticini, burro, panna, formaggio, formaggi, yogurt, grana, stracchino, crescenza, scamorza, '
        'caciocavallo, provola, robiola, besciamella, lattosio, caseina, gelato, margarina, mascarpone, ricotta, caciotta, cioccolato bianco',
    'ja':
        '牛乳, 生乳, 乳製品, 粉乳, 脱脂乳, 練乳, 全乳, 乳清, 乳糖, 乳酸菌飲料, ミルク, バター, クリーム, チーズ, ヨーグルト, ホエイ, カゼイン, カスタード, '
        'プリン, カルピス, ラッシー, マーガリン, ホワイトチョコ, ホワイトソース, モッツァレラ, マスカルポーネ, リコッタ',
    'ko':
        '우유*, *우유, 생크림*, 크림*, *크림, 버터*, *버터, 마가린*, 치즈*, *치즈, 요거트*, *요거트, 요구르트*, 요플레*, 연유*, 분유*, 유청*, 유당*, '
        '카제인*, 밀크*, *밀크, 유제품*, 모짜렐라*, 모차렐라*, 파마산*, 파르메산*, 리코타*, 마스카포네*, 커스터드*, 화이트초콜릿*, 화이트 초콜릿*',
    'nl':
        '*melk*, boter*, *boter, margarine*, ?room, ?*room, slagroom*, kookroom*, roomkaas*, roomboter*, roomijs*, zure room, kaas*, *kaas, '
        'kwark*, *yoghurt*, weipoeder*, wei eiwit*, zuivel*, hangop, vla, vanillevla, ijs, lactose, caseine, witte chocola*',
    'pl':
        'mlek*, mlecz*, maslo, masla, maslem, maslan*, margaryn*, smietan*, ?ser, sera, serem, sery, serow*, serek, serka, serki, serkow*, '
        'serwat*, twarog*, twaroz*, jogurt*, kefir*, laktoz*, kazein*, budyn*, lody, lodow, ricott*, mozzarell*, parmezan*, gorgonzol*, '
        'oscypek*, bryndz*, nabial*, bial* czekolad*',
    'pt':
        'leite, laticinio, lacticinio, lacteo, lactea, manteiga, margarina, natas, ?nata, creme, queijo, requeijao, iogurte, coalhada, '
        'lactose, caseina, sorvete, gelado, catupiry, brigadeiro, chocolate branco',
    'ru':
        'молок*, молоч*, сливк*, сливоч*, масло, масла, маслом, маргарин*, сыр, сыра, сыру, сыром, сыре, сыры, сыров, сырн*, творог*, творож*, '
        'сметан*, кефир*, йогурт*, ряженк*, сгущ*, пармезан*, моцарел*, моццарел*, брынз*, рикотт*, маскарпоне, морожен*, сыворотк*, простокваш*, '
        'лактоз*, казеин*, пломбир*, фета, феты, фету, фетой, бел* шоколад*',
    'zh':
        '奶, 乳酪, 乳清, 乳糖, 乳制品, 乳製品, 炼乳, 煉乳, 酪蛋白, 芝士, 起司, 起士, 黄油, 黃油, 牛油, 优格, 優格, 忌廉, 马苏里拉, 馬蘇里拉, '
        '帕玛森, 冰淇淋, 冰激凌, 雪糕, 布丁, 白巧克力',
  },
  Allergen.eggs: {
    'en':
        'egg, yolk, eggnog, eggwash, eggshell, albumin, albumen, ovalbumin, ovomucin, ovomucoid, lysozyme, meringue, mayonnaise, mayo, '
        'aioli, hollandaise, bearnaise, remoulade, tartar|tartare sauce, custard, quiche, frittata, omelette, omelet, souffle, challah, '
        'brioche, ladyfinger, zabaglione, tiramisu, carbonara, advocaat, lemon curd, macaron, caesar, pavlova, french toast, pound cake, '
        'sponge cake',
    'de':
        'ei, eier*, *eier, eigelb*, eiweiss*, eiklar*, eidotter*, dotter, huhnerei, huhnereigelb, wachtelei, *vollei*, eischnee*, mayonnaise*, '
        'majonase*, remoulade*, baiser*, spatzle*, ruhrei*, spiegelei, loffelbiskuit*, biskuit*, omelett*',
    'es':
        'huevo, huevina, yema, claras, =clara, mayonesa, mahonesa, alioli, merengue, tortilla francesa, flan, bizcocho, ovoproducto',
    'fr':
        'oeuf, =jaune, =jaunes, blancs en neige, blancs battus, mayonnaise, meringue, flan, genoise, boudoirs, creme anglaise, '
        'creme patissiere, sauce gribiche, brioche',
    'it':
        'uovo, uova, ovetto, ovetti, tuorlo, tuorli, albume, albumi, maionese, meringa, meringhe, savoiardo, savoiardi, pan di spagna, '
        'frittata, zabaione, crema pasticcera',
    'ja':
        '卵, 玉子, たまご, タマゴ, マヨネーズ, メレンゲ, カスタード, 温玉, うずら, プリン, カステラ, オムレツ',
    'ko':
        '계란*, *계란, 달걀*, *달걀, 노른자*, 흰자*, 메추리알*, 마요네즈*, 머랭*, 커스터드*, 난황*, 난백*, 지단*, 카스테라*',
    'nl':
        'ei, eitje, eitjes, eieren, *eieren, eier*, eigeel, eigelen, eiwit, eiwitten, eidooier*, dooier*, kippenei*, mayonaise*, roerei*, omelet*, '
        'schuimpje*, advocaat, lange vingers',
    'pl':
        'jaj*, zoltk*, zoltek, bialek, bialka, bialko, majonez*, beza, bezy, bezow*, omlet*, biszkopt*',
    'pt':
        'ovo, gema, claras, =clara, maionese, merengue, suspiro, omelete, gemada, pudim, pao de lo',
    'ru':
        'яйц*, яиц, яич*, желток, желтк*, белок, белка, белки, белков, белком, майонез*, безе, меренг*, омлет*, меланж*, бисквит*',
    'zh': '蛋, 美乃滋, 沙拉酱, 沙拉醬, 布丁',
  },
  Allergen.fish: {
    'en':
        'fish, fishcake, fishball, whitefish, swordfish, monkfish, catfish, rockfish, codfish, salmon, tuna, cod, bacalao, halibut, tilapia, '
        'trout, bass, snapper, mahi, mackerel, herring, sardine, pilchard, sprat, anchovy, caviar, roe, tobiko, masago, ikura, '
        'worcestershire, worcester sauce, caesar, ?sole, flounder, haddock, pollock, pollack, perch, pike, carp, eel, unagi, hake, grouper, '
        'turbot, whiting, plaice, barramundi, branzino, arctic char, =char, sturgeon, bonito, katsuobushi, dashi, surimi, imitation crab, '
        'crab stick, crabstick, kipper, lox, gravlax, basa, pangasius, swai, skate, garum, nam pla, nuoc mam, bottarga, taramasalata, '
        'tapenade, fumet, smelt, yellowtail, hamachi, escolar, kimchi, kimchee, seafood',
    'de':
        '*fisch*, *lachs*, *forelle*, *kabeljau*, *dorsch*, hering*, brathering*, *hering, *heringe, matjes*, *sardelle*, *sardine*, *makrele*, '
        'zander*, karpfen*, *heilbutt*, *steinbutt*, scholle*, *barsch*, hecht*, saibling*, aal, aale, raucheraal*, sprotte*, anchovi*, '
        '*kaviar*, surimi*, worcester*, seeteufel*, seezunge*, dorade*',
    'es':
        'pescado, pescadito, pescadilla, pez, peces, atun, merluza, bacalao, trucha, anchoa, boqueron, boquerones, sardina, caballa, lubina, '
        '=dorada, doradas, filete|filetes de dorada, ?rape, lenguado, ?mero, arenque, caviar, huevas, besugo, corvina, pargo, salmon, jurel, '
        'salsa perrins',
    'fr':
        'poisson, saumon, thon, cabillaud, morue, truite, anchois, maquereau, hareng, merlu, merlan, lieu noir|jaune, bar de ligne, '
        'filet|filets|pave|paves de bar, loup de mer, dorade, daurade, ?raie, lotte, lingue, aiglefin, haddock, rouget, colin, brochet, '
        'sandre, congre, fletan, tarama, oeufs de lump',
    'it':
        'pesce, pesci, tonno, salmone, merluzzo, baccala, stoccafisso, acciuga, acciughe, alici, sardina, sarda, sarde, sgombro, sgombri, '
        'trota, orata, spigola, platessa, sogliola, nasello, colatura di alici, bottarga, cernia, dentice, rombo, triglia, triglie, aringa, '
        'aringhe, anguilla',
    'ja':
        '魚, さかな, サカナ, 鮭, さけ, サケ, サーモン, 鮪, マグロ, まぐろ, ツナ, シーチキン, 鯖, サバ, さば, 鯛, 鰤, ぶり, ブリ, 鱈, タラ, =たら, 生たら, 塩たら, 銀たら, たらの切り身, たらこ, 明太子, '
        'いくら, イクラ, しらす, ちりめん, 鰹, かつお, カツオ, 鰯, いわし, イワシ, アンチョビ, 鯵, アジ, さんま, 秋刀魚, うなぎ, ウナギ, 鰻, ちくわ, かまぼこ, '
        'はんぺん, さつま揚げ, 出汁, だし, 煮干し, 煮干, ナンプラー, めんつゆ, カレイ, ヒラメ, シーフード, キムチ',
    'ko':
        '생선*, *생선, 연어*, *연어, 참치*, *참치, 고등어*, 멸치*, *멸치, 대구살*, 대구, 명태*, 동태*, 북어*, 황태*, 갈치*, 가자미*, 광어*, 장어*, 꽁치*, '
        '삼치*, 조기, 어묵*, *어묵, 맛살*, 게맛살*, 액젓*, *액젓, 까나리*, 명란*, 날치알*, 가쓰오*, 가다랑어*, 다시다*, 엔초비*, 안초비*, 피시소스*, 도미, 우럭*, '
        '김치*, *김치, 해물*, 해산물*',
    'nl':
        'vis, ?*vis, vissen, witvis*, stokvis, zwaardvis*, koolvis*, vissaus, visbouillon*, visolie, visfilet*, vissticks, visfond, viskoek*, '
        '*zalm*, tonijn*, *kabeljauw*, haring, haringen, haringfilet*, makreel*, *forel, forel*, ansjovis*, sardien*, *kaviaar*, schol, '
        'scholfilet*, heilbot*, schelvis*, paling*, zeebaars*, zeeduivel*, ?tong, tongfilet*, surimi*, worcester*',
    'pl':
        'ryb*, losos*, tunczyk*, dorsz*, makrel*, sledz*, sardynk*, pstrag*, karp, karpia, mintaj*, anchois, sardel*, szprot*, halibut*, '
        'morszczuk*, fladr*, ?sola, ?soli, wegorz*, sandacz*, szczupak*, kawior*, ikra, ikry, surimi, worcester*, panga, pangi, tilapi*, '
        'paluszk* krabow*',
    'pt':
        'peixe, salmao, atum, bacalhau, pescada, sardinha, cavala, truta, anchova, robalo, =dourada, filete|filetes|posta|postas de dourada, '
        'linguado, arenque, tamboril, garoupa, carapau, caviar, corvina, tilapia',
    'ru':
        'рыб*, лосос*, семг*, форел*, тунец, тунц*, треск*, скумбри*, сельдь, сельди, сельдью, селед*, анчоус*, сардин*, шпрот*, минтай*, минтая, '
        'хек, хека, судак*, щук*, карп, карпа, палтус*, камбал*, окун*, икра, икры, икру, икрой, угорь, угря, кильк*, горбуш*, кета, кеты, кету, '
        'осетр*, сурими, крабов* палоч*, вустер*, ворчестер*, морепродукт*',
    'zh':
        '鱼, 魚, 鲑, 鮭, 鲔, 鮪, 鳕, 鱈, 鲈, 鱸, 鳗, 鰻, 鲳, 鯧, 沙丁, 柴鱼, 蟹柳, 蟹棒, 伍斯特, 海鲜, 海鮮',
  },
  Allergen.shellfish: {
    'en':
        'shellfish, seafood, crustacean, shrimp, prawn, crab, crabmeat, lobster, crayfish, crawfish, langoustine, scampi, krill, bisque, '
        'belacan, xo sauce, surimi, crab stick, crabstick, kimchi, kimchee',
    'de':
        '*garnele*, *krabbe*, krebs*, *krebs, *krebse, hummer*, *languste*, *shrimp*, *schrimp*, scampi*, meeresfruchte*, krustentier*, '
        'schalentier*, gambas, krevette*, crevette*, surimi*',
    'es':
        'marisco, camaron, camarones, gamba, langostino, langosta, cangrejo, jaiba, cigala, bogavante, centollo, necora, buey de mar, '
        'percebe, crustaceo',
    'fr':
        'crevette, crabe, homard, langouste, langoustine, ecrevisse, fruits de mer, crustace, gambas, tourteau, araignee de mer, surimi',
    'it':
        'gambero, gamberi, gamberetto, gamberetti, gamberone, gamberoni, mazzancolla, mazzancolle, granchio, granchi, aragosta, aragoste, '
        'astice, scampo, scampi, frutti di mare, crostaceo, crostacei, surimi, granseola',
    'ja':
        'えび, エビ, 海老, 蝦, かに, カニ, 蟹, ロブスター, シーフード, 甲殻類, ザリガニ, シャコ, オマール, オキアミ, キムチ',
    'ko':
        '새우*, *새우, 게, 게살*, 꽃게*, 대게*, 킹크랩*, 크랩*, 랍스터*, 바닷가재*, 해물*, 해산물*, 갑각류*, 가재*, 맛살*, 게맛살*, 크래미*, 김치*, *김치',
    'nl':
        '*garnaal, *garnalen, garnalen*, krab*, *krab, *kreeft*, scampi*, langoustine*, zeevruchten*, schaaldier*, schelpdier*, gamba, '
        'trassi*, terasi, kroepoek*, surimi*',
    'pl':
        'krewet*, krab, kraba, krabem, kraby, krabow*, homar*, langust*, owoc* morza, skorupiak*, ?raki, ?rakow, ?rak, rakow*, kryl*, surimi',
    'pt':
        'camarao, camaroes, gamba, caranguejo, siri, lagosta, lagostim, lagostins, marisco, frutos do mar, crustaceo, sapateira, kani',
    'ru':
        'кревет*, краб*, омар, омара, омары, лангуст*, рак, раки, раков, раков* шей*, морепродукт*, ракообразн*, криль, криля, сурими',
    'zh': '虾, 蝦, 蟹, 海鲜, 海鮮, 甲壳类, 甲殼類',
  },
  Allergen.mollusks: {
    'en':
        'mollusk, mollusc, snail, escargot, squid, calamari, octopus, cuttlefish, clam, clamato, mussel, oyster, scallop, abalone, conch, '
        'cockle, whelk, periwinkle, geoduck, winkle, seafood, shellfish, vongole',
    'de':
        '*muschel*, *tintenfisch*, calamari*, kalmar*, sepia*, schnecke, schnecken, weinbergschnecke*, auster*, krake, kraken, oktopus*, '
        'pulpo, weichtier*, meeresfruchte*, vongole',
    'es':
        'mejillon, mejillones, almeja, calamar, calamares, pulpo, sepia, ostra, ostion, ostiones, vieira, caracol, caracoles, berberecho, '
        'chipiron, chipirones, navajas, molusco, marisco',
    'fr':
        'moules, ?moule, calmar, calamar, encornet, seiche, poulpe, huitre, escargot, palourde, saint|st jacques, bulot, bigorneau, bigorneaux, '
        'mollusque, fruits de mer, praire, petoncle',
    'it':
        'cozza, cozze, vongola, vongole, calamaro, calamari, calamaretti, seppia, seppie, polpo, polpi, moscardino, moscardini, ostrica, '
        'ostriche, capasanta, capesante, lumaca, lumache, mollusco, molluschi, frutti di mare, totano, totani',
    'ja':
        'いか, イカ, 烏賊, たこ, タコ, 蛸, あさり, アサリ, しじみ, はまぐり, ハマグリ, 牡蠣, かき油, カキ, オイスター, ホタテ, 帆立, ほたて, 貝, アワビ, あわび, 鮑, '
        'シーフード, エスカルゴ, サザエ',
    'ko':
        '오징어*, *오징어, 문어*, 낙지*, 주꾸미*, 쭈꾸미*, 조개*, *조개, 조갯살*, 바지락*, 홍합*, 굴, 굴소스*, 생굴*, 관자*, 가리비*, 전복*, 소라, 꼬막*, '
        '골뱅이*, 달팽이*, 해물*, 해산물*, 한치*, 연체류*',
    'nl':
        'mossel*, *mosselen, *inktvis*, calamari*, octopus*, oester*, *kokkel*, slak, slakken, *wijngaardslak*, sint jakob*, jakobsschelp*, '
        'coquille*, venusschelp*, weekdier*, zeevruchten*, schelpdier*, vongole, wulk*',
    'pl':
        'malze, malzy, malza, malzow*, kalmar*, osmiornic*, matw*, ostryg*, slimak*, przegrzebk*, omulk*, omulek, mieczak*, owoc* morza',
    'pt':
        'mexilhao, mexilhoes, lula, ?polvo, ?choco, ostra, vieira, ameijoa, berbigao, caracol, caracois, molusco, marisco, frutos do mar',
    'ru':
        'мидии, мидий, мидия, мидиями, кальмар*, осьминог*, каракатиц*, устриц*, устричн*, гребешок, гребешк*, улитк*, моллюск*, '
        'морепродукт*, рапан*',
    'zh':
        '鱿, 魷, 墨鱼, 墨魚, 章鱼, 章魚, 乌贼, 烏賊, 花枝, 蛤, 蚬, 蜆, 蚝, 蠔, 牡蛎, 牡蠣, 扇贝, 扇貝, 干贝, 干貝, 瑶柱, 瑤柱, 贻贝, 貽貝, 青口, 鲍鱼, 鮑魚, '
        '蜗牛, 蝸牛, 田螺, 海螺, 海鲜, 海鮮, 贝类, 貝類',
  },
  Allergen.treeNuts: {
    'en':
        'nut, almond, cashew, walnut, pecan, pistachio, macadamia, hazelnut, filbert, chestnut, pinenut, pinon, pignoli, marcona, praline, '
        'marzipan, nougat, gianduja, frangipane, nutella, amaretto, amaretti, orgeat, baklava, pesto, romesco, dukkah, macaron, noisette, '
        'frangelico, nocino, torrone, turron, trail mix, granola, muesli',
    'de':
        '*nuss*, *mandel*, *cashew*, *pistazie*, *marone*, maroni*, *kastanie*, pinienkern*, *marzipan*, *nougat*, *nugat*, *krokant*, '
        'makronen*, *pekan*, pesto*, musli*',
    'es':
        'nuez, nueces, almendra, almendrado, anacardo, avellana, pistacho, pinon, pinones, castana, pecana, frutos secos, fruto seco, '
        'mazapan, turron, praline, maranon',
    'fr':
        'noix, noisette, amande, amandine, pistache, pignon, cajou, chataigne, marrons, creme de marron, pralin, praline, massepain, nougat, '
        'nougatine, frangipane, calisson, fruits a coque, pecan, dacquoise',
    'it':
        'noce, noci, nocciola, nocciole, mandorla, mandorle, pistacchio, pistacchi, pinolo, pinoli, anacardo, anacardi, castagna, castagne, '
        'marroni, torrone, marzapane, gianduia, frutta secca, frutta a guscio, pralina',
    'ja':
        'ナッツ, アーモンド, くるみ, クルミ, 胡桃, ピスタチオ, マカダミア, マカデミア, ピーカン, ペカン, 松の実, 栗, マロン, プラリネ, マジパン, ヌテラ, 杏仁',
    'ko':
        '견과*, 아몬드*, *아몬드, 호두*, *호두, 캐슈*, 피스타치오*, 헤이즐넛*, 마카다미아*, 피칸*, 잣, 잣가루*, 밤, 깐밤*, 군밤*, 너트*, *넛, 누텔라*, 페스토*',
    'nl':
        'noot, noten, *noot, *noten, *nootje, *nootjes, notenmix*, notenpasta*, *amandel*, cashew*, pistache*, pecan*, kastanje*, *kastanjes, '
        'pijnboompit*, marsepein*, noga, praline*, pesto*, hazelnoot*, walnoot*, muesli*, spijs',
    'pl':
        'orzech*, orzesz*, migdal*, pistacj*, nerkow*, laskow*, pekan*, kasztan*, pinii, piniow*, marcepan*, nugat*, pralin*, frangipan*, '
        'pesto, bakali*, makadami*',
    'pt':
        'noz, nozes, amendoa, caju, castanha, avela, pistache, pistacio, pinhao, pinhoes, pinoli, marzipa, macapao, praline, frutos secos, '
        'frutos de casca rija, oleaginosas, torrone, peca',
    'ru':
        'орех*, орешк*, ореш*, миндал*, кешью, фундук*, фисташ*, пекан*, кедров*, каштан*, макадами*, марципан*, пралине, нуга, нуги, песто, '
        'лещин*',
    'zh':
        '坚果, 堅果, 杏仁, 腰果, 核桃, 榛, 开心果, 開心果, 夏威夷果, 碧根果, 胡桃, 松子, 松仁, 栗, 巴旦木, 果仁, 能多益',
  },
  Allergen.peanuts: {
    'en':
        'peanut, groundnut, ground nut, arachis, monkey nut, satay, pad thai, kung pao, gado gado, mole sauce|poblano|paste, mixed nuts, '
        'nut butter, trail mix, beer nuts',
    'de': '*erdnuss*, sate, satesauce*, satesosse*, studentenfutter',
    'es': 'cacahuete, cacahuate, mani, manies',
    'fr': 'cacahuete, cacahouete, cacahouette, arachide, satay',
    'it': 'arachide, arachidi, nocciolina, noccioline',
    'ja': 'ピーナッツ, ピーナツ, 落花生, 南京豆, サテソース',
    'ko': '땅콩*, *땅콩, 피넛*',
    'nl': '*pinda*, aardnoot, aardnoten, sate*',
    'pl':
        'arachid*, fistaszk*, orzech*|orzesz* ziemn*, maslo|masla|maslem orzechow*, krem|pasta|pasty orzechow*',
    'pt': 'amendoim, amendoins, pacoca',
    'ru': 'арахис*, земляно* орех*',
    'zh': '花生, 沙茶',
  },
  Allergen.wheat: {
    'en':
        'wheat*, wholewheat, ~flour, ~bread, ~breadcrumb, ~breaded, ~breading, ~breadstick, ~pasta, ~noodle, ~cracker, ~cookie, ~biscuit, '
        '~*cake, ~shortbread, ~gingerbread, ~flatbread, ~cornbread, ~brownie, ~pastry, ~pie, ~piecrust, ~crust, ~dough, ~batter, ~roux, '
        '~tortilla, ~pita, ~pitta, ~naan, ~roti, ~chapati, ~paratha, ~lavash, ~matzo, ~matzah, ~matza, couscous, bulgur, bulghur, farro, spelt, '
        'emmer, einkorn, kamut, khorasan, freekeh, triticale, semolina, durum, ?farina, seitan, ~panko, ~crouton, ~crostini, =~toast, ~toasts, '
        '~slice|slices|piece|pieces toast, ~slice|slices|piece|pieces of toast, ~melba|french|texas toast, ~bagel, ~bun, ~brioche, ~croissant, '
        '~baguette, ~ciabatta, ~focaccia, ~sourdough, ~pretzel, ~muffin, ~scone, ~doughnut, ~donut, ~waffle, ~crepe, ~rolls, =~roll, '
        '~dinner|bread|crescent|hoagie|kaiser|sandwich roll, ~wraps, ~spaghetti, ~penne, ~macaroni, ~linguine, ~linguini, ~fettuccine, '
        '~fettucine, ~tagliatelle, ~pappardelle, ~lasagna, ~lasagne, ~vermicelli, ~?orzo, ~fusilli, ~farfalle, ~rigatoni, ~ziti, ~ravioli, '
        '~tortellini, ~cannelloni, ~gnocchi, ~capellini, ~bucatini, ~orecchiette, ~ditalini, ~cavatappi, ~rotini, ~conchiglie, ~tortelloni, '
        '~udon, ~ramen, ~soba, ~wonton, ~dumpling, ~gyoza, ~filo, ~phyllo, ~fillo, ~pizza, ~stuffing, ~gravy, ~soy|soya sauce, ~teriyaki, '
        '~hoisin, ~oreo, ~graham, ~ladyfinger, ~strudel, ~churro, ~cereal, ~bisquick, ~baking mix, ~bechamel, ~tempura, ~crumbs, ~baklava, '
        '~digestives, ~digestive, ~wafer, ~cream of mushroom|chicken|celery soup, ~condensed soup',
    'de':
        '*weizen*, *dinkel*, emmer, einkorn*, grunkern*, kamut, griess*, *griess, seitan, couscous, bulgur*, ~mehl*, ~*mehl, ~brot, ~brote*, ~brotk*, ~brots*, ~brotw*, ~brotr*, ~*brot, '
        '~*brote, ~*brotchen*, ~*brosel*, ~semmel*, ~*semmeln, ~nudel*, ~*nudel, ~*nudeln, ~spaghetti*, ~pasta*, ~teig*, ~*teig, ~kuchen*, '
        '~*kuchen, ~*keks*, ~*torte, ~torten*, ~zwieback*, ~?toast, ~toastbrot*, ~toastscheibe*, ~baguette*, ~brezel*, ~breze*, ~spatzle*, ~maultasche*, ~*knodel*, '
        '~*stollen, ~waffel*, ~pfannkuchen*, ~platzchen*, ~hornchen, ~makkaroni, ~lasagne*, ~fladen*, ~sojasauce*, ~sojasosse*, ~geback*, '
        '~strudel*, ~schupfnudel*, ~loffelbiskuit*, ~biskuit*, ~panade, ~paniermehl*',
    'es':
        'trigo, espelta, semola, seitan, cuscus, bulgur, ~harina, ~?pan, ~panes, ~pan rallado|molido|integral|blanco|duro|tostado, ~panecillo, '
        '~barra de pan, ~fideo, ~espagueti, ~macarron, ~macarrones, ~tallarin, ~tallarines, ~galleta, ~bizcocho, ~?masa, ~masa quebrada, '
        '~masa de pizza, ~hojaldre, ~empanada, ~empanadilla, ~tostada, ~pastel, ~magdalena, ~bollo, ~rebozado, ~empanizado, ~empanizador, '
        '~salsa de soja|soya, ~canelones',
    'fr':
        'ble, froment, epeautre, semoule, boulgour, couscous, seitan, ~farine, ~pain, ~baguette, ~brioche, ~chapelure, ~?pate, ~pates, '
        '~pate brisee|feuilletee|sablee|filo, ~nouille, ~biscuit, ~gateau, ~gateaux, ~biscotte, ~croissant, ~tarte, ~feuille|feuilles de brick, '
        '~crepe, ~crouton, ~sauce soja, ~coquillettes, ~boudoirs, ~speculoos, ~gaufre, ~galette, ~genoise, ~quenelle',
    'it':
        'grano, frumento, farro, semola, semolino, cuscus, seitan, ~farina, ~pane, ~pangrattato, ~pan grattato, ~pan carre, ~pancarre, '
        '~panino, ~panini, ~spaghetti, ~maccheroni, ~gnocco, ~biscotto, ~biscotti, ~torta, ~sfoglia, ~cracker, ~grissini, ~grissino, '
        '~piadina, ~piadine, ~pan di spagna, ~salsa di soia, ~crostini, ~crostino, ~fette biscottate, ~savoiardi, ~fregola, ~trofie, ~impasto',
    'ja':
        '小麦, 薄力粉, 強力粉, 中力粉, 全粒粉, セモリナ, デュラム, クスクス, 麩, セイタン, ブルグル, ~パン, ~麺, ~うどん, ~ウドン, ~ラーメン, ~そば, ~蕎麦, '
        '~そうめん, ~パスタ, ~スパゲ, ~マカロニ, ~ペンネ, ~ラザニア, ~ニョッキ, ~餃子の皮, ~ぎょうざの皮, ~春巻きの皮, ~春巻の皮, ~シュウマイの皮, ~ワンタン, ~クッキー, '
        '~ビスケット, ~ケーキ, ~クラッカー, ~天ぷら粉, ~てんぷら粉, ~お好み焼き粉, ~たこ焼き粉, ~から揚げ粉, ~唐揚げ粉, ~カレールー, ~カレールウ, ~シチュールー, '
        '~シチューの素, ~パイシート, ~パイ生地, ~ピザ, ~醤油, ~しょうゆ, ~しょう油, ~正油, ~揚げ玉, ~天かす, ~バゲット, ~焼きそば, ~カステラ, ~トルティーヤ, ~クルトン, ~ホワイトソース',
    'ko':
        '밀, 밀가루*, *밀가루, 통밀*, 중력분*, 강력분*, 박력분*, 부침가루*, 튀김가루*, 쿠스쿠스*, 세몰리나*, 듀럼*, ~빵, ~*빵, ~빵가루*, ~식빵*, ~국수*, '
        '~소면*, ~중면*, ~칼국수*, ~라면*, ~우동*, ~파스타*, ~스파게티*, ~마카로니*, ~만두*, ~과자*, ~쿠키*, ~케이크*, ~비스킷*, ~크래커*, ~또띠아*, '
        '~또르띠아*, ~토르티야*, ~바게트*, ~수제비*, ~간장*, ~*간장, ~고추장*, ~춘장*, ~어묵*, ~핫케이크*, ~피자*',
    'nl':
        '*tarwe*, spelt*, *griesmeel, griesmeel*, couscous*, bulgur*, seitan*, durum*, emmer, eenkoorn*, ~*bloem, ~*meel, ~brood*, ~*brood, '
        '~*broodje*, ~boterham*, ~paneermeel*, ~beschuit*, ~*pasta, ~spaghetti*, ~macaroni*, ~*noedel*, ~mie, ~bami*, ~*koek, ~*koeken, '
        '~*koekje*, ~*deeg, ~deeg*, ~*taart, ~taart*, ~cracker*, ~croissant*, ~sojasaus*, ~ketjap*, ~wrap, ~wraps, ~speculaas*, ~lange vingers, '
        '~beslag, ~vermicelli*, ~pannenkoek*, ~wafel*',
    'pl':
        'pszen*, orkisz*, semolin*, manna, manny, manne, kuskus*, bulgur*, seitan*, durum, ~maka, ~?maki, ~?make, ~chleb*, ~bulka, ~bulki, '
        '~bulke, ~bulek, ~bulecz*, ~makaron*, ~spaghetti, ~klusk*, ~pierog*, ~ciast*, ~herbatnik*, ~sucharek, ~sucharki, ~bagietk*, ~grzank*, '
        '~kopytk*, ~pyzy, ~krakers*, ~nalesnik*, ~wafel, ~wafle, ~sos* sojow*, ~biszkopt*, ~tortill*, ~panierk*, ~drozdzow*, ~rogal*',
    'pt':
        'trigo, espelta, semola, semolina, cuscuz, seitan, bulgur, triguilho, ~farinha, ~pao, ~paes, ~paozinho, ~massa, ~macarrao, ~espaguete, '
        '~esparguete, ~lasanha, ~biscoito, ~bolacha, ~bolo, ~torrada, ~panado, ~molho de soja, ~shoyu, ~nhoque, ~empada, ~aletria, ~panqueca',
    'ru':
        'пшениц*, пшенич*, манка, манки, манку, манкой, манн*, полб*, спельт*, семолин*, кускус*, булгур*, сейтан*, ~мука, ~муки, ~муку, ~мукой, '
        '~муке, ~хлеб*, ~батон*, ~булк*, ~булоч*, ~багет*, ~лаваш*, ~сухар*, ~макарон*, ~спагетти, ~лапш*, ~вермишел*, ~тесто, ~теста, ~тестом, '
        '~печенье, ~печенья, ~печеньем, ~вафл*, ~вафел*, ~блин*, ~панировоч*, ~пельмен*, ~вареник*, ~крекер*, ~гренк*, ~торт, ~торта, ~торты, '
        '~пирог*, ~пирож*, ~соев* соус*, ~соус* соев*, ~лазань*, ~тортиль*, ~пряник*, ~бисквит*, ~кекс*, ~сушки, ~сушек, ~баранки, ~паста, '
        '~пасты, ~пасту, ~слоен*',
    'zh':
        '小麦, 小麥, ~面粉, ~麵粉, ~麪粉, 面筋, 麵筋, 低筋, 高筋, 中筋, 全麦, 全麥, 粗麦, 库斯库斯, 麸, 麩, ~面包, ~麵, ~麪, ~面条, ~挂面, ~拉面, ~乌冬, ~烏龍麵, ~意面, '
        '~意大利面, ~通心粉, ~方便面, ~荞麦面, ~手擀面, ~鸡蛋面, ~面团, ~面皮, ~千层面, ~饺, ~餃, ~馄饨, ~餛飩, ~云吞, ~雲吞, ~春卷皮, ~馒头, ~饅頭, ~饼干, ~餅乾, '
        '~蛋糕, ~吐司, ~披萨, ~披薩, ~油条, ~油條, ~酱油, ~醬油, ~生抽, ~老抽, ~蚝油, ~蠔油, ~曲奇, ~煎饼',
  },
  Allergen.soy: {
    'en':
        'soy, soya, soybean, soyabean, tofu, tempeh, edamame, miso, natto, tamari, shoyu, okara, yuba, bean curd, beancurd, '
        'textured vegetable protein, tvp, teriyaki, hoisin, liquid aminos, gochujang, doenjang, vegetable protein, ponzu, douchi, '
        'black bean sauce, bean paste',
    'de': '*soja*, tofu*, *tofu, tempeh*, miso*, edamame*, teriyaki*, shoyu, hoisin*',
    'es': 'soja, soya, tofu, tempeh, miso, edamame',
    'fr': 'soja, tofu, tempeh, miso, edamame, tamari',
    'it': 'soia, tofu, tempeh, miso, edamame, tamari',
    'ja':
        '大豆, 豆腐, 豆乳, 味噌, みそ, 醤油, しょうゆ, しょう油, 正油, 納豆, 枝豆, おから, 油揚げ, 油あげ, 厚揚げ, きな粉, きなこ, 湯葉, テンペ, ポン酢, ぽん酢, 豆板醤, '
        'コチュジャン, 甜麺醤, めんつゆ, がんもどき',
    'ko':
        '콩, 대두*, 두부*, *두부, 두유*, 간장*, *간장, 된장*, *된장, 고추장*, 쌈장*, 춘장*, 청국장*, 유부*, 콩나물*, 콩가루*, 메주*, 낫토*, 템페*, 풋콩*, '
        '미소, 검은콩*, 서리태*, 콩국*',
    'nl': '*soja*, tofu*, tahoe*, tempe, tempeh*, miso*, edamame*, ketjap*, tauge*, teriyaki*, hoisin*',
    'pl': 'soja, soi, soje, sojow*, tofu, tempeh*, miso, edamame',
    'pt': 'soja, tofu, tempeh, misso, edamame, shoyu',
    'ru': 'соя, сои, сою, соев*, тофу, темпе, мисо, эдамаме, терияки',
    'zh':
        '大豆, 黄豆, 黃豆, 豆腐, 豆浆, 豆漿, 豆奶, 酱油, 醬油, 生抽, 老抽, 味噌, 毛豆, 豆豉, 豆瓣, 腐竹, 豆皮, 豆干, 千张, 纳豆, 納豆, 黑豆, 腐乳, 甜面酱, 甜麵醬, '
        '蚝油, 蠔油',
  },
  Allergen.sesame: {
    'en':
        'sesame, tahini, tahina, tehina, hummus, houmous, humus, halvah, halva, gomashio, gomasio, furikake, zaatar, za atar, benne seed, '
        'gingelly, dukkah, baba ganoush, everything bagel, everything seasoning, falafel',
    'de': '*sesam*, tahin*, hummus*, humus, halva, zaatar, falafel*',
    'es': 'sesamo, ajonjoli, tahini, tahina, hummus, falafel',
    'fr': 'sesame, tahin, tahini, tahine, houmous, hoummous, falafel',
    'it': 'sesamo, tahina, tahini, tahin, hummus, falafel',
    'ja': 'ごま, ゴマ, 胡麻, タヒニ, タヒーニ, フムス, ふりかけ, ラー油, 芝麻',
    'ko':
        '참깨*, 깨, 깨소금*, 통깨*, 볶은깨*, 검은깨*, 흑임자*, 참기름*, *참기름, 타히니*, 후무스*, 깨가루*, 쌈장*',
    'nl': '*sesam*, tahin*, hummus*, houmous, falafel*, zaatar, halva',
    'pl': 'sezam*, tahin*, hummus*, chalw*, falafel*',
    'pt': 'gergelim, sesamo, tahine, tahini, homus, hummus, falafel',
    'ru': 'кунжут*, тахин*, хумус*, халв*, фалафел*, сезам*',
    'zh': '芝麻, 麻油, 香油, 麻酱, 麻醬, 鹰嘴豆泥, 鷹嘴豆泥, 胡麻',
  },
  Allergen.mustard: {
    'en': 'mustard, dijon, piccalilli, mayonnaise, mayo, vinaigrette',
    'de': '*senf*, *mostrich*, vinaigrette*',
    'es': 'mostaza, dijon, vinagreta',
    'fr': 'moutarde, vinaigrette',
    'it': 'senape, mostarda, vinaigrette',
    'ja': 'マスタード, からし, カラシ, 辛子, 芥子',
    'ko': '겨자*, 머스타드*, *머스타드, 머스터드*, 연겨자*, 갓김치*',
    'nl': '*mosterd*, vinaigrette*, piccalilly',
    'pl': 'musztard*, gorczyc*, winegret*',
    'pt': 'mostarda, vinagrete',
    'ru': 'горчиц*, горчич*',
    'zh': '芥末, 芥子, 芥菜籽, 黄芥, 黃芥',
  },
  Allergen.celery: {
    'en':
        'celery, celeriac, mirepoix, bouillon, stock|broth cube, vegetable stock|broth, soup mix, v8',
    'de': '*sellerie*, suppengrun*, suppengemuse*, *bruhwurfel*, gemusebruhe*, suppenwurze*',
    'es':
        'apio, apionabo, caldo de verduras, caldo vegetal, pastilla|cubito|cubitos de caldo, sofrito',
    'fr': 'celeri, cube|cubes de bouillon, bouillon, bouquet garni, mirepoix',
    'it': 'sedano, soffritto, ?dado, brodo vegetale, brodo di verdure',
    'ja': 'セロリ, セルリ, コンソメ, ブイヨン, ミルポワ',
    'ko': '셀러리*, 샐러리*, 치킨스톡*, 부용*',
    'nl': '*selderij*, *selderie*, knolselder*, bleekselder*, soepgroente*, bouillonblok*, groentebouillon*',
    'pl': 'seler*, wloszczyzn*, kostk* roso*, kostk* bulionow*, bulion* warzywn*, wegeta, vegeta',
    'pt': 'aipo, salsao, caldo de legumes, cubo|cubos de caldo',
    'ru': 'сельдере*, бульонн* кубик*, овощн* бульон*',
    'zh': '芹, 高汤块, 高湯塊, 浓汤宝, 濃湯寶',
  },
  Allergen.lupin: {
    'en': 'lupin, lupine, lupini',
    'de': '*lupine*',
    'es': 'altramuz, altramuces, lupino, chocho',
    'fr': 'lupin',
    'it': 'lupino, lupini',
    'ja': 'ルピナス, ルピン, ルーピン, はうちわ豆',
    'ko': '루핀*, 루피너스*, 루피니*',
    'nl': '*lupine*',
    'pl': 'lubin, lubinu, lubinow*',
    'pt': 'tremoco, lupino',
    'ru': 'люпин*',
    'zh': '羽扇豆',
  },
  Allergen.sulfites: {
    'en':
        'sulfite, sulphite, sulfur|sulphur dioxide, metabisulfite, metabisulphite, bisulfite, bisulphite, e220, wine, dried fruit, '
        'dried apricot, raisin, sultana, balsamic, cider, grape juice, maraschino, bottled lemon juice, sauerkraut, instant potato, prune, '
        'dried cranberry, dried cranberries, champagne, prosecco, vermouth, sherry, marsala',
    'de':
        '*sulfit*, schwefeldioxid*, wein, *wein, weinessig*, weissweinessig*, rotweinessig*, trockenobst*, trockenfruchte*, rosine*, '
        'getrocknete aprikosen, sultanine*, balsamico*, sekt, sauerkraut*',
    'es':
        'sulfito, metabisulfito, dioxido de azufre, vino, pasas, orejones, frutas secas, balsamico, cava, sidra',
    'fr':
        'sulfite, metabisulfite, dioxyde de soufre, vin, raisins secs, abricot sec, abricots secs, fruits secs, balsamique, champagne, cidre, '
        'choucroute',
    'it':
        'solfito, solfiti, metabisolfito, anidride solforosa, vino, balsamico, uvetta, albicocche secche, frutta secca, prosecco, spumante, '
        'marsala',
    'ja':
        '亜硫酸, ワイン, ドライフルーツ, レーズン, 干しぶどう, ドライアプリコット, バルサミコ, シャンパン, かんぴょう, 二酸化硫黄',
    'ko': '아황산*, 와인*, *와인, 건포도*, 건과일*, 말린 과일*, 발사믹*, 샴페인*, 건살구*',
    'nl':
        '*sulfiet*, zwaveldioxide*, wijn*, *wijn, rozijn*, krent, krenten*, gedroogd fruit, gedroogde abrikozen, balsamico*, zuurkool*',
    'pl':
        'siarczyn*, pirosiarczyn*, dwutlen* siarki, wino, wina, winem, winny, winnego, rodzynk*, suszon* morel*, suszon* owoc*, balsamicz*, '
        'szampan*, cydr*, kapust* kiszon*',
    'pt':
        'sulfito, metabissulfito, dioxido de enxofre, vinho, passas, uva passa, frutas secas, frutos secos, balsamico, espumante, sidra',
    'ru':
        'сульфит*, диоксид серы, метабисульфит*, вино, вина, вином, винн*, изюм*, курага, кураги, курагу, сухофрукт*, чернослив*, '
        'бальзамич*, шампанск*, сидр*',
    'zh': '亚硫酸, 亞硫酸, 二氧化硫, 葡萄酒, 红酒, 紅酒, 葡萄干, 葡萄乾, 果干, 果乾, 杏干, 香槟, 香檳, 巴萨米克, 蜜饯, 蜜餞',
  },
  Allergen.gluten: {
    'en':
        'gluten, barley, rye, malt, malted, ~oat, ~oatmeal, ~oatcake, brewer yeast, brewers yeast, beer, ale, lager, stout, pumpernickel, '
        '~granola, ~muesli, marmite, vegemite, bran',
    'de':
        'gluten*, *gerste*, *graupen*, *roggen*, malz*, *malz, ~hafer*, ~*hafer, bier, *bier, pumpernickel, ~musli*',
    'es': 'gluten, cebada, centeno, malta, ~avena, cerveza',
    'fr': 'gluten, orge, seigle, malt, ~avoine, biere',
    'it': 'glutine, ?orzo, segale, malto, ~avena, birra',
    'ja':
        'グルテン, 大麦, ライ麦, 麦芽, モルト, 押し麦, もち麦, 麦みそ, 麦茶, ~オート麦, ~オートミール, ~オーツ, ビール',
    'ko':
        '글루텐*, 보리, 보리쌀*, 보릿가루*, 찰보리*, 호밀*, 맥아*, 엿기름*, ~귀리*, ~오트밀, ~오트, 맥주*, 몰트*',
    'nl':
        'gluten*, *gerst*, gort, parelgort, rogge*, *rogge, mout, gerstemout*, moutextract*, moutsiroop*, ~haver*, ~*haver, bier, *bier, '
        '~muesli*',
    'pl':
        'gluten*, jeczm*, peczak*, zyto, zyta, zytn*, slod, slodu, slodow*, ~owsian*, ~owies, ~owsa, piwo, piwa, piwem, zurek*, otreb*',
    'pt': 'gluten, cevada, centeio, malte, ~aveia, cerveja',
    'ru':
        'глютен*, клейковин*, ячмен*, ячнев*, перлов*, рожь, ржи, ржан*, солод, солода, солодов*, ~овес, ~овса, ~овсян*, пиво, пива, пивом, '
        'пивн*, отруб*',
    'zh': '麸质, 麩質, 谷朊, 大麦, 大麥, 黑麦, 黑麥, 麦芽, 麥芽, 裸麦, 青稞, ~燕麦, ~燕麥, 啤酒',
  },
  Allergen.corn: {
    'en':
        'corn, sweetcorn, maize, cornmeal, cornstarch, cornflour, cornflake, cornbread, popcorn, polenta, grits, hominy, masa, tortilla chip, '
        'nacho, taco shell, tostada, tamale, elote, hfcs, high fructose, dextrose, maltodextrin, glucose syrup, baking powder, '
        'powdered|confectioners|confectioner sugar, cornhusk, nixtamal',
    'de':
        '?mais, ?*mais, maismehl*, maisstarke*, maiskorn*, maiskolben*, maisgriess*, zuckermais*, gemusemais*, maisol*, maissirup*, '
        'maistortilla*, maiswaffel*, polenta*, popcorn*, maizena, glukosesirup*, tortillachip*, nacho*, speisestarke*',
    'es':
        'maiz, maicena, choclo, elote, polenta, palomita, masa harina, nacho, mazorca, pozole',
    'fr': '?mais, maizena, polenta, popcorn, pop corn, sirop|fecule|farine|epi|epis|amidon de mais, sirop de glucose',
    'it':
        '?mais, granturco, granoturco, polenta, maizena, amido|farina di mais, farina gialla, popcorn, pannocchia, pannocchie',
    'ja': 'とうもろこし, トウモロコシ, コーン, ポレンタ',
    'ko': '옥수수*, *옥수수, 콘, 콘스타치*, 전분, 옥분*, 폴렌타*, 팝콘*, 물엿*, 스위트콘*, 콘시럽*',
    'nl':
        '?mais, ?*mais, maismeel*, maiszetmeel*, maisbloem*, maisolie*, maischips, maistortilla*, suikermais*, maiskolf*, maiskolven, '
        'maiswafel*, maizena*, polenta*, popcorn*, nacho*, tortillachips',
    'pl': 'kukuryd*, polent*, popcorn*, maizen*, mazen*, nacho*, syrop* glukozow*',
    'pt': 'milho, maisena, fuba, polenta, pipoca, canjica, pamonha, curau, nacho',
    'ru': 'кукуруз*, полент*, попкорн*, мамалыг*',
    'zh': '玉米, 粟米, 爆米花, 玉蜀黍, 苞米',
  },
  Allergen.nightshades: {
    'en':
        'tomato, passata, ketchup, marinara, salsa, potato, hash brown, fries, eggplant, aubergine, peppers, '
        'bell|red|green|yellow|orange|sweet|hot|chili|chilli|chile|roasted|jarred|banana|serrano|ancho|cayenne|poblano|aleppo|romano pepper, '
        'pepper +flake|flakes|diced|chopped|sliced|seeded|deseeded|cored|roasted|strips|halved|julienned, paprika, cayenne, chili, chilli, '
        'chile, jalapeno, habanero, serrano, chipotle, ancho, poblano, capsicum, pimento, pimiento, pepperoncini, sriracha, tabasco, '
        'hot sauce, harissa, gochujang, gochugaru, curry powder, goji, tomatillo, sambal, crisps, kimchi',
    'de':
        '*tomate*, *kartoffel*, *paprika*, *aubergine*, *chili*, *peperoni*, *peperoncini*, cayenne*, ketchup*, passata, pommes, tabasco, '
        'erdapfel*, *pfefferschote*, harissa',
    'es':
        'tomate, jitomate, tomatito, patata, papas, ?papa, berenjena, pimiento, pimenton, chile, aji, morron, guindilla, cayena, jalapeno, '
        'salsa, ketchup, tomatillo, chipotle',
    'fr':
        'tomate, pomme|pommes de terre, patate, aubergine, poivron, piment, paprika, cayenne, espelette, ketchup, harissa, frites, '
        'ratatouille',
    'it':
        'pomodoro, pomodori, pomodorino, pomodorini, passata, pelati, patata, patate, melanzana, melanzane, peperone, peperoni, peperoncino, '
        'peperoncini, paprika, ketchup, friggitelli',
    'ja':
        'トマト, じゃがいも, ジャガイモ, じゃが芋, 馬鈴薯, なす, ナス, 茄子, ピーマン, パプリカ, 唐辛子, とうがらし, トウガラシ, 鷹の爪, チリ, ケチャップ, ポテト, しし唐, '
        'ししとう, ラー油, 豆板醤, コチュジャン, タバスコ, 一味, 七味, キムチ',
    'ko':
        '토마토*, *토마토, 감자*, *감자, 가지, 가지나물*, 피망*, 파프리카*, 고추*, *고추, 고춧가루*, 고추장*, 케첩*, 케찹*, 칠리*, 핫소스*, 김치*',
    'nl':
        '*tomaat*, *tomaten*, *aardappel*, *aubergine*, paprika*, pepers, rode|groene|spaanse|gele peper, *chilipeper*, cayennepeper*, chili*, '
        'ketchup*, passata, friet*, sambal*, krieltje*',
    'pl':
        'pomidor*, ziemniak*, ziemniacz*, kartofl*, baklazan*, papryk*, chili, chilli, ketchup*, frytk*, pieprz* cayenne, passat*, peperoni',
    'pt':
        'tomate, batata, berinjela, beringela, pimentao, pimentoes, pimento, pimentas, malagueta, '
        'pimenta malagueta|vermelha|calabresa|caiena|verde|dedo, piri piri, colorau, paprica, ketchup, jalapeno',
    'ru':
        'помидор*, томат*, картоф*, картош*, баклажан*, перцы, перцев, перчик*, болгарск*|сладк*|красн*|жгуч*|остр*|зелен*|желт* перец|перца|перцем, '
        'перец|перца болгарск*|сладк*|красн*|жгуч*|остр*|чили|кайенск*, паприк*, чили, кетчуп*, аджик*, лечо, чипсы',
    'zh':
        '番茄, 西红柿, 西紅柿, 土豆, 马铃薯, 馬鈴薯, 茄子, 辣椒, 青椒, 甜椒, 彩椒, 尖椒, 红椒, 紅椒, 剁椒, 泡椒, 薯条, 薯條, 洋芋, 豆瓣酱, 豆瓣醬, 枸杞',
  },
  Allergen.chocolate: {
    'en':
        'chocolate, choc, choco, cocoa, cacao, brownie, fudge, ganache, truffle, mocha, nutella, oreo',
    'de': '*schoko*, *kakao*, *kuverture*, brownie*, ganache*, nutella*',
    'es': 'chocolate, cacao, cocoa, brownie, nutella',
    'fr': 'chocolat, cacao, ganache, nutella, brownie',
    'it': 'cioccolato, cioccolata, cioccolatino, cioccolatini, cacao, gianduia, nutella',
    'ja': 'チョコ, ココア, カカオ, ガナッシュ, ブラウニー, ヌテラ',
    'ko': '초콜릿*, *초콜릿, 초콜렛*, 초코*, *초코, 코코아*, 카카오*, 가나슈*, 브라우니*, 누텔라*',
    'nl': '*chocola*, *choco*, cacao*, hagelslag*, ganache*, nutella',
    'pl': 'czekolad*, kakao*, nutell*, ganache, brownie',
    'pt': 'chocolate, cacau, achocolatado, brigadeiro, nutella',
    'ru': 'шоколад*, какао, ганаш*, нутелл*, брауни',
    'zh': '巧克力, 可可, 朱古力, 布朗尼, 能多益',
  },
  Allergen.caffeine: {
    'en':
        'coffee, espresso, cappuccino, ?latte, mocha, caffeine, tea, matcha, yerba mate, guarana, cola, coke, pepsi, energy drink, red bull, '
        'kombucha, kahlua, tiramisu, chocolate, cocoa',
    'de':
        '*kaffee*, espresso*, koffein*, ?tee, ?*tee, schwarztee*, gruntee*, matcha*, mate, cola, *schokolade*, *kakao*',
    'es': 'cafe, expreso, cafeina, ?te, te verde|negro|matcha, matcha, yerba mate, cola, chocolate, cacao',
    'fr': 'cafe, expresso, cafeine, ?the, the vert|noir, matcha, cola, chocolat, cacao',
    'it': 'caffe, espresso, caffeina, ?te, te verde|nero, matcha, cola, cioccolato, cacao',
    'ja':
        'コーヒー, 珈琲, エスプレッソ, カフェイン, カフェ, 緑茶, 紅茶, 抹茶, 煎茶, ほうじ茶, ウーロン茶, 烏龍茶, お茶, コーラ, チョコ, ココア',
    'ko': '커피*, *커피, 에스프레소*, 카페인*, 녹차*, 홍차*, 말차*, 우롱차*, 콜라*, 초콜릿*, 코코아*',
    'nl': '*koffie*, espresso*, cafeine*, thee, *thee, theebl*, matcha*, cola, chocola*, cacao*',
    'pl':
        'kawa, kawy, kawe, kawow*, espresso, kofein*, herbat*, matcha, matchy, yerba, cola, coli, czekolad*, kakao*',
    'pt':
        'cafe, expresso, cafeina, ?cha, cha verde|preto|mate, matcha, erva mate, guarana, cola, chocolate, cacau',
    'ru':
        'кофе, кофейн*, эспрессо, кофеин*, чай, чая, чаем, чайн* лист*, матча, матчи, мате, кола, колы, шоколад*, какао',
    'zh': '咖啡, 茶, 可乐, 可樂, 巧克力, 可可',
  },
  Allergen.alcohol: {
    'en':
        'alcohol, wine, beer, ale, lager, stout, vodka, whiskey, whisky, scotch, rum, gin, tequila, mezcal, brandy, cognac, armagnac, '
        'calvados, liqueur, liquor, schnapps, champagne, prosecco, sake, mirin, sherry, port, marsala, madeira, vermouth, bourbon, absinthe, '
        'amaretto, kahlua, baileys, cointreau, triple sec, grand marnier, limoncello, kirsch, aperol, campari, hard cider, shaoxing, '
        'shaohsing, soju, bitters, bourguignon, curacao, sangria, eggnog, advocaat, vanilla extract',
    'de':
        '*alkohol*, wein, *wein, bier, *bier, wodka, rum, whisky, *likor*, *schnaps, weinbrand*, cognac, sekt, champagner*, sherry*, '
        'portwein*, kirschwasser, madeira, wermut*, obstler, prosecco, weisswein*, rotwein*',
    'es':
        'alcohol, vino, cerveza, ?ron, vodka, whisky, ginebra, tequila, brandy, conac, licor, champan, cava, jerez, oporto, vermut, '
        'aguardiente, mezcal, pisco, sangria',
    'fr':
        'alcool, vin, biere, rhum, vodka, whisky, cognac, armagnac, calvados, liqueur, champagne, porto, madere, kirsch, eau de vie, pastis, '
        'cidre, vermouth, cointreau, marsala, xeres',
    'it':
        'alcol, alcool, vino, birra, rum, vodka, whisky, grappa, liquore, liquori, spumante, prosecco, marsala, vermut, brandy, cognac, '
        'limoncello, amaretto, sambuca, alchermes, maraschino, porto',
    'ja':
        '酒, ワイン, ビール, ブランデー, ウイスキー, ウィスキー, ウォッカ, みりん, 味醂, 焼酎, リキュール, シャンパン, コアントロー, アルコール, ジン, テキーラ, キルシュ',
    'ko':
        '술, 소주*, 맥주*, 와인*, *와인, 청주*, 맛술*, 미림*, 미향*, 막걸리*, 정종*, 럼, 럼주*, 보드카*, 위스키*, 브랜디*, 샴페인*, 알코올*, 요리술*, '
        '리큐르*, 청하',
    'nl':
        '*alcohol*, wijn, *wijn, bier, *bier, rum, wodka, whisky, cognac, jenever, *likeur*, champagne, sherry, port, vermout*, brandewijn, '
        'marsala, madera, prosecco, advocaat, cider, kirsch',
    'pl':
        'alkohol*, wino, wina, winem, piwo, piwa, piwem, wodk*, rum, rumu, rumem, whisky, koniak*, brandy, likier*, szampan*, nalewk*, '
        'spirytus*, porto, sherry, wermut*, cydr*',
    'pt':
        'alcool, vinho, cerveja, rum, vodca, vodka, cachaca, aguardente, uisque, whisky, conhaque, licor, champanhe, espumante, vermute, '
        'jerez, ginja, sidra',
    'ru':
        'алкогол*, спирт*, вино, вина, вином, пиво, пива, пивом, водк*, ром, рома, ромом, виски, коньяк*, бренди, ликер*, шампанск*, портвейн*, '
        'херес*, текил*, джин, джина, вермут*, саке, мирин*, сидр*, настойк*',
    'zh': '酒, 朗姆, 兰姆, 伏特加, 威士忌, 白兰地, 白蘭地, 味淋, 味醂, 花雕, 香槟, 香檳',
  },
  Allergen.citrus: {
    'en':
        'citrus, lemon, lemonade, lime, orange, grapefruit, tangerine, mandarin, clementine, satsuma, kumquat, yuzu, bergamot, pomelo, '
        'calamansi, ponzu, marmalade, citron, citric acid, triple sec, makrut, earl grey, zest',
    'de':
        '*zitrone*, *zitronat*, *limette*, *orange*, *apfelsine*, *mandarine*, *grapefruit*, *clementine*, *klementine*, pampelmuse*, '
        '*zitrus*, bergamotte*, kumquat*',
    'es':
        'limon, limones, lima, naranja, pomelo, toronja, mandarina, citrico, clementina, yuzu, cidra, bergamota',
    'fr':
        'citron, citronnade, orange, pamplemousse, mandarine, clementine, agrume, yuzu, bergamote, zeste, kumquat, combava, cedrat',
    'it':
        'limone, limoni, lime, arancia, arance, arancio, pompelmo, pompelmi, mandarino, mandarini, clementina, clementine, agrume, agrumi, '
        'bergamotto, cedro, chinotto, limoncello',
    'ja':
        'レモン, ライム, オレンジ, みかん, ミカン, 柚子, ゆず, ユズ, すだち, かぼす, グレープフルーツ, ポン酢, ぽん酢, 柑橘, はっさく, シトラス, 陳皮, マーマレード, きんかん',
    'ko':
        '레몬*, *레몬, 라임*, 오렌지*, *오렌지, 귤, 귤피*, 감귤*, 유자*, 자몽*, 한라봉*, 금귤*, 진피*, 시트러스*, 폰즈*',
    'nl':
        '*citroen*, limoen*, *sinaasappel*, *mandarijn*, *grapefruit*, *citrus*, clementine*, bergamot*, pompelmoes*, sukade*, yuzu',
    'pl':
        'cytryn*, limonk*, limon*, pomarancz*, grejpfrut*, mandaryn*, klementyn*, cytrus*, bergamot*, pomelo, kumkwat*',
    'pt':
        'limao, limoes, ?lima, laranja, toranja, tangerina, mexerica, bergamota, clementina, citrico, citrino, yuzu, pomelo',
    'ru':
        'лимон*, лайм*, апельсин*, грейпфрут*, мандарин*, цитрус*, цедр*, бергамот*, клементин*, помело, юдзу, кумкват*',
    'zh': '柠檬, 檸檬, 青柠, 青檸, 橙, 橘, 柑, 柚, 金桔, 桔, 陈皮, 陳皮, 莱姆, 萊姆',
  },
  Allergen.stoneFruits: {
    'en':
        'peach, nectarine, plum, prune, cherry, apricot, mango, lychee, damson, greengage, umeboshi, kirsch, maraschino, pluot, stone fruit',
    'de':
        '*pfirsich*, *nektarine*, *pflaume*, *zwetschge*, zwetschke*, *kirsch*, *aprikose*, *marille*, *mango*, *litschi*, mirabelle*, powidl',
    'es':
        'melocoton, melocotones, durazno, nectarina, ciruela, cereza, albaricoque, chabacano, damasco, mango, lichi, guinda',
    'fr':
        'peche, nectarine, prune, pruneau, pruneaux, cerise, griotte, abricot, mangue, litchi, mirabelle, quetsche, brugnon',
    'it':
        'pesca, pesche, nettarina, nettarine, prugna, prugne, susina, susine, ciliegia, ciliegie, ciliege, amarena, amarene, albicocca, '
        'albicocche, mango, litchi',
    'ja':
        '桃, ピーチ, ネクタリン, プラム, すもも, プルーン, 梅, うめ, さくらんぼ, チェリー, あんず, 杏, アプリコット, マンゴー, ライチ',
    'ko': '복숭아*, 천도복숭아*, 자두*, 체리*, 살구*, 매실*, 망고*, 리치, 앵두*, 푸룬*, 건자두*',
    'nl':
        'perzik*, nectarine*, pruim*, *pruimen, kers, kersen*, *kersen, abrikoos*, abrikozen*, mango*, lychee*, mirabel*',
    'pl':
        'brzoskwin*, nektaryn*, sliwka, sliwki, sliwek, sliwkow*, wisni*, czeresni*, morele, moreli, morela, morelow*, mango, liczi, mirabelk*, powidl*',
    'pt': 'pessego, nectarina, ameixa, cereja, ginja, damasco, alperce, manga, lichia',
    'ru':
        'персик*, нектарин*, слива, сливы, сливу, слив, сливов*, чернослив*, вишн*, вишен*, черешн*, абрикос*, курага, кураги, курагу, манго, '
        'личи, алыч*',
    'zh': '桃, 李子, 樱桃, 櫻桃, 车厘子, 車厘子, 杏, 芒果, 荔枝, 话梅, 話梅, 乌梅, 烏梅, 西梅, 梅子, 青梅',
  },
  Allergen.coconut: {
    'en': 'coconut, copra, coco, pina colada, laksa',
    'de': '*kokos*',
    'es': 'coco',
    'fr': 'coco',
    'it': 'cocco',
    'ja': 'ココナッツ, ココナツ, ココヤシ, ナタデココ',
    'ko': '코코넛*, *코코넛, 야자*',
    'nl': '*kokos*, santen',
    'pl': 'kokos*',
    'pt': 'coco',
    'ru': 'кокос*',
    'zh': '椰',
  },
  Allergen.garlic: {
    'en': 'garlic, garlicky, aioli, toum, allium',
    'de': '*knoblauch*, barlauch*, aioli',
    'es': 'ajo, alioli, ajillo, ajito',
    'fr': 'ail, aulx, aioli, persillade',
    'it': 'aglio, aioli',
    'ja': 'にんにく, ニンニク, 大蒜, ガーリック',
    'ko': '마늘*, *마늘, 갈릭*',
    'nl': '*knoflook*, daslook, aioli',
    'pl': 'czosn*',
    'pt': 'alho, aioli',
    'ru': 'чеснок*, чесноч*, черемш*',
    'zh': '蒜',
  },
  Allergen.onion: {
    'en': 'onion, shallot, leek, scallion, chive, ramp, allium',
    'de': '*zwiebel*, *schalotte*, lauch*, *schnittlauch*, porree*',
    'es': 'cebolla, cebolleta, cebollin, cebollino, puerro, chalota, chalote, cebollita',
    'fr': 'oignon, ognon, echalote, poireau, poireaux, ciboulette, cebette, cive',
    'it':
        'cipolla, cipolle, cipollotto, cipollotti, cipollina, cipolline, scalogno, scalogni, porro, porri',
    'ja':
        '玉ねぎ, たまねぎ, 玉葱, タマネギ, ねぎ, ネギ, 葱, エシャロット, リーキ, ニラ, にら, チャイブ, らっきょう, あさつき',
    'ko': '양파*, *양파, 파, 대파*, 쪽파*, 실파*, 부추*, 샬롯*, 파채*, 달래*',
    'nl':
        'ui, uien*, *uien, uitje, uitjes, lenteui, bosui, *uitjes, ajuin*, sjalot*, prei, preien, bieslook*',
    'pl': 'cebul*, szalotk*, ?por, pora, pory, porow*, szczypior*, dymk*',
    'pt': 'cebola, cebolinha, cebolinho, chalota, alho poro, alho frances, echalota',
    'ru': 'лук, лука, луку, луком, луков*, порей, порея, шалот*, шнит*',
    'zh': '葱, 蔥, 韭',
  },
  Allergen.mushrooms: {
    'en':
        'mushroom, shiitake, portobello, portabella, cremini, crimini, porcini, chanterelle, morel, truffle, enoki, maitake, shimeji, fungus, '
        'fungi, quorn',
    'de':
        '*pilz*, *champignon*, *pfifferling*, *morchel*, *truffel*, shiitake*, *seitling*, steinpilz*',
    'es':
        'champinon, champinones, seta, hongo, trufa, boletus, portobello, niscalo, huitlacoche, shiitake',
    'fr': 'champignon, cepe, girolle, morille, truffe, pleurote, chanterelle, shiitake, bolet',
    'it':
        'fungo, funghi, porcino, porcini, tartufo, tartufi, champignon, finferli, pleurotus, cardoncelli, prataioli',
    'ja':
        'きのこ, キノコ, 椎茸, しいたけ, シイタケ, しめじ, シメジ, えのき, エノキ, エリンギ, 舞茸, まいたけ, マッシュルーム, なめこ, きくらげ, キクラゲ, 木耳, 松茸, トリュフ, ポルチーニ',
    'ko': '버섯*, *버섯, 표고*, 새송이*, 느타리*, 팽이*, 양송이*, 목이*, 트러플*',
    'nl':
        '*champignon*, *paddenstoel*, *paddestoel*, cantharel*, *truffel*, shiitake*, oesterzwam*, eekhoorntjesbrood*, morielje*',
    'pl':
        'pieczark*, grzyb*, kurki, kurek, borowik*, prawdziwk*, boczniak*, trufl*, shiitake, smardz*',
    'pt':
        'cogumelo, champignon, shitake, shiitake, shimeji, trufa, funghi, portobello, porcini',
    'ru':
        'гриб*, шампиньон*, лисичк*, опята, опят, опен*, вешенк*, трюфел*, шиитак*, подосинов*, подберез*, сморч*',
    'zh': '菇, 口蘑, 蘑, 木耳, 松露, 银耳, 銀耳, 牛肝菌, 菌',
  },
  Allergen.avocado: {
    'en': 'avocado, guacamole, guac',
    'de': '*avocado*, guacamole*',
    'es': 'aguacate, palta, guacamole',
    'fr': 'avocat, guacamole',
    'it': 'avocado, guacamole',
    'ja': 'アボカド, アボガド, ワカモレ, ワカモーレ',
    'ko': '아보카도*, *아보카도, 과카몰리*, 과카몰레*',
    'nl': '*avocado*, guacamole*',
    'pl': 'awokado, avocado, guacamole',
    'pt': 'abacate, avocado, guacamole',
    'ru': 'авокадо, гуакамоле',
    'zh': '牛油果, 鳄梨, 鱷梨, 酪梨',
  },
  Allergen.banana: {
    'en': 'banana, plantain',
    'de': '*banane*',
    'es': 'platano, banana, banano, guineo, cambur, tostones',
    'fr': 'banane, plantain',
    'it': 'banana, banane, platano',
    'ja': 'バナナ, プランテン',
    'ko': '바나나*, *바나나, 플랜틴*',
    'nl': '*banaan*, *bananen*',
    'pl': 'banan*, plantan*',
    'pt': 'banana',
    'ru': 'банан*, плантан*',
    'zh': '香蕉, 芭蕉, 大蕉',
  },
  Allergen.kiwi: {
    'en': 'kiwi, kiwifruit',
    'de': 'kiwi*',
    'es': 'kiwi, quivi',
    'fr': 'kiwi',
    'it': 'kiwi',
    'ja': 'キウイ, キーウィ',
    'ko': '키위*, *키위, 참다래*',
    'nl': 'kiwi*',
    'pl': 'kiwi',
    'pt': 'kiwi, quiui',
    'ru': 'киви',
    'zh': '猕猴桃, 獼猴桃, 奇异果, 奇異果',
  },
  Allergen.latexFoods: {
    'en':
        'chestnut, papaya, passion fruit, passionfruit, fig, mango, pineapple, strawberry, melon, watermelon, tomato, potato, celery',
    'de':
        '*kastanie*, *marone*, papaya*, passionsfrucht*, maracuja*, feige*, *feigen, *mango*, *ananas*, *erdbeer*, melone*, *melone, '
        '*tomate*, *kartoffel*, *sellerie*',
    'es':
        'castana, papaya, maracuya, higo, mango, pina, fresa, melon, melones, tomate, patata, papas, apio',
    'fr':
        'chataigne, papaye, fruit de la passion, figue, mangue, ananas, fraise, melon, tomate, pomme|pommes de terre, celeri',
    'it':
        'castagna, castagne, papaia, papaya, frutto della passione, fico, fichi, mango, ananas, fragola, fragole, melone, pomodoro, pomodori, '
        'patata, patate, sedano',
    'ja':
        '栗, パパイヤ, パパイア, パッションフルーツ, いちじく, イチジク, マンゴー, パイナップル, いちご, イチゴ, 苺, メロン, トマト, じゃがいも, セロリ',
    'ko':
        '밤, 깐밤*, 파파야*, 패션프루트*, 패션후르츠*, 무화과*, 망고*, 파인애플*, 딸기*, *딸기, 멜론*, 토마토*, *토마토, 감자*, 셀러리*',
    'nl':
        'kastanje*, papaja*, passievrucht*, vijg, vijgen*, mango*, ananas*, aardbei*, *meloen*, *tomaat*, *tomaten*, *aardappel*, *selderij*',
    'pl':
        'kasztan*, papaj*, marakuj*, figi, fig, figa, figow*, mango, ananas*, truskaw*, melon*, pomidor*, ziemniak*, seler*',
    'pt':
        'castanha, mamao, papaia, maracuja, figo, manga, abacaxi, ananas, morango, melao, tomate, batata, aipo',
    'ru':
        'каштан*, папай*, маракуй*, инжир*, манго, ананас*, клубник*, клубнич*, дыня, дыни, дынн*, помидор*, томат*, картоф*, сельдере*',
    'zh':
        '栗, 木瓜, 百香果, 无花果, 無花果, 芒果, 菠萝, 菠蘿, 鳳梨, 凤梨, 草莓, 甜瓜, 哈密瓜, 番茄, 西红柿, 土豆, 马铃薯, 芹',
  },
  Allergen.fodmap: {
    'en':
        'apple, pear, watermelon, mango, honey, agave, bean, lentil, chickpea, cauliflower, cashew, pistachio, milk, mushroom, asparagus, '
        'artichoke, blackberry, cherry, peach, plum, inulin, chicory, high fructose, sorbitol, mannitol, xylitol, hummus',
    'de':
        '*apfel, apfel*, birne*, wassermelone*, *honig*, agave*, *bohne*, linsen*, *linsen, kichererbse*, blumenkohl*, *milch*, spargel*, '
        'artischocke*, *pilz*, *champignon*, pfirsich*, pflaume*, inulin, sorbit*',
    'es':
        'manzana, pera, sandia, miel, agave, alubia, frijol, frijoles, judia, lenteja, garbanzo, coliflor, leche, esparrago, alcachofa, '
        'champinon, champinones, mango',
    'fr':
        'pomme, poire, pasteque, miel, agave, haricot, lentille, pois chiche, pois chiches, chou fleur, lait, asperge, artichaut, '
        'champignon, mangue',
    'it':
        'mela, mele, pera, pere, anguria, miele, agave, fagiolo, fagioli, lenticchia, lenticchie, cece, ceci, cavolfiore, latte, asparago, '
        'asparagi, carciofo, carciofi, fungo, funghi, mango',
    'ja':
        'りんご, リンゴ, 林檎, 梨, スイカ, すいか, 西瓜, はちみつ, ハチミツ, 蜂蜜, アガベ, 豆, カリフラワー, 牛乳, アスパラ, きのこ, マッシュルーム, マンゴー',
    'ko':
        '사과*, 배, 수박*, 꿀, 벌꿀*, 아가베*, 콩, 강낭콩*, 렌틸*, 병아리콩*, 콜리플라워*, 컬리플라워*, 우유*, 아스파라거스*, 버섯*, 망고*',
    'nl':
        'appel*, *appel, *appels, ?peer, peren, watermeloen*, *honing*, agave*, *boon, *bonen, linze*, kikkererwt*, bloemkool*, *melk*, '
        'asperge*, artisjok*, *champignon*, mango*',
    'pl':
        'jablk*, jablek, gruszk*, gruszek, arbuz*, miod, miodu, miodem, agaw*, fasol*, soczewic*, ciecierzyc*, cieciork*, kalafior*, mlek*, '
        'szparag*, karczoch*, pieczark*, mango',
    'pt':
        'maca, pera, melancia, mel, agave, feijao, feijoes, lentilha, grao de bico, couve flor, leite, aspargo, espargo, alcachofra, '
        'cogumelo, manga',
    'ru':
        'яблок*, яблоч*, груш*, арбуз*, мед, меда, медом, медов*, агав*, фасол*, чечевиц*, нут, нута, нутов*, цветн* капуст*, молок*, спарж*, '
        'артишок*, гриб*, шампиньон*, манго',
    'zh':
        '苹果, 蘋果, 梨, 西瓜, 蜂蜜, 龙舌兰, 龍舌蘭, 豆, 花椰菜, 菜花, 牛奶, 芦笋, 蘆筍, 蘑菇, 芒果',
  },
  Allergen.histamine: {
    'en':
        'aged cheese, parmesan, cheddar, gouda, blue cheese, wine, beer, champagne, cured meat, salami, pepperoni, prosciutto, chorizo, bacon, '
        'ham, sausage, smoked fish, smoked salmon, tuna, mackerel, sardine, anchovy, fermented, sauerkraut, kimchi, miso, soy sauce, vinegar, '
        'pickled, pickle, tomato, ketchup, spinach, eggplant, avocado, strawberry, chocolate, citrus, kombucha, yeast extract, sourdough',
    'de':
        'wein, *wein, bier, *bier, sekt, salami*, *schinken*, speck, *speck, speckwurfel*, *wurst*, thunfisch*, makrele*, sardelle*, sardine*, '
        '*sauerkraut*, *essig*, sojasauce*, sojasosse*, *tomate*, *spinat*, *aubergine*, avocado*, *erdbeer*, *schokolade*, parmesan*, '
        'bergkase, *hefeextrakt*, raucherlachs*',
    'es':
        'vino, cerveza, salami, jamon, jamones, chorizo, tocino, embutido, salchicha, atun, caballa, sardina, anchoa, chucrut, vinagre, '
        'encurtido, salsa de soja|soya, tomate, espinaca, berenjena, aguacate, fresa, chocolate, queso curado, parmesano',
    'fr':
        'vin, biere, champagne, saucisson, salami, jambon, lardon, bacon, saucisse, thon, maquereau, sardine, anchois, choucroute, vinaigre, '
        'cornichon, sauce soja, tomate, epinard, aubergine, avocat, fraise, chocolat, parmesan, roquefort, charcuterie',
    'it':
        'vino, birra, salame, salumi, prosciutto, pancetta, guanciale, speck, salsiccia, salsicce, tonno, sgombro, sardine, acciuga, acciughe, '
        'crauti, aceto, salsa di soia, pomodoro, pomodori, pomodorini, spinaci, melanzana, melanzane, avocado, fragola, fragole, cioccolato, '
        'parmigiano',
    'ja':
        'ワイン, ビール, サラミ, ベーコン, ハム, ソーセージ, まぐろ, マグロ, ツナ, サバ, さば, いわし, イワシ, アンチョビ, キムチ, ザワークラウト, 酢, 醤油, しょうゆ, 味噌, みそ, '
        '納豆, 漬物, トマト, ほうれん草, なす, チョコ, チーズ',
    'ko':
        '와인*, 맥주*, 살라미*, 베이컨*, 햄, 소시지*, 참치*, 고등어*, 정어리*, 멸치*, 김치*, 식초*, *식초, 간장*, *간장, 된장*, 고추장*, 액젓*, 장아찌*, '
        '토마토*, *토마토, 시금치*, 가지, 딸기*, 초콜릿*, 치즈*, *치즈',
    'nl':
        'wijn, *wijn, bier, ham, ?*ham, salami*, spek*, *spek, ?*worst*, rookworst*, tonijn*, makreel*, sardien*, ansjovis*, zuurkool*, '
        '*azijn*, augurk*, sojasaus*, *tomaat*, *tomaten*, spinazie*, aubergine*, avocado*, aardbei*, chocola*, oude kaas, parmezaan*',
    'pl':
        'wino, wina, piwo, piwa, salami, szynk*, boczek, boczk*, kielbas*, tunczyk*, makrel*, sardynk*, anchois, kiszon*, ocet, octu, octem, '
        'sos* sojow*, pomidor*, szpinak*, baklazan*, awokado, truskaw*, czekolad*, parmezan*',
    'pt':
        'vinho, cerveja, salame, presunto, bacon, toucinho, linguica, salsicha, atum, cavala, sardinha, anchova, chucrute, vinagre, picles, '
        'molho de soja, tomate, espinafre, berinjela, abacate, morango, chocolate, parmesao, queijo curado',
    'ru':
        'вино, вина, пиво, пива, салями, ветчин*, бекон*, колбас*, сосиск*, тунец, тунц*, скумбри*, сардин*, анчоус*, квашен*, уксус*, '
        'соев* соус*, помидор*, томат*, шпинат*, баклажан*, авокадо, клубник*, шоколад*, пармезан*, маринован*, солен* огур*',
    'zh':
        '红酒, 紅酒, 葡萄酒, 啤酒, 料酒, 腊肠, 臘腸, 香肠, 香腸, 火腿, 培根, 金枪鱼, 金槍魚, 鲭, 鯖, 沙丁, 凤尾鱼, 泡菜, 酸菜, 醋, 酱油, 醬油, 豆瓣酱, 腐乳, 番茄, 西红柿, '
        '菠菜, 茄子, 草莓, 巧克力, 奶酪',
  },
  Allergen.salicylates: {
    'en':
        'berry, strawberry, blueberry, raspberry, blackberry, cranberry, cherry, grape, raisin, orange, pineapple, plum, prune, apricot, date, '
        'cucumber, pepper, tomato, radish, zucchini, mint, thyme, rosemary, oregano, sage, curry, paprika, turmeric, cumin, cinnamon, mustard, '
        'honey, almond, tea, peppermint, licorice, wintergreen, olive oil',
    'de':
        '*beere*, *erdbeer*, *himbeer*, *kirsch*, *traube*, rosine*, *orange*, *ananas*, *pflaume*, *aprikose*, *gurke*, *pfeffer*, *paprika*, '
        '*tomate*, *rettich*, radieschen*, zucchini*, *minze*, *thymian*, *rosmarin*, *oregano*, *curry*, *kurkuma*, *zimt*, *senf*, *honig*, '
        '*mandel*',
    'es':
        'fresa, frambuesa, arandano, mora, cereza, uva, pasas, naranja, pina, ciruela, albaricoque, pepino, pimiento, pimienta, tomate, rabano, '
        'calabacin, menta, tomillo, romero, oregano, curry, pimenton, curcuma, canela, miel, almendra',
    'fr':
        'fraise, framboise, myrtille, mures, cerise, raisin, orange, ananas, prune, abricot, concombre, poivre, poivron, tomate, radis, '
        'courgette, menthe, thym, romarin, origan, curry, paprika, curcuma, cannelle, moutarde, miel, amande',
    'it':
        'fragola, fragole, lampone, lamponi, mirtillo, mirtilli, ciliegia, ciliegie, uva, uvetta, arancia, arance, ananas, prugna, prugne, '
        'albicocca, albicocche, cetriolo, cetrioli, pepe, peperone, peperoni, pomodoro, pomodori, ravanello, ravanelli, zucchina, zucchine, '
        'menta, timo, rosmarino, origano, curry, paprika, curcuma, cannella, miele, mandorla, mandorle',
    'ja':
        'ベリー, いちご, イチゴ, 苺, さくらんぼ, ぶどう, ブドウ, 葡萄, レーズン, オレンジ, パイナップル, プラム, きゅうり, キュウリ, 胡椒, こしょう, コショウ, ピーマン, トマト, '
        'ラディッシュ, ズッキーニ, ミント, タイム, ローズマリー, オレガノ, カレー, パプリカ, ターメリック, ウコン, シナモン, はちみつ, アーモンド',
    'ko':
        '딸기*, 블루베리*, 라즈베리*, 크랜베리*, *베리, 체리*, 포도*, 건포도*, 오렌지*, 파인애플*, 자두*, 오이*, 후추*, *후추, 피망*, 토마토*, 래디쉬*, 래디시*, '
        '주키니*, 애호박*, 민트*, 타임, 로즈마리*, 오레가노*, 카레*, 커리*, 파프리카*, 강황*, 계피*, 시나몬*, 꿀, 아몬드*',
    'nl':
        '?bes, bessen*, *bessen, aardbei*, framboos*, frambozen*, kers, kersen*, druif, druiven*, rozijn*, *sinaasappel*, ananas*, pruim*, '
        'abrikoos*, komkommer*, peper*, *peper, paprika*, *tomaat*, *tomaten*, radijs*, courgette*, munt*, *tijm*, rozemarijn*, oregano*, '
        'kerrie*, kurkuma*, *kaneel*, *mosterd*, *honing*, *amandel*',
    'pl':
        'truskaw*, malin*, borowk*, jagod*, wisni*, czeresni*, winogron*, rodzynk*, pomarancz*, ananas*, sliw*, morel*, ogorek, ogork*, '
        'pieprz*, papryk*, pomidor*, rzodkiew*, cukini*, mieta, miety, tymian*, rozmaryn*, oregano, curry, kurkum*, cynamon*, musztard*, miod, '
        'miodu, migdal*',
    'pt':
        'morango, framboesa, mirtilo, amora, cereja, uva, passas, laranja, abacaxi, ameixa, damasco, pepino, pimenta, pimentao, tomate, '
        'rabanete, abobrinha, hortela, menta, tomilho, alecrim, oregano, curry, caril, paprica, curcuma, canela, mel, amendoa',
    'ru':
        'ягод*, клубник*, малин*, черник*, вишн*, черешн*, виноград*, изюм*, апельсин*, ананас*, слив, слива, сливы, абрикос*, огур*, перец, '
        'перца, перц*, помидор*, томат*, редис*, кабач*, цукини, мята, мяты, мятн*, тимьян*, розмарин*, орегано, карри, паприк*, куркум*, '
        'кориц*, горчиц*, мед, меда, миндал*',
    'zh':
        '莓, 樱桃, 櫻桃, 葡萄, 橙, 菠萝, 菠蘿, 李子, 杏, 黄瓜, 黃瓜, 胡椒, 青椒, 番茄, 西红柿, 萝卜, 蘿蔔, 西葫芦, 薄荷, 百里香, 迷迭香, 牛至, 咖喱, 咖哩, 姜黄, 薑黃, 肉桂, '
        '桂皮, 芥末, 蜂蜜, 杏仁',
  },
  Allergen.msg: {
    'en':
        'msg, monosodium glutamate, glutamate, hydrolyzed, hydrolysed, autolyzed, autolysed, yeast extract, accent seasoning, bouillon, '
        'stock cube, soup mix, seasoned salt, umami seasoning, ajinomoto, maggi, vegeta, dashi powder, ranch seasoning, e621',
    'de': '*glutamat*, *hefeextrakt*, *bruhwurfel*, *bruhpulver*, geschmacksverstarker*, maggi*, fondor',
    'es':
        'glutamato, extracto de levadura, potenciador del sabor, cubito|cubitos|pastilla|pastillas de caldo, caldo en polvo, ajinomoto, maggi',
    'fr': 'glutamate, extrait de levure, exhausteur de gout, cube|cubes de bouillon, bouillon cube, maggi',
    'it': 'glutammato, estratto di lievito, esaltatore di sapidita, ?dado, maggi',
    'ja':
        '味の素, グルタミン酸, うま味調味料, うまみ調味料, 旨味調味料, 化学調味料, 酵母エキス, ほんだし, 顆粒だし, コンソメ, ブイヨン, 鶏ガラスープの素, 中華だし, 味覇, アミノ酸等',
    'ko': '미원*, 조미료*, *조미료, 다시다*, 치킨스톡*, 맛소금*, 글루탐산*, 효모추출물*, 연두*, 라면스프*',
    'nl':
        '*glutamaat*, *gistextract*, smaakversterker*, *bouillonblok*, *bouillonpoeder*, vetsin, maggi*',
    'pl':
        'glutamin*, ekstrakt* drozdz*, wzmacniacz* smaku, kostk* roso*, kostk* bulionow*, vegeta, wegeta, maggi',
    'pt':
        'glutamato, extrato de levedura, realcador de sabor, caldo em po, cubo|cubos de caldo, tempero pronto, ajinomoto, sazon, maggi',
    'ru':
        'глутамат*, дрожжев* экстракт*, усилител* вкуса, бульонн* кубик*, вегета, вегеты, магги',
    'zh': '味精, 鸡精, 雞精, 谷氨酸, 鸡粉, 雞粉, 味素, 酵母提取物, 浓汤宝, 濃湯寶, 蚝油, 蠔油',
  },
  Allergen.redMeat: {
    'en':
        'beef, pork, lamb, mutton, venison, bison, buffalo meat, goat, veal, rabbit, bacon, ham, hamburger, burger, sausage, hot dog, hotdog, '
        'frankfurter, pepperoni, salami, prosciutto, pancetta, guanciale, chorizo, bratwurst, kielbasa, andouille, mortadella, bologna, '
        'pastrami, bresaola, nduja, spam, steak, rib, brisket, sirloin, ribeye, tenderloin, oxtail, tallow, lard, suet, liver, kidney, tripe, '
        'meatball, meat, mincemeat, =mince, lean mince, bone broth, demi glace, gelatin, gelatine, liverwurst, gammon',
    'de':
        '?rind, ?rinds*, rinder*, *rindfleisch*, *schwein*, lamm*, *lamm, *kalb*, hammel*, hirsch*, ?reh, rehfleisch*, rehrucken*, rehkeule*, '
        '?wild, wildfleisch*, ziegenfleisch*, kaninchen*, speck, ?speck*, *speck, *schinken*, *wurst*, *wurstchen*, salami*, ?*hack, '
        'hackfleisch*, faschiertes, *steak*, *gulasch*, *schnitzel*, *kotelett*, *rippchen*, *schmalz*, talg, rindertalg*, leber, kalbsleber*, '
        'schweineleber*, leberwurst*, niere, nieren, frikadelle*, mett, mettwurst*, kassler*, *fleisch*, chorizo*, gelatine*',
    'es':
        'ternera, vaca, buey, res, cerdo, puerco, cordero, cabrito, chivo, venado, conejo, tocino, jamon, jamones, panceta, chorizo, salchicha, '
        'salchichon, morcilla, longaniza, carne, bistec, lomo, costilla, carnitas, chicharron, chicharrones, solomillo, higado, gelatina, '
        'albondiga, hamburguesa',
    'fr':
        'boeuf, porc, agneau, veau, mouton, chevreuil, cerf, sanglier, lapin, lard, lardon, jambon, saucisse, saucisson, merguez, chorizo, '
        'boudin, steak, viande, entrecote, bavette, saindoux, rillettes, cotelette, pancetta, gelatine, echine, chipolata, andouille',
    'it':
        'manzo, bovino, maiale, suino, agnello, vitello, montone, capretto, cervo, cinghiale, coniglio, prosciutto, pancetta, guanciale, speck, '
        'salsiccia, salsicce, salame, salamino, mortadella, bresaola, carne, carni, =macinato, macinato misto|scelto, bistecca, bistecche, '
        'costine, costolette, strutto, lardo, fegato, gelatina, polpette, polpetta, wurstel, lonza, ossobuco, nduja',
    'ja':
        '牛, 豚, ラム肉, 羊, マトン, 鹿肉, 猪, ベーコン, ハム, ソーセージ, ウインナー, ウィンナー, サラミ, チョリソー, パンチェッタ, ひき肉, 挽き肉, 挽肉, 合挽, 合いびき, ミンチ, '
        'ラード, チャーシュー, ステーキ, スパム, レバー, ゼラチン',
    'ko':
        '소고기*, *소고기, 쇠고기*, 돼지*, 양고기*, 송아지*, 삼겹살*, *삼겹살, 목살*, 갈비*, *갈비, 베이컨*, 햄, 소시지*, 스팸*, 불고기*, 차돌*, 사골*, '
        '다짐육*, 등심*, 안심*, 앞다리*, 뒷다리*, 족발*, 순대*, 곱창*, 라드, 살라미*, 스테이크*, 양지*, 사태*, 젤라틴*',
    'nl':
        '?rund, runder*, rundvlees*, *varken*, lam, lams*, kalf*, kalfs*, hert, herten*, *konijn*, geitenvlees*, spek*, *spek, ham, hamblok*, '
        'hamreep*, ?*ham, ?*worst*, rookworst*, *gehakt*, *biefstuk*, *vlees*, *karbonade*, *reuzel*, chorizo*, salami*, ?lever, kalfslever*, '
        'spareribs, gelatine*, bacon*, hamburger*, slavink*',
    'pl':
        'wolow*, wieprz*, cielec*, jagniec*, baranin*, dziczyz*, sarnin*, krolik*, boczek, boczk*, szynk*, kielbas*, parowk*, salami, kabanos*, '
        'smalec, smalc*, slonin*, mieso, miesa, miesem, miesn*, stek, steki, stekow*, zeberk*, schab*, karkow*, watrob*, golonk*, mielone, '
        'chorizo, zelatyn*, loj, loju, poledwic*',
    'pt':
        'vaca, boi, bovina, porco, suina, suino, cordeiro, borrego, vitela, cabrito, veado, coelho, bacon, toucinho, presunto, fiambre, '
        'linguica, chourico, salsicha, salame, carne, bife, picanha, alcatra, costela, banha, figado, gelatina, lombo, entrecosto, hamburguer, '
        'almondega, patinho, calabresa',
    'ru':
        'говяд*, говяж*, свинин*, свин*, баранин*, барань*, ягнят*, ягнен*, телят*, оленин*, крольч*, кролик*, бекон*, ветчин*, колбас*, '
        'сосиск*, сардельк*, салями, сало, сала, салом, фарш*, мясо, мяса, мясом, мясн*, стейк*, ребр*, печень, печени, печенью, печенк*, '
        'грудинк*, окорок*, корейк*, желатин*, котлет*, карбонад*, буженин*',
    'zh':
        '牛, 猪, 豬, 羊, 鹿肉, 兔肉, 培根, 火腿, 香肠, 香腸, 腊肠, 臘腸, 腊肉, 臘肉, 肉末, 肉馅, 肉餡, 排骨, 五花肉, 里脊, 里肌, 叉烧, 叉燒, 绞肉, 絞肉, 明胶, 明膠, 吉利丁, '
        '午餐肉, 肉丝, 肉絲, 肉片, 瘦肉, 肥肉',
  },
  Allergen.gelatin: {
    'en':
        'gelatin, gelatine, jello, jell o, gummy, gummi, marshmallow, aspic, isinglass, collagen, panna cotta, gelee, gum drop, jelly bean, '
        'jelly crystal',
    'de': '*gelatine*, gummibar*, marshmallow*, *aspik*, gotterspeise*, sulze*, wackelpudding*, kollagen*',
    'es':
        'gelatina, grenetina, cola de pescado, malvavisco, malvaviscos, gominola, colageno, aspic',
    'fr': 'gelatine, guimauve, chamallow, gelee, aspic, collagene',
    'it': 'gelatina, colla di pesce, marshmallow, caramelle gommose, aspic, collagene',
    'ja': 'ゼラチン, マシュマロ, グミ, ゼリー, 煮こごり, コラーゲン',
    'ko': '젤라틴*, 판젤라틴*, 마시멜로*, 마쉬멜로*, 젤리*, 콜라겐*',
    'nl': '*gelatine*, marshmallow*, winegum*, spekjes, collageen*, aspic',
    'pl': 'zelatyn*, zelk*, pianki, pianek, galaretk*, kolagen*, auszpik*',
    'pt': 'gelatina, marshmallow, bala de goma, colageno, aspic',
    'ru': 'желатин*, маршмеллоу, мармелад*, холодец, холодц*, желе, коллаген*, зефир*',
    'zh': '明胶, 明膠, 吉利丁, 吉利片, 鱼胶, 魚膠, 棉花糖, 果冻, 果凍, 软糖, 軟糖, 胶原蛋白, 膠原蛋白',
  },
};

/// Foods that have one of the words above in their name but are something
/// else. Only the words of the phrase are left out: "peanut butter and milk"
/// still has the milk. All languages together, written like the words.
const allergenSafePhrases = <Allergen, String>{
  Allergen.milk:
      'almond|oat|soy|soya|rice|coconut|cashew|hemp|hazelnut|macadamia|nut|peanut|walnut|pistachio|flax|flaxseed|quinoa|pea|tigernut|plant milk, '
      'tiger nut milk, coconut|soy|soya|oat|cashew|rice cream, coconut whipping|whipped cream, soy|soya|oat|cashew yogurt|yoghurt, oat|soy|soya creamer, '
      'almond|cashew|hazelnut|macadamia|nut|peanut|walnut|pistachio|pecan|apple|cocoa|cacao|shea|seed|sunflower|sesame|pumpkin|pear|fruit|soy|soynut butter, '
      'butter bean|lettuce, butternut*, butterfl*, butterhead*, butterbean*, butterball*, buttercup*, bread and butter pickle|pickles, '
      'cream of tartar|coconut|wheat|rice, creamed coconut|honey, cream soda, milk thistle, swiss chard|roll|steak|brown, romano bean|beans|pepper|peppers|tomato|tomatoes, '
      'bean curd, room temperatur*, caramel color|colour|coloring|colouring, '
      'kokosmilch*, kokosnussmilch*, mandelmilch*, hafermilch*, sojamilch*, reismilch*, cashewmilch*, haselnussmilch*, dinkelmilch*, erbsenmilch*, pflanzenmilch*, '
      '*nussbutter*, mandelbutter*, kakaobutter*, sheabutter*, cashewbutter*, sesambutter*, kokosbutter*, butternuss*, butterkurbis*, butterbohne*, buttersalat*, butterpilz*, '
      'sojajoghurt*, sojasahne*, hafersahne*, kokossahne*, '
      'leche|leches|bebida de coco|almendra|almendras|avena|soja|soya|arroz|avellana|avellanas|anacardo|anacardos, leche|leches|bebida vegetal|vegetales, '
      'crema de coco|cacahuete|cacahuate|mani|arroz, mantequilla|manteca de cacahuete|cacahuate|mani|almendra|almendras|cacao|karite, manteca de cerdo, nata de coco, '
      'cremor tartaro, crema tartara, '
      'leite de coco|amendoa|amendoas|aveia|soja|arroz|castanha|castanhas|caju, leite vegetal, creme de leite de coco, creme de coco|amendoim|arroz, '
      'manteiga de amendoim|cacau|amendoa|amendoas|karite, creme tartaro, creme de tartaro, '
      'lait|laits|creme de coco|soja|riz|noisette|noisettes|cajou, lait d amande|amandes|avoine|epeautre, lait vegetal, laits vegetaux, creme d avoine, '
      'beurre de cacahuete|cacahuetes|cacao|karite|sesame|noisettes|cajou, beurre d amande|amandes|arachide|arachides, creme de tartre|marron|marrons|cassis|sesame|riz, '
      'latte|panna di cocco|mandorla|mandorle|soia|riso|avena|nocciola|nocciole, latte|bevanda vegetale, crema di cocco|riso, burro di arachidi|cacao|karite|mandorle|anacardi, cremor tartaro, '
      'kokosmelk*, amandelmelk*, havermelk*, sojamelk*, rijstmelk*, notenmelk*, cashewmelk*, kokosroom*, sojaroom*, haverroom*, pindakaas*, sojayoghurt*, cacaoboter*, amandelboter*, '
      'sheaboter*, pindaboter*, botersla*, boterboon*, boterbonen*, boterham*, plantaardige melk|room, op kamertemperatuur, '
      'mlek*|mleczk*|napoj*|smietan* kokosow*|migdalow*|owsian*|sojow*|ryzow*|roslinn*|orzechow*|konopn*, maslo|masla|maslem orzechow*|kakaow*|migdalow*|shea|arachidow*, '
      'кокосов*|миндальн*|соев*|овсян*|рисов*|растительн* молок*|сливк*|напит*, молок*|сливк* кокосов*|миндальн*|соев*|овсян*|рисов*|растительн*, '
      'растит*|оливков*|подсолн*|кунжутн*|кукурузн*|рапсов*|льнян*|арахисов*|ореховое|горчичн*|виноградн*|трюфельн*|пальмов*|соев*|кокосов*|рафинир*|эфирн* масло|масла|маслом, '
      'масло|масла|маслом растит*|оливков*|подсолн*|кунжутн*|кукурузн*|рапсов*|льнян*|арахисов*|горчичн*|виноградн*|трюфельн*|пальмов*|соев*|кокосов*|рафинир*|какао, '
      'масло|масла|маслом для жарки|фритюра|обжаривания, какао масло|масла, '
      '코코넛밀크*, 코코넛크림*, 코코넛우유*, 아몬드밀크*, 아몬드우유*, 귀리우유*, 귀리밀크*, 오트밀크*, 라이스밀크*, 캐슈밀크*, 코코넛 밀크*|크림|우유, 아몬드|오트|귀리|라이스|캐슈 밀크*|우유, '
      '식물성 우유|밀크|크림, 땅콩버터*, 피넛버터*, 아몬드버터*, 카카오버터*, 코코아버터*, 땅콩|피넛|아몬드|코코아|카카오|너트 버터, 버터넛*, 밀크씨슬*',
  Allergen.eggs:
      'egg plant, egg replacer|replacement|substitute, flax|chia|vegan egg|eggs, egg fruit, spargeleier, yema|yemas de esparrago|esparragos, clara|claras de coco, '
      'соев*|горохов*|растительн*|пшеничн* белок|белка|белки|белком, белок|белка соев*|горохов*|растительн*|пшеничн*, '
      'bialko|bialka roslinn*|sojow*|grochow*|serwatk*|konopn*',
  Allergen.fish:
      'fish mint, swedish fish, tintenfisch*, *tintenfisch, inktvis*, *inktvis, rape seed|seeds|oil, bass clef, '
      'кабачков*|баклажан*|овощн*|грибн*|свекольн* икра|икры|икру, икра|икры|икру из|кабачков*|баклажан*|овощн*|грибн*',
  Allergen.shellfish: 'crab apple|apples, crab grass',
  Allergen.mollusks:
      'oyster mushroom|mushrooms|cracker|crackers|plant, *seitling*, austernpilz*, *muschelnudel*, oesterzwam*, moule a, pate a moule, moules a muffin|muffins|gateau|gateaux|tarte|tartelette|tartelettes, '
      'устричн* гриб*, sepia tone, scallop squash',
  Allergen.treeNuts:
      'tiger|soy|corn|ground|monkey|pea nut|nuts, water chestnut|chestnuts, chestnut mushroom|mushrooms, butter nut squash, nut meg, nut free, '
      '*erdnuss*, *kokosnuss*, muskatnuss*, butternuss*, genuss*, vollgenuss, *mandelentzundung*, '
      'nuez moscada, nuez de coco, noix de coco|muscade|beurre|jambon|veau|boeuf, noix de saint|st|saintes jacques, noisette de beurre|porc|agneau, noisette d agneau, beurre noisette, '
      'champignon|champignons marrons, noce moscata, noce di cocco|burro, noz moscada, '
      'nootmuskaat*, kokosnoot*, kokosnoten*, muskaatnoot*, muskaatnoten*, aardnoot*, aardnoten*, kastanjechampignon*, waterkastanje*, '
      'orzech*|orzesz* ziemn*|kokosow*|muszkat*, мускатн* орех*, орех* мускатн*|земляно*|кокосов*, кокосов*|земляно* орех*, '
      '코코넛*, *코코넛, 넛맥*, 너트맥*, 도넛*, *도넛, 버터넛*, 피넛*, *피넛, 밤고구마*',
  Allergen.peanuts: 'maslo|krem orzechow* laskow*',
  Allergen.wheat:
      'rice|corn|maize|almond|coconut|chickpea|gram|besan|tapioca|cassava|yuca|potato|buckwheat|sorghum|teff|millet|amaranth|quinoa|soy|soya|oat|rye|barley|lentil|banana|plantain|arrowroot|hazelnut|nut|peanut|tigernut|lupin|lupine|garbanzo|urad|chestnut|flax|flaxseed|hemp|pea|bean|masa flour, '
      'tiger nut flour, rice|glass|cellophane|shirataki|konjac|kelp|zucchini|courgette|bean|mung|vermicelli noodle|noodles, sweet potato noodle|noodles, bean thread|threads noodle|noodles|vermicelli, '
      'rice vermicelli|cake|cakes|ramen, rice paper roll|rolls, corn tortilla|tortillas, chickpea|lentil|quinoa pasta, buck wheat, masa harina, '
      'sushi rolls, bread and butter pickle|pickles, pasta|pizza sauce|water|seasoning|cheese|cutter|stone|wheel, pie weight|weights|dish|plate|tin|pumpkin, cake pan|tin|stand|board|tester|topper, '
      'muffin tin|pan|cup|cups|liner|liners|case|cases, waffle iron, crepe pan, loaf pan, bread knife|machine|maker, cookie cutter|cutters|sheet|sheets|scoop, noodle maker, '
      '*buchweizen*, *maismehl*, *reismehl*, *mandelmehl*, *kokosmehl*, *kichererbsenmehl*, *kartoffelmehl*, *hafermehl*, *roggenmehl*, *gerstenmehl*, *sojamehl*, *linsenmehl*, *tapiokamehl*, '
      '*guarkernmehl*, *johannisbrot*, *kastanienmehl*, *lupinenmehl*, *hirsemehl*, *teffmehl*, *quinoamehl*, *leinmehl*, *leinsamenmehl*, *traubenkernmehl*, *hanfmehl*, *nussmehl*, *maniokmehl*, '
      '*bananenmehl*, *erbsenmehl*, knochenmehl, fischmehl, mehlig*, *reisnudel*, *glasnudel*, *konjaknudel*, *shiratakinudel*, *zucchininudel*, nudelholz*, nudelsieb*, nudelwasser*, maisgriess*, '
      'reisgriess*, hirsegriess*, reiswaffel*, maiswaffel*, reiskuchen*, kuchenpapier*, kuchenmaschine*, kuchengarn*, kuchenkraut*, kuchenkrepp*, kuchenrolle*, kuchenfertig*, kuchenthermometer*, '
      'kuchensieb*, kuchenwaage*, kuchentuch*, '
      'harina|harinas de arroz|maiz|almendra|almendras|coco|garbanzo|garbanzos|avena|yuca|patata|tapioca|centeno|cebada|soja|mandioca|quinoa|teff|lentejas, tortilla|tortillas de maiz|patata|patatas|papa|papas|huevo, '
      'pasta de tomate|curry|miso|sesamo|chile|cacahuete|cacahuate|almendra|almendras|datil|datiles|ajo|aji|achiote|tamarindo|anchoas|aceitunas|vainilla, masa de maiz, trigo sarraceno, fideos de arroz, '
      'en grano|granos, papel de arroz, en la|una pan, '
      'farinha de arroz|milho|amendoa|amendoas|coco|mandioca|grao|aveia|tapioca|centeio|soja|linhaca|castanha|banana, massa de tomate|tamarindo|pimentao|milho|arroz, bolo de arroz, pao de queijo, '
      'farine|farines de riz|mais|coco|chataigne|chataignes|sarrasin|pois|lupin|soja|manioc|teff|seigle|quinoa|souchet|lentille|lentilles|banane, farine d amande|amandes|avoine|orge, ble noir, '
      'nouille|nouilles|vermicelle|vermicelles|galette|galettes|feuille|feuilles|pates de riz, pate de curry|miso|sesame|tamarin|piment|tomate|datte|dattes|cacahuete|cacahuetes|soja|noisette|noisettes|fruit|fruits, '
      'pate d amande|amandes|arachide|arachides|anchois|ail, galette|galettes de sarrasin|mais, moule a tarte|gateau, '
      'farina|farine di riso|mais|mandorle|mandorla|cocco|ceci|castagne|avena|segale|orzo|soia|tapioca|manioca|quinoa|lenticchie|lupini|teff, farina di grano saraceno, grano saraceno, farina gialla, '
      'semola|semolino|semolina di|de mais|maiz|riso|arroz|milho, pasta di acciughe|pomodoro|mandorle|curry|sesamo|miso|nocciole|pistacchio|pistacchi|olive|peperoncino|riso, '
      '*boekweit*, *maismeel*, *rijstmeel*, *amandelmeel*, *kokosmeel*, *havermeel*, *roggemeel*, *gerstemeel*, *kikkererwtenmeel*, *aardappelmeel*, *zetmeel*, *tapiocameel*, *sojameel*, *maisbloem*, '
      '*rijstebloem*, *rijstbloem*, *boekweitbloem*, *kikkererwtenbloem*, zonnebloem*, goudsbloem*, korenbloem*, saffloerbloem*, vlierbloesem*, rijstnoedel*, glasnoedel*, rijstvermicelli*, tomatenpasta, '
      'currypasta, sesampasta, amandelpasta, notenpasta, pindapasta, kruidenpasta, misopasta, chilipasta, garnalenpasta, knoflookpasta, kikkererwtenpasta, linzenpasta, rijstwafel*, maiswafel*, '
      'maisgriesmeel*, rijstkoek*, *johannesbrood*, eekhoorntjesbrood*, '
      'maka|maki|make ryzow*|kukurydzian*|migdalow*|kokosow*|gryczan*|ziemniaczan*|jaglan*|sojow*|kasztanow*|owsian*|zytni*|jeczmienn*|lnian*|arachidow*|konopn*, maka|maki|make z ciecierzyc*|tapiok*|kasztan*, '
      'makaron* ryzow*|sojow*|konjac*, wafl*|wafel* ryzow*|kukurydz*, papier* ryzow*, maki sushi|roll|rolls, sushi maki, '
      'рисов*|кукурузн*|миндальн*|кокосов*|гречнев*|гречишн*|нутов*|картофельн*|соев*|овсян*|ржан*|ячменн*|льнян*|амарантов* мука|муки|муку|мукой|муке, '
      'мука|муки|муку|мукой рисов*|кукурузн*|миндальн*|кокосов*|гречнев*|гречишн*|нутов*|картофельн*|соев*|овсян*|ржан*|ячменн*|льнян*, рисов* лапш*|бумаг*|вермишел*, лапш* рисов*, '
      'томатн*|кунжутн*|орехов*|арахисов*|чесночн* паст*, паст* томатн*|карри|тахин*|кунжутн*|орехов*|арахисов*|чили|мисо, '
      '쌀국수*, 당면*, 쌀가루*, 쌀빵*, 쌀식빵*, 쌀|옥수수|곤약|메밀 국수*|가루*, 토마토 파스타소스*, 파스타소스*',
  Allergen.gluten:
      'rice|corn bran, oat grass, barley grass, root|ginger beer, ginger ale, beer can chicken, bierschinken*, maltodextrin*, '
      'рисов*|кукурузн* отруб*, отруб* рисов*, 보리새우*',
  Allergen.soy: 'red|white bean paste, vanilla bean paste, pea vegetable protein',
  Allergen.corn:
      'corn salad, cornish*, peppercorn*, pepper corn|corns, corned beef, barley corn, 아이스크림 콘',
  Allergen.nightshades:
      'sweet potato|potatoes, pepper jack|mill|grinder, *susskartoffel*, *sußkartoffel*, boniato, patata|patatas dulce|dulces, papa|papas dulce|dulces, '
      'patate|patates douce|douces, patata dolce, patate dolci, patata|patate americana|americane, batata|batatas doce|doces|baroa, *zoete aardappel*, zoete aardappel|aardappels|aardappelen, '
      'salsa di soia|pesce|senape, salsa de soja|soya|pescado|ostras, slodk* ziemniak*, 후추*, *후추',
  Allergen.chocolate:
      'black|white|summer|winter|mushroom truffle|truffles, truffle oil|salt|butter|cheese|paste',
  Allergen.caffeine:
      'decaf|decaffeinated coffee|tea|espresso|coffees, herbal|chamomile|peppermint|mint|rooibos|hibiscus|ginger|fruit|barley tea|teas, tea towel|towels|spoon|spoons|light|lights, tea tree, white chocolate, '
      'coffee filter|filters|grinder|cup|mug|cake, *krautertee*, *fruchtetee*, *pfefferminztee*, *kamillentee*, *rooibos*, *kruidenthee*, *muntthee*, *kamillethee*, te de manzanilla|menta|tila, '
      'cola de pescado|caballo|rata, травян*|ромашков*|мятн* чай|чая, chocolate blanco|branco, chocolat blanc, cioccolato bianco, weiss* schokolade*, witte chocola*, bial* czekolad*, бел* шоколад*',
  Allergen.alcohol:
      'ginger ale|beer, root beer, port salut, sake of, wine|cider vinegar, *schwein*, *weinstein*, *weintraube*, *weinblatt*, *weinessig*, *zwijn*, *wijnazijn*, scotch bonnet|bonnets|egg|eggs|broth, '
      'vinaigre de vin|cidre, vinaigre d alcool, vinagre de vino|vinho|sidra|alcohol|alcool, aceto di vino, ocet|octu|octem z wina, винн* уксус*|кислот*|камен*, уксус* винн*, spirytusow* ocet, ocet|octu spirytusow*, '
      'madeira cake, wine glass|glasses, beer batter mix, 큰 술, 작은 술, 큰술, 작은술, 밥 술',
  Allergen.citrus:
      'orange bell|pepper|peppers|lentil|lentils|tomato|tomatoes|food, lime stone, pickling lime, lemon balm|grass|thyme|basil|verbena, *zitronenmelisse*, *zitronengras*, *zitronenthymian*, *zitronenbasilikum*, '
      'citroengras*, citroenmelisse*, citroentijm*, lima bean|beans, limabohne*',
  Allergen.stoneFruits:
      'plum|cherry|grape tomato|tomatoes, *kirschtomate*, *kirschpaprika*, *kirschkern*, kerstomaat*, kerstomaten*, pruimtomaat*, pruimtomaten*, tomate|tomates cerise|cerises|cereza|cerezas|cereja, 체리토마토*, 체리 토마토*, 방울토마토*',
  Allergen.coconut: 'coco pops, haricot|haricots coco|cocos, coco|cocos de paimpol',
  Allergen.garlic: 'garlic chive|chives',
  Allergen.onion: '*meerzwiebel*',
  Allergen.mushrooms:
      'chocolate|cocoa truffle|truffles, truffe|truffes au|en chocolat, trufa|trufas de chocolate|cacau|cacao, tartufo|tartufi al cioccolato, *pralinentruffel*, *schokotruffel*, *schokoladentruffel*, '
      '*chocoladetruffel*, *hefepilz*',
  Allergen.banana: 'banana pepper|peppers|shallot|shallots|squash',
  Allergen.latexFoods:
      'water chestnut|chestnuts, sweet potato|potatoes, chestnut mushroom|mushrooms, waterkastanje*, *susskartoffel*, zoete aardappel|aardappels|aardappelen, fig leaf|leaves',
  Allergen.fodmap:
      'vanilla|cocoa|coffee|cacao|tonka|jelly|green|string bean|beans, pine apple, *granatapfel*, *erdapfel*, pomme|pommes de terre, coconut|almond|rice|oat|macadamia|hemp milk, kokosmilch*, mandelmilch*, '
      'reismilch*, kokosmelk*, amandelmelk*, rijstmelk*, *sinaasappel*, *aardappel*, *granaatappel*, *koffieboon*, *koffiebonen*, *cacaobonen*, *kaffeebohne*, *kakaobohne*, *vanillebohne*, *tonkabohne*, '
      'leche de coco|almendra|almendras|arroz, lait de coco|riz, lait d amande|amandes, latte di cocco|mandorla|mandorle|riso, leite de coco|amendoa|amendoas|arroz, mlek* kokosow*|migdalow*|ryzow*, '
      'кокосов*|миндальн*|рисов* молок*, haricot|haricots vert|verts, prickly pear',
  Allergen.salicylates: 'use by date, best before date, expiry date, up to date',
  Allergen.redMeat:
      'turkey|vegan|veggie|vegetarian|tofu|coconut|tempeh|mushroom|chicken bacon|burger|burgers|sausage|sausages|ham|mince|meat|meatball|meatballs|pepperoni|salami|liver|livers|tenderloin|tenderloins|steak, '
      'cod liver, crab|coconut|lobster|nut|chicken|turkey|duck meat, celery|rhubarb|cabbage|kale rib|ribs, kidney bean|beans, tuna|salmon|cauliflower|swordfish|halibut|cabbage|tofu steak|steaks, '
      'beefsteak|beef tomato|tomatoes, goat cheese|milk|butter|yogurt, hamburger|burger|hotdog bun|buns|seasoning, hot dog bun|buns, meat thermometer|mallet|tenderizer|substitute, '
      '*fruchtfleisch*, fleischtomate*, *huhnerfleisch*, *hahnchenfleisch*, *putenfleisch*, *huhnchenfleisch*, *hahnchenschnitzel*, *putenschnitzel*, *kokosfleisch*, *krebsfleisch*, *krabbenfleisch*, '
      '*thunfischsteak*, *lachssteak*, butterschmalz*, hirschhornsalz*, *vruchtvlees*, *kokosvlees*, *kippenvlees*, *kipgehakt*, *kalkoengehakt*, *kalkoenham*, *krabvlees*, vleestomaat*, vleestomaten*, '
      'carne de coco|soja|soya|siri|cangrejo|jaca|caju|caranguejo|pollo|frango|membrillo, lomo|lomos|solomillo de salmon|atun|merluza|bacalao|pollo, filete|bife de peixe|atum|frango, '
      'lait|yaourt|fromage de mouton, steak|pave de thon|saumon, carne di pollo|granchio|tacchino, gelatina di frutta, '
      'mies* z|ze|mielon* kurczak*|indyk*|krab*, мясо|мяса|фарш* курин*|куриц*|индейк*|индюш*|краб*|кальмар*, курин*|краб*|индюш* мясо|мяса|фарш*|печень|печени, фарш*|печень|печени из|курин*|трески|индейк*, печени трески',
  Allergen.gelatin:
      'agar agar gelatin, vegan|vegetarian gelatin|gelatine|marshmallow|marshmallows|gummies, желе из агара',
};

/// The same for Chinese and Japanese, looked for anywhere in the text.
const allergenSafePhrasesCjk = <Allergen, String>{
  Allergen.milk:
      'ココナッツミルク, ココナツミルク, ココナッツクリーム, ココナツクリーム, アーモンドミルク, オーツミルク, オートミルク, ライスミルク, ソイミルク, 豆乳クリーム, 豆乳ヨーグルト, ピーナッツバター, ピーナツバター, '
      'アーモンドバター, カカオバター, ココアバター, ナッツバター, クリームタータ, クリームオブタータ, 植物性ミルク, 椰奶, 椰子奶, 豆奶, 杏仁奶, 燕麦奶, 燕麥奶, 米奶, 植物奶, 腰果奶, 牛油果, 奶白菜, '
      '奶油生菜, 奶油南瓜, 塔塔粉',
  Allergen.eggs:
      '蛋白质, 蛋白質, 大豆蛋白, 植物蛋白, 乳清蛋白, 豌豆蛋白, 酪蛋白, 胶原蛋白, 膠原蛋白, 玉米蛋白, 小麦蛋白, 小麥蛋白, うずら豆',
  Allergen.fish:
      '鱼腥草, 魚腥草, 章鱼, 章魚, 鱿鱼, 魷魚, 墨鱼, 墨魚, 鲍鱼, 鮑魚, 鳄鱼, 甲鱼, 昆布だし, こんぶだし, 椎茸だし, しいたけだし, だして, だした, 久しぶり, アジア, さけるチーズ, タラゴン, '
      'さばい, さばく, アジョワン, ブリー, ブリオ, ブリト, ブリス',
  Allergen.shellfish:
      'ほのかに, えびす, 海老芋, 静かに, しずかに, なめらかに, 細かに, こまかに, さわやかに, わずかに, やわらかに, 柔らかに, 豊かに, なかに',
  Allergen.mollusks:
      'すいか, スイカ, タコス, タコシーズニング, タコミート, タコライス, タコシェル, たこ糸, イカリ, 貝割れ, かいわれ, いかが, いかぼちゃ, いかぶ, いから, 蚝菇, 蠔菇, カキ氷, たこ焼き粉',
  Allergen.treeNuts:
      'ココナッツ, ココナツ, ピーナッツ, ドーナッツ, ナッツメグ, 栗かぼちゃ, 栗南瓜, 栗子南瓜',
  Allergen.wheat:
      'フライパン, パンプキン, パンチェッタ, ジャパン, シャンパン, パンダン, そば粉, 蕎麦粉, そばの実, 蕎麦の実, パスタソース, ピザソース, ピザ用チーズ, ピザチーズ, こんにゃく麺, コンニャク麺, 春雨麺, '
      '米粉パン, 荞麦粉, 蕎麥粉, 荞麦米, 玉米面粉, 魔芋面, 蒟蒻麵, 米線麵',
  Allergen.gluten: 'ジンジャービール, 姜汁啤酒, 根汁啤酒',
  Allergen.soy: '杏仁豆腐',
  Allergen.caffeine:
      '麦茶, 麥茶, 大麦茶, 大麥茶, ルイボス, 茶碗, 茶匙, 茶树菇, 茶樹菇, 茶油, 菊花茶, 花草茶, ハーブティー, 茶巾, 茶こし, ホワイトチョコ, 茶色, そば茶, 柚子茶, 白巧克力',
  Allergen.alcohol:
      '酒石酸, ジンジャー, ニンジン, ジンギスカン, ワインビネガー, ワインビネガ, 葡萄酒醋, 红酒醋, 紅酒醋, 白酒醋, 酒精灯',
  Allergen.redMeat:
      '牛乳, 牛奶, 牛油果, 牛蒡, 牛至, 牛肝菌, 蜗牛, 蝸牛, 牛轧, 牛軋, 羊羹, 羊かん, 羊栖菜, 羊奶, 羊角面包, 羊肚菌, 鶏ひき肉, 鶏挽き肉, 鶏挽肉, 鸡绞肉, 雞絞肉, 鸡肉末, 鸡肉丝, 鸡肉片, 雞肉片, '
      '鶏レバー, 鶏ハム, 猪苓, 牛皮纸, 大豆ミート, ツナステーキ, 猕猴, 牛角包, 牛角面包',
  Allergen.corn: 'アイスクリームコーン, ペッパーコーン, ユニコーン',
  Allergen.nightshades: 'スイートポテト, なすりつけ, こなす, みなす, 地茄, アナナス, ナスタチウム',
  Allergen.citrus:
      'プライム, スライム, 橙色, 柠檬草, 檸檬草, 柠檬香茅, 檸檬香茅, 柠檬百里香',
  Allergen.stoneFruits:
      '桃仁, 核桃, 胡桃, 猕猴桃, 獼猴桃, 杏仁, 杏鲍菇, 杏鮑菇, 樱桃番茄, 櫻桃番茄, 樱桃萝卜, チェリートマト, 銀杏, 银杏, 桃胶, 桃膠, 杨桃, 楊桃, 梅花肉, 梅头肉, 梅頭肉',
  Allergen.onion: 'にらむ, にらみ',
  Allergen.mushrooms:
      'チョコトリュフ, トリュフチョコ, 松露巧克力, 益生菌, 乳酸菌, 酵母菌, 菌种, 杀菌, 殺菌, 除菌, 納豆菌',
  Allergen.fodmap:
      'コーヒー豆, 咖啡豆, 可可豆, カカオ豆, 豆蔻, 豆板醤, 豆瓣, 豆豉, 豆腐, 納豆, 纳豆, 豆芽, 豆苗, 香草豆, 梨花, 酪梨, 鳄梨, 鱷梨, 鳳梨, 凤梨',
  Allergen.histamine: '酢橘, 醋栗, なすりつけ, みなす, こなす, ハムスター',
  Allergen.salicylates:
      'タイムセール, タイムライン, リアルタイム, 杏鲍菇, 杏鮑菇, 胡萝卜, 胡蘿蔔, 橙色, 银杏, 銀杏',
  Allergen.gelatin: '寒天ゼリー, 魔芋果冻, 蒟蒻ゼリー, こんにゃくゼリー',
};
