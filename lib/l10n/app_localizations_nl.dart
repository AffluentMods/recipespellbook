// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Dutch Flemish (`nl`).
class AppLocalizationsNl extends AppLocalizations {
  AppLocalizationsNl([String locale = 'nl']) : super(locale);

  @override
  String get plannerPrevWeek => 'Vorige week';

  @override
  String get convertToSection => 'Omzetten naar sectie';

  @override
  String get convertToStep => 'Omzetten naar stap';

  @override
  String get addSection => 'Sectie toevoegen';

  @override
  String get sectionLabel => 'Sectie';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps stappen',
      one: '1 stap',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections secties',
      one: '1 sectie',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'Startpagina';

  @override
  String get navCookbooks => 'Kookboeken';

  @override
  String get navPlanner => 'Planner';

  @override
  String get navShopping => 'Boodschappen';

  @override
  String get navSettings => 'Instellingen';

  @override
  String get homeGreeting => 'Welkom terug!';

  @override
  String get homeQuickAccess => 'Snelle toegang';

  @override
  String get homeMealPlan => 'Maaltijden van vandaag';

  @override
  String get homePinnedRecipes => 'Vastgezette recepten';

  @override
  String get homeRecentRecipes => 'Recent bekeken';

  @override
  String get homeNoMealsPlanned => 'Geen maaltijden gepland voor vandaag';

  @override
  String get homeNoPinnedRecipes => 'Nog geen vastgezette recepten';

  @override
  String get homeNoRecentRecipes => 'Geen recente recepten';

  @override
  String get recipesTitle => 'Recepten';

  @override
  String get recipesEmpty => 'Nog geen recepten';

  @override
  String get recipesEmptySubtitle => 'Voeg je eerste recept toe om te beginnen';

  @override
  String get recipeAdd => 'Recept toevoegen';

  @override
  String get recipeEdit => 'Recept bewerken';

  @override
  String get recipeDelete => 'Recept verwijderen';

  @override
  String get recipeDeleteConfirm => 'Weet je zeker dat je dit recept wilt verwijderen?';

  @override
  String get recipeFavorite => 'Toevoegen aan favorieten';

  @override
  String get recipeUnfavorite => 'Verwijderen uit favorieten';

  @override
  String get recipePin => 'Recept vastzetten';

  @override
  String get recipeUnpin => 'Recept losmaken';

  @override
  String get recipeShare => 'Recept delen';

  @override
  String get recipePrint => 'Recept afdrukken';

  @override
  String get recipeDuplicate => 'Recept dupliceren';

  @override
  String get recipeAddToMealPlan => 'Toevoegen aan maaltijdplan';

  @override
  String get recipeAddToShoppingList => 'Toevoegen aan boodschappenlijst';

  @override
  String get recipeStartCooking => 'Beginnen met koken';

  @override
  String get recipeFieldTitle => 'Titel';

  @override
  String get recipeFieldDescription => 'Beschrijving';

  @override
  String get recipeFieldIngredients => 'Ingrediënten';

  @override
  String get recipeFieldInstructions => 'Instructies';

  @override
  String get recipeFieldNotes => 'Notities';

  @override
  String get notesTitle => 'Notities';

  @override
  String get recipeFieldServings => 'Porties';

  @override
  String get recipeFieldPrepTime => 'Voorbereidingstijd';

  @override
  String get recipeFieldCookTime => 'Kooktijd';

  @override
  String get recipeFieldTotalTime => 'Totale tijd';

  @override
  String get recipeFieldSource => 'Bron';

  @override
  String get recipeFieldCourse => 'Gang';

  @override
  String get recipeFieldCategory => 'Categorie';

  @override
  String get recipeFieldTags => 'Labels';

  @override
  String get recipeFieldRating => 'Beoordeling';

  @override
  String get ratingCommon => 'Gewoon';

  @override
  String get ratingUncommon => 'Ongewoon';

  @override
  String get ratingRare => 'Zeldzaam';

  @override
  String get ratingEpic => 'Episch';

  @override
  String get ratingLegendary => 'Legendarisch';

  @override
  String get ratingUnrated => 'Niet beoordeeld';

  @override
  String get minutesAbbrev => 'min';

  @override
  String get hoursAbbrev => 'u';

  @override
  String get servingsUnit => 'porties';

  @override
  String get ingredientsTitle => 'Ingrediënten';

  @override
  String get ingredientsEmpty => 'Geen ingrediënten toegevoegd';

  @override
  String get ingredientAdd => 'Ingrediënt toevoegen';

  @override
  String get ingredientPlaceholder => 'bijv. 2 kopjes bloem';

  @override
  String get instructionsTitle => 'Instructies';

  @override
  String get instructionsEmpty => 'Geen instructies toegevoegd';

  @override
  String get instructionAdd => 'Stap toevoegen';

  @override
  String get instructionPlaceholder => 'Beschrijf deze stap...';

  @override
  String stepNumber(int number) {
    return 'Stap $number';
  }

  @override
  String get cookbooksTitle => 'Kookboeken';

  @override
  String get cookbooksEmpty => 'Nog geen kookboeken';

  @override
  String get cookbookAdd => 'Nieuw kookboek';

  @override
  String get isbnScreenTitle => 'Kookboek toevoegen via barcode';

  @override
  String get isbnAddFromBarcode => 'Barcode van een kookboek scannen';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Voeg een gedrukt kookboek toe via het ISBN';

  @override
  String get isbnCreateBlank => 'Nieuw kookboek maken';

  @override
  String get isbnCreateBlankSubtitle => 'Begin met een lege verzameling';

  @override
  String get isbnPointCamera => 'Richt je camera op de barcode op de achterkant';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'Of typ het ISBN dat boven de barcode staat';

  @override
  String get isbnLookUp => 'Opzoeken';

  @override
  String get isbnInvalid => 'Dat lijkt geen geldig ISBN. Controleer de 10 of 13 cijfers en probeer het opnieuw.';

  @override
  String get isbnLookingUp => 'Boek opzoeken…';

  @override
  String get isbnNotFound => 'We konden dit boek niet vinden in de catalogi. Vul de gegevens in, dan voegen we het toch toe.';

  @override
  String get isbnTitleLabel => 'Titel';

  @override
  String get isbnAuthorLabel => 'Auteur';

  @override
  String get isbnAddToLibrary => 'Toevoegen aan mijn kookboeken';

  @override
  String get isbnScanAnother => 'Nog een boek scannen';

  @override
  String get isbnAlreadyAdded => 'Dit boek staat al in je kookboeken.';

  @override
  String get isbnOpenCookbook => 'Kookboek openen';

  @override
  String get isbnAddedTitle => 'Toegevoegd aan je kookboeken';

  @override
  String get isbnAddedBody => 'Voeg nu de recepten toe die je eruit kookt.';

  @override
  String get isbnAddRecipes => 'Recepten uit dit boek toevoegen';

  @override
  String isbnPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pagina\'s',
      one: 'pagina',
    );
    return '$count $_temp0';
  }

  @override
  String get isbnScanBookDetected => 'Dat is een boekbarcode. De kookboekscanner wordt geopend.';

  @override
  String get isbnCameraUnavailable => 'Camera niet beschikbaar. Je kunt het ISBN hieronder nog steeds typen.';

  @override
  String get bookScanAction => 'Pagina\'s scannen';

  @override
  String get bookScanFromBook => 'Pagina\'s uit dit boek scannen';

  @override
  String get bookScanIntroTitle => 'Pagina\'s uit dit boek scannen';

  @override
  String bookScanIntroBody(String book) {
    return 'Fotografeer de receptpagina\'s een voor een. Ze worden op dit apparaat gelezen en elk recept wordt opgeslagen onder $book.';
  }

  @override
  String get bookScanTipLightTitle => 'Vlakke pagina, goed licht';

  @override
  String get bookScanTipLightBody => 'Schaduwen en gebogen pagina\'s zijn moeilijker te lezen.';

  @override
  String get bookScanTipOrderTitle => 'De ene pagina na de andere';

  @override
  String get bookScanTipOrderBody => 'Een recept dat doorloopt op de volgende pagina wordt voor je samengevoegd.';

  @override
  String get bookScanTipPagesTitle => 'Paginanummers blijven bewaard';

  @override
  String get bookScanTipPagesBody => 'Elk recept wordt opgeslagen met de pagina waar het vandaan komt.';

  @override
  String get bookScanStart => 'Begin met scannen';

  @override
  String get bookScanChoosePhotos => 'Liever foto\'s kiezen';

  @override
  String get bookScanChoosePhotosShort => 'Foto\'s kiezen';

  @override
  String get bookScanTile => 'Boekpagina\'s';

  @override
  String get bookScanMoreSubtitle => 'Maak recepten van gedrukte kookboekpagina\'s';

  @override
  String get bookScanPrivacy => 'Pagina\'s worden op dit apparaat gelezen. Er wordt niets geüpload.';

  @override
  String get bookScanPrivacySynced => 'Pagina\'s worden op dit apparaat gelezen. De recepten die je toevoegt, worden met hun foto\'s gesynchroniseerd.';

  @override
  String get bookScanCameraDenied => 'Cameratoegang staat uit voor Recipe Spellbook. Zet die aan in Instellingen, of kies foto\'s die je al hebt gemaakt.';

  @override
  String get bookScanScannerFailed => 'De scanner kon niet worden geopend. Je kunt nog steeds foto\'s kiezen die je al hebt gemaakt.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Een eerdere scan is onderbroken. De $count pagina\'s staan nog op dit apparaat.',
      one: 'Een eerdere scan is onderbroken. De pagina staat nog op dit apparaat.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina\'s lezen',
      one: '1 pagina lezen',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'Je kunt dit kookboek alleen bekijken, dus er kunnen geen recepten aan worden toegevoegd.';

  @override
  String get bookScanReadingTitle => 'Je pagina\'s worden gelezen';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Pagina $current van $total';
  }

  @override
  String get bookScanFindingRecipes => 'Recepten zoeken';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten gevonden',
      one: '1 recept gevonden',
      zero: 'Geen recepten gevonden',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina\'s',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return 'blz. $page';
  }

  @override
  String bookScanPages(String pages) {
    return 'blz. $pages';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book, blz. $page';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book, blz. $pages';
  }

  @override
  String get bookScanNoPageNumbers => 'Geen paginanummers gevonden';

  @override
  String get bookScanSetPageNumbers => 'Paginanummers instellen';

  @override
  String get bookScanChangePageNumbers => 'Paginanummers';

  @override
  String get bookScanPageNumbersTitle => 'Paginanummers';

  @override
  String get bookScanFirstPageLabel => 'Eerste pagina';

  @override
  String get bookScanFirstPageHelp => 'Het nummer dat op de eerste gescande pagina staat. De rest volgt op volgorde.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrediënten',
      one: '1 ingrediënt',
      zero: 'Geen ingrediënten',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
      zero: 'Geen stappen',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Titel ontbreekt';

  @override
  String get bookScanIssueIngredients => 'Geen ingrediënten gevonden';

  @override
  String get bookScanIssueSteps => 'Geen stappen gevonden';

  @override
  String get bookScanDuplicate => 'Staat al in dit boek';

  @override
  String get bookScanUntitled => 'Recept zonder titel';

  @override
  String get bookScanMergeNext => 'Samenvoegen met volgende';

  @override
  String get bookScanSplit => 'In tweeën splitsen';

  @override
  String get bookScanDiscarded => 'Recept weggelaten';

  @override
  String get bookScanMerged => 'Recepten samengevoegd';

  @override
  String get bookScanSplitHelp => 'Tik op de regel waar het tweede recept begint.';

  @override
  String get bookScanSplitEditedNote => 'Beide helften worden opnieuw van de pagina gelezen, dus je wijzigingen aan dit recept worden vervangen.';

  @override
  String get bookScanSplitFailed => 'Met die regel kan geen tweede recept beginnen.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten toevoegen',
      one: '1 recept toevoegen',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return '$current van $total toevoegen';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten toegevoegd aan $book',
      one: '1 recept toegevoegd aan $book',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten konden niet worden toegevoegd',
      one: '1 recept kon niet worden toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Kies een kookboek';

  @override
  String get bookScanChooseCookbook => 'Kies het kookboek waar de gescande recepten in moeten.';

  @override
  String get bookScanNoCookbook => 'Er is geen kookboek waaraan recepten kunnen worden toegevoegd.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return '$book staat niet meer op dit apparaat. Kies het kookboek waar deze recepten in moeten.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return '$book staat niet meer op dit apparaat en er is geen ander kookboek om deze recepten aan toe te voegen.';
  }

  @override
  String get bookScanMore => 'Meer pagina\'s scannen';

  @override
  String get bookScanEmptyTitle => 'Geen recepten gevonden';

  @override
  String get bookScanEmptyBody => 'De pagina\'s zijn gelezen, maar geen ervan leek op een recept. Probeer het opnieuw met de hele pagina op de foto.';

  @override
  String get bookScanNothingReadTitle => 'Er kon niets worden gelezen';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Geen van de $count pagina\'s kon worden gelezen. Probeer het opnieuw bij goed licht, met de hele pagina op de foto.',
      one: 'De pagina kon niet worden gelezen. Probeer het opnieuw bij goed licht, met de hele pagina op de foto.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'Niets meer om toe te voegen';

  @override
  String get bookScanNothingLeftBody => 'Elk gevonden recept is toegevoegd of weggelaten. Scan meer pagina\'s of ga terug.';

  @override
  String get bookScanTryAgain => 'Opnieuw scannen';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina\'s konden niet worden gelezen. Scan ze opnieuw om toe te voegen wat ontbreekt.',
      one: '1 pagina kon niet worden gelezen. Scan die opnieuw om toe te voegen wat ontbreekt.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Foto\'s $photos konden niet worden gelezen. Scan die pagina\'s opnieuw om toe te voegen wat ontbreekt.',
      one: 'Foto $photos kon niet worden gelezen. Scan die pagina opnieuw om toe te voegen wat ontbreekt.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'Deze scan weggooien?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De $count gevonden recepten worden niet toegevoegd.',
      one: 'Het gevonden recept wordt niet toegevoegd.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Verder controleren';

  @override
  String get bookScanEditTitle => 'Recept bewerken';

  @override
  String get bookScanFieldPage => 'Pagina';

  @override
  String get bookScanFieldSteps => 'Stappen';

  @override
  String get bookScanIngredientsHelp => 'Eén per regel. Eindig een regel met een dubbele punt om er een kopje van te maken.';

  @override
  String get bookScanStepsHelp => 'Eén stap per regel.';

  @override
  String get bookScanViewPage => 'Pagina bekijken';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Pagina $current van $total';
  }

  @override
  String get bookScanOptions => 'Meer opties';

  @override
  String get recipeSourceOpen => 'Bron openen';

  @override
  String get cookbookEdit => 'Kookboek bewerken';

  @override
  String get cookbookDelete => 'Kookboek verwijderen';

  @override
  String get cookbookDeleteConfirm => 'Dit kookboek en alle recepten verwijderen?';

  @override
  String cookbookRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten',
      one: '1 recept',
      zero: 'Geen recepten',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Delicatessen';

  @override
  String get shoppingCannedGoods => 'Blikvoer & Soepen';

  @override
  String get shoppingCondiments => 'Condimenten & Sauzen';

  @override
  String get shoppingGrainsAndPasta => 'Granen, Pasta & Rijst';

  @override
  String get shoppingCookingAndBaking => 'Koken & Bakken';

  @override
  String get shoppingBreakfastCereal => 'Ontbijt & Granen';

  @override
  String get shoppingBeerWineSpirits => 'Bier, Wijn & Sterke drank';

  @override
  String get shoppingBaby => 'Baby';

  @override
  String get shoppingPet => 'Huisdier';

  @override
  String get shoppingHousehold => 'Huishouden';

  @override
  String get shoppingPersonalCare => 'Persoonlijke verzorging';

  @override
  String get plannerTitle => 'Maaltijdplanner';

  @override
  String get plannerEmpty => 'Geen maaltijden gepland';

  @override
  String get plannerEmptySubtitle => 'Tik op + om een maaltijd toe te voegen';

  @override
  String get plannerAddMeal => 'Maaltijd toevoegen';

  @override
  String get plannerToday => 'Vandaag';

  @override
  String get plannerThisWeek => 'Deze week';

  @override
  String get plannerBreakfast => 'Ontbijt';

  @override
  String get plannerLunch => 'Lunch';

  @override
  String get plannerDinner => 'Diner';

  @override
  String get plannerSnack => 'Snack';

  @override
  String get shoppingTitle => 'Boodschappenlijst';

  @override
  String get addFirstItem => 'Voeg je eerste item toe';

  @override
  String get addAMeal => 'Maaltijd toevoegen';

  @override
  String get clearFilters => 'Filters wissen';

  @override
  String get shoppingEmpty => 'Je lijst is leeg';

  @override
  String get shoppingEmptySubtitle => 'Voeg items toe of importeer vanuit recepten';

  @override
  String get shoppingAddItem => 'Item toevoegen...';

  @override
  String get shoppingCheckedItems => 'Aangevinkte items';

  @override
  String get shoppingClearChecked => 'Aangevinkte items verwijderen';

  @override
  String get shoppingClearAll => 'Alles verwijderen';

  @override
  String get shoppingCategories => 'Boodschappencategorieën';

  @override
  String get shoppingUncategorized => 'Ongecategoriseerd';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Geen items',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Gedeeld';

  @override
  String get settingsTitle => 'Instellingen';

  @override
  String get settingsAppearance => 'Uiterlijk';

  @override
  String get settingsTheme => 'Thema';

  @override
  String get settingsThemeMode => 'Theemmodus';

  @override
  String get settingsThemeModeSystem => 'Systeem';

  @override
  String get settingsThemeModeLight => 'Licht';

  @override
  String get settingsThemeModeDark => 'Donker';

  @override
  String get settingsLanguage => 'Taal';

  @override
  String get settingsMeasurements => 'Maten';

  @override
  String get settingsMeasurementsUS => 'VS (kopjes, oz)';

  @override
  String get settingsMeasurementsMetric => 'Metrisch (ml, g)';

  @override
  String get settingsKitchenBuddy => 'RPG-modus';

  @override
  String get settingsKitchenBuddySubtitle => 'Fantasy-stijl tekst en afbeeldingen inschakelen';

  @override
  String get settingsRecipes => 'Recepten';

  @override
  String get settingsManageCourses => 'Gangen beheren';

  @override
  String get settingsManageCategories => 'Categorieën beheren';

  @override
  String get settingsManageTags => 'Labels beheren';

  @override
  String get settingsData => 'Gegevens';

  @override
  String get settingsExport => 'Gegevens exporteren';

  @override
  String get settingsExportSubtitle => 'Back-up van je recepten';

  @override
  String get settingsImport => 'Gegevens importeren';

  @override
  String get settingsImportSubtitle => 'Herstellen van back-up';

  @override
  String get settingsImportFromApps => 'Importeren vanuit andere apps';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela en meer';

  @override
  String get settingsAbout => 'Over';

  @override
  String settingsVersion(String version) {
    return 'Versie $version';
  }

  @override
  String get settingsPrivacy => 'Privacybeleid';

  @override
  String get settingsTerms => 'Servicevoorwaarden';

  @override
  String get settingsFeedback => 'Feedback sturen';

  @override
  String get importTitle => 'Importeren';

  @override
  String get importCreate => 'Aanmaken';

  @override
  String get importCreateSubtitle => 'Schrijf je eigen recept';

  @override
  String get importSubtitle => 'Van URL, afbeelding of bestand';

  @override
  String get importChooseMethod => 'Hoe wil je je recept toevoegen?';

  @override
  String get importProgress => 'Recept importeren...';

  @override
  String get importFromURL => 'Van URL';

  @override
  String get importFromImage => 'Van afbeelding';

  @override
  String get importFromFile => 'Van bestand';

  @override
  String get importFromText => 'Importeren van tekst';

  @override
  String get importProcessing => 'Verwerken...';

  @override
  String get importSuccess => 'Recept succesvol geïmporteerd';

  @override
  String get importError => 'Importeren mislukt';

  @override
  String get importBulkTitle => 'Recepten importeren';

  @override
  String importBulkFound(int count) {
    return '$count recepten gevonden';
  }

  @override
  String get importBulkImportAll => 'Alles importeren';

  @override
  String get importBulkImportFirst => 'Eerste importeren';

  @override
  String get searchTitle => 'Zoeken';

  @override
  String get searchHint => 'Recepten zoeken...';

  @override
  String get searchNoResults => 'Geen recepten gevonden';

  @override
  String get searchFilters => 'Filters';

  @override
  String get actionSave => 'Opslaan';

  @override
  String get actionCancel => 'Annuleren';

  @override
  String get actionDelete => 'Verwijderen';

  @override
  String get actionEdit => 'Bewerken';

  @override
  String get actionAdd => 'Toevoegen';

  @override
  String get actionDone => 'Klaar';

  @override
  String get actionClose => 'Sluiten';

  @override
  String get actionConfirm => 'Bevestigen';

  @override
  String get actionUndo => 'Ongedaan maken';

  @override
  String get actionRetry => 'Opnieuw proberen';

  @override
  String get actionCopy => 'Kopiëren';

  @override
  String get actionPaste => 'Plakken';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => 'Delen';

  @override
  String get actionClear => 'Wissen';

  @override
  String get errorGeneric => 'Er is iets misgegaan';

  @override
  String get errorNetwork => 'Netwerkfout. Controleer je verbinding.';

  @override
  String get errorNotFound => 'Niet gevonden';

  @override
  String get errorInvalidURL => 'Ongeldige URL';

  @override
  String get successSaved => 'Succesvol opgeslagen';

  @override
  String get successDeleted => 'Succesvol verwijderd';

  @override
  String get successCopied => 'Gekopieerd naar klembord';

  @override
  String get confirmDeleteTitle => 'Verwijdering bevestigen';

  @override
  String get confirmDeleteMessage => 'Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get emptyStateTitle => 'Hier is nog niets';

  @override
  String get emptyStateSubtitle => 'Begin door je eerste item toe te voegen';

  @override
  String get dateToday => 'Vandaag';

  @override
  String get dateYesterday => 'Gisteren';

  @override
  String get dateTomorrow => 'Morgen';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuten',
      one: 'minuut',
    );
    return '$count $_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'uur',
      one: 'uur',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Prullenbak';

  @override
  String get trashEmpty => 'Prullenbak is leeg';

  @override
  String get trashEmptySubtitle => 'Verwijderde recepten verschijnen hier 30 dagen lang';

  @override
  String get trashRestore => 'Herstellen';

  @override
  String get trashRestored => 'hersteld';

  @override
  String get trashDeletePermanently => 'Definitief verwijderen';

  @override
  String get trashEmptyTrash => 'Prullenbak legen';

  @override
  String get trashEmptyConfirm => 'Dit verwijdert alle recepten in de prullenbak definitief. Deze actie kan niet ongedaan worden gemaakt.';

  @override
  String get trashEmptied => 'Prullenbak geleegd';

  @override
  String get trashDeleted => 'Verwijderd';

  @override
  String get trashDeletedToday => 'Vandaag verwijderd';

  @override
  String get trashDeletedYesterday => 'Gisteren verwijderd';

  @override
  String trashDeletedDaysAgo(int days) {
    return '$days dagen geleden verwijderd';
  }

  @override
  String get trashExpiresToday => 'Verloopt vandaag';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dagen',
      one: 'dag',
    );
    return 'Nog $days $_temp0';
  }

  @override
  String get cookingModeTitle => 'Kookmodus';

  @override
  String get cookingSetTimer => 'Timer instellen';

  @override
  String get cookingTimerDone => 'Timer klaar!';

  @override
  String get cookingTimerFinished => 'Je timer is afgelopen.';

  @override
  String get cookingExitTitle => 'Kookmodus verlaten?';

  @override
  String get cookingExitMessage => 'Je voortgang gaat verloren.';

  @override
  String get cookingExit => 'Verlaten';

  @override
  String get cookingFinish => 'Voltooien';

  @override
  String get taxonomyAddCourse => 'Gang toevoegen';

  @override
  String get taxonomyEditCourse => 'Gang bewerken';

  @override
  String get taxonomyDeleteCourse => 'Gang verwijderen?';

  @override
  String get taxonomyAddCategory => 'Categorie toevoegen';

  @override
  String get taxonomyEditCategory => 'Categorie bewerken';

  @override
  String get taxonomyDeleteCategory => 'Categorie verwijderen?';

  @override
  String get taxonomyBuiltIn => 'Standaard';

  @override
  String get taxonomyCustom => 'Aangepast';

  @override
  String get taxonomyRestoreDefaults => 'Standaarden herstellen';

  @override
  String get taxonomyDefaultsRestored => 'Aangepaste items verwijderd, standaarden hersteld';

  @override
  String get taxonomyCourseName => 'Naam gang';

  @override
  String get taxonomyCourseNameHint => 'bijv. Brunch, Voorgerecht';

  @override
  String get taxonomyCategoryName => 'Naam categorie';

  @override
  String get taxonomyCategoryNameHint => 'bijv. Glutenvrij, Weinig koolhydraten';

  @override
  String get taxonomyEmojiHint => 'Tik op het emojiveld om te bewerken';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return 'Gang \"$name\" verwijderen? Recepten met deze gang worden ongecategoriseerd.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return 'Categorie \"$name\" verwijderen? Recepten met deze categorie worden ongecategoriseerd.';
  }

  @override
  String get settingsQuickAccess => 'Snelle toegang';

  @override
  String get settingsPlaceholders => 'Standaardafbeeldingen';

  @override
  String get actionView => 'Weergeven';

  @override
  String get browseViewAll => 'Alle recepten bekijken';

  @override
  String browseRecipesTotal(int count) {
    return '$count recepten in totaal';
  }

  @override
  String get browseCourses => 'Gangen';

  @override
  String get browseCategories => 'Categorieën';

  @override
  String get browseNoCourse => 'Zonder gang';

  @override
  String get browseUncategorized => 'Ongecategoriseerd';

  @override
  String get favoritesTitle => 'Favorieten';

  @override
  String get favoritesEmpty => 'Geen favoriete recepten';

  @override
  String get favoritesEmptySubtitle => 'Tik op de ster van een recept om het hier toe te voegen';

  @override
  String get favoritesRemoved => 'Verwijderd uit favorieten';

  @override
  String get recentTitle => 'Recent bekeken';

  @override
  String get recentEmpty => 'Geen recente recepten';

  @override
  String get recentEmptySubtitle => 'Recepten die je bekijkt verschijnen hier';

  @override
  String get recentJustNow => 'Zojuist';

  @override
  String recentMinutesAgo(int count) {
    return '$count min geleden';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count uur geleden';
  }

  @override
  String get recentYesterday => 'Gisteren';

  @override
  String recentDaysAgo(int count) {
    return '$count dagen geleden';
  }

  @override
  String get importFromUrl => 'Importeren van URL';

  @override
  String get importUrlHint => 'Recept-URL';

  @override
  String get importUrlPlaceholder => 'https://voorbeeld.nl/recept';

  @override
  String get importFetch => 'Recept ophalen';

  @override
  String get importFetching => 'Ophalen...';

  @override
  String get importPreview => 'Voorbeeld';

  @override
  String get importRecipeFound => 'Recept gevonden!';

  @override
  String get importReviewSave => 'Bekijken en opslaan';

  @override
  String get importEditBeforeSave => 'Je kunt het recept bewerken voor het opslaan';

  @override
  String get importSupportedSites => 'Ondersteunde sites';

  @override
  String get importSupportedSitesInfo => 'Werkt met de meeste receptsites!';

  @override
  String get importFromScan => 'Recept scannen';

  @override
  String get importFromPdf => 'Importeren van PDF';

  @override
  String get cookbookNew => 'Nieuw kookboek';

  @override
  String get cookbookNameLabel => 'Naam kookboek';

  @override
  String get cookbookNameHint => 'bijv. Familierecepten';

  @override
  String get cookbookDescLabel => 'Beschrijving';

  @override
  String get cookbookDescHint => 'Een verzameling recepten...';

  @override
  String get cookbookAddCover => 'Omslag toevoegen';

  @override
  String get cookbookTapToAdd => 'Tik om omslagafbeelding toe te voegen';

  @override
  String get cookbookDeleteTitle => 'Kookboek verwijderen?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ze worden',
      one: 'Het wordt',
    );
    return 'Dit kookboek bevat $count $_temp0. $_temp1 naar de prullenbak verplaatst.';
  }

  @override
  String get cookbookCannotDelete => 'Je kunt je enige kookboek niet verwijderen';

  @override
  String get fontSizeTitle => 'Tekstgrootte';

  @override
  String get fontSizeReset => 'Standaard herstellen';

  @override
  String get fontSizeSmaller => 'Kleinere tekst';

  @override
  String get fontSizeLarger => 'Grotere tekst';

  @override
  String get defaultCookbookName => 'Mijn recepten';

  @override
  String get defaultCookbookDescription => 'Je persoonlijke receptenverzameling';

  @override
  String get defaultShoppingListName => 'Boodschappenlijst';

  @override
  String get courseBreakfast => 'Ontbijt';

  @override
  String get courseLunch => 'Lunch';

  @override
  String get courseDinner => 'Diner';

  @override
  String get courseAppetizer => 'Voorgerecht';

  @override
  String get courseSoup => 'Soep';

  @override
  String get courseSalad => 'Salade';

  @override
  String get courseMain => 'Hoofdgerecht';

  @override
  String get courseSide => 'Bijgerecht';

  @override
  String get courseDessert => 'Dessert';

  @override
  String get courseSnack => 'Snack';

  @override
  String get courseBeverage => 'Drank';

  @override
  String get categoryQuick => 'Snel & Makkelijk';

  @override
  String get categoryHealthy => 'Gezond';

  @override
  String get categoryComfort => 'Troosteten';

  @override
  String get categoryVegetarian => 'Vegetarisch';

  @override
  String get categoryVegan => 'Veganistisch';

  @override
  String get categoryGlutenFree => 'Glutenvrij';

  @override
  String get categoryDairyFree => 'Zuivelvrij';

  @override
  String get categoryLowCarb => 'Weinig koolhydraten';

  @override
  String get categorySpicy => 'Pittig';

  @override
  String get categoryFamilyFriendly => 'Gezinsvriendelijk';

  @override
  String get categoryParty => 'Feest';

  @override
  String get categoryHoliday => 'Feestdagen';

  @override
  String get categoryBbq => 'BBQ & Grill';

  @override
  String get categoryBaking => 'Bakken';

  @override
  String get shoppingProduce => 'Groente & Fruit';

  @override
  String get shoppingDairy => 'Zuivel & Eieren';

  @override
  String get shoppingMeat => 'Vlees & Gevogelte';

  @override
  String get shoppingSeafood => 'Zeevruchten';

  @override
  String get shoppingBakery => 'Bakkerij';

  @override
  String get shoppingFrozen => 'Diepvries';

  @override
  String get shoppingPantry => 'Voorraadkast';

  @override
  String get shoppingSpices => 'Kruiden & Specerijen';

  @override
  String get shoppingBeverages => 'Dranken';

  @override
  String get shoppingSnacks => 'Snacks';

  @override
  String get shoppingInternational => 'Internationaal';

  @override
  String get shoppingOther => 'Overig';

  @override
  String get unitCup => 'kopje';

  @override
  String get unitCups => 'kopjes';

  @override
  String get unitTablespoon => 'eetlepel';

  @override
  String get unitTablespoonAbbrev => 'el';

  @override
  String get unitTeaspoon => 'theelepel';

  @override
  String get unitTeaspoonAbbrev => 'tl';

  @override
  String get unitFluidOunce => 'vloeistofons';

  @override
  String get unitFluidOunceAbbrev => 'fl oz';

  @override
  String get unitPint => 'pint';

  @override
  String get unitQuart => 'quart';

  @override
  String get unitGallon => 'gallon';

  @override
  String get unitMilliliter => 'milliliter';

  @override
  String get unitMilliliterAbbrev => 'ml';

  @override
  String get unitLiter => 'liter';

  @override
  String get unitLiterAbbrev => 'L';

  @override
  String get unitOunce => 'ons';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'pond';

  @override
  String get unitPoundAbbrev => 'lb';

  @override
  String get unitGram => 'gram';

  @override
  String get unitGramAbbrev => 'g';

  @override
  String get unitKilogram => 'kilogram';

  @override
  String get unitKilogramAbbrev => 'kg';

  @override
  String get unitPinch => 'snufje';

  @override
  String get unitDash => 'scheutje';

  @override
  String get unitClove => 'teen';

  @override
  String get unitCloves => 'tenen';

  @override
  String get unitHead => 'bol';

  @override
  String get unitBunch => 'bosje';

  @override
  String get unitCan => 'blik';

  @override
  String get unitPackage => 'pakket';

  @override
  String get unitSlice => 'plakje';

  @override
  String get unitSlices => 'plakjes';

  @override
  String get unitPiece => 'stuk';

  @override
  String get unitPieces => 'stuks';

  @override
  String get unitWhole => 'geheel';

  @override
  String get unitLarge => 'groot';

  @override
  String get unitMedium => 'middel';

  @override
  String get unitSmall => 'klein';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'inch';

  @override
  String get unitInches => 'inch';

  @override
  String get unitInchAbbrev => 'in';

  @override
  String get unitCentimeter => 'centimeter';

  @override
  String get unitCentimeterAbbrev => 'cm';

  @override
  String get unitMillimeter => 'millimeter';

  @override
  String get unitMillimeterAbbrev => 'mm';

  @override
  String get convertUnitsTitle => 'Eenheden omrekenen';

  @override
  String get convertMetricToImperial => 'Metrisch → Imperiaal';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'Imperiaal → Metrisch';

  @override
  String get convertImperialToMetricDesc => 'kopjes → ml, oz → g, tl → ml';

  @override
  String get convertResetToOriginal => 'Herstellen naar origineel';

  @override
  String get settingsRecipeLayout => 'Receptindeling';

  @override
  String get settingsRecipeLayoutDescription => 'Kies hoe ingrediënten en instructies worden weergegeven';

  @override
  String get settingsRecipeDisplay => 'Receptweergave';

  @override
  String get layoutStacked => 'Gestapeld';

  @override
  String get layoutStackedDescription => 'Alle inhoud in een scrollbare lijst';

  @override
  String get layoutTabbed => 'Tabbladen';

  @override
  String get layoutTabbedDescription => 'Veeg tussen ingrediënten en instructies';

  @override
  String get recipeSwipeHint => 'Veeg om van sectie te wisselen';

  @override
  String get recipeIngredients => 'Ingrediënten';

  @override
  String get recipeInstructions => 'Instructies';

  @override
  String get dateNextWeek => 'Volgende week';

  @override
  String get timeJustNow => 'Zojuist';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten geleden',
      one: '1 minuut geleden',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur geleden',
      one: '1 uur geleden',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden',
      one: '1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken geleden',
      one: '1 week geleden',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maanden geleden',
      one: '1 maand geleden',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jaar geleden',
      one: '1 jaar geleden',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuten',
      one: '1 minuut',
    );
    return 'over $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count uur',
      one: '1 uur',
    );
    return 'over $_temp0';
  }

  @override
  String durationMinutes(int count) {
    return '$count min';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count u',
      one: '1 u',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours u $minutes min';
  }

  @override
  String countRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten',
      one: '1 recept',
      zero: 'Geen recepten',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrediënten',
      one: '1 ingrediënt',
      zero: 'Geen ingrediënten',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
      zero: 'Geen stappen',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'Geen items',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    return '$count geselecteerd';
  }

  @override
  String get errorGenericTitle => 'Fout';

  @override
  String get errorGenericMessage => 'Er is iets misgegaan. Probeer opnieuw.';

  @override
  String get errorNetworkTitle => 'Verbindingsfout';

  @override
  String get errorNetworkMessage => 'Controleer je verbinding en probeer opnieuw.';

  @override
  String get errorNotFoundTitle => 'Niet gevonden';

  @override
  String get errorNotFoundMessage => 'De gevraagde inhoud is niet gevonden.';

  @override
  String get errorInvalidUrlTitle => 'Ongeldige URL';

  @override
  String get errorInvalidUrlMessage => 'Voer een geldige URL in die begint met http:// of https://';

  @override
  String get errorPermissionDenied => 'Toestemming geweigerd';

  @override
  String get errorStorageFull => 'Opslag vol';

  @override
  String get errorFileNotFound => 'Bestand niet gevonden';

  @override
  String get errorUnsupportedFormat => 'Bestandsformaat niet ondersteund';

  @override
  String get errorParsingFailed => 'Verwerken van inhoud mislukt';

  @override
  String get errorSaveFailed => 'Opslaan mislukt';

  @override
  String get errorLoadFailed => 'Laden mislukt';

  @override
  String get errorDeleteFailed => 'Verwijderen mislukt';

  @override
  String get errorImportFailed => 'Importeren mislukt';

  @override
  String get errorExportFailed => 'Exporteren mislukt';

  @override
  String get errorCameraAccess => 'Kan geen toegang krijgen tot camera';

  @override
  String get errorGalleryAccess => 'Kan geen toegang krijgen tot galerij';

  @override
  String get errorTimeout => 'Tijdslimiet overschreden';

  @override
  String get errorServerError => 'Serverfout. Probeer later opnieuw.';

  @override
  String get errorNoRecipeFound => 'Geen recept gevonden op deze pagina';

  @override
  String get errorInvalidRecipe => 'Ongeldige receptgegevens';

  @override
  String get errorDuplicateRecipe => 'Dit recept bestaat al';

  @override
  String get validationRequired => 'Dit veld is verplicht';

  @override
  String validationTooShort(int min) {
    return 'Moet minimaal $min tekens bevatten';
  }

  @override
  String validationTooLong(int max) {
    return 'Moet minder dan $max tekens bevatten';
  }

  @override
  String get validationInvalidEmail => 'Voer een geldig e-mailadres in';

  @override
  String get validationInvalidUrl => 'Voer een geldige URL in';

  @override
  String get validationInvalidNumber => 'Voer een geldig getal in';

  @override
  String validationMinValue(int min) {
    return 'Moet minimaal $min zijn';
  }

  @override
  String validationMaxValue(int max) {
    return 'Moet maximaal $max zijn';
  }

  @override
  String get photoTakePhoto => 'Foto maken';

  @override
  String get photoChooseFromGallery => 'Kiezen uit galerij';

  @override
  String get photoRemoveImage => 'Afbeelding verwijderen';

  @override
  String get shareAsText => 'Tekst';

  @override
  String get shareAsImage => 'Afbeelding';

  @override
  String get shareAsFile => 'Delen als bestand';

  @override
  String get shareQrCode => 'QR-code recept';

  @override
  String get languageSystem => 'Systeemstandaard';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Origineel';

  @override
  String get scalingHalf => 'Half';

  @override
  String get scalingDouble => 'Dubbel';

  @override
  String get scalingTriple => 'Drievoudig';

  @override
  String get scalingCustom => 'Aangepast';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porties',
      one: '1 portie',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Recept importeren';

  @override
  String get importFile => 'Bestand';

  @override
  String get importImage => 'Afbeelding';

  @override
  String get importPaste => 'Plakken';

  @override
  String get importPasteUrl => 'Recept-URL plakken';

  @override
  String get importOr => 'OR';

  @override
  String get importSupportsFormats => 'Ondersteunt exports van Paprika, Mela, JSON en ZIP';

  @override
  String get importFromSocialMedia => 'Importeer je recepten van elk sociaal medium of elke website.';

  @override
  String get tagsTitle => 'Labels';

  @override
  String get tagsSelect => 'Labels selecteren';

  @override
  String get tagsNoTags => 'Geen labels';

  @override
  String get tagsCreate => 'Label aanmaken';

  @override
  String get tagsCreateNew => 'Nieuw label aanmaken';

  @override
  String get tagsEnterName => 'Labelnaam';

  @override
  String get tagsSearch => 'Labels zoeken...';

  @override
  String get tagsSuggested => 'Aanbevolen labels';

  @override
  String get tagsRecent => 'Recent gebruikt';

  @override
  String get tagsAll => 'Alle labels';

  @override
  String get tagVegetarian => 'Vegetarisch';

  @override
  String get tagVegan => 'Veganistisch';

  @override
  String get tagGlutenFree => 'Glutenvrij';

  @override
  String get tagDairyFree => 'Zuivelvrij';

  @override
  String get tagNutFree => 'Notenvrij';

  @override
  String get tagLowCarb => 'Weinig koolhydraten';

  @override
  String get tagKeto => 'Keto';

  @override
  String get tagPaleo => 'Paleo';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Snel';

  @override
  String get tagEasy => 'Makkelijk';

  @override
  String get tagHealthy => 'Gezond';

  @override
  String get tagComfortFood => 'Troosteten';

  @override
  String get tagFamilyFriendly => 'Gezinsvriendelijk';

  @override
  String get tagKidFriendly => 'Kindvriendelijk';

  @override
  String get tagMealPrep => 'Maaltijdvoorbereiding';

  @override
  String get tagOnePot => 'Eén pot';

  @override
  String get tagInstantPot => 'Instant Pot';

  @override
  String get tagSlowCooker => 'Slowcooker';

  @override
  String get tagAirFryer => 'Airfryer';

  @override
  String get tagGrill => 'Grill';

  @override
  String get tagBBQ => 'BBQ';

  @override
  String get tagHoliday => 'Feestdagen';

  @override
  String get tagParty => 'Feest';

  @override
  String get tagBudget => 'Budgetvriendelijk';

  @override
  String get tagSpicy => 'Pittig';

  @override
  String get tagSweet => 'Zoet';

  @override
  String get tagSavory => 'Hartig';

  @override
  String get tagLight => 'Licht';

  @override
  String get tagHearty => 'Stevig';

  @override
  String get tagSummer => 'Zomer';

  @override
  String get tagWinter => 'Winter';

  @override
  String get tagFall => 'Herfst';

  @override
  String get tagSpring => 'Lente';

  @override
  String get settingsImagePlaceholders => 'Standaardafbeeldingen';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Kies wat er wordt weergegeven als afbeeldingen ontbreken';

  @override
  String get settingsQuickAccessSubtitle => 'Snelle toegang configureren';

  @override
  String get settingsManageCoursesSubtitle => 'Gangen toevoegen, bewerken of verwijderen';

  @override
  String get settingsManageCategoriesSubtitle => 'Categorieën toevoegen, bewerken of verwijderen';

  @override
  String get settingsShoppingCategories => 'Boodschappencategorieën';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Items per afdeling organiseren';

  @override
  String get shoppingIngredientMappings => 'Ingrediëntmappings';

  @override
  String shoppingPriority(int priority) {
    return 'Prioriteit: $priority';
  }

  @override
  String get shoppingAddCategory => 'Categorie toevoegen';

  @override
  String get shoppingEditCategory => 'Categorie bewerken';

  @override
  String get shoppingDeleteCategory => 'Categorie verwijderen?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return 'Categorie \"$name\" verwijderen? Items worden ongecategoriseerd.';
  }

  @override
  String get shoppingCategoryName => 'Naam';

  @override
  String get shoppingSearchIngredients => 'Ingrediënten zoeken...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'toewijzingen',
      one: 'toewijzing',
    );
    return 'Tik op categorie om locatie te wijzigen. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Categorie voor \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" verplaatst naar $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" hersteld naar standaard';
  }

  @override
  String get actionReset => 'Herstellen';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" verplaatst naar $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" hersteld naar standaard';
  }

  @override
  String get addPhoto => 'Foto toevoegen';

  @override
  String get addPhotoSubtitle => 'Tik om te selecteren uit galerij of camera';

  @override
  String get viewAllRecipes => 'Alle recepten bekijken';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 in totaal';
  }

  @override
  String get coursesTitle => 'Gangen';

  @override
  String get categoriesTitle => 'Categorieën';

  @override
  String get courseBrunch => 'Brunch';

  @override
  String get courseMainDish => 'Hoofdgerecht';

  @override
  String get courseSideDish => 'Bijgerecht';

  @override
  String get courseSauce => 'Saus';

  @override
  String get courseBread => 'Brood';

  @override
  String get categoryBean => 'Peulvruchten';

  @override
  String get categoryBread => 'Brood';

  @override
  String get categoryBurritoTaco => 'Burrito/Taco';

  @override
  String get categoryCasserole => 'Ovenschotel';

  @override
  String get categoryChickenSteakMeat => 'Kip/Biefstuk/Vlees';

  @override
  String get categoryDessert => 'Dessert';

  @override
  String get categoryFish => 'Vis';

  @override
  String get categoryFruit => 'Fruit';

  @override
  String get categoryPasta => 'Pasta';

  @override
  String get categoryPizza => 'Pizza';

  @override
  String get categoryPork => 'Varkensvlees';

  @override
  String get categoryRice => 'Rijst';

  @override
  String get categorySandwich => 'Broodje';

  @override
  String get categorySeafood => 'Zeevruchten';

  @override
  String get categorySoup => 'Soep';

  @override
  String get categoryVegetable => 'Groente';

  @override
  String get or => 'of';

  @override
  String get and => 'en';

  @override
  String get wordOf => 'van';

  @override
  String get items => 'items';

  @override
  String get more => 'meer';

  @override
  String get moreLabel => 'Meer';

  @override
  String get less => 'minder';

  @override
  String get all => 'Alles';

  @override
  String get none => 'Geen';

  @override
  String get other => 'Overig';

  @override
  String get custom => 'Aangepast';

  @override
  String get defaultValue => 'Standaard';

  @override
  String get required => 'Verplicht';

  @override
  String get optional => 'Optioneel';

  @override
  String get photoChooseGallery => 'Kiezen uit galerij';

  @override
  String get importFirstRecipe => 'Eerste importeren';

  @override
  String get importAllRecipes => 'Alles importeren';

  @override
  String get parseRecipe => 'Recept verwerken';

  @override
  String get shareRecipe => 'Recept delen';

  @override
  String get shareExport => 'Exporteren';

  @override
  String shareServings(int count) {
    return 'Porties: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Voorbereiding: $minutes min';
  }

  @override
  String shareCook(int minutes) {
    return 'Kooktijd: $minutes min';
  }

  @override
  String get shareFromApp => 'Gedeeld vanuit Recipe Spellbook ✨';

  @override
  String get shareCreatingCard => 'Receptkaart aanmaken...';

  @override
  String shareCheckRecipe(String title) {
    return 'Bekijk dit recept: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Fout bij aanmaken afbeelding: $error';
  }

  @override
  String get editItem => 'Item bewerken';

  @override
  String get selectAll => 'Alles selecteren';

  @override
  String get selectNone => 'Niets selecteren';

  @override
  String get viewPlanner => 'Planner bekijken';

  @override
  String get planNow => 'Nu plannen';

  @override
  String get loadingText => 'Laden...';

  @override
  String get errorText => 'Fout';

  @override
  String get errorLoadingMeals => 'Fout bij laden maaltijden';

  @override
  String get readingImage => 'Afbeelding lezen...';

  @override
  String get parsingRecipe => 'Recept verwerken...';

  @override
  String get noTextInImage => 'Geen tekst gevonden in afbeelding';

  @override
  String failedProcessImage(String error) {
    return 'Fout bij verwerken afbeelding: $error';
  }

  @override
  String get cookingModeExit => 'Kookmodus verlaten';

  @override
  String cookingModeStep(int current, int total) {
    return 'Stap $current van $total';
  }

  @override
  String get cookingModePrevious => 'Vorige';

  @override
  String get cookingModeNext => 'Volgende';

  @override
  String get cookingModeFinish => 'Voltooien';

  @override
  String get cookingModeCompleted => 'Recept voltooid!';

  @override
  String get cookingModeGreatJob => 'Goed gedaan! Eet smakelijk.';

  @override
  String get mealPlanBreakfast => 'Ontbijt';

  @override
  String get mealPlanLunch => 'Lunch';

  @override
  String get mealPlanDinner => 'Diner';

  @override
  String get mealPlanSnack => 'Snack';

  @override
  String get mealPlanAddMeal => 'Maaltijd toevoegen';

  @override
  String get mealPlanRemove => 'Verwijderen uit plan';

  @override
  String get mealPlanNoMeals => 'Geen maaltijden gepland';

  @override
  String get mealPlanTapToAdd => 'Tik op + om een maaltijd toe te voegen';

  @override
  String get thisWeek => 'Deze week';

  @override
  String get itemName => 'Itemnaam';

  @override
  String get addToShoppingList => 'Toevoegen aan boodschappenlijst';

  @override
  String get addToList => 'Toevoegen aan lijst';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items toegevoegd aan je boodschappenlijst',
      one: '1 item toegevoegd aan je boodschappenlijst',
    );
    return '$_temp0';
  }

  @override
  String get scanToImport => 'Scannen om recept te importeren';

  @override
  String xOfY(int current, int total) {
    return '$current van $total';
  }

  @override
  String addItems(int count) {
    return '$count items toevoegen';
  }

  @override
  String failedToParse(String error) {
    return 'Verwerken mislukt: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Importeren mislukt: $error';
  }

  @override
  String get groupBy => 'Groeperen op';

  @override
  String get cookbookHint => 'Tik om te selecteren • Lang tikken om te bewerken';

  @override
  String get rename => 'Hernoemen';

  @override
  String get renameCookbook => 'Kookboek hernoemen';

  @override
  String get seeAll => 'Alles bekijken';

  @override
  String get imagePlaceholders => 'Vervangende afbeeldingen';

  @override
  String get imagePlaceholdersSubtitle => 'Kies wat er wordt getoond als een afbeelding ontbreekt';

  @override
  String get homeScreenSection => 'Startscherm';

  @override
  String get quickAccessSubtitle => 'Stel in wat er in Snelle toegang verschijnt';

  @override
  String get manageCoursesSubtitle => 'Gangen toevoegen, bewerken of verwijderen';

  @override
  String get manageCategoriesSubtitle => 'Categorieën toevoegen, bewerken of verwijderen';

  @override
  String get shoppingCategoriesSubtitle => 'Items ordenen per gangpad';

  @override
  String get syncSection => 'Synchronisatie';

  @override
  String get cloudSync => 'Cloudsynchronisatie';

  @override
  String get comingSoon => 'Binnenkort';

  @override
  String get resetApp => 'App resetten';

  @override
  String get resetAppSubtitle => 'Alle gegevens permanent verwijderen';

  @override
  String get trashSubtitle => 'Verwijderde recepten (30 dagen bewaard)';

  @override
  String get importRecipeTitle => 'Recept importeren';

  @override
  String get importSocialMedia => 'Importeer je recepten van sociale media of elke website.';

  @override
  String get pasteRecipeUrl => 'Recept-URL plakken';

  @override
  String get orDivider => 'OF';

  @override
  String get fileOption => 'Bestand';

  @override
  String get imageOption => 'Afbeelding';

  @override
  String get pasteOption => 'Plakken';

  @override
  String get supportedFormats => 'Ondersteunt Paprika, Mela, JSON, ZIP';

  @override
  String get pasteRecipeTitle => 'Recept plakken';

  @override
  String get pasteRecipeHint => 'Plak je recept hier...';

  @override
  String get quickAccessHelpIntro => 'Deze badges geven aan waarom recepten hier verschijnen:';

  @override
  String get quickAccessHelpMealPlan => 'Gepland voor vandaag';

  @override
  String get quickAccessHelpPinned => 'Je hebt dit recept vastgezet';

  @override
  String get quickAccessHelpRecent => 'Recent bekeken';

  @override
  String get openCalendar => 'Kalender openen';

  @override
  String get editNotes => 'Notities bewerken';

  @override
  String get addNotesHint => 'Notities toevoegen...';

  @override
  String get moveToAnotherDay => 'Naar andere dag verplaatsen';

  @override
  String get addToPlan => 'Toevoegen aan plan';

  @override
  String importBulkQuestion(int count) {
    return 'Wil je alle $count recepten importeren of individueel selecteren?';
  }

  @override
  String get importingRecipes => 'Recepten importeren...';

  @override
  String importedRecipesCount(int count) {
    return '$count recepten geïmporteerd';
  }

  @override
  String get extractingArchive => 'Archief uitpakken...';

  @override
  String get themeSpellbook => 'Spellbook';

  @override
  String get themeForest => 'Bos';

  @override
  String get themeOcean => 'Oceaan';

  @override
  String get themeSunset => 'Zonsondergang';

  @override
  String get themeMidnight => 'Middernacht';

  @override
  String get themeRose => 'Roos';

  @override
  String get colorTheme => 'Kleurthema';

  @override
  String get colorThemeSubtitle => 'Kies het kleurpalet';

  @override
  String get preview => 'Voorbeeld';

  @override
  String get previewPrimary => 'Primair';

  @override
  String get previewSecondary => 'Secundair';

  @override
  String get previewTertiary => 'Tertiair';

  @override
  String get previewError => 'Fout';

  @override
  String get placeholderDescription => 'Kies wat er wordt weergegeven wanneer recepten of kookboeken geen afbeeldingen hebben.';

  @override
  String get recipePlaceholders => 'Receptafbeeldingen';

  @override
  String get cookbookPlaceholders => 'Kookboekafbeeldingen';

  @override
  String get defaultImages => 'Standaardafbeeldingen';

  @override
  String get defaultImagesDescription => 'Standaardafbeeldingen van de app voor recepten en kookboeken';

  @override
  String get themeBased => 'Op thema gebaseerd';

  @override
  String get themeBasedDescription => 'Verloop met logo op basis van je thema';

  @override
  String get groupBySection => 'Op afdeling';

  @override
  String get groupByRecipe => 'Op recept';

  @override
  String get groupByUngrouped => 'Niet gegroepeerd';

  @override
  String get copyAsText => 'Kopiëren als tekst';

  @override
  String get printList => 'Lijst afdrukken';

  @override
  String get manageLists => 'Lijsten beheren';

  @override
  String get newList => 'Nieuw';

  @override
  String get newShoppingList => 'Nieuwe boodschappenlijst';

  @override
  String get listNameHint => 'Lijstnaam';

  @override
  String get recipeLayoutSetting => 'Indeling';

  @override
  String get recipeLayoutSettingSubtitle => 'Kies hoe recepten worden weergegeven';

  @override
  String get layoutTabbedOption => 'Tabbladweergave';

  @override
  String get layoutStackedOption => 'Gestapelde weergave';

  @override
  String get nutrientsTitle => 'Voedingswaarden';

  @override
  String get nutrientsSubtitle => 'Voedingsinformatie per portie';

  @override
  String get addNutrients => 'Voedingsinformatie toevoegen';

  @override
  String get calculateNutrients => 'Berekenen van ingrediënten';

  @override
  String get nutrientsDisclaimer => 'Voedingswaarden zijn schattingen.';

  @override
  String get calories => 'Calorieën';

  @override
  String get protein => 'Eiwit';

  @override
  String get carbohydrates => 'Koolhydraten';

  @override
  String get fat => 'Vet';

  @override
  String get fiber => 'Vezels';

  @override
  String get sugar => 'Suiker';

  @override
  String get sodium => 'Natrium';

  @override
  String get cholesterol => 'Cholesterol';

  @override
  String get saturatedFat => 'Verzadigd vet';

  @override
  String get transFat => 'Transvet';

  @override
  String get servingSize => 'Portiegrootte';

  @override
  String get perServing => 'Per portie';

  @override
  String get calculatingNutrients => 'Voedingswaarden berekenen...';

  @override
  String get nutrientsCalculated => 'Voedingswaarden berekend';

  @override
  String nutrientsFailed(String error) {
    return 'Kan voedingswaarden niet berekenen: $error';
  }

  @override
  String get premiumFeature => 'Premium functie';

  @override
  String get exportCurrentCookbook => 'Huidig kookboek exporteren';

  @override
  String get exporting => 'Exporteren...';

  @override
  String get exportAllCookbooks => 'Alle kookboeken exporteren';

  @override
  String get importing => 'Importeren...';

  @override
  String get importFromJson => 'Importeren van JSON';

  @override
  String get importFromJsonSubtitle => 'Back-upbestand selecteren';

  @override
  String get aboutDescription => 'Je magische metgezel voor het organiseren, plannen en koken van heerlijke maaltijden.';

  @override
  String get madeWithLove => 'Gemaakt met ❤️ voor koks over de hele wereld';

  @override
  String get resetAppWarning => 'Dit verwijdert al je recepten, maaltijdplannen, boodschappenlijsten en instellingen permanent.';

  @override
  String get actionContinue => 'Doorgaan';

  @override
  String get finalConfirmation => 'Definitieve bevestiging';

  @override
  String get typeDeleteToConfirm => 'Typ VERWIJDER ter bevestiging';

  @override
  String get typeDeleteHint => 'VERWIJDER';

  @override
  String get resetScopeLocal => 'lokale gegevens';

  @override
  String get resetScopeCloud => 'cloudgegevens';

  @override
  String get resetScopeAll => 'alle gegevens en instellingen';

  @override
  String get resetEverything => 'Alles resetten';

  @override
  String get resettingApp => 'Resetten...';

  @override
  String get appResetSuccess => 'App gereset';

  @override
  String get resetFailed => 'Resetten mislukt';

  @override
  String get successAdded => 'Succesvol toegevoegd';

  @override
  String get selectToday => 'Vandaag selecteren';

  @override
  String get selectTomorrow => 'Morgen selecteren';

  @override
  String get addedManually => 'Handmatig toegevoegd';

  @override
  String get unknownRecipe => 'Onbekend recept';

  @override
  String get shoppingListEmpty => 'Je boodschappenlijst is leeg';

  @override
  String get shoppingListEmptyHint => 'Voeg items toe of importeer vanuit recepten';

  @override
  String get settingsKitchenBuddyActive => 'Magische tekst oproepen...';

  @override
  String get shoppingCheckAll => 'Alles aanvinken';

  @override
  String get shoppingUncheckAll => 'Alles uitvinken';

  @override
  String get shoppingManageLists => 'Lijsten beheren';

  @override
  String get shoppingNewList => 'Nieuwe boodschappenlijst';

  @override
  String get shoppingListName => 'Lijstnaam';

  @override
  String get shoppingLists => 'Boodschappenlijsten';

  @override
  String get shoppingRenameList => 'Lijst hernoemen';

  @override
  String get shoppingDeleteList => 'Lijst verwijderen?';

  @override
  String get categoryProduce => 'Groente & Fruit';

  @override
  String get categoryDairy => 'Zuivel';

  @override
  String get categoryMeat => 'Vlees';

  @override
  String get categoryBakery => 'Bakkerij';

  @override
  String get categoryFrozen => 'Diepvries';

  @override
  String get categoryBeverages => 'Dranken';

  @override
  String get categoryPantry => 'Voorraadkast';

  @override
  String get categorySpices => 'Kruiden';

  @override
  String get categoryInternational => 'Internationaal';

  @override
  String get categorySnacks => 'Snacks';

  @override
  String get categoryOther => 'Overig';

  @override
  String get from => 'van';

  @override
  String get deleted => 'verwijderd';

  @override
  String get currently => 'Momenteel in';

  @override
  String get autoDetect => 'Automatisch detecteren';

  @override
  String get category => 'Categorie';

  @override
  String get actionNew => 'Nieuw';

  @override
  String get actionCreate => 'Aanmaken';

  @override
  String get tagsAdd => 'Label toevoegen';

  @override
  String get tagsSearchOrCreate => 'Label zoeken of aanmaken...';

  @override
  String get tagsNoResults => 'Geen labels gevonden';

  @override
  String get color => 'Kleur';

  @override
  String get icon => 'Icoon';

  @override
  String get nutritionTitle => 'Voeding';

  @override
  String get nutritionEmpty => 'Geen voedingsgegevens';

  @override
  String get nutritionEmptyHint => 'Bewerk dit recept en bereken voeding vanuit de ingrediënten';

  @override
  String get scaled => 'geschaald';

  @override
  String get nutritionCalculate => 'Voeding berekenen';

  @override
  String get nutritionCalculating => 'Berekenen...';

  @override
  String get nutritionMatchingIngredients => 'Ingrediënten koppelen aan USDA-database';

  @override
  String get nutritionCalculationFailed => 'Kan voeding niet berekenen';

  @override
  String get nutritionDisclaimer => 'Voedingswaarden zijn schattingen op basis van USDA-gegevens.';

  @override
  String get nutritionPerServing => 'Per portie';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porties',
      one: 'portie',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Uitsplitsing per ingrediënt';

  @override
  String get nutritionIngredientsMatched => 'Gekoppelde ingrediënten';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched van $total gekoppeld';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count te controleren';
  }

  @override
  String get nutritionUncertain => 'koppeling controleren';

  @override
  String get nutritionNotFound => 'Geen koppeling gevonden, tik om te zoeken';

  @override
  String get nutritionRecalculate => 'Herberekenen';

  @override
  String get nutritionOverwriteTitle => 'Voedingsgegevens overschrijven?';

  @override
  String get nutritionOverwriteMessage => 'Dit recept heeft al voedingsgegevens. Wil je herberekenen?';

  @override
  String get nutritionCalculated => 'Voeding succesvol berekend';

  @override
  String get nutritionSave => 'Voeding opslaan';

  @override
  String get nutritionSelectFood => 'USDA-voedingsmiddel selecteren';

  @override
  String get nutritionSearchFood => 'Voedingsmiddelen zoeken...';

  @override
  String get nutritionNoResults => 'Geen resultaten';

  @override
  String get nutritionCalories => 'Calorieën';

  @override
  String get nutritionProtein => 'Eiwit';

  @override
  String get nutritionCarbs => 'Koolhydraten';

  @override
  String get nutritionFat => 'Totaal vet';

  @override
  String get nutritionSaturatedFat => 'Verzadigd vet';

  @override
  String get nutritionTransFat => 'Transvet';

  @override
  String get nutritionFiber => 'Voedingsvezels';

  @override
  String get nutritionSugar => 'Suikers';

  @override
  String get nutritionCholesterol => 'Cholesterol';

  @override
  String get nutritionSodium => 'Natrium';

  @override
  String get nutritionPotassium => 'Kalium';

  @override
  String get nutritionCalcium => 'Calcium';

  @override
  String get nutritionIron => 'IJzer';

  @override
  String get nutritionVitaminA => 'Vitamine A';

  @override
  String get nutritionVitaminC => 'Vitamine C';

  @override
  String get nutritionVitaminD => 'Vitamine D';

  @override
  String get layoutInfoText => 'Voedingsgegevens verschijnen in beide indelingen.';

  @override
  String get settingsManageTagsSubtitle => 'Labels maken en organiseren';

  @override
  String get nutritionTotal => 'Totaal';

  @override
  String get nutritionAutoCalculate => 'Automatisch berekenen';

  @override
  String get nutritionManualEntry => 'Handmatige invoer';

  @override
  String get nutritionManualEntryTitle => 'Bekende waarden invoeren';

  @override
  String get nutritionManualEntryDescription => 'Als je de exacte waarden kent, voer ze dan hier in.';

  @override
  String get nutritionMainNutrients => 'Hoofdvoedingsstoffen';

  @override
  String get nutritionOtherNutrients => 'Andere voedingsstoffen';

  @override
  String get nutritionEnterAtLeastOne => 'Voer minimaal calorieën of een macronutriënt in';

  @override
  String get nutritionHowToFix => 'Hoe te herstellen';

  @override
  String get nutritionHowToImproveAccuracy => 'Hoe nauwkeurigheid te verbeteren';

  @override
  String get nutritionEditIngredient => 'Ingrediënt bewerken';

  @override
  String get nutritionSearchUsda => 'USDA doorzoeken';

  @override
  String get nutritionEnterManually => 'Handmatig invoeren';

  @override
  String get nutritionManualIngredientHint => 'Voer de voedingswaarden voor dit ingrediënt in.';

  @override
  String get nutritionApplyManual => 'Handmatige waarden toepassen';

  @override
  String get nutritionTotalRecipe => 'Totale voeding recept';

  @override
  String get nutritionMatchRate => 'Koppelingspercentage';

  @override
  String get allergySettingsTitle => 'Allergieënstellingen';

  @override
  String get allergyInfoText => 'Selecteer je allergenen. Recipe Spellbook waarschuwt je wanneer recepten deze bevatten.';

  @override
  String allergySelectedCount(int count) {
    return '$count allergenen geselecteerd';
  }

  @override
  String get allergySelectAll => 'Alles selecteren';

  @override
  String get allergyClearAll => 'Alles wissen';

  @override
  String get allergyMajorTitle => 'Belangrijkste allergenen';

  @override
  String get allergyMajorSubtitle => 'Door de FDA erkende voedselallergenen';

  @override
  String get allergyAdditionalTitle => 'Aanvullende allergenen';

  @override
  String get allergyAdditionalSubtitle => 'Andere veelvoorkomende voedselgevoeligheden';

  @override
  String get allergyWillWarn => 'Je wordt gewaarschuwd voor dit allergeen';

  @override
  String get allergyWarningTitle => '⚠️ Allergiewaarschuwing';

  @override
  String get allergyWarningTitlePossible => '⚠️ Mogelijke allergenen';

  @override
  String get allergyContains => 'Bevat:';

  @override
  String get allergyMayContain => 'Kan bevatten:';

  @override
  String get allergyContainsAllergens => 'Bevat allergenen';

  @override
  String get allergyManageSettings => 'Allergieënstellingen beheren';

  @override
  String get allergyDetailsTitle => 'Allergenendetails';

  @override
  String get settingsAllergies => 'Allergieën';

  @override
  String get settingsAllergiesSubtitle => 'Allergeenwaarschuwingen configureren';

  @override
  String get allergenMilk => 'Melk/Zuivel';

  @override
  String get allergenEggs => 'Eieren';

  @override
  String get allergenFish => 'Vis';

  @override
  String get allergenShellfish => 'Schaaldieren';

  @override
  String get allergenTreeNuts => 'Boomnotenoten';

  @override
  String get allergenPeanuts => 'Pinda\'s';

  @override
  String get allergenWheat => 'Tarwe/Gluten';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenSesame => 'Sesam';

  @override
  String get allergenMustard => 'Mosterd';

  @override
  String get allergenCelery => 'Selderij';

  @override
  String get allergenLupin => 'Lupine';

  @override
  String get allergenMollusks => 'Weekdieren';

  @override
  String get allergenSulfites => 'Sulfieten';

  @override
  String get allergenCorn => 'Maïs';

  @override
  String get allergenNightshades => 'Nachtschaden';

  @override
  String get nutritionCopyFromAuto => 'Kopiëren van automatische berekening';

  @override
  String get nutritionEstimatedDisclaimer => 'Waarden zijn geschat op basis van USDA-gegevens';

  @override
  String get actionDiscard => 'Verwijderen';

  @override
  String get unsavedChangesTitle => 'Niet-opgeslagen wijzigingen';

  @override
  String get unsavedChangesMessage => 'Je hebt niet-opgeslagen wijzigingen. Wil je ze opslaan?';

  @override
  String get tagsEmptyTitle => 'Geen labels';

  @override
  String get tagsEmptySubtitle => 'Maak labels aan om je recepten te organiseren.';

  @override
  String get tagsLoadDefaults => 'Standaardlabels laden';

  @override
  String get tagsAddNew => 'Label toevoegen';

  @override
  String get tagsEdit => 'Label bewerken';

  @override
  String get tagsDelete => 'Label verwijderen';

  @override
  String tagsDeleteConfirm(String name) {
    return 'Weet je zeker dat je \"$name\" wilt verwijderen?';
  }

  @override
  String get tagsNameLabel => 'Labelnaam';

  @override
  String get tagsIconLabel => 'Icoon (emoji)';

  @override
  String get tagsColorLabel => 'Kleur';

  @override
  String get settingsKitchenBuddyEnabled => 'Verdien munten en kleed je buddy aan!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Receptweergave aanpassen';

  @override
  String get shareLink => 'Link';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => 'Afdrukken';

  @override
  String get shareLinkDescription => 'Deel een link zodat anderen dit recept kunnen bekijken.';

  @override
  String get shareLinkNote => 'Ontvangers hebben Recipe Spellbook nodig of kunnen het op het web bekijken.';

  @override
  String get shareCreatingDocument => 'Document aanmaken...';

  @override
  String get editLayoutTitle => 'Bewerkingsindeling';

  @override
  String get editLayoutStacked => 'Gestapeld';

  @override
  String get editLayoutTabbed => 'Tabbladen';

  @override
  String get editLayoutStackedDesc => 'Alle secties in een scrollbare weergave';

  @override
  String get editLayoutTabbedDesc => 'Aparte tabbladen voor details, ingrediënten, instructies';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabIngredients => 'Ingrediënten';

  @override
  String get tabInstructions => 'Instructies';

  @override
  String get stepImageAdd => 'Afbeelding toevoegen';

  @override
  String get stepImageChange => 'Afbeelding wijzigen';

  @override
  String get stepImageRemove => 'Afbeelding verwijderen';

  @override
  String get stepTimer => 'Timer';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recipeAddToCookbook => 'Toevoegen aan kookboek';

  @override
  String get recipeMoveToTrash => 'Naar prullenbak verplaatsen';

  @override
  String get tagsEmpty => 'Geen labels';

  @override
  String get nutritionPerServingLabel => 'Per portie';

  @override
  String get nutritionTotalLabel => 'Volledig recept';

  @override
  String get trendingRecipes => 'Populaire recepten';

  @override
  String get addShortcut => 'Recipe Spellbook-snelkoppeling toevoegen';

  @override
  String get addShortcutSubtitle => 'Importeer recepten met één gebaar';

  @override
  String get importGuides => 'Lees onze importgidsen';

  @override
  String get useOnDesktop => 'Recipe Spellbook gebruiken op desktop';

  @override
  String get inviteFriends => 'Vrienden uitnodigen';

  @override
  String get inviteFriendsTitle => 'Recipe Spellbook delen';

  @override
  String get inviteFriendsSubtitle => 'Nodig vrienden en familie uit om samen te koken!';

  @override
  String get shareApp => 'App delen';

  @override
  String get maybeLater => 'Misschien later';

  @override
  String get createAccount => 'Account aanmaken';

  @override
  String get upgradeToPremium => 'Upgraden naar Premium';

  @override
  String get premiumSubtitle => 'Ontgrendel synchronisatie, onbeperkte recepten en meer';

  @override
  String get leaderboards => 'Ranglijsten';

  @override
  String get achievements => 'Prestaties';

  @override
  String get cookingStats => 'Kookstatistieken';

  @override
  String get stepByStepGuides => 'Stap-voor-stap gidsen';

  @override
  String get importGuidesSubtitle => 'Leer importeren vanuit je favoriete apps en sites';

  @override
  String get importFromOtherApps => 'Importeren vanuit andere apps';

  @override
  String get orderOnline => 'Online bestellen';

  @override
  String get helpTitle => 'Help';

  @override
  String get navMenu => 'Menu';

  @override
  String get mealPlanTitle => 'Mijn maaltijdplan';

  @override
  String get noRecipesYet => 'Nog geen recepten';

  @override
  String get breakfast => 'Ontbijt';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Diner';

  @override
  String get snack => 'Snack';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenChocolate => 'Chocolade & Cacao';

  @override
  String get allergenCaffeine => 'Cafeïne';

  @override
  String get allergenAlcohol => 'Alcohol';

  @override
  String get allergenCitrus => 'Citrus';

  @override
  String get allergenStoneFruits => 'Steenvruchten';

  @override
  String get allergenCoconut => 'Kokosnoot';

  @override
  String get allergenGarlic => 'Knoflook';

  @override
  String get allergenOnion => 'Ui';

  @override
  String get allergenMushrooms => 'Paddenstoelen';

  @override
  String get allergenAvocado => 'Avocado';

  @override
  String get allergenBanana => 'Banaan';

  @override
  String get allergenKiwi => 'Kiwi';

  @override
  String get allergenLatexFoods => 'Latex-kruisreactiviteit';

  @override
  String get allergenFodmap => 'Hoog FODMAP';

  @override
  String get allergenHistamine => 'Hoge histamine';

  @override
  String get allergenSalicylates => 'Salicylaten';

  @override
  String get allergenMsg => 'MSG';

  @override
  String get allergenRedMeat => 'Rood vlees (Alpha-gal)';

  @override
  String get allergenGelatin => 'Gelatine';

  @override
  String get allergyWarningContains => 'Bevat';

  @override
  String get allergyDismissForRecipe => 'Negeren voor dit recept';

  @override
  String get allergyDismissUndo => 'Ongedaan maken';

  @override
  String get allergyWarningDismissed => 'Waarschuwing genegeerd voor dit recept';

  @override
  String get scaleCustom => 'Aangepast';

  @override
  String get scaleCustomTitle => 'Aangepaste schaal';

  @override
  String get scaleCustomHint => 'Voer een getal in (bijv. 0,75 voor ¾, 2,5 voor 2½)';

  @override
  String get scaleApply => 'Toepassen';

  @override
  String get addStep => 'Stap toevoegen';

  @override
  String get noInstructionsYet => 'Nog geen instructies';

  @override
  String get addFirstStep => 'Eerste stap toevoegen';

  @override
  String get enterInstruction => 'Voer instructie in...';

  @override
  String get addStepImage => 'Afbeelding toevoegen aan stap';

  @override
  String get removeStep => 'Stap verwijderen';

  @override
  String get plannerNoMeals => 'Geen maaltijden gepland';

  @override
  String get plannerAddMealHint => 'Tik op + om een maaltijd toe te voegen';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe toegevoegd aan $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Maaltijdplan delen';

  @override
  String get plannerAddWeekToShopping => 'Week toevoegen aan boodschappenlijst';

  @override
  String get plannerClearWeek => 'Deze week wissen';

  @override
  String get plannerClearWeekConfirm => 'Dit verwijdert alle geplande maaltijden van deze week.';

  @override
  String get plannerWeekCleared => 'Week gewist';

  @override
  String get plannerGoToToday => 'Naar vandaag gaan';

  @override
  String get plannerAddAnother => 'Nog een maaltijd toevoegen';

  @override
  String get plannerSearchRecipes => 'Recepten zoeken...';

  @override
  String get mealTypeBreakfast => 'Ontbijt';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeDinner => 'Diner';

  @override
  String get mealTypeSnack => 'Snack';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingBySection => 'Op afdeling';

  @override
  String get shoppingByRecipe => 'Op recept';

  @override
  String get shoppingUngrouped => 'Niet gegroepeerd';

  @override
  String get shoppingOrderOnline => 'Online bestellen';

  @override
  String get shoppingEditItem => 'Item bewerken';

  @override
  String get shoppingItemName => 'Itemnaam';

  @override
  String get shoppingSelectCategory => 'Categorie selecteren';

  @override
  String get shoppingAddedManually => 'Handmatig toegevoegd';

  @override
  String get shoppingEmptyList => 'Je lijst is leeg';

  @override
  String get shoppingEmptyHint => 'Tik op + om items toe te voegen';

  @override
  String get shoppingAddHint => 'Druk op Enter om toe te voegen, typ dan het volgende';

  @override
  String get categoryDeli => 'Delicatessen';

  @override
  String get categoryBreakfast => 'Ontbijt & granen';

  @override
  String get categoryCanned => 'Conserven & soepen';

  @override
  String get categoryCondiments => 'Sauzen, smaakmakers & kruiden';

  @override
  String get categoryAlcohol => 'Bier, wijn & sterke drank';

  @override
  String get categoryBaby => 'Baby';

  @override
  String get categoryBeauty => 'Verzorging & beauty';

  @override
  String get categoryHousehold => 'Huishoudartikelen';

  @override
  String get categoryPet => 'Huisdieren';

  @override
  String importFromPlatform(String platform) {
    return 'Importeren van $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Importeren van $app';
  }

  @override
  String get helpAddingRecipes => 'Recepten toevoegen';

  @override
  String get helpAddingRecipesDesc => 'Tik op + in een kookboek om een recept toe te voegen.';

  @override
  String get helpImporting => 'Importeren vanuit apps';

  @override
  String get helpImportingDesc => 'Deel een recept vanuit Instagram, TikTok of een website.';

  @override
  String get helpMealPlanning => 'Maaltijdplanning';

  @override
  String get helpMealPlanningDesc => 'Tik op het tabblad Planner om je maaltijden voor de week te plannen.';

  @override
  String get helpShopping => 'Boodschappenlijsten';

  @override
  String get helpShoppingDesc => 'Voeg ingrediënten toe aan je lijst. Items zijn georganiseerd per afdeling.';

  @override
  String get helpSyncing => 'Synchronisatie';

  @override
  String get helpSyncingDesc => 'Met Premium worden je recepten, kookboeken en foto\'s automatisch gesynchroniseerd op al je apparaten.';

  @override
  String get helpContactUs => 'Neem contact op';

  @override
  String get helpContactUsDesc => 'Vragen? Schrijf ons op support@recipespellbook.app';

  @override
  String get navCommunity => 'Community';

  @override
  String get navMore => 'Meer';

  @override
  String get navComingSoon => 'Binnenkort';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyShift => 'Shift';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyEsc => 'Esc';

  @override
  String get keyEnter => 'Enter';

  @override
  String get keyDelete => 'Del';

  @override
  String get keySpace => 'Spatie';

  @override
  String get sidebarLibrary => 'Bibliotheek';

  @override
  String get sidebarPlan => 'Plannen';

  @override
  String get sidebarDiscover => 'Ontdekken';

  @override
  String get sidebarAllRecipes => 'Alle recepten';

  @override
  String get sidebarCollapse => 'Zijbalk inklappen';

  @override
  String get sidebarExpand => 'Zijbalk uitklappen';

  @override
  String get sidebarSwitchCookbook => 'Ander kookboek kiezen';

  @override
  String get sidebarManageCookbooks => 'Kookboeken beheren';

  @override
  String get sidebarSignInToSync => 'Inloggen om te synchroniseren';

  @override
  String get syncStatusJustNow => 'Zojuist gesynchroniseerd';

  @override
  String syncStatusMinutes(int minutes) {
    return '$minutes min geleden gesynchroniseerd';
  }

  @override
  String syncStatusHours(int hours) {
    return '$hours uur geleden gesynchroniseerd';
  }

  @override
  String get syncStatusLocal => 'Opgeslagen op dit apparaat';

  @override
  String get paletteHint => 'Zoek recepten en opdrachten…';

  @override
  String get paletteSectionRecent => 'Recent';

  @override
  String get paletteSectionGoTo => 'Ga naar';

  @override
  String get paletteSectionActions => 'Acties';

  @override
  String get paletteSectionRecipes => 'Recepten';

  @override
  String get paletteImportSubtitle => 'Via een link, foto of bestand';

  @override
  String get paletteAdvancedSearch => 'Zoeken met filters';

  @override
  String get paletteToggleTheme => 'Licht / donker wisselen';

  @override
  String get paletteAppearance => 'Uiterlijk';

  @override
  String paletteSearchAll(String query) {
    return 'Alle recepten doorzoeken op ‘$query’';
  }

  @override
  String get paletteNoMatches => 'Geen resultaten';

  @override
  String get paletteNavigateHint => 'Navigeren';

  @override
  String get paletteOpenHint => 'Openen';

  @override
  String get shortcutsTitle => 'Sneltoetsen';

  @override
  String get shortcutsGeneral => 'Algemeen';

  @override
  String get shortcutsNavigation => 'Navigatie';

  @override
  String get shortcutsRecipes => 'Recepten';

  @override
  String get shortcutsShopping => 'Boodschappen';

  @override
  String get shortcutsEditor => 'Editor';

  @override
  String get shortcutCommandPalette => 'Opdrachtenpalet';

  @override
  String get shortcutNewRecipe => 'Nieuw recept';

  @override
  String get shortcutToggleSidebar => 'Zijbalk tonen/verbergen';

  @override
  String get shortcutGoBack => 'Terug';

  @override
  String get shortcutDismiss => 'Sluiten';

  @override
  String get shortcutMoveSelection => 'Selectie verplaatsen';

  @override
  String get shortcutOpenRecipe => 'Recept openen';

  @override
  String get shortcutAddToSelection => 'Toevoegen aan selectie';

  @override
  String get shortcutRangeSelect => 'Een reeks selecteren';

  @override
  String get shortcutClick => 'Klik';

  @override
  String get shortcutTrash => 'Naar prullenbak';

  @override
  String get shortcutAddItem => 'Item toevoegen';

  @override
  String get shortcutToggleItem => 'Item afvinken';

  @override
  String get shortcutSaveRecipe => 'Recept opslaan';

  @override
  String get windowMinimize => 'Minimaliseren';

  @override
  String get windowMaximize => 'Maximaliseren';

  @override
  String get windowRestore => 'Herstellen';

  @override
  String get windowClose => 'Sluiten';

  @override
  String selectionCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String get selectionClear => 'Selectie wissen';

  @override
  String get selectAction => 'Selecteren';

  @override
  String get homeGreetingMorning => 'Goedemorgen';

  @override
  String get homeGreetingAfternoon => 'Goedemiddag';

  @override
  String get homeGreetingEvening => 'Goedenavond';

  @override
  String get homeNextSevenDays => 'Komende 7 dagen';

  @override
  String get homeOpenList => 'Lijst openen';

  @override
  String get homeAllCaughtUp => 'Alles gedaan';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items te kopen',
      one: '1 item te kopen',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return '+$count meer';
  }

  @override
  String get homeNothingPlanned => 'Niets gepland';

  @override
  String get homePlanAMeal => 'Plan een maaltijd';

  @override
  String get homeJumpBackIn => 'Ga verder';

  @override
  String shoppingAddNamed(String name) {
    return '‘$name’ toevoegen';
  }

  @override
  String get shoppingUncheck => 'Terugzetten op de lijst';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kookboeken',
      one: '1 kookboek',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Kies een recept';

  @override
  String get detailChooseRecipeHint => 'Kies er een uit de lijst om het hier te lezen.';

  @override
  String get mealPlanButton => 'Maaltijdplan';

  @override
  String get groceriesButton => 'Boodschappen';

  @override
  String get shareButton => 'Delen';

  @override
  String get scaleRecipeButton => 'Schalen';

  @override
  String get convertUnitsButton => 'Omrekenen';

  @override
  String get allergyDismissTooltip => 'Waarschuwing negeren';

  @override
  String get allergyDisablePrompt => 'Deze waarschuwing permanent uitschakelen voor dit recept?';

  @override
  String get allergyDisabledForRecipe => 'Waarschuwing uitgeschakeld voor dit recept';

  @override
  String get allergyRestoreWarnings => 'Waarschuwingen herstellen';

  @override
  String get recipeDuplicated => 'Recept gedupliceerd';

  @override
  String get recipeDeleted => 'Recept naar prullenbak verplaatst';

  @override
  String get deleteRecipeTitle => 'Recept verwijderen';

  @override
  String get deleteRecipeConfirm => 'Weet je zeker dat je dit recept wilt verwijderen? Het wordt naar de prullenbak verplaatst.';

  @override
  String get addToShoppingListTitle => 'Toevoegen aan boodschappenlijst';

  @override
  String get viewList => 'Lijst bekijken';

  @override
  String get selectItems => 'Items selecteren';

  @override
  String addToListCount(int count) {
    return '$count items toevoegen';
  }

  @override
  String get yes => 'Ja';

  @override
  String get no => 'Nee';

  @override
  String get cancel => 'Annuleren';

  @override
  String get delete => 'Verwijderen';

  @override
  String get save => 'Opslaan';

  @override
  String get restore => 'Herstellen';

  @override
  String get unselectAll => 'Selectie opheffen';

  @override
  String get deleteStep => 'Stap verwijderen';

  @override
  String get deleteSteps => 'Stappen verwijderen';

  @override
  String get deleteStepConfirm => 'Deze stap verwijderen?';

  @override
  String deleteStepsConfirm(int count) {
    return '$count stappen verwijderen?';
  }

  @override
  String stepSelected(int count) {
    return '$count geselecteerd';
  }

  @override
  String get selectAllSteps => 'Alles selecteren';

  @override
  String get gradientBased => 'Op verloop gebaseerd';

  @override
  String get gradientBasedDescription => 'Kleurverloop van je thema';

  @override
  String get startCooking => 'Beginnen met koken';

  @override
  String get fontSizeLabel => 'Tekstgrootte';

  @override
  String get krogerLoginDenied => 'Kroger-aanmelding geweigerd.';

  @override
  String get krogerNoAuthCode => 'Geen autorisatiecode ontvangen van Kroger.';

  @override
  String get krogerConnected => 'Kroger verbonden! Je kunt items rechtstreeks naar je winkelwagen sturen.';

  @override
  String get krogerConnectFailed => 'Verbinding met Kroger mislukt.';

  @override
  String get krogerConnecting => 'Verbinding maken met Kroger…';

  @override
  String get krogerExchanging => 'Autorisatie uitwisselen...';

  @override
  String get krogerConnectedTitle => 'Verbonden!';

  @override
  String get krogerConnectionFailed => 'Verbinding mislukt';

  @override
  String get goToShoppingList => 'Naar boodschappenlijst gaan';

  @override
  String get tryAgain => 'Opnieuw proberen';

  @override
  String get scannerCameraError => 'De camera of de barcodelezer kon niet starten.';

  @override
  String get scannerCameraDenied => 'Geef Recipe Spellbook in de instellingen van je telefoon toegang tot de camera om te scannen.';

  @override
  String get skipForNow => 'Voorlopig overslaan';

  @override
  String get skipDuplicates => 'Duplicaten overslaan';

  @override
  String get deselectAll => 'Selectie opheffen';

  @override
  String get duplicate => 'Dupliceren';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten geïmporteerd',
      one: 'recept geïmporteerd',
    );
    return '$count $_temp0';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 importeren';
  }

  @override
  String get importSelectRecipes => 'Selecteer recepten om te importeren';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 gevonden';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'duplicaten',
      one: 'duplicaat',
    );
    return '$count $_temp0';
  }

  @override
  String get importCheckingDuplicates => 'duplicaten controleren...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'extra stappen',
      one: 'extra stap',
    );
    return '+$count $_temp0';
  }

  @override
  String get importRenameRecipe => 'Recept hernoemen';

  @override
  String get importNeedsReview => 'Mogelijk is niet alles goed gelezen. Controleer na het importeren de ingrediënten en stappen.';

  @override
  String importingCount(int current, int total) {
    return '$current van $total importeren...';
  }

  @override
  String get importStopping => 'Stoppen...';

  @override
  String importStoppedCount(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$imported van $total $_temp0 geïmporteerd';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return '$imported geïmporteerd, $failed mislukt';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'afbeeldingen konden',
      one: 'afbeelding kon',
    );
    return '$count $_temp0 niet worden opgeslagen';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items zonder ingrediënten of stappen zijn',
      one: 'item zonder ingrediënten of stappen is',
    );
    return '$count $_temp0 weggelaten';
  }

  @override
  String get importNothingToImport => 'Geen recept gevonden. Er zijn geen ingrediënten en geen stappen om te importeren.';

  @override
  String get importNoRecipeAtLink => 'We konden geen recept vinden via die link.';

  @override
  String get importNoRecipeInText => 'We konden geen recept vinden in die tekst. Er zijn ingrediënten of stappen nodig.';

  @override
  String get importNoRecipeInFile => 'Geen recept gevonden in dat bestand.';

  @override
  String get importFileUnreadable => 'Dat bestand kon niet worden gelezen.';

  @override
  String get importPdfMobileOnly => 'PDF\'s kunnen alleen in de mobiele app worden gelezen. Kopieer op dit apparaat de recepttekst en plak die als tekst.';

  @override
  String get importPdfScanMobileOnly => 'Deze pdf is een scan (afbeeldingen van pagina\'s) die alleen de mobiele app kan lezen. Kopieer op dit apparaat de recepttekst en gebruik Tekst plakken.';

  @override
  String get importPhotoMobileOnly => 'Foto\'s kunnen alleen in de mobiele app worden gelezen.';

  @override
  String get scanProductNoRecipe => 'Dit product heeft geen ingrediënten of voedingswaarden om als recept op te slaan.';

  @override
  String get productNotFound => 'Product niet gevonden';

  @override
  String barcodeNotFound(String barcode) {
    return 'Geen product gevonden voor barcode:\n$barcode';
  }

  @override
  String get manualEntryHint => 'Je kunt de productnaam handmatig invoeren.';

  @override
  String get productLookupFailed => 'Product opzoeken mislukt';

  @override
  String get productLookupFailedHint => 'De productdatabase gaf geen antwoord. Controleer je verbinding en probeer het opnieuw, of vul de productnaam zelf in.';

  @override
  String get scanAgain => 'Opnieuw scannen';

  @override
  String get enterManually => 'Handmatig invoeren';

  @override
  String get enterProductName => 'Productnaam invoeren';

  @override
  String get productName => 'Productnaam';

  @override
  String get scanBarcode => 'Barcode scannen';

  @override
  String get lookingUpProduct => 'Product opzoeken...';

  @override
  String get pointCameraBarcode => 'Richt je camera op een barcode';

  @override
  String get unknownProduct => 'Onbekend product';

  @override
  String get nutritionPer100g => 'Voeding (per 100g)';

  @override
  String get findRecipesWithThis => 'Recepten vinden met dit product';

  @override
  String get scanAnother => 'Nog een scannen';

  @override
  String get exportFormat => 'Exportformaat';

  @override
  String get gotIt => 'Begrepen';

  @override
  String get calendar => 'Kalender';

  @override
  String get today => 'Vandaag';

  @override
  String get shareMealPlan => 'Maaltijdplan delen';

  @override
  String get addWeekToShoppingList => 'Week toevoegen aan lijst';

  @override
  String get clearThisWeek => 'Deze week wissen?';

  @override
  String get clearWeekWarning => 'Dit verwijdert alle geplande maaltijden van deze week.';

  @override
  String get goToToday => 'Naar vandaag';

  @override
  String get addAnotherMeal => 'Nog een maaltijd toevoegen';

  @override
  String get meal => 'Maaltijd';

  @override
  String get noMealsPlanned => 'Geen maaltijden gepland';

  @override
  String get tapToAddMeal => 'Tik op + om toe te voegen';

  @override
  String get addMeal => 'Maaltijd toevoegen';

  @override
  String addToDay(String dayName) {
    return 'Toevoegen aan $dayName';
  }

  @override
  String get searchRecipes => 'Recepten zoeken...';

  @override
  String get noRecipesFound => 'Geen recepten gevonden';

  @override
  String get exitShoppingListGenerator => 'Lijstgenerator verlaten?';

  @override
  String get actionExit => 'Verlaten';

  @override
  String get shoppingListGenerator => 'Boodschappenlijstgenerator';

  @override
  String reviewAndAdd(int count) {
    return 'Bekijken en toevoegen ($count items)';
  }

  @override
  String addItemsToList(int count) {
    return '$count items toevoegen aan lijst';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '$count items toegevoegd aan boodschappenlijst';
  }

  @override
  String get createNewList => 'Nieuwe lijst aanmaken';

  @override
  String get listName => 'Lijstnaam';

  @override
  String get manage => 'Beheren';

  @override
  String get myPantry => 'Mijn voorraadkast';

  @override
  String get itemsAlwaysOnHand => 'Items altijd beschikbaar';

  @override
  String get whatToDelete => 'Wat wil je verwijderen?';

  @override
  String get localData => 'Lokale gegevens';

  @override
  String get localDataDesc => 'Recepten, kookboeken, maaltijdplannen, boodschappenlijsten op dit apparaat';

  @override
  String get allData => 'Alle gegevens';

  @override
  String get allDataDesc => 'Verwijdert ALLES permanent: lokale gegevens, cloudgegevens en je account. Een volledig nieuwe start.';

  @override
  String get allDataWarningTitle => 'Dit verwijdert alles';

  @override
  String get allDataWarningCloudData => 'Alle recepten, kookboeken en maaltijdplannen gesynchroniseerd met de cloud';

  @override
  String get allDataWarningLocalData => 'Alle lokale gegevens op dit apparaat';

  @override
  String get allDataWarningAccount => 'Je account (abonnement wordt automatisch hersteld bij inloggen)';

  @override
  String get allDataWarningSettings => 'Alle app-instellingen en voorkeuren';

  @override
  String get allDataIUnderstand => 'Ik begrijp dat al mijn gegevens permanent worden verwijderd';

  @override
  String get allDataNoUndo => 'Ik begrijp dat deze actie niet ongedaan kan worden gemaakt';

  @override
  String get localNoCloudWarning => 'Je hebt geen Cloud Sync, dus er is geen back-up om van te herstellen';

  @override
  String permanentDeleteWarning(String scope) {
    return 'Dit verwijdert $scope permanent. Deze actie kan niet ongedaan worden gemaakt.';
  }

  @override
  String get dataResetComplete => 'Gegevens reset voltooid';

  @override
  String get noThanks => 'Nee bedankt';

  @override
  String importFailed(String error) {
    return 'Importeren mislukt: $error';
  }

  @override
  String get yesAddThem => 'Ja, toevoegen';

  @override
  String get nutritionDisplay => 'Voedingsweergave';

  @override
  String get nutritionDisplaySubtitle => 'Grafiekstijl, zichtbare voedingsstoffen';

  @override
  String get storeIntegrations => 'Wintelintegraties';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Verbonden';

  @override
  String get setCustomApiKey => 'Aangepaste API-sleutel instellen';

  @override
  String get useOwnInstacartKey => 'Je eigen Instacart Connect-sleutel gebruiken';

  @override
  String get instacartApiKey => 'Instacart API-sleutel';

  @override
  String get resetToDefaultKey => 'Herstellen naar standaardsleutel';

  @override
  String get removeCustomKey => 'Aangepaste sleutel verwijderen';

  @override
  String get signInToKroger => 'Inloggen bij Kroger';

  @override
  String get connectToAddItems => 'Verbind om items aan je winkelwagen toe te voegen';

  @override
  String get setPreferredStore => 'Voorkeurwinkel instellen';

  @override
  String get searchByZipCode => 'Zoeken op postcode';

  @override
  String get disconnect => 'Verbinding verbreken';

  @override
  String get apiKeySaved => 'API-sleutel opgeslagen';

  @override
  String get findYourKrogerStore => 'Je Kroger-winkel vinden';

  @override
  String get enterZipCode => 'Postcode invoeren';

  @override
  String storeSet(String name) {
    return 'Winkel ingesteld: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, websites...';

  @override
  String get menuSyncToMobile => 'Synchroniseren naar mobiel';

  @override
  String get menuSyncToDesktop => 'Synchroniseren naar desktop';

  @override
  String get menuTransferToPhone => 'Gegevens overzetten naar je telefoon';

  @override
  String get menuTransferToDevice => 'Gegevens overzetten naar ander apparaat';

  @override
  String get menuProfile => 'Profiel';

  @override
  String get menuProfileSubtitle => 'Je statistieken en voortgang bekijken';

  @override
  String get menuAchievementsSubtitle => 'Beloningen ontgrendelen';

  @override
  String get menuCosmetics => 'Cosmetica';

  @override
  String get menuCosmeticsSubtitle => 'Je uiterlijk aanpassen';

  @override
  String get menuLeaderboardsSubtitle => 'Concurreren met anderen';

  @override
  String get menuBossBattles => 'Bosggevechten';

  @override
  String get menuBossBattlesSubtitle => 'Epische kookuitdagingen';

  @override
  String get menuImportRecipes => 'Recepten importeren';

  @override
  String get menuHelpSupport => 'Help & Ondersteuning';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Recipe Spellbook delen';

  @override
  String get menuShareSubtitle => 'Nodig vrienden en familie uit om samen te koken!';

  @override
  String get menuShareMessage => 'Bekijk Recipe Spellbook - de beste recepten-app! https://recipespellbook.app/get';

  @override
  String get signIn => 'Inloggen';

  @override
  String get helpFromWebsite => 'Van een website';

  @override
  String get helpFromWebsiteDesc => 'Tik op + in een kookboek en plak een recept-URL.';

  @override
  String get helpFromSocial => 'Van Instagram of TikTok';

  @override
  String get helpFromSocialDesc => 'Kopieer de link van een receptpost, tik op + en plak.';

  @override
  String get helpFromPhoto => 'Van een foto';

  @override
  String get helpFromPhotoDesc => 'Maak een foto van een recept in een boek. Tik op + en kies Afbeelding.';

  @override
  String get helpFromPdf => 'Van een PDF';

  @override
  String get helpFromPdfDesc => 'Tik op + en kies Bestand om een PDF te importeren.';

  @override
  String get helpFromText => 'Van tekst';

  @override
  String get helpFromTextDesc => 'Kopieer recepttekst, tik op + en dan Plakken.';

  @override
  String get helpFromPaprika => 'Van Paprika';

  @override
  String get helpFromPaprikaDesc => 'Ga in Paprika naar Exporteren en kies HTML-formaat.';

  @override
  String get helpFromOtherApps => 'Van andere apps';

  @override
  String get helpFromOtherAppsDesc => 'De meeste recepten-apps kunnen exporteren als HTML of tekst.';

  @override
  String get helpCloudSync => 'Cloudsynchronisatie';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountCloudSync => 'Cloudsynchronisatie';

  @override
  String get accountSyncNow => 'Nu synchroniseren';

  @override
  String get accountIntegrations => 'Integraties';

  @override
  String get accountDangerZone => 'Gevarenzone';

  @override
  String get purchasesRestored => 'Aankopen succesvol hersteld!';

  @override
  String get noPurchasesFound => 'Geen eerdere aankopen gevonden.';

  @override
  String get restoreFailed => 'Herstel mislukt. Probeer het opnieuw.';

  @override
  String get restorePurchasesLong => 'Aankopen herstellen';

  @override
  String get cancelled => 'Geannuleerd';

  @override
  String get accessUntil => 'toegang tot';

  @override
  String get renews => 'Verlenging';

  @override
  String get plan => 'Plan';

  @override
  String get upgradeDescription => 'Ontgrendel cloudsynchronisatie, slim importeren en meer.';

  @override
  String get syncDescription => 'Houd je recepten gesynchroniseerd tussen apparaten.';

  @override
  String get sync => 'Synchroniseren';

  @override
  String get signInToSync => 'Inloggen om te synchroniseren';

  @override
  String get signInSyncDesc => 'Maak back-up van je recepten, synchroniseer op meerdere apparaten en ontgrendel premium functies.';

  @override
  String get continueWithGoogle => 'Doorgaan met Google';

  @override
  String get continueWithApple => 'Doorgaan met Apple';

  @override
  String get signOut => 'Uitloggen';

  @override
  String get signOutQuestion => 'Uitloggen?';

  @override
  String get signOutDesc => 'Je recepten blijven op dit apparaat.';

  @override
  String get deleteAccount => 'Account verwijderen';

  @override
  String get deleteAccountQuestion => 'Account verwijderen?';

  @override
  String get deleteAccountDesc => 'Dit verwijdert je account en alle gesynchroniseerde gegevens permanent.\n\nLokaal opgeslagen recepten worden NIET verwijderd.';

  @override
  String get deletePermanently => 'Permanent verwijderen';

  @override
  String get deleteAccountFailed => 'Account verwijderen mislukt.';

  @override
  String get signInToApp => 'Inloggen bij Recipe Spellbook';

  @override
  String get signInSyncLong => 'Synchroniseer je recepten, ontgrendel cloud-back-up en toegang tot Pro-functies.';

  @override
  String get recipesStayOnDevice => 'Je recepten blijven op dit apparaat, ook zonder account.';

  @override
  String get upgradeToPro => 'Upgraden naar Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Geannuleerd: toegang tot $date';
  }

  @override
  String get lifetimeNeverExpires => 'Levenslang: verloopt nooit';

  @override
  String renewsDate(String date) {
    return 'Verlengt op $date';
  }

  @override
  String get manageSubscription => 'Abonnement beheren';

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Standaard';

  @override
  String get tierBasic => 'Basis';

  @override
  String get tierFree => 'Gratis';

  @override
  String tierPlan(String tier) {
    return 'Plan $tier';
  }

  @override
  String get upgradeArrow => 'Upgraden →';

  @override
  String get syncNow => 'Nu synchroniseren';

  @override
  String get syncing => 'Synchroniseren...';

  @override
  String lastSynced(String time) {
    return 'Laatste sync $time';
  }

  @override
  String get notYetSynced => 'Nog niet gesynchroniseerd';

  @override
  String get cloudSyncSection => 'CLOUD SYNC';

  @override
  String get noRecipesPlannedThisWeek => 'Geen recepten gepland deze week';

  @override
  String get todayBadge => 'VANDAAG';

  @override
  String get noCourseAssigned => 'Geen gang';

  @override
  String get uncategorized => 'Ongecategoriseerd';

  @override
  String get allRecipesHaveCourse => 'Alle recepten hebben een gang!';

  @override
  String get allRecipesCategorized => 'Alle recepten zijn gecategoriseerd!';

  @override
  String get greatJobOrganizing => 'Goed georganiseerd!';

  @override
  String countOfTotal(int count, int total) {
    return '$count van $total';
  }

  @override
  String get tapToAssignCourse => 'Tik om gang toe te wijzen';

  @override
  String get tapToAssignCategory => 'Tik om categorie toe te wijzen';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verwijderen?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 naar prullenbak verplaatst';
  }

  @override
  String get setCourse => 'Gang instellen';

  @override
  String get setCategory => 'Categorie instellen';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return 'Gang ingesteld voor $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return 'Categorie ingesteld voor $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 toegevoegd aan favorieten';
  }

  @override
  String get bulkCourse => 'Gang';

  @override
  String get bulkCategory => 'Categorie';

  @override
  String get bulkFavorite => 'Favoriet';

  @override
  String get aiImportTitle => 'Importeren via AI';

  @override
  String get aiCopyPrompt => 'Prompt kopiëren';

  @override
  String get aiCopyPromptSubtitle => 'Plak dit in ChatGPT, Claude, Gemini of een AI naar keuze met je recept.';

  @override
  String get aiCopied => 'Gekopieerd!';

  @override
  String get aiCopyToClipboard => 'Prompt kopiëren';

  @override
  String get aiPreviewPrompt => 'Prompt bekijken';

  @override
  String get aiPasteOutput => 'AI-uitvoer plakken';

  @override
  String get aiPasteSubtitle => 'Plak de JSON van de AI of importeer een .json-bestand.';

  @override
  String get aiPasteFirst => 'Plak of laad eerst de JSON.';

  @override
  String aiFailedReadFile(String error) {
    return 'Fout bij lezen bestand: $error';
  }

  @override
  String get aiUntitledRecipe => 'Recept zonder titel';

  @override
  String get aiImporting => 'Importeren...';

  @override
  String get aiImportToCookbook => 'Importeren naar kookboek';

  @override
  String get aiImportSuccess => 'Recept succesvol geïmporteerd!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten geïmporteerd in $cookbook.',
      one: 'Recept geïmporteerd in $cookbook.',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'Er is geen kookboek om in te importeren. Voeg eerst een kookboek toe.';

  @override
  String get aiPreviewImport => 'Bekijken en importeren';

  @override
  String get aiPromptCopied => 'Prompt gekopieerd! Plak het in een AI met je recept.';

  @override
  String get aiLoadJsonFile => '.json-bestand laden';

  @override
  String get aiPaste => 'Plakken';

  @override
  String get aiTipsTitle => 'Tips';

  @override
  String get aiTip1 => 'Werkt met ChatGPT, Claude, Gemini, Copilot of elke AI';

  @override
  String get aiTip2 => 'Je kunt ook een foto van een recept maken en met de prompt plakken';

  @override
  String get aiTip3 => 'AI zet handgeschreven, gedrukte of webrecepten om';

  @override
  String get aiTip4 => 'Als de JSON fouten bevat, vraag de AI dit te corrigeren';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porties',
      one: 'portie',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '${minutes}min prep';
  }

  @override
  String aiCookLabel(String minutes) {
    return '${minutes}min koken';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Ingrediënten ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Stappen ($count)';
  }

  @override
  String get restoreAllWarnings => 'Alle waarschuwingen herstellen';

  @override
  String get warningsRestoredForRecipe => 'Waarschuwingen hersteld voor dit recept';

  @override
  String get restoreAllWarningsQuestion => 'Alle waarschuwingen herstellen?';

  @override
  String get restoreAll => 'Alles herstellen';

  @override
  String get allWarningsRestored => 'Alle waarschuwingen hersteld';

  @override
  String dismissedWarnings(int count) {
    return '$count genegeerd';
  }

  @override
  String get restoringPurchases => 'Aankopen herstellen...';

  @override
  String get restorePurchases => 'Herstellen';

  @override
  String get compareAllPlans => 'Alle plannen vergelijken';

  @override
  String get oneTimeTab => 'Eenmalig';

  @override
  String get payOnceKeepForever => 'Eén keer betalen, voor altijd behouden';

  @override
  String get cloudSyncFreeTrial => '1 week gratis proberen';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync+';

  @override
  String get unableToLoadProducts => 'Kan producten niet laden.';

  @override
  String get noOfferingsAvailable => 'Geen aanbiedingen beschikbaar.';

  @override
  String purchaseFailed(String error) {
    return 'Aankoop mislukt: $error';
  }

  @override
  String get hintProductExample => 'bijv. Biologische tomatensaus';

  @override
  String get previewPhoto => 'Foto bekijken';

  @override
  String get retake => 'Opnieuw maken';

  @override
  String get usePhoto => 'Foto gebruiken';

  @override
  String get takePhoto => 'Foto maken';

  @override
  String get chooseFromGallery => 'Kiezen uit galerij';

  @override
  String get removeImage => 'Afbeelding verwijderen';

  @override
  String get tipsPlaceholder => 'Tips, variaties, bewaarinstructies...';

  @override
  String get totalCalories => 'Totaal calorieën';

  @override
  String get caloriesPerServing => 'Cal./portie';

  @override
  String get totalNutrition => 'Totaal';

  @override
  String get linkRecipe => 'Recept koppelen';

  @override
  String get addIngredient => 'Ingrediënt toevoegen';

  @override
  String get searchRecipesToLink => 'Recepten zoeken om te koppelen...';

  @override
  String linkToIngredient(String name) {
    return 'Koppelen aan \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Fout bij opslaan: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return '$count verwijderen';
  }

  @override
  String get takeAPhoto => 'Een foto maken';

  @override
  String get defaultLabel => 'Standaard';

  @override
  String get scaleRecipe => 'Recept schalen';

  @override
  String get scaleHint => 'bijv. 2,5';

  @override
  String get badgePinned => 'Vastgezet';

  @override
  String get badgeRecentlyViewed => 'Recent bekeken';

  @override
  String get displayOptions => 'Weergaveopties';

  @override
  String get showMealPlan => 'Maaltijdplan weergeven';

  @override
  String get showMealPlanSubtitle => 'Geplande recepten voor vandaag weergeven';

  @override
  String get showPinnedRecipes => 'Vastgezette recepten weergeven';

  @override
  String get showPinnedSubtitle => 'Vastgezette recepten weergeven';

  @override
  String get showRecentHistory => 'Recente geschiedenis weergeven';

  @override
  String get showRecentSubtitle => 'Recent bekeken recepten weergeven';

  @override
  String versionLabel(String version) {
    return 'Versie $version';
  }

  @override
  String get measurementsUS => 'kopjes, lepels, ons, °F';

  @override
  String get measurementsMetric => 'milliliters, gram, °C';

  @override
  String defaultRecipesImported(int count) {
    return '$count standaardrecepten geïmporteerd!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Boodschappenlijstgenerator';

  @override
  String get exitShoppingListGeneratorQuestion => 'Generator verlaten?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bekijken en toevoegen ($count items)',
      one: 'Bekijken en toevoegen (1 item)',
    );
    return '$_temp0';
  }

  @override
  String addedTotalItemsToList(int count) {
    return '$count items toegevoegd aan lijst';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Ingrediënten';

  @override
  String get printInstructions => 'Instructies';

  @override
  String get printNotes => 'Notities';

  @override
  String printPrep(int minutes) {
    return 'Voorbereiding: $minutes min';
  }

  @override
  String printCook(int minutes) {
    return 'Kooktijd: $minutes min';
  }

  @override
  String get printFooter => 'Afgedrukt vanuit Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Pagina $current van $total';
  }

  @override
  String get menuNavigation => 'NAVIGATIE';

  @override
  String get menuImport => 'IMPORTEREN';

  @override
  String get menuKitchenBuddyMode => 'RPG-MODUS';

  @override
  String get menuSocial => 'SOCIAAL';

  @override
  String get menuApp => 'APP';

  @override
  String get historyCount => 'Geschiedenisaantal';

  @override
  String get historyCountSubtitle => 'Maximum aantal recente recepten om weer te geven';

  @override
  String get restoreAllWarningsDesc => 'Dit heractiveer allergiewaarschuwingen voor alle recepten.';

  @override
  String get signInToContinue => 'Inloggen om door te gaan';

  @override
  String get signInForPurchaseDesc => 'Een account is vereist voor aankoop.';

  @override
  String get menuAchievements => 'Prestaties';

  @override
  String get menuLeaderboards => 'Ranglijsten';

  @override
  String get requiresPremium => 'Premium vereist';

  @override
  String deleteCount(int count) {
    return '$count verwijderen';
  }

  @override
  String get tapToSelectPhoto => 'Tik om te selecteren uit galerij of camera';

  @override
  String get rating => 'Beoordeling';

  @override
  String get usUnits => 'cups, eetlepels, ounces, °F';

  @override
  String get metricUnits => 'milliliters, grammen, °C';

  @override
  String selectedCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verwijderen?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return 'Gang ingesteld voor $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => 'Recept succesvol geïmporteerd!';

  @override
  String get promptCopied => 'Prompt gekopieerd! Plak het in een AI met je recept.';

  @override
  String get importFromAI => 'Importeren via AI';

  @override
  String get paste => 'Plakken';

  @override
  String get previewAndImport => 'Bekijken en importeren';

  @override
  String get signInDescription => 'Sla je recepten op, synchroniseer op meerdere apparaten.';

  @override
  String get signOutConfirmTitle => 'Uitloggen?';

  @override
  String get signOutConfirmMessage => 'Je recepten blijven op dit apparaat.';

  @override
  String get deleteAccountConfirmTitle => 'Account verwijderen?';

  @override
  String get deleteAccountConfirmMessage => 'Dit verwijdert je account permanent.\n\nLokale recepten worden NIET verwijderd.';

  @override
  String planLabel(String label) {
    return 'Plan $label';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'Dit verwijdert $scope permanent. Deze actie kan niet ongedaan worden gemaakt.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count recept(en) naar prullenbak verplaatst';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 toegevoegd aan favorieten';
  }

  @override
  String get upgradeRecipeSpellbook => 'Recipe Spellbook upgraden';

  @override
  String get choosePlanSubtitle => 'Kies het juiste plan voor jouw keuken';

  @override
  String get bestValue => 'BESTE WAARDE';

  @override
  String get save16Badge => 'BESPAAR 16%';

  @override
  String get monthly => 'Maandelijks';

  @override
  String get signInRequiredBeforePurchase => 'Inloggen vereist voor aankoop';

  @override
  String get terms => 'Voorwaarden';

  @override
  String get privacy => 'Privacy';

  @override
  String get comparePlans => 'Plannen vergelijken';

  @override
  String get featureCloudSyncPersonal => 'Cloud sync (persoonlijk)';

  @override
  String get featurePhotosOnSteps => 'Foto\'s bij stappen';

  @override
  String get featureCloudStorageLimited => 'Cloudopslag: beperkt';

  @override
  String get featureFamilySharing5 => 'Gezinsdeling (30 leden)';

  @override
  String get featureCloudStorage => 'Cloudopslag';

  @override
  String get featureSharedLists => 'Gedeelde boodschappenlijsten';

  @override
  String get featureSharedCookbooks => 'Gedeelde kookboeken';

  @override
  String get featureSharedMealPlan => 'Gedeeld maaltijdplan';

  @override
  String get featureAutoBackups => 'Automatische back-ups';

  @override
  String get featureFamilySharing10 => 'Gezinsdeling (10 leden)';

  @override
  String get featurePrioritySync => 'Prioriteitssynchronisatie';

  @override
  String get featureFutureAdvanced => 'Toekomstige geavanceerde functies inbegrepen';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Prijs';

  @override
  String get compareDeviceTransfer => 'Apparaatoverdracht';

  @override
  String get qrCode => 'QR-code';

  @override
  String get cloud => 'Cloud';

  @override
  String get comparePhotoStorage => 'Fotoopslag';

  @override
  String get compareStepPhotos => 'Stap-foto\'s';

  @override
  String get compareFamilySharing => 'Gezinsdeling';

  @override
  String get compareSharedLists => 'Gedeelde lijsten';

  @override
  String get compareSharedCookbooks => 'Gedeelde kookboeken';

  @override
  String get compareSharedMealPlan => 'Gedeeld maaltijdplan';

  @override
  String get compareBackups => 'Back-ups';

  @override
  String get compareCloudStorage => 'Cloudopslag';

  @override
  String get compareCloudStorageBasic => 'Basis';

  @override
  String get compareCloudStorageStandard => 'Standaard';

  @override
  String get compareCloudStorageExtended => 'Uitgebreid';

  @override
  String get printOf => 'van';

  @override
  String get printRecipe => 'Afdrukken';

  @override
  String get stackedLayout => 'Gestapelde indeling';

  @override
  String get tabbedLayout => 'Tabbladindeling';

  @override
  String get printLabelIngredients => 'Ingrediënten';

  @override
  String get printLabelInstructions => 'Instructies';

  @override
  String get printLabelNotes => 'Notities';

  @override
  String get printLabelPrep => 'Voorbereiding';

  @override
  String get printLabelCook => 'Kooktijd';

  @override
  String get printLabelFooter => 'Afgedrukt vanuit Recipe Spellbook';

  @override
  String get printLabelPage => 'Pagina';

  @override
  String get printLabelOf => 'van';

  @override
  String get smallerText => 'Kleinere tekst';

  @override
  String get largerText => 'Grotere tekst';

  @override
  String get textSize => 'Tekstgrootte';

  @override
  String get ingredientPreview => 'Ingrediëntenvoorbeeld';

  @override
  String get resetToDefault => 'Standaard herstellen';

  @override
  String get learnMore => 'Meer informatie';

  @override
  String get retry => 'Opnieuw proberen';

  @override
  String get upgrade => 'Upgraden';

  @override
  String get cookingMode => 'Kookmodus';

  @override
  String get mealTypeDessert => 'Dessert';

  @override
  String get noContentToSave => 'Geen inhoud om op te slaan';

  @override
  String get recipeSaved => 'Recept opgeslagen!';

  @override
  String get qrScanningMobileOnly => 'QR-scannen is alleen beschikbaar op mobiel.';

  @override
  String get communityComingSoon => 'Communityfuncties komen binnenkort!';

  @override
  String somethingWentWrong(String error) {
    return 'Er is iets misgegaan: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'startersrecepten',
      one: 'startersrecept',
    );
    return '$count $_temp0 toegevoegd! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Voer minimaal calorieën of een macronutriënt in';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Toegevoegd aan $mealType op $date';
  }

  @override
  String get noItemsFoundInText => 'Geen items gevonden in tekst';

  @override
  String get noTextFoundInImage => 'Geen tekst gevonden in afbeelding';

  @override
  String get addDayToShoppingList => 'Dag toevoegen aan lijst';

  @override
  String get sendDayToShoppingList => 'Dag sturen naar lijst';

  @override
  String get sectionSchedule => 'Planning';

  @override
  String get sectionMeal => 'Maaltijd';

  @override
  String get changeTime => 'Tijd wijzigen';

  @override
  String get replaceMeal => 'Maaltijd vervangen';

  @override
  String get cardColor => 'Kaartkleur';

  @override
  String get mealColorAuto => 'Automatisch';

  @override
  String get removeMeal => 'Maaltijd verwijderen';

  @override
  String removeMealConfirm(String recipeName) {
    return '$recipeName verwijderen van deze dag?';
  }

  @override
  String get actionRemove => 'Verwijderen';

  @override
  String get plannerMealRemoved => 'Maaltijd verwijderd';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maaltijden verwijderd',
      one: '1 maaltijd verwijderd',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Verplaatst naar $date';
  }

  @override
  String get plannerChangeMealType => 'Soort maaltijd wijzigen';

  @override
  String get plannerMoveToDate => 'Naar andere datum verplaatsen';

  @override
  String get weekStartsOn => 'Week begint op';

  @override
  String get monday => 'Maandag';

  @override
  String get saturday => 'Zaterdag';

  @override
  String get sunday => 'Zondag';

  @override
  String get ingredientHeader => 'Koptekst';

  @override
  String get ingredientHeaderHint => 'bijv. Voor de saus';

  @override
  String get settingsWeekStartDay => 'Week begint op';

  @override
  String get settingsSurpriseMe => '\'Verras me\'-kaart tonen';

  @override
  String get settingsSurpriseMeSubtitle => 'Receptsuggestiekaart op het startscherm tonen';

  @override
  String get settingsNotifications => 'Meldingen';

  @override
  String get settingsNotifCooking => 'Kookherinneringen';

  @override
  String get settingsNotifCookingSubtitle => 'Maaltijdplan-meldingen en kookherinneringen';

  @override
  String get settingsNotifCommunity => 'Community-updates';

  @override
  String get settingsNotifCommunitySubtitle => 'Downloads, beoordelingen en reacties op je recepten';

  @override
  String get settingsNotifAchievements => 'Prestaties';

  @override
  String get settingsNotifAchievementsSubtitle => 'Ontgrendelde prestaties en mijlpaalmeldingen';

  @override
  String get settingsNotifBuddy => 'Questherinneringen';

  @override
  String get settingsNotifBuddySubtitle => 'Dagelijkse quest-resets en XP-herinneringen';

  @override
  String get settingsNotifManagePreferences => 'Meldingsvoorkeuren beheren';

  @override
  String get settingsNotifNewDownloads => 'Nieuwe downloads';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'Wanneer iemand je gepubliceerde recept downloadt';

  @override
  String get settingsNotifRatingUpdates => 'Beoordelingsupdates';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'Wanneer je gepubliceerde recept een nieuwe beoordeling krijgt';

  @override
  String get settingsNotifComments => 'Reacties';

  @override
  String get settingsNotifCommentsSubtitle => 'Wanneer iemand een reactie plaatst op je recept';

  @override
  String get settingsNotifSyncNote => 'Meldingsvoorkeuren worden gesynchroniseerd met je account.';

  @override
  String get tuesday => 'Dinsdag';

  @override
  String get wednesday => 'Woensdag';

  @override
  String get thursday => 'Donderdag';

  @override
  String get friday => 'Vrijdag';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 toegevoegd aan \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$added $_temp0 toegevoegd aan \"$listName\", $combined gecombineerd';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 bijgewerkt in \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Fout: $message';
  }

  @override
  String get editCookbook => 'Kookboek bewerken';

  @override
  String get newCookbook => 'Nieuw kookboek';

  @override
  String get tapToAddCoverImage => 'Tik om omslagafbeelding toe te voegen';

  @override
  String get cookbookDescriptionLabel => 'Beschrijving';

  @override
  String get cookbookDescriptionHint => 'Een verzameling recepten...';

  @override
  String get cookbookNameRequired => 'Voer een naam in';

  @override
  String get addCover => 'Omslag toevoegen';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ze worden',
      one: 'Het wordt',
    );
    return 'Dit kookboek bevat $count $_temp0. $_temp1 naar de prullenbak verplaatst.\n\nWeet je zeker dat je \"$name\" wilt verwijderen?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return 'Weet je zeker dat je \"$name\" wilt verwijderen?';
  }

  @override
  String get cookbookLeave => 'Kookboek verlaten';

  @override
  String cookbookLeaveConfirm(String name) {
    return '\"$name\" verlaten? Het verdwijnt van dit apparaat en de eigenaar houdt alle recepten. Vraag om een nieuwe uitnodiging om het terug te krijgen.';
  }

  @override
  String get cookbookLeaveFailed => 'Kon het kookboek niet verlaten. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get shareCookbook => 'Kookboek delen';

  @override
  String get cookbookEmpty => 'Dit kookboek heeft geen recepten om te delen';

  @override
  String get recipes => 'recepten';

  @override
  String get sendSuggestion => 'Suggestie sturen';

  @override
  String get sendSuggestionSubtitle => 'Help ons Recipe Spellbook te verbeteren';

  @override
  String get reportBug => 'Bug rapporteren';

  @override
  String get reportBugSubtitle => 'Werkt iets niet goed?';

  @override
  String get joinDiscord => 'Ons Discord-server joinen';

  @override
  String get joinDiscordSubtitle => 'Krijg hulp en deel recepten';

  @override
  String get mealTypeAppetizer => 'Voorgerecht';

  @override
  String get allergenContains => 'Bevat';

  @override
  String get settingsIngredientLayout => 'Ingrediëntenindeling';

  @override
  String get ingredientLayoutInline => 'Inline: 1 tl boter';

  @override
  String get ingredientLayoutColumnar => 'Kolommen: hoeveelheden uitgelijnd';

  @override
  String get settingsIngredientLayoutDescription => 'Kies hoe hoeveelheden en ingrediëntnamen worden weergegeven.';

  @override
  String get ingredientLayoutInlineDescription => 'Hoeveelheid, eenheid en naam in natuurlijke volgorde';

  @override
  String get ingredientLayoutColumnarDescription => 'Hoeveelheden uitgelijnd in vaste kolom';

  @override
  String get ingredientLayoutInfoText => 'Deze instelling geldt voor de receptweergave, lijstgenerator en afgedrukte recepten.';

  @override
  String get searchCookbooks => 'Kookboeken zoeken...';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutPrivacyPolicy => 'Privacybeleid';

  @override
  String get aboutPrivacyPolicySub => 'Hoe we je gegevens behandelen';

  @override
  String get aboutTermsOfService => 'Servicevoorwaarden';

  @override
  String get aboutTermsOfServiceSub => 'Gebruiksvoorwaarden';

  @override
  String get aboutCommunity => 'Community';

  @override
  String get aboutCommunitySub => 'Ons Discord-server joinen';

  @override
  String get aboutReportBug => 'Bug rapporteren';

  @override
  String get aboutReportBugSub => 'Help ons de app te verbeteren';

  @override
  String get aboutRateApp => 'App beoordelen';

  @override
  String get aboutRateAppSub => 'Een recensie achterlaten in de store';

  @override
  String get aboutLicenses => 'Open-source licenties';

  @override
  String get aboutLicensesSub => 'Gebruikte software van derden';

  @override
  String get sortOrder => 'Sorteervolgorde';

  @override
  String get ingredientAddHeader => 'Koptekst toevoegen';

  @override
  String get saveAsRecipe => 'Opslaan als recept';

  @override
  String get exportFullBackup => 'Volledige back-up';

  @override
  String get exportCookbooksRecipes => 'Kookboeken en recepten';

  @override
  String get exportShoppingLists => 'Boodschappenlijsten';

  @override
  String get exportMealPlans => 'Maaltijdplannen';

  @override
  String get exportTags => 'Labels';

  @override
  String get exportCategories => 'Aangepaste categorieën';

  @override
  String get exportCourses => 'Aangepaste gangen';

  @override
  String get createRecipeManually => 'Of maak een recept handmatig';

  @override
  String get transferYourRecipes => 'Je recepten overzetten';

  @override
  String get transferUpgradeBanner => 'Automatische synchronisatie gewenst? Upgrade naar Premium voor cloud-sync op al je apparaten.';

  @override
  String get transferCodeLength => 'Code moet 6 tekens zijn';

  @override
  String get transferItemRecipes => 'Alle recepten';

  @override
  String get transferItemCookbooks => 'Kookboeken & categorieën';

  @override
  String get transferItemMealPlans => 'Maaltijdplannen';

  @override
  String get transferItemShoppingLists => 'Boodschappenlijsten';

  @override
  String get transferItemSettings => 'App-instellingen';

  @override
  String get transferItemAccount => 'Accountaanmelding (als afzender is ingelogd)';

  @override
  String get codeCopied => 'Code gekopieerd!';

  @override
  String get transferTitle => 'Gegevens overzetten';

  @override
  String get transferReceiveSubtitle => 'Voer een code in of scan de QR van het verzendende apparaat';

  @override
  String get transferPreparing => 'Je gegevens worden voorbereid...';

  @override
  String get transferFailed => 'Overdracht mislukt';

  @override
  String get transferScanDesc => 'Scan deze QR op je andere apparaat, of voer de code hieronder in.';

  @override
  String get transferReady => 'Klaar voor overdracht';

  @override
  String get transferCodeExpires => 'Deze code werkt 15 minuten';

  @override
  String transferCodeExpiresAt(String time) {
    return 'Deze code verloopt om $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s pasten niet in de overdracht en blijven op dit apparaat.',
      one: '1 foto paste niet in de overdracht en blijft op dit apparaat.',
    );
    return '$_temp0 Wil je alles met elke foto overzetten, gebruik deze code dan niet. Gebruik in plaats daarvan Gegevens exporteren in Instellingen op dit apparaat en Gegevens importeren op het andere.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'Niet alle foto\'s passen';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s passen niet in een overdracht en zouden op dit apparaat blijven.',
      one: '1 foto past niet in een overdracht en zou op dit apparaat blijven.',
    );
    return '$_temp0 Een back-upbestand bevat elke foto: annuleer en gebruik dan Gegevens exporteren in Instellingen op dit apparaat en Gegevens importeren op het andere. Gebruik het een of het ander. Een back-up die na een overdracht wordt geïmporteerd, voegt elk recept een tweede keer toe.';
  }

  @override
  String get transferSendWithoutPhotos => 'Versturen zonder deze foto\'s';

  @override
  String get transferSignInToSend => 'Log in om je recepten naar een ander apparaat te sturen. Het apparaat dat ze ontvangt, heeft geen account nodig.';

  @override
  String get transferComplete => 'Overdracht voltooid!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten stonden al op dit apparaat en zijn ongewijzigd gelaten.',
      one: '1 recept stond al op dit apparaat en is ongewijzigd gelaten.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Account ingelogd van afzender';

  @override
  String get transferScanQr => 'QR-code scannen';

  @override
  String get transferScanQrDesc => 'Richt je camera op de QR op het andere apparaat';

  @override
  String get transferEnterCode => 'Overdrachtscode invoeren';

  @override
  String get transferWhatMoves => 'Wat wordt overgezet:';

  @override
  String get transferMergeNote => 'Bestaande gegevens op dit apparaat worden samengevoegd. Duplicaten worden overgeslagen.';

  @override
  String get transferErrorTooLarge => 'Je bibliotheek is te groot om in één overdracht te versturen. Maak met Gegevens exporteren in Instellingen een back-upbestand en gebruik Gegevens importeren op het andere apparaat.';

  @override
  String get transferErrorOffline => 'Kan de server niet bereiken. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get transferErrorServer => 'De server kon de overdracht niet voltooien. Probeer het zo meteen opnieuw.';

  @override
  String get transferErrorCodeNotFound => 'Overdrachtscode niet gevonden. Controleer de code en probeer het opnieuw.';

  @override
  String get transferErrorCodeExpired => 'Deze overdrachtscode is verlopen. Maak een nieuwe aan op het verzendende apparaat.';

  @override
  String get transferErrorCodeUsed => 'Deze overdrachtscode is al gebruikt. Als de overdracht niet is voltooid, maak dan een nieuwe code aan op het verzendende apparaat. Er wordt niets dubbel geïmporteerd.';

  @override
  String get transferErrorSyncRunning => 'Er loopt een synchronisatie. Probeer het zo meteen opnieuw.';

  @override
  String get transferErrorUnreadable => 'Deze overdracht kon niet worden gelezen. Maak een nieuwe code aan op het verzendende apparaat.';

  @override
  String get transferErrorNotSaved => 'De overdracht is aangekomen, maar kon niet worden opgeslagen. Er is niets op dit apparaat gewijzigd. Probeer het opnieuw met dezelfde code.';

  @override
  String get transferPointCamera => 'Richt op de QR-code van het verzendende apparaat';

  @override
  String get labelPrepMin => 'Voorb. (min)';

  @override
  String get labelCookMin => 'Koken (min)';

  @override
  String get labelTotalCal => 'Totaal cal';

  @override
  String get labelCalPerServing => 'Cal/portie';

  @override
  String get tooltipViewSize => 'Weergavegrootte';

  @override
  String get pantryClearTitle => 'Voorraadkast legen?';

  @override
  String get pantryAddHint => 'Item toevoegen aan voorraadkast...';

  @override
  String get pantryAddStaples => 'Alle basisproducten toevoegen';

  @override
  String get pantrySearchHint => 'Voorraadkast doorzoeken...';

  @override
  String get settingsRecipesShopping => 'Recepten & Boodschappen';

  @override
  String get settingsAdvanced => 'Geavanceerde instellingen';

  @override
  String get settingsAdvancedSubtitle => 'Labels, gangen, categorieën & meer';

  @override
  String get settingsRestoreDefaults => 'Standaardrecepten herstellen';

  @override
  String get settingsRestoreDefaultsSubtitle => 'De 10 startrecepten opnieuw toevoegen';

  @override
  String get settingsRestoreDefaultsConfirm => '10 startrecepten aan je kookboek toevoegen? Bestaande recepten blijven ongewijzigd.';

  @override
  String get settingsDeleteData => 'Gegevens verwijderen';

  @override
  String get settingsDeleteDataSubtitle => 'App- of cloudgegevens wissen';

  @override
  String get settingsUpgradeSubtitle => 'Cloud-sync, foto\'s & meer';

  @override
  String get settingsTextSizeSubtitle => 'Tekstgrootte in de hele app aanpassen';

  @override
  String get settingsGoogleOrApple => 'Google of Apple';

  @override
  String get alwaysVisible => 'Altijd zichtbaar';

  @override
  String get chartNumbers => 'Getallen';

  @override
  String get chartDonut => 'Donut';

  @override
  String get chartBars => 'Staafdiagram';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Aangepaste schaal';

  @override
  String get nutritionScaleLabel => 'Schaalmultiplicator';

  @override
  String get nutritionScaleHint => 'bijv. 0,5, 1,5, 3,0';

  @override
  String get nutritionSet => 'Instellen';

  @override
  String get nutritionApplyRecalculate => 'Toepassen & Herberekenen';

  @override
  String get calAbbrev => 'Cal';

  @override
  String get nutritionServingSizeHint => 'bijv. 1 kopje, 100g';

  @override
  String get shoppingExportList => 'Lijst exporteren';

  @override
  String get shoppingExportListSubtitle => 'Delen als tekstbestand of back-up';

  @override
  String get shoppingImportList => 'Lijst importeren';

  @override
  String get shoppingImportListSubtitle => 'Items toevoegen vanuit bestand, foto of tekst';

  @override
  String get shoppingScanBarcodeSubtitle => 'Een product opzoeken om toe te voegen';

  @override
  String get exportBackupFile => 'Back-upbestand';

  @override
  String get exportBackupFileSubtitle => 'Voor overdracht naar een ander apparaat of app';

  @override
  String get exportFormattedList => 'Opgemaakte lijst';

  @override
  String get exportFormattedListSubtitle => 'Met selectievakjes, ideaal voor notitie-apps';

  @override
  String get exportPlainText => 'Platte tekst';

  @override
  String get exportPlainTextSubtitle => 'Eenvoudige lijst, overal te plakken';

  @override
  String get importFromBackupFile => 'Van back-upbestand';

  @override
  String get importFromBackupSubtitle => 'Een Recipe Spellbook-back-up importeren';

  @override
  String get importFromTextShoppingSubtitle => 'Plak of typ een lijst met items';

  @override
  String get importFromPhotoOcrSubtitle => 'OCR-scan van een handgeschreven of gedrukte lijst';

  @override
  String get importFromPhotoGallerySubtitle => 'Maak een foto of kies uit galerij';

  @override
  String get shoppingSendToStore => 'Naar winkel sturen';

  @override
  String get shoppingSendToCart => 'Naar winkelwagen sturen';

  @override
  String get shoppingCopyToClipboard => 'Lijst kopiëren naar klembord';

  @override
  String get shoppingGoToCart => 'Naar winkelwagen';

  @override
  String get shoppingAddItems => 'Items toevoegen';

  @override
  String get shoppingAddItemHintLong => 'bijv. 2 kopjes bloem, kipfilet...';

  @override
  String get importReviewItems => 'Items bekijken';

  @override
  String get importNoItemsDetected => 'Geen items gedetecteerd';

  @override
  String get mealPlanDate => 'Datum';

  @override
  String get mealPlanThisWeekend => 'Dit weekend';

  @override
  String get menuKitchenBuddy => 'RPG-profiel';

  @override
  String get menuTools => 'Hulpmiddelen';

  @override
  String get menuSupport => 'Ondersteuning';

  @override
  String get menuHowCanWeHelp => 'Hoe kunnen we helpen?';

  @override
  String get menuGetInTouch => 'Neem contact op of bekijk onze gidsen.';

  @override
  String get menuVisitWebsite => 'Bezoek onze website';

  @override
  String get feedbackTitleLabel => 'Titel';

  @override
  String get feedbackDetailsLabel => 'Details';

  @override
  String get feedbackDescriptionLabel => 'Beschrijving';

  @override
  String get menuSigningIn => 'Bezig met inloggen…';

  @override
  String get menuSignInSync => 'Inloggen om te synchroniseren & back-uppen';

  @override
  String get tagsSave => 'Labels opslaan';

  @override
  String get recipeFieldCategories => 'Categorieën';

  @override
  String get selectCategories => 'Categorieën selecteren';

  @override
  String get searchOrCreateNew => 'Zoeken of nieuwe aanmaken...';

  @override
  String get noMatchesFound => 'Geen overeenkomsten gevonden';

  @override
  String get taxonomyAddCategoryNew => 'Toevoegen als nieuwe categorie';

  @override
  String get ingredientSubstitutionsTitle => 'Ingrediëntvervangers';

  @override
  String get ingredientSubstitutionsSearch => 'Zoek een ingrediënt...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Alle vervangers doorzoeken';

  @override
  String get ingredientName => 'Ingrediëntnaam';

  @override
  String get ingredientNameHint => 'bijv. kurkuma, tahini, miso';

  @override
  String get ingredientBulkHint => 'Voer één ingrediënt per regel in:\n\n2 kopjes bloem\n1 tl zout\n3 eieren';

  @override
  String get viewPlans => 'Plannen bekijken';

  @override
  String get renewsLabel => 'Verlengt op';

  @override
  String get upgradeToProUnlock => 'Upgrade naar Pro om te ontgrendelen';

  @override
  String get kitchenBuddyTitle => 'Kitchen Buddy';

  @override
  String get kitchenBuddyCloset => 'Kledingkast';

  @override
  String get kitchenBuddyShop => 'Winkel';

  @override
  String get kitchenBuddyAchievements => 'Prestaties';

  @override
  String kitchenBuddyStreakDays(int count) {
    return 'Dagenreeks: $count';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'Nog geen items! Ga naar de Winkel om te beginnen.';

  @override
  String get kitchenBuddyShopOwnEverything => 'Je hebt alles al!';

  @override
  String get kitchenBuddyShopCheckBack => 'Kom terug als er nieuwe items zijn.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return '$itemName kopen?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'Dit kost 🪙 $price Spice Coins.';
  }

  @override
  String get kitchenBuddyBuy => 'Kopen';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return '$itemName gekocht!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'Niet genoeg munten';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Vereist: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Geef je buddy een naam';

  @override
  String get kitchenBuddyIntroTitle => 'Maak kennis met je Kitchen Buddy!';

  @override
  String get kitchenBuddyIntroDescription => 'Deze kleine kok wordt je maatje in de keuken.\nKook recepten en verdien munten om hem aan te kleden!';

  @override
  String get kitchenBuddyNameLabel => 'Naam van je buddy';

  @override
  String get kitchenBuddyNameHint => 'Voer een naam in...';

  @override
  String get kitchenBuddyCreate => 'Buddy maken';

  @override
  String get settingsNoMatchingSettings => 'Geen overeenkomende instellingen';

  @override
  String get settingsSearchHint => 'Instellingen zoeken...';

  @override
  String get textSizeSmall => 'Klein';

  @override
  String get textSizeDefault => 'Standaard';

  @override
  String get textSizeMedium => 'Gemiddeld';

  @override
  String get textSizeLarge => 'Groot';

  @override
  String get textSizeExtraLarge => 'Extra groot';

  @override
  String get resetDataClearedDesc => 'Alle gegevens zijn succesvol gewist.\n\nWil je de 10 standaard startersrecepten importeren?';

  @override
  String get yesImport => 'Ja, importeren';

  @override
  String get importingDefaultRecipes => 'Standaardrecepten importeren...';

  @override
  String get checking => 'Controleren...';

  @override
  String get connectedTapToManage => 'Verbonden • Tik om te beheren';

  @override
  String get notConnected => 'Niet verbonden';

  @override
  String get tapToSignIn => 'Tik om in te loggen';

  @override
  String get noneSelected => 'Geen selectie';

  @override
  String get partialBackup => 'Gedeeltelijke back-up';

  @override
  String get settingsShopping => 'Boodschappen & Planning';

  @override
  String get settingsManage => 'Beheren';

  @override
  String get manageTags => 'Labels beheren';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'labels',
      one: 'label',
    );
    return '$count $_temp0 toegepast';
  }

  @override
  String tagsEditTitle(String name) {
    return '\"$name\" bewerken';
  }

  @override
  String get tagsEditComingSoon => 'Labels bewerken binnenkort beschikbaar!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'Mijn publicaties';

  @override
  String get communitySearchCookbooks => 'Kookboeken zoeken...';

  @override
  String get communitySortRecent => 'Recent';

  @override
  String get communitySortPopular => 'Populair';

  @override
  String get communitySortMostDownloaded => 'Meest gedownload';

  @override
  String communityNoResultsFor(String query) {
    return 'Geen resultaten voor \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'Nog geen kookboeken';

  @override
  String get communityClearSearch => 'Zoekopdracht wissen';

  @override
  String get communityPublish => 'Publiceren';

  @override
  String communityByPublisher(String name) {
    return 'door $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count recepten';
  }

  @override
  String get communityPublishCookbook => 'Kookboek publiceren';

  @override
  String get communitySignInToPublish => 'Inloggen om te publiceren';

  @override
  String get communitySignInToPublishMessage => 'Je hebt een account nodig om kookboeken te delen met de community.';

  @override
  String get communityGoToSettings => 'Naar instellingen';

  @override
  String get communityNoCookbooksToPublish => 'Geen kookboeken om te publiceren';

  @override
  String get communityPublishInfo => 'Kookboeken moeten minimaal 5 recepten bevatten om te publiceren. Je recepten worden gedeeld als momentopname, wijzigingen worden niet gesynchroniseerd.';

  @override
  String get communitySelectCookbook => 'Selecteer een kookboek om te publiceren';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Minimaal 5 recepten nodig (heeft $count)';
  }

  @override
  String get communityPublishConfirmTitle => 'Publiceren naar Community?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return '\"$name\" ($count recepten) wordt openbaar gedeeld. Iedereen kan het bekijken en downloaden.\n\nJe kunt het op elk moment ongedaan maken.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '\"$name\" gepubliceerd naar de community!';
  }

  @override
  String get communityPublishFailed => 'Publiceren mislukt';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count recepten (5+ nodig)';
  }

  @override
  String get communityNoPublicationsYet => 'Nog geen publicaties';

  @override
  String get communityNoPublicationsMessage => 'Publiceer een kookboek om het te delen met de community.';

  @override
  String get communityUnpublish => 'Publicatie ongedaan maken';

  @override
  String get communityUnpublishConfirmTitle => 'Publicatie ongedaan maken?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return '\"$title\" verwijderen uit de community? Mensen die het al gedownload hebben behouden hun kopie.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" publicatie ongedaan gemaakt';
  }

  @override
  String get communityUnpublishFailed => 'Publicatie ongedaan maken mislukt';

  @override
  String get communityRemovedByModeration => 'Verwijderd door moderatie';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount recepten, $downloadCount downloads, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Publicatie niet gevonden';

  @override
  String get communityReport => 'Rapporteren';

  @override
  String get communityReportTitle => 'Dit kookboek rapporteren';

  @override
  String get communityReportSpam => 'Spam of lage kwaliteit';

  @override
  String get communityReportInappropriate => 'Ongepaste inhoud';

  @override
  String get communityReportStolen => 'Gestolen / gekopieerde recepten';

  @override
  String get communityReportOther => 'Anders';

  @override
  String get communityReportSuccess => 'Melding ingediend. Bedankt!';

  @override
  String get communitySignInToReport => 'Inloggen om inhoud te rapporteren';

  @override
  String get communityDownloadFailed => 'Downloaden mislukt';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '\"$title\" gedownload, $count $_temp0 toegevoegd!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Downloaden mislukt: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count downloads';
  }

  @override
  String get communityDownloading => 'Downloaden...';

  @override
  String get communityDownloadToMyCookbooks => 'Downloaden naar Mijn kookboeken';

  @override
  String communityPrepTime(int minutes) {
    return '$minutes min voorb.';
  }

  @override
  String communityCookTime(int minutes) {
    return '${minutes}m koken';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porties',
      one: 'portie',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingrediënten',
      one: 'ingrediënt',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Recepten worden naar de prullenbak verplaatst. Je kunt ze later herstellen.';

  @override
  String get hintTitleExample => 'bijv. Oma\'s appeltaart';

  @override
  String get hintDescription => 'Een korte beschrijving van het recept';

  @override
  String get hintServingsExample => 'bijv. 4';

  @override
  String get prepMin => 'Voorb. (min)';

  @override
  String get cookMin => 'Koken (min)';

  @override
  String get hintNotes => 'Tips, variaties, bewaarinstructies...';

  @override
  String get pinchToZoomCropped => 'Knijp om te zoomen. Bijgesneden gebied wordt opgeslagen';

  @override
  String get pinchToZoomOrUseAsIs => 'Knijp om te zoomen en bij te snijden. Of gebruik zoals het is';

  @override
  String get savingLabel => 'Opslaan...';

  @override
  String get emptyHeader => '(lege koptekst)';

  @override
  String get emptyIngredient => '(leeg ingrediënt)';

  @override
  String get recipeUpdated => 'Recept bijgewerkt!';

  @override
  String get nutritionLessInfo => 'Minder info';

  @override
  String get nutritionMoreInfo => 'Meer info';

  @override
  String scaleOriginal(String servings) {
    return 'Origineel: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Ingrediënthoeveelheden aanpassen';

  @override
  String get scaleOriginalLabel => '1x (Origineel)';

  @override
  String get stepWillBeRemoved => 'Deze stap wordt permanent verwijderd.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deze $count stappen worden',
      one: 'Deze stap wordt',
    );
    return '$_temp0 permanent verwijderd.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'Nog geen instructies';

  @override
  String get instructionsAddStepsGuide => 'Voeg stappen toe om door het recept te leiden';

  @override
  String get pinchToZoomPreview => 'Knijp om te zoomen. Zo ziet je foto eruit';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrediënten',
      one: '1 ingrediënt',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Voer één ingrediënt per regel in:\n\n2 kopjes bloem\n1 tl zout\n3 eieren';

  @override
  String get ingredientTip => 'Tip: Voer één ingrediënt per regel in. Druk na elk ingrediënt op Enter.';

  @override
  String get cookbookEditSubtitle => 'Hernoemen, omslagfoto';

  @override
  String get shareCookbookSubtitle => 'Link, familie of community';

  @override
  String shareNamedCookbook(String name) {
    return '\"$name\" delen';
  }

  @override
  String shareNamedList(String name) {
    return '\"$name\" delen';
  }

  @override
  String get shareAsTextDescription => 'Lijstitems als tekst versturen';

  @override
  String get oneTimeLink => 'Eenmalige link';

  @override
  String get oneTimeLinkDescription => 'Gratis • 24 uur geldig • Iedereen kan downloaden';

  @override
  String get familyShare => 'Gezinsdeling';

  @override
  String get familyShareDescription => 'Realtime synchronisatie met gezinsleden';

  @override
  String get postToCommunity => 'Publiceren naar Community';

  @override
  String get postToCommunityDescription => 'Publiceer zodat iedereen het kan ontdekken en downloaden';

  @override
  String get signInToShare => 'Inloggen om deellinks te maken';

  @override
  String get generatingLink => 'Link wordt gegenereerd...';

  @override
  String get failedToCreateLink => 'Link aanmaken mislukt';

  @override
  String get linkCreated => 'Link aangemaakt!';

  @override
  String get expiresIn24Hours => 'Verloopt over 24 uur';

  @override
  String get linkCopied => 'Link gekopieerd!';

  @override
  String unlockFeature(String feature) {
    return '$feature ontgrendelen';
  }

  @override
  String get notNow => 'Niet nu';

  @override
  String get upgradeButton => 'Upgraden';

  @override
  String publishMinRecipes(int count) {
    return 'Minimaal 10 recepten nodig (heeft $count)';
  }

  @override
  String get publishConfirmTitle => 'Publiceren naar Community?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count recepten) wordt openbaar zichtbaar. Iedereen kan het bekijken en downloaden.\n\nJe kunt het altijd verwijderen via Community → Mijn publicaties.';
  }

  @override
  String get publishButton => 'Publiceren';

  @override
  String get selectCourse => 'Gang selecteren';

  @override
  String get selectCategory => 'Categorie selecteren';

  @override
  String get taxonomyNone => 'Geen';

  @override
  String createTaxonomy(String name) {
    return '\"$name\" aanmaken';
  }

  @override
  String get addAsNewCourse => 'Toevoegen als nieuwe gang';

  @override
  String get addAsNewCategory => 'Toevoegen als nieuwe categorie';

  @override
  String doneWithCount(int count) {
    return 'Klaar ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'Nog geen snelle-toegangsrecepten';

  @override
  String get quickAccessEmptyMealPlan => 'Geen maaltijden gepland';

  @override
  String get quickAccessEmptyPinned => 'Geen vastgezette recepten';

  @override
  String get quickAccessEmptyRecent => 'Geen recente recepten';

  @override
  String get importingRecipe => 'Recept importeren…';

  @override
  String errorWithMessage(String message) {
    return 'Fout: $message';
  }

  @override
  String get minutesPrepSuffix => ' min voorb.';

  @override
  String get minutesCookSuffix => 'm koken';

  @override
  String couldNotOpenUrl(String url) {
    return 'Kan $url niet openen';
  }

  @override
  String get familyCodeCopied => 'Uitnodigingscode gekopieerd!';

  @override
  String get familyCopyLink => 'Link kopiëren';

  @override
  String get familyCreate => 'Gezin aanmaken';

  @override
  String get familyCreateFailed => 'Gezin aanmaken mislukt';

  @override
  String get familyCreateTitle => 'Gezin aanmaken';

  @override
  String get familyCreated => 'Gezin aangemaakt!';

  @override
  String get familyDelete => 'Gezin verwijderen';

  @override
  String get familyDeleteConfirm => 'Weet je zeker dat je dit gezin wilt verwijderen? Alle leden worden verwijderd.';

  @override
  String get familyDeleted => 'Gezin verwijderd';

  @override
  String get familyEnterInviteCode => 'Uitnodigingscode invoeren';

  @override
  String get familyInvite => 'Leden uitnodigen';

  @override
  String get familyJoinAction => 'Deelnemen';

  @override
  String get familyJoinFailed => 'Deelnemen aan gezin mislukt';

  @override
  String get familyJoinTitle => 'Gezin bijtreden';

  @override
  String get familyJoinWithCode => 'Met code deelnemen';

  @override
  String familyJoined(String familyName) {
    return 'Aangesloten bij $familyName!';
  }

  @override
  String get familyLeave => 'Gezin verlaten';

  @override
  String get familyLeaveAction => 'Verlaten';

  @override
  String get familyLeaveConfirm => 'Weet je zeker dat je dit gezin wilt verlaten?';

  @override
  String get familyLeft => 'Gezin verlaten';

  @override
  String get familyLinkCopied => 'Uitnodigingslink gekopieerd!';

  @override
  String get familyManage => 'Je gezin beheren';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName verwijderd';
  }

  @override
  String get familyMembers => 'Leden';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'leden',
      one: 'lid',
    );
    return '$current van $max $_temp0';
  }

  @override
  String get familyNameHint => 'Gezinsnaam';

  @override
  String get familyNewCodeGenerated => 'Nieuwe uitnodigingscode gegenereerd';

  @override
  String get familyOwner => 'EIGENAAR';

  @override
  String get familyRegenerateCode => 'Code opnieuw genereren';

  @override
  String get familyRemoveMember => 'Lid verwijderen';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return '$displayName uit het gezin verwijderen?';
  }

  @override
  String get familyRename => 'Gezin hernoemen';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Doe mee met mijn gezin op Recipe Spellbook! Code: $inviteCode of gebruik deze link: $shareLink';
  }

  @override
  String get familyShareSubject => 'Doe mee met mijn Recipe Spellbook-gezin';

  @override
  String get familyShareUpgradeMessage => 'Upgrade om kookboeken in realtime te delen met gezinsleden.';

  @override
  String get familySharing => 'Gezinsdeling';

  @override
  String get familySharingDescription => 'Deel kookboeken, boodschappenlijsten en maaltijdplannen met je gezin.';

  @override
  String get familySharingSubtitle => 'Kookboeken, lijsten & maaltijdplannen delen';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Vervangers voor $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'Geen vervangers gevonden';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'Geen vervangers gevonden voor $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Probeer een ander ingrediënt';

  @override
  String get integrationsChecking => 'Controleren...';

  @override
  String get integrationsConnectedManage => 'Verbonden: tik om te beheren';

  @override
  String get integrationsNotConnected => 'Niet verbonden';

  @override
  String get integrationsTapToSignIn => 'Tik om in te loggen';

  @override
  String get nutritionCalculateFromEdit => 'Berekenen vanuit het bewerkingsscherm';

  @override
  String get nutritionCaloriesAlwaysShow => 'Calorieën altijd tonen';

  @override
  String get nutritionChartStyle => 'Grafiekstijl';

  @override
  String get nutritionResetDefaults => 'Standaardwaarden herstellen';

  @override
  String get nutritionSettingsLink => 'Voedingsinstellingen';

  @override
  String get nutritionTapToCalculate => 'Tik om voeding te berekenen';

  @override
  String get nutritionVisibleNutrients => 'Zichtbare voedingsstoffen';

  @override
  String pantryAddedStaples(int count) {
    return '$count basisproducten toegevoegd aan voorraadkast';
  }

  @override
  String get pantryClearAll => 'Alles wissen';

  @override
  String get pantryClearMessage => 'Alle items uit je voorraadkast verwijderen?';

  @override
  String get pantryCommonStaples => 'Veel voorkomende basisproducten';

  @override
  String get pantryEmpty => 'Je voorraadkast is leeg';

  @override
  String get pantryEmptySubtitle => 'Voeg items toe die je altijd in huis hebt';

  @override
  String get pantryInfoMessage => 'Items in je voorraadkast worden uitgesloten van boodschappenlijsten wanneer je receptingrediënten toevoegt.';

  @override
  String pantryItemCount(int count) {
    return '$count items';
  }

  @override
  String get mealPlanAddTitle => 'Toevoegen aan maaltijdplan';

  @override
  String get mealPlanMealLabel => 'Maaltijd';

  @override
  String get mealPlanAdding => 'Toevoegen...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday $day $month';
  }

  @override
  String get splashRecipe => 'Recept';

  @override
  String get splashSpellbook => 'Spreukenboek';

  @override
  String get splashTagline => 'Je culinaire avontuur wacht';

  @override
  String get servingSizeHint => 'bijv. 1 kopje, 100g';

  @override
  String get mainNutrients => 'Hoofdvoedingsstoffen';

  @override
  String get additionalNutrients => 'Overige voedingsstoffen';

  @override
  String get onboardingWelcomeTo => 'Welkom bij';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 zorgvuldig geselecteerde recepten van over de hele wereld om mee te beginnen.';

  @override
  String get onboardingDeleteLater => 'Je kunt ze later altijd verwijderen.';

  @override
  String get onboardingAdding => 'Toevoegen...';

  @override
  String get onboardingAddStarter => 'Startrecepten toevoegen';

  @override
  String get onboardingBlankCookbook => 'Begin met een leeg kookboek';

  @override
  String get onboardingBlankConfirmTitle => 'Leeg beginnen?';

  @override
  String get onboardingBlankConfirmBody => 'Je kunt de startrecepten later altijd toevoegen via Instellingen.';

  @override
  String get onboardingBlankConfirmYes => 'Ja, leeg beginnen';

  @override
  String get onboardingSpellbookAwaits => 'Je spreukenboek wacht';

  @override
  String get onboardingYourSpellbookAwaits => 'Je spreukenboek wacht...';

  @override
  String get onboardingSummoning => 'Oproepen...';

  @override
  String get onboardingBlankSpellbook => 'Begin met een leeg spreukenboek';

  @override
  String get onboardingSkip => 'Overslaan';

  @override
  String get communitySearchHint => 'Zoek recepten en kookboeken';

  @override
  String get badgeNewThisWeek => 'Nieuw deze week';

  @override
  String bylineByAuthor(String author) {
    return 'door $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porties',
      one: '1 portie',
    );
    return '$_temp0';
  }

  @override
  String countSaves(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString keer opgeslagen',
      one: '1 keer opgeslagen',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto’s',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration voorbereiding';
  }

  @override
  String durationCook(String duration) {
    return '$duration kooktijd';
  }

  @override
  String get filterHasPhotosOnly => 'Alleen met foto’s';

  @override
  String get filterHasPhotosOnlySub => 'Verberg recepten zonder afbeelding';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'resultaten',
      one: 'resultaat',
    );
    return 'Toon $count $_temp0';
  }

  @override
  String get filterNoMatches => 'Geen resultaten';

  @override
  String get previewSavedRecipe => 'Opgeslagen';

  @override
  String cookbookDownloadAll(int count) {
    return 'Alle $count recepten downloaden';
  }

  @override
  String get cookbookChooseRecipes => 'Recepten kiezen';

  @override
  String get cookbookInside => 'IN DIT KOOKBOEK';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => 'Live';

  @override
  String get publicationStatePending => 'In beoordeling';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Bijgewerkt $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Update publiceren';

  @override
  String get publicationChanged => 'Gewijzigd';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kookboeken gewijzigd sinds ze zijn gepubliceerd',
      one: '1 kookboek gewijzigd sinds het is gepubliceerd',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Alle gewijzigde bijwerken';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kookboeken bijwerken?',
      one: '1 kookboek bijwerken?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Je gepubliceerde kookboeken worden bijgewerkt';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Zoeken naar wijzigingen ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Kookboek $current van $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Stoppen';

  @override
  String get publicationsUpdateAllStopping => 'Bezig met stoppen...';

  @override
  String get publicationsUpdateAllDone => 'Bijwerken klaar';

  @override
  String get publicationsUpdateAllStopped => 'Bijwerken gestopt';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bijgewerkt',
      one: '1 bijgewerkt',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count waren al bijgewerkt',
      one: '1 was al bijgewerkt',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zijn niet gekoppeld aan een kookboek op dit apparaat. Werk ze een voor een bij met Update publiceren.',
      one: '1 is niet gekoppeld aan een kookboek op dit apparaat. Werk het apart bij met Update publiceren.',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count konden niet worden bijgewerkt:',
      one: '1 kon niet worden bijgewerkt:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count zijn niet bijgewerkt. Gebruik Alle gewijzigde bijwerken opnieuw om af te ronden.',
      one: 'Nog 1 is niet bijgewerkt. Gebruik Alle gewijzigde bijwerken opnieuw om af te ronden.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'Community beperkt op dit moment uploads. Probeer de rest later opnieuw.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'De recepten zijn bijgewerkt, maar de nieuwe naam is niet opgeslagen.';

  @override
  String get publicationsUpdateAllNothing => 'Er hoefde niets te worden bijgewerkt.';

  @override
  String get publicationNotRated => 'Niet beoordeeld';

  @override
  String get publicationStatRecipes => 'recepten';

  @override
  String get publicationStatSaves => 'opgeslagen';

  @override
  String get publicationStatRating => 'beoordeling';

  @override
  String unpublishConfirmTitle(String name) {
    return '$name intrekken?';
  }

  @override
  String get unpublishCancel => 'Gepubliceerd laten';

  @override
  String get communityKindRecipe => 'Recept';

  @override
  String get communityKindCookbook => 'Kookboek';

  @override
  String get preparationTitle => 'Bereiding';

  @override
  String get settingsBrowseCommunity => 'Community verkennen';

  @override
  String get settingsBrowseCommunitySubtitle => 'Openbare kookboeken ontdekken';

  @override
  String get settingsCommunity => 'Community';

  @override
  String get settingsFamily => 'Gezin';

  @override
  String get settingsIntegrations => 'Integraties';

  @override
  String get settingsMyPublications => 'Mijn publicaties';

  @override
  String get settingsMyPublicationsSubtitle => 'Gepubliceerde kookboeken beheren';

  @override
  String get settingsShoppingPlanning => 'Boodschappen & Planning';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 toevoegen';
  }

  @override
  String get shoppingAddIngredient => 'Ingrediënt toevoegen';

  @override
  String shoppingAddedItemName(String name) {
    return '\"$name\" toegevoegd';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added toegevoegd, $failed niet gevonden';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Toevoegen aan $provider…';
  }

  @override
  String get shoppingCamera => 'camera';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Aangevinkte items ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'Kan geen toegang krijgen tot $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count toegevoegd';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Lijst aanmaken op $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$current van $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return 'Weet je zeker dat je \"$name\" wilt verwijderen?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Fout bij lezen afbeelding: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Exporteren mislukt: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return '\"$name\" exporteren';
  }

  @override
  String get shoppingFamilyShare => 'Gezinsdeling';

  @override
  String get shoppingFamilyShareSubtitle => 'Lijst delen met gezin of eenmalige link';

  @override
  String get shoppingFromPhoto => 'Van foto';

  @override
  String get shoppingFromText => 'Van tekst';

  @override
  String get shoppingGallery => 'galerij';

  @override
  String get shoppingImportItems => 'Items importeren';

  @override
  String get shoppingImportShoppingList => 'Boodschappenlijst importeren';

  @override
  String get shoppingImportTextHint => '2 kopjes bloem\nkipfilet\n500g gehakt\nmelk\n...';

  @override
  String get shoppingImportedList => 'Geïmporteerde lijst';

  @override
  String get shoppingIngredientHint => 'bijv. kipfilet, olijfolie';

  @override
  String get shoppingIngredientName => 'Ingrediëntnaam';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingrediënten',
      one: 'ingrediënt',
    );
    return '$count $_temp0 beschikbaar';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 toegevoegd';
  }

  @override
  String get shoppingItemsAddedSuccess => 'Items toegevoegd!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 gekopieerd naar klembord';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 in je $provider-winkelwagen';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 op je Instacart-lijst';
  }

  @override
  String get shoppingJustAdded => 'Zojuist toegevoegd';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'Lijst gekopieerd! $name openen...';
  }

  @override
  String get shoppingListReady => 'Boodschappenlijst klaar!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'Niet gevonden: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'Eén item per regel';

  @override
  String get shoppingPartiallyAdded => 'Gedeeltelijk toegevoegd';

  @override
  String get shoppingProviderConnected => 'Verbonden';

  @override
  String get shoppingRemoveFromList => 'Verwijderen van lijst';

  @override
  String get shoppingStartTyping => 'Begin te typen voor suggesties';

  @override
  String get shoppingTapToAddToCart => 'Tik om items direct aan je winkelwagen toe te voegen';

  @override
  String get shoppingTapToCreateShoppableList => 'Tik om een boodschappenlijst te maken';

  @override
  String get swipeToSwitch => 'Veeg om van sectie te wisselen';

  @override
  String get syncFailed => 'Synchronisatie mislukt';

  @override
  String get syncPhotosStuck => 'Foto\'s worden niet geüpload';

  @override
  String get syncPhotosStuckDetail => 'Je recepten zijn gesynchroniseerd, maar sommige foto\'s kunnen nu niet worden geüpload. Ze worden automatisch opnieuw geprobeerd.';

  @override
  String get syncHealthSharedPush => 'Je wijzigingen in gedeelde kookboeken zijn nog niet verstuurd. De volgende synchronisatie verstuurt ze.';

  @override
  String get syncHealthSharedPull => 'Gedeelde kookboeken en lijsten konden niet worden bijgewerkt. De volgende synchronisatie probeert het opnieuw.';

  @override
  String get syncHealthPantry => 'De voorraadkast is niet gesynchroniseerd. De volgende synchronisatie probeert het opnieuw.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Gesynchroniseerd: $pushed verzonden, $pulled ontvangen';
  }

  @override
  String get textSizePreview => 'Voorbeeld';

  @override
  String get transferDeviceDesktop => 'desktop';

  @override
  String get transferDeviceMobileApp => 'mobiele app';

  @override
  String get transferDeviceThisDevice => 'dit apparaat';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Verplaats al je recepten, kookboeken en maaltijdplannen van $currentDevice naar je $targetDevice. Dit is een eenmalige kopie, geen synchronisatie.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items succesvol geïmporteerd.',
      one: '1 item succesvol geïmporteerd.',
      zero: 'Er is niets nieuws geïmporteerd.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'OF';

  @override
  String transferReceiveOn(String device) {
    return 'Ontvangen op $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Verzenden vanaf $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Genereer een code die je $device kan ontvangen';
  }

  @override
  String get importGuidesTitle => 'Importgidsen';

  @override
  String get importGuidesOpenInBrowser => 'Gidsen openen in browser';

  @override
  String get importGuideHeroTitle => 'Breng je recepten van overal';

  @override
  String get importGuideHeroSubtitle => 'Tik op een gids hieronder voor stap-voor-stap instructies met schermafbeeldingen.';

  @override
  String get importGuideQuickTipLabel => 'Snelle tip';

  @override
  String get importGuideQuickTipText => 'De snelste manier? Kopieer een receptlink en deel die met Recipe Spellbook. Het werkt vanuit bijna elke app.';

  @override
  String get importGuideWebButton => 'Web';

  @override
  String get importGuideFollowInBrowser => 'Volg in browser';

  @override
  String get importGuideTagPopular => 'Populair';

  @override
  String get importGuideTagEasiest => 'Makkelijkst';

  @override
  String get importGuideDifficultyEasy => 'Makkelijk';

  @override
  String get importGuideDifficultyMedium => 'Gemiddeld';

  @override
  String get importGuideTime15Sec => '15 sec';

  @override
  String get importGuideTime30Sec => '30 sec';

  @override
  String get importGuideTime1Min => '1 min';

  @override
  String get importGuideTime2To5Min => '2-5 min';

  @override
  String importGuideStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stappen',
      one: 'stap',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Sociale media';

  @override
  String get importGuideCategoryWebsites => 'Websites';

  @override
  String get importGuideCategoryPhotos => 'Foto\'s & Bestanden';

  @override
  String get importGuideCategoryOtherApps => 'Andere recepten-apps';

  @override
  String get importGuideCategoryAi => 'AI-import';

  @override
  String get importGuideTagNew => 'Nieuw';

  @override
  String get importGuideScreenshotNeeded => 'Schermafbeelding nodig';

  @override
  String get importGuideGifNeeded => 'GIF nodig';

  @override
  String get importGuideVideoNeeded => 'Video nodig';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Importeren vanuit Reels, berichten en stories';

  @override
  String get importGuideInstagramStep1Title => 'Zoek een receptbericht of Reel';

  @override
  String get importGuideInstagramStep1Desc => 'Open Instagram en zoek een recept dat je wilt opslaan. Dit werkt met feedberichten, Reels en carrousels.';

  @override
  String get importGuideInstagramStep2Title => 'Tik op de deelknop';

  @override
  String get importGuideInstagramStep2Desc => 'Tik op het papiervliegtuigpictogram (delen) onder het bericht.';

  @override
  String get importGuideInstagramStep3Title => 'Delen naar Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Scrol door de app-rij en tik op Recipe Spellbook. Als je het niet ziet, tik op \"Meer\" en zoek het in de lijst.';

  @override
  String get importGuideInstagramStep3Tip => 'Je kunt ook de link kopiëren, in de app op + tikken en hem plakken.';

  @override
  String get importGuideInstagramStep4Title => 'Recipe Spellbook zoeken';

  @override
  String get importGuideInstagramStep4Desc => 'Tik op Meer om al je apps te zien en tik dan op Recipe Spellbook.';

  @override
  String get importGuideInstagramStep5Title => 'Voorbeeld & importeren';

  @override
  String get importGuideInstagramStep5Desc => 'Bekijk de receptgegevens en tik op Importeren om het in je kookboek op te slaan.';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Recepten opslaan van kookvideo\'s';

  @override
  String get importGuideTiktokStep1Title => 'Zoek een recept-TikTok';

  @override
  String get importGuideTiktokStep1Desc => 'Open TikTok en zoek een kookvideo die je wilt opslaan.';

  @override
  String get importGuideTiktokStep2Title => 'Tik op de deelpijl';

  @override
  String get importGuideTiktokStep2Desc => 'Tik op het pijlpictogram rechts van de video.';

  @override
  String get importGuideTiktokStep3Title => 'Kies \"Link kopiëren\" of deel direct';

  @override
  String get importGuideTiktokStep3Desc => 'Tik op \"Link kopiëren\" en plak in Recipe Spellbook, of zoek Recipe Spellbook in de deelopties.';

  @override
  String get importGuideTiktokStep3Tip => '\"Link kopiëren\" is vaak de betrouwbaarste methode voor TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Recipe Spellbook zoeken';

  @override
  String get importGuideTiktokStep4Desc => 'Tik op Meer om al je apps te zien en tik dan op Recipe Spellbook.';

  @override
  String get importGuideTiktokStep5Title => 'Voorbeeld & importeren';

  @override
  String get importGuideTiktokStep5Desc => 'Bekijk de receptgegevens en tik op Importeren om het in je kookboek op te slaan.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Importeren vanuit kookkanalen & Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Zoek een receptvideo';

  @override
  String get importGuideYoutubeStep1Desc => 'Open YouTube en zoek een kookvideo. Werkt met gewone video\'s, Shorts en livestream-replays.';

  @override
  String get importGuideYoutubeStep2Title => 'Tik op Delen';

  @override
  String get importGuideYoutubeStep2Desc => 'Tik op de deelknop onder de videotitel.';

  @override
  String get importGuideYoutubeStep3Title => 'Link kopiëren of delen naar app';

  @override
  String get importGuideYoutubeStep3Desc => 'Tik op \"Link kopiëren\" of zoek Recipe Spellbook in het deelmenu.';

  @override
  String get importGuideYoutubeStep3Tip => 'Veel YouTube-creators zetten het volledige recept in de videobeschrijving. Daardoor wordt de extractie nauwkeuriger.';

  @override
  String get importGuideYoutubeStep4Title => 'Voorbeeld & importeren';

  @override
  String get importGuideYoutubeStep4Desc => 'Bekijk het geëxtraheerde recept en tik op Importeren om het in je kookboek op te slaan.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Vastgepinde recepten opslaan in je kookboek';

  @override
  String get importGuidePinterestStep1Title => 'Open een receptpin';

  @override
  String get importGuidePinterestStep1Desc => 'Tik op een receptpin om deze te openen. De meeste pins linken naar de originele receptwebsite.';

  @override
  String get importGuidePinterestStep2Title => 'Tik op de bronlink';

  @override
  String get importGuidePinterestStep2Desc => 'Tik op de link boven- of onderaan de pin om de originele receptpagina te bezoeken.';

  @override
  String get importGuidePinterestStep2Tip => 'Als de pin geen bronlink heeft, probeer dan de deelmethode hieronder.';

  @override
  String get importGuidePinterestStep3Title => 'Delen naar Recipe Spellbook';

  @override
  String get importGuidePinterestStep3Desc => 'Tik op de deelknop en kies Recipe Spellbook in de lijst met apps.';

  @override
  String get importGuidePinterestStep4Title => 'Voorbeeld & importeren';

  @override
  String get importGuidePinterestStep4Desc => 'Bekijk de receptgegevens en tik op Importeren om het in je kookboek op te slaan.';

  @override
  String get importGuideWebsiteTitle => 'Elke receptwebsite';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, blogs & meer';

  @override
  String get importGuideWebsiteStep1Title => 'Open de receptpagina';

  @override
  String get importGuideWebsiteStep1Desc => 'Navigeer naar een recept op sites zoals AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking of een foodblog.';

  @override
  String get importGuideWebsiteStep2Title => 'URL kopiëren';

  @override
  String get importGuideWebsiteStep2Desc => 'Tik op de adresbalk en kopieer de volledige URL naar het recept.';

  @override
  String get importGuideWebsiteStep3Title => 'Tik op de deelknop';

  @override
  String get importGuideWebsiteStep3Desc => 'Tik op de deel- of Meer-knop van de browser om de deelopties te zien.';

  @override
  String get importGuideWebsiteStep4Title => 'Kies Recipe Spellbook';

  @override
  String get importGuideWebsiteStep4Desc => 'Zoek Recipe Spellbook in de lijst met apps en tik erop.';

  @override
  String get importGuideWebsiteStep5Title => 'Voorbeeld & importeren';

  @override
  String get importGuideWebsiteStep5Desc => 'Bekijk het geëxtraheerde recept en tik op Importeren om het in je kookboek op te slaan.';

  @override
  String get importGuideWebsiteStep5Tip => 'Werkt met meer dan 10.000 receptsites. Als extractie mislukt, probeer dan de \"Van tekst\"-methode.';

  @override
  String get importGuidePhotoTitle => 'Foto / Camera';

  @override
  String get importGuidePhotoSubtitle => 'Recepten scannen van boeken, tijdschriften of handgeschreven kaarten';

  @override
  String get importGuidePhotoStep1Title => 'Fotografeer het recept';

  @override
  String get importGuidePhotoStep1Desc => 'Maak een duidelijke, goed verlichte foto van een recept uit een kookboek, tijdschrift of handgeschreven receptkaart. Zorg dat alle tekst leesbaar is.';

  @override
  String get importGuidePhotoStep1Tip => 'Voor het beste resultaat: goede verlichting, stilhouden en het hele recept in beeld. Vermijd schaduwen.';

  @override
  String get importGuidePhotoStep2Title => 'Tik op + en dan \"Pagina of foto scannen\"';

  @override
  String get importGuidePhotoStep2Desc => 'Open Recipe Spellbook, tik op + en kies \"Pagina of foto scannen\".';

  @override
  String get importGuidePhotoStep3Title => 'Kies je afbeelding';

  @override
  String get importGuidePhotoStep3Desc => 'Kies de receptafbeelding uit je galerij.';

  @override
  String get importGuidePhotoStep4Title => 'Bekijken & fouten corrigeren';

  @override
  String get importGuidePhotoStep4Desc => 'Controleer het geëxtraheerde recept. OCR leest soms tekens verkeerd: \"1/2\" kan \"1l2\" worden. Corrigeer fouten en sla op.';

  @override
  String get importGuidePhotoStep4Tip => 'Handgeschreven recepten werken ook, maar gedrukte tekst geeft de beste resultaten.';

  @override
  String get importGuidePdfTitle => 'PDF-document';

  @override
  String get importGuidePdfSubtitle => 'Importeren vanuit PDF-kookboeken of downloads';

  @override
  String get importGuidePdfStep1Title => 'Een recept-PDF gereed hebben';

  @override
  String get importGuidePdfStep1Desc => 'Dit werkt met gedownloade recept-PDF\'s, e-book kookboeken, gescande documenten of PDF\'s gedeeld via e-mail.';

  @override
  String get importGuidePdfStep2Title => 'Tik op + en dan \"Bestand importeren\"';

  @override
  String get importGuidePdfStep2Desc => 'Open Recipe Spellbook, tik op + en kies \"Bestand importeren\".';

  @override
  String get importGuidePdfStep3Title => 'Kies de recepten';

  @override
  String get importGuidePdfStep3Desc => 'Alle recepten die in de PDF zijn gevonden, staan in de lijst. Haal het vinkje weg bij wat je niet wilt.';

  @override
  String get importGuidePdfStep4Title => 'Bekijken & opslaan';

  @override
  String get importGuidePdfStep4Desc => 'Het recept wordt uit de PDF geëxtraheerd. Bekijk de ingrediënten en stappen en sla op in je kookboek.';

  @override
  String get importGuideTextTitle => 'Tekst / Plakken';

  @override
  String get importGuideTextSubtitle => 'Een recept plakken van berichten, e-mail of notities';

  @override
  String get importGuideTextStep1Title => 'Recepttekst kopiëren';

  @override
  String get importGuideTextStep1Desc => 'Kopieer de recepttekst van een SMS, e-mail, notitie-app, WhatsApp of ergens anders.';

  @override
  String get importGuideTextStep2Title => 'Tik op + en dan \"Recepttekst plakken\"';

  @override
  String get importGuideTextStep2Desc => 'Open Recipe Spellbook, tik op + en kies \"Recepttekst plakken\".';

  @override
  String get importGuideTextStep3Title => 'Je recept plakken';

  @override
  String get importGuideTextStep3Desc => 'Plak de gekopieerde tekst in het tekstveld. De app verdeelt die in titel, ingrediënten en stappen.';

  @override
  String get importGuideTextStep3Tip => 'Dit werkt ook zonder opmaak. Kopjes zoals Ingrediënten en Bereiding maken het nauwkeuriger.';

  @override
  String get importGuideTextStep4Title => 'Bekijken & opslaan';

  @override
  String get importGuideTextStep4Desc => 'Controleer het verwerkte recept, pas aan en sla op.';

  @override
  String get importGuideAiTitle => 'AI (ChatGPT, Claude, enz.)';

  @override
  String get importGuideAiSubtitle => 'Genereer recepten met AI en importeer ze direct';

  @override
  String get importGuideAiStep1Title => 'Open AI-import';

  @override
  String get importGuideAiStep1Desc => 'Tik op + om een recept toe te voegen en kies \"AI (ChatGPT, Claude, enz.)\".';

  @override
  String get importGuideAiStep2Title => 'Kopieer de prompt';

  @override
  String get importGuideAiStep2Desc => 'Tik op de knop prompt kopiëren. Open vervolgens je favoriete AI, ChatGPT, Claude, Gemini of een andere, en plak de prompt.';

  @override
  String get importGuideAiStep3Title => 'Kopieer het antwoord van de AI';

  @override
  String get importGuideAiStep3Desc => 'De AI genereert een recept in JSON-formaat. Kopieer het volledige antwoord.';

  @override
  String get importGuideAiStep4Title => 'Plak in Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Ga terug naar Recipe Spellbook, tik op de plakknop en tik vervolgens op Voorbeeld om het verwerkte recept te bekijken.';

  @override
  String get importGuideAiStep5Title => 'Voorbeeld bekijken & importeren';

  @override
  String get importGuideAiStep5Desc => 'Controleer of alles er goed uitziet en tik vervolgens op Importeren om het recept in je kookboek op te slaan.';

  @override
  String get importGuideOtherAppsTitle => 'Andere recepten-apps';

  @override
  String get importGuideOtherAppsSubtitle => 'Elke app die recepten kan exporteren';

  @override
  String get importGuideOtherAppsStep1Title => 'Exporteren vanuit je huidige app';

  @override
  String get importGuideOtherAppsStep1Desc => 'De meeste recepten-apps ondersteunen exporteren naar JSON, HTML of tekst. Controleer Instellingen > Exporteren of Back-up.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON bewaart het meest. HTML, PDF, Word en platte tekst werken ook. Kan je app niet exporteren, kopieer dan de tekst van een recept en gebruik \"Recepttekst plakken\".';

  @override
  String get importGuideOtherAppsStep2Title => 'Bestand op je apparaat krijgen';

  @override
  String get importGuideOtherAppsStep2Desc => 'Sla het geëxporteerde bestand op of zet het over naar je telefoon via e-mail, cloudopslag of een andere methode.';

  @override
  String get importGuideOtherAppsStep3Title => 'Het bestand importeren';

  @override
  String get importGuideOtherAppsStep3Desc => 'Tik in Recipe Spellbook op +, kies \"Bestand importeren\" en dan het geëxporteerde bestand.';

  @override
  String get importGuideOtherAppsStep4Title => 'Je recepten controleren';

  @override
  String get importGuideOtherAppsStep4Desc => 'De recepten komen in het kookboek dat open is. Je kunt ze later naar andere kookboeken verplaatsen.';

  @override
  String get importGuideDeviceTransferTitle => 'Apparaatoverdracht';

  @override
  String get importGuideDeviceTransferSubtitle => 'Kopieer je recepten met een code naar een nieuw apparaat';

  @override
  String get importGuideDeviceTransferStep1Title => 'Open Overdracht op het OUDE apparaat';

  @override
  String get importGuideDeviceTransferStep1Desc => 'Log op het oude apparaat in, open Instellingen, Gegevens overzetten, en kies \"Mijn recepten staan op dit apparaat\".';

  @override
  String get importGuideDeviceTransferStep2Title => 'Overdrachtscode ophalen';

  @override
  String get importGuideDeviceTransferStep2Desc => 'Er verschijnt een code van 6 tekens. Die werkt 15 minuten.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Code invoeren op NIEUW apparaat';

  @override
  String get importGuideDeviceTransferStep3Desc => 'Open op het nieuwe apparaat Instellingen, Gegevens overzetten, kies \"Dit is het nieuwe apparaat\" en voer de code in. Daar is geen account nodig.';

  @override
  String get importGuideDeviceTransferStep4Title => 'Recepten overgezet!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'Al je recepten, kookboeken, boodschappenlijsten en maaltijdplannen worden overgezet naar het nieuwe apparaat.';

  @override
  String get importGuideDeviceTransferStep4Tip => 'Een betaald account? Log gewoon in op het nieuwe apparaat en alles wordt automatisch gesynchroniseerd.';

  @override
  String get faqTitle => 'FAQ\'s';

  @override
  String get faqHeroTitle => 'Veelgestelde vragen';

  @override
  String get faqHeroSubtitle => 'Vind antwoorden en stapsgewijze handleidingen voor veelgebruikte functies.';

  @override
  String get faqHowToGuides => 'Handleidingen';

  @override
  String get faqCommonQuestions => 'Veelgestelde vragen';

  @override
  String get faqSeeHowTo => 'Bekijk de handleiding';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'stappen',
      one: 'stap',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'Hoe voeg je koppen toe';

  @override
  String get faqAddHeadersSubtitle => 'Organiseer je receptingrediënten en -stappen in secties';

  @override
  String get faqAddHeadersStep1Title => 'Open de recepteditor';

  @override
  String get faqAddHeadersStep1Desc => 'Open een recept en tik op het bewerkicoon.';

  @override
  String get faqAddHeadersStep2Title => 'Voeg een kop toe';

  @override
  String get faqAddHeadersStep2Desc => 'Tik op de knop \'Kop toevoegen\' om een sectiekop in te voegen.';

  @override
  String get faqAddHeadersStep3Title => 'Open het kopmenu';

  @override
  String get faqAddHeadersStep3Desc => 'Tik op de drie puntjes (⋮) naast de kop voor meer opties.';

  @override
  String get faqAddHeadersStep4Title => 'Herorden je koppen';

  @override
  String get faqAddHeadersStep4Desc => 'Tik op Sorteervolgorde om te herschikken. Sleep het ≡-handvat om koppen omhoog of omlaag te verplaatsen.';

  @override
  String get faqAddHeadersStep4Tip => 'Je kunt koppen slepen door het ≡ (twee lijnen) handvat aan de linkerkant ingedrukt te houden.';

  @override
  String get faqAddHeadersStep5Title => 'Sla je wijzigingen op';

  @override
  String get faqAddHeadersStep5Desc => 'Tik op de opslaanknop om je nieuwe koppen te bewaren.';

  @override
  String get faqAddHeadersStep6Title => 'Klaar!';

  @override
  String get faqAddHeadersStep6Desc => 'Je recept heeft nu georganiseerde secties met koppen.';

  @override
  String get faqAddSublinkedTitle => 'Hoe voeg je gekoppelde recepten toe';

  @override
  String get faqAddSublinkedSubtitle => 'Koppel gerelateerde recepten aan elkaar voor snelle toegang';

  @override
  String get faqAddSublinkedStep1Title => 'Open de recepteditor';

  @override
  String get faqAddSublinkedStep1Desc => 'Open een recept en tik op het bewerkicoon.';

  @override
  String get faqAddSublinkedStep2Title => 'Open het menu';

  @override
  String get faqAddSublinkedStep2Desc => 'Tik op de drie puntjes (⋮) in het bewerkscherm.';

  @override
  String get faqAddSublinkedStep3Title => 'Tik op Recept koppelen';

  @override
  String get faqAddSublinkedStep3Desc => 'Selecteer \'Recept koppelen\' in het menu.';

  @override
  String get faqAddSublinkedStep4Title => 'Kies een recept om te koppelen';

  @override
  String get faqAddSublinkedStep4Desc => 'Tik op het koppelingspictogram naast het recept dat je wilt verbinden (bijv. Pizzadeeg).';

  @override
  String get faqAddSublinkedStep5Title => 'Sla je wijzigingen op';

  @override
  String get faqAddSublinkedStep5Desc => 'Tik op het opslaanpictogram om het gekoppelde recept te bewaren.';

  @override
  String get faqAddSublinkedStep6Title => 'Klaar!';

  @override
  String get faqAddSublinkedStep6Desc => 'Het gekoppelde recept verschijnt nu in je recept, klaar om op te tikken en te bekijken.';

  @override
  String get faqWhatAreHeadersTitle => 'Wat zijn koppen?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Organiseer recepten in secties';

  @override
  String get faqWhatAreHeadersAnswer => 'Met koppen kun je je receptingrediënten en -stappen in secties verdelen. Zo kun je bijvoorbeeld aparte secties hebben voor \'Saus\', \'Deeg\' en \'Beleg\' in een pizzarecept. Ze maken lange recepten veel gemakkelijker te volgen.';

  @override
  String get faqWhatAreSublinkedTitle => 'Wat zijn gekoppelde recepten?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Verbind gerelateerde recepten met elkaar';

  @override
  String get faqWhatAreSublinkedAnswer => 'Gekoppelde recepten laten je gerelateerde recepten aan elkaar verbinden. Zo kan een Margherita Pizza-recept bijvoorbeeld linken naar je Pizzadeeg-recept. Bij het bekijken van het hoofdrecept kun je op het gekoppelde recept tikken om er direct naartoe te gaan, zonder te zoeken.';

  @override
  String get faqMacroCalcTitle => 'Hoe gebruik je de Macro Calculator';

  @override
  String get faqMacroCalcSubtitle => 'Bereken automatisch calorieën en macro\'s voor elk recept';

  @override
  String get faqMacroCalcStep1Title => 'Open een recept';

  @override
  String get faqMacroCalcStep1Desc => 'Open een recept en scroll naar het gedeelte Voedingswaarden.';

  @override
  String get faqMacroCalcStep2Title => 'Tik om te berekenen';

  @override
  String get faqMacroCalcStep2Desc => 'Tik op het lege voedingswaardengedeelte om de calculator te openen. Er staat \'Tik om te berekenen\'.';

  @override
  String get faqMacroCalcStep3Title => 'Automatische analyse';

  @override
  String get faqMacroCalcStep3Desc => 'De calculator koppelt je ingrediënten automatisch aan de USDA-voedingsdatabase en berekent calorieën, eiwitten, koolhydraten, vetten en meer.';

  @override
  String get faqMacroCalcStep4Title => 'Handmatig invoeren';

  @override
  String get faqMacroCalcStep4Desc => 'Tik op \'Handmatig invoeren\' om de voedingswaarden zelf te bewerken.';

  @override
  String get faqMacroCalcStep5Title => 'Ingrediëntmatches bekijken';

  @override
  String get faqMacroCalcStep5Desc => 'Scroll naar beneden om te zien hoe elk ingrediënt is gekoppeld aan een USDA-voedingsmiddel. Gekoppelde recepten gebruiken hun eigen voedingsgegevens.';

  @override
  String get faqMacroCalcStep5Tip => 'Wat zijn gekoppelde recepten? Bekijk het onderdeel \'Wat zijn gekoppelde recepten?\' in de FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'USDA-database doorzoeken';

  @override
  String get faqMacroCalcStep6Desc => 'Tik op een ingrediënt om in de USDA-database naar een betere match te zoeken.';

  @override
  String get faqMacroCalcStep7Title => 'Voeding gekoppelde recepten';

  @override
  String get faqMacroCalcStep7Desc => 'Ingrediënten die aan een ander recept zijn gekoppeld, tonen de voedingsgegevens van dat recept. Je kunt de schaal aanpassen.';

  @override
  String get faqMacroCalcStep8Title => 'Sla je resultaten op';

  @override
  String get faqMacroCalcStep8Desc => 'Tik op Opslaan om de voedingsgegevens op te slaan. De macro\'s verschijnen bij je recept met grafieken en details per portie.';

  @override
  String get faqMacroCalcStep9Title => 'Weergave aanpassen';

  @override
  String get faqMacroCalcStep9Desc => 'Via Instellingen > Voedingsweergave kun je kiezen welke voedingsstoffen je wilt tonen en hoe de grafieken eruitzien.';

  @override
  String get faqWhatIsMacroCalcTitle => 'Wat is de Macro Calculator?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Automatische voedingsschatting voor recepten';

  @override
  String get faqWhatIsMacroCalcAnswer => 'De Macro Calculator schat automatisch de voedingswaarde van je recepten door elk ingrediënt te koppelen aan de USDA-voedingsdatabase. Het berekent calorieën, eiwitten, koolhydraten, vetten, vezels, suiker, natrium en meer, alles per portie. Je vindt het in het gedeelte Voedingswaarden van elk recept.';

  @override
  String get faqImportFailedTitle => 'Waarom is mijn import mislukt?';

  @override
  String get faqImportFailedSubtitle => 'Veelvoorkomende oorzaken en oplossingen';

  @override
  String get faqImportFailedAnswer => 'Imports kunnen om verschillende redenen mislukken:\n\n• De website blokkeert mogelijk geautomatiseerde toegang. Kopieer de recepttekst en gebruik in plaats daarvan Tekstimport.\n• De link is mogelijk verlopen of privé. Zorg ervoor dat het een openbare link is.\n• Sommige sites gebruiken formaten die moeilijker te verwerken zijn. Probeer als alternatief de AI-import.\n• Controleer je internetverbinding en probeer het opnieuw.';

  @override
  String get faqDeviceTransferTitle => 'Kan ik importeren vanaf andere apparaten?';

  @override
  String get faqDeviceTransferSubtitle => 'Draag recepten over tussen telefoons en tablets';

  @override
  String get faqDeviceTransferAnswer => 'Ja! Gebruik de functie Apparaatoverdracht in Instellingen > Gegevens > Apparaatoverdracht. Genereer een code op je oude apparaat en voer deze in op je nieuwe. Al je recepten, kookboeken en afbeeldingen worden overgedragen.';

  @override
  String get themeFrost => 'Vorst';

  @override
  String get themeEmber => 'Gloed';

  @override
  String get themeSpring => 'Lente';

  @override
  String get themeAlchemist => 'Alchemist';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeCustom => 'Aangepast';

  @override
  String get communitySortTopRated => 'Best beoordeeld';

  @override
  String get communityHasImages => 'Met afbeeldingen';

  @override
  String get communityListView => 'Lijstweergave';

  @override
  String get communityGridView => 'Rasterweergave';

  @override
  String get communityDownloadOptions => 'Downloadopties';

  @override
  String communityDownloadWithImages(String size) {
    return 'Met afbeeldingen ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'foto\'s',
      one: 'foto',
    );
    return '$count $_temp0 inbegrepen';
  }

  @override
  String get communityDownloadTextOnly => 'Alleen tekst';

  @override
  String get communityDownloadTextOnlySubtitle => 'Snellere download, geen afbeeldingen';

  @override
  String get communityTapToPreview => 'Tik op een recept voor een voorbeeld';

  @override
  String communityImageCountLabel(int count) {
    return '$count afbeeldingen';
  }

  @override
  String get communityYourRating => 'Jouw beoordeling:';

  @override
  String get communityRateThis => 'Beoordeel dit kookboek:';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Afbeeldingen downloaden... $current/$total';
  }

  @override
  String get communityViewFullRecipe => 'Volledig recept bekijken';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count meer';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stappen',
      one: '1 stap',
    );
    return '$_temp0';
  }

  @override
  String get communityNotes => 'Notities';

  @override
  String get communityStatPrep => 'Voorbereiding';

  @override
  String get communityStatCook => 'Koken';

  @override
  String get communityStatTotal => 'Totaal';

  @override
  String get communityStatServings => 'Porties';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get communityEditPublication => 'Publicatie bewerken';

  @override
  String get communityEditDescription => 'Beschrijving';

  @override
  String get communityEditDescriptionHint => 'Vertel mensen over dit kookboek...';

  @override
  String get communityEditTags => 'Tags';

  @override
  String get communityEditSuccess => 'Publicatie bijgewerkt!';

  @override
  String get communityEditFailed => 'Bijwerken van publicatie mislukt';

  @override
  String get communityNoRatingsYet => 'Nog geen beoordelingen';

  @override
  String get communityStatusPublished => 'Gepubliceerd';

  @override
  String get communityStatusUnderReview => 'Wordt beoordeeld';

  @override
  String get communityStatusRemoved => 'Verwijderd';

  @override
  String get communityUnderReview => 'Dit kookboek wordt beoordeeld door ons moderatieteam.';

  @override
  String get communityPublishPreparing => 'Kookboek voorbereiden...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Afbeeldingen uploaden ($current/$total)';
  }

  @override
  String get communityPublishPublishing => 'Publiceren naar community...';

  @override
  String get communityPublishBackground => 'Je kunt verder kijken terwijl het publiceren doorgaat.\nHoud de app open: als je van app wisselt, kunnen uploads mislukken.';

  @override
  String get communityPublishDone => 'Gepubliceerd!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count afbeeldingen zijn overgeslagen (afgewezen door moderatie)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'afbeeldingen konden',
      one: 'afbeelding kon',
    );
    return '$count $_temp0 niet worden geüpload';
  }

  @override
  String get communityConfigurePublication => 'Publicatie configureren';

  @override
  String get communityPublishTitle => 'Titel';

  @override
  String get communityPublishTitleHint => 'Kookboektitel';

  @override
  String get communityPublishDescription => 'Beschrijving';

  @override
  String get communityPublishDescriptionHint => 'Vertel mensen over dit kookboek...';

  @override
  String get communityPublishTags => 'Tags';

  @override
  String get communityPublishIncludeImages => 'Afbeeldingen toevoegen';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Upload receptafbeeldingen bij dit kookboek. Afbeeldingen worden gecontroleerd op veiligheid.';

  @override
  String get communityPublishSummary => 'Samenvatting';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count recepten';
  }

  @override
  String get communityPublishImagesWillUpload => 'Afbeeldingen worden geüpload';

  @override
  String get communityPublishTextOnlyNoImages => 'Alleen tekst (geen afbeeldingen)';

  @override
  String get communityPublishTryAgain => 'Opnieuw proberen';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Publicatie bezig... ($current/$total afbeeldingen)';
  }

  @override
  String get surpriseMeTitle => 'Verras me!';

  @override
  String get surpriseMeSubtitle => 'Wat zal ik koken?';

  @override
  String get hintNutritionCalculator => 'Wist je dat? Tik op het voedingsicoon om automatisch de voedingswaarden van elk recept te berekenen.';

  @override
  String get hintCookingScreen => 'Probeer de kookmodus! Tik op \'Koken\' bij een recept voor handsfree stap-voor-stap instructies.';

  @override
  String get hintIngredientHeaders => 'Tip: Typ een regel die eindigt met \':\' bij de ingrediënten om een sectiekop te maken.';

  @override
  String get hintImportMethods => 'Importeer recepten van URL\'s, foto\'s, PDF\'s of zelfs Instagram en TikTok!';

  @override
  String get hintMealPlanAutoFill => 'Sleep recepten naar je maaltijdplanner, of tik op een dag om uit je collectie te kiezen.';

  @override
  String get hintRecipeScaling => 'Tik op het aantal porties bij een recept om de ingrediënten aan te passen.';

  @override
  String get hintShoppingListGen => 'Voeg receptingrediënten met één tik toe aan je boodschappenlijst.';

  @override
  String get hintRecipeNotes => 'Voeg persoonlijke notities toe aan elk recept: tips, aanpassingen of herinneringen.';

  @override
  String get hintCookbookOrganization => 'Maak meerdere kookboeken om je recepten te ordenen op thema of gelegenheid.';

  @override
  String get hintTagSystem => 'Tag recepten om makkelijk te filteren. Maak eigen tags zoals \'Snel\', \'Favoriet\', enz.';

  @override
  String get allergyMyAllergies => 'Mijn Allergieën';

  @override
  String get allergyDisabledTab => 'Uitgeschakeld';

  @override
  String get allergyNoDisabledTitle => 'Geen uitgeschakelde waarschuwingen';

  @override
  String get allergyNoDisabledSubtitle => 'Wanneer je allergiewaarschuwingen bij recepten uitschakelt, verschijnen ze hier zodat je ze kunt herstellen.';

  @override
  String get allergyDisabledInfo => 'Deze recepten hebben allergiewaarschuwingen uitgeschakeld. Tik om te herstellen.';

  @override
  String trashRestoredMessage(String title) {
    return '\"$title\" hersteld';
  }

  @override
  String get nutrientCalories => 'Calorieën';

  @override
  String get nutrientTotalFat => 'Totaal vet';

  @override
  String get nutrientSaturatedFat => 'Verzadigd vet';

  @override
  String get nutrientTransFat => 'Transvet';

  @override
  String get nutrientMonounsaturatedFat => 'Enkelvoudig onverzadigd vet';

  @override
  String get nutrientPolyunsaturatedFat => 'Meervoudig onverzadigd vet';

  @override
  String get nutrientCarbohydrates => 'Koolhydraten';

  @override
  String get nutrientFiber => 'Voedingsvezel';

  @override
  String get nutrientSugars => 'Suikers';

  @override
  String get nutrientProtein => 'Eiwitten';

  @override
  String get nutrientCholesterol => 'Cholesterol';

  @override
  String get nutrientSodium => 'Natrium';

  @override
  String get nutrientPotassium => 'Kalium';

  @override
  String get nutrientCalcium => 'Calcium';

  @override
  String get nutrientIron => 'IJzer';

  @override
  String get nutrientMagnesium => 'Magnesium';

  @override
  String get nutrientPhosphorus => 'Fosfor';

  @override
  String get nutrientZinc => 'Zink';

  @override
  String get nutrientCopper => 'Koper';

  @override
  String get nutrientManganese => 'Mangaan';

  @override
  String get nutrientSelenium => 'Selenium';

  @override
  String get nutrientVitaminA => 'Vitamine A';

  @override
  String get nutrientVitaminC => 'Vitamine C';

  @override
  String get nutrientVitaminD => 'Vitamine D';

  @override
  String get nutrientVitaminE => 'Vitamine E';

  @override
  String get nutrientVitaminK => 'Vitamine K';

  @override
  String get nutrientThiaminB1 => 'Thiamine (B1)';

  @override
  String get nutrientRiboflavinB2 => 'Riboflavine (B2)';

  @override
  String get nutrientNiacinB3 => 'Niacine (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'Pantotheenzuur (B5)';

  @override
  String get nutrientVitaminB6 => 'Vitamine B6';

  @override
  String get nutrientVitaminB12 => 'Vitamine B12';

  @override
  String get nutrientFolate => 'Foliumzuur';

  @override
  String get nutrientCholine => 'Choline';

  @override
  String get nutrientCategoryMacronutrients => 'Macronutriënten';

  @override
  String get nutrientCategoryMinerals => 'Mineralen';

  @override
  String get nutrientCategoryVitamins => 'Vitaminen';

  @override
  String get nutrientCarbs => 'Koolhydraten';

  @override
  String get nutrientFat => 'Vet';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal/portie';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal totaal';
  }

  @override
  String get shareShoppingList => 'Boodschappenlijst delen';

  @override
  String get shareOneTimeLink => 'Eenmalige link';

  @override
  String get shareOneTimeLinkSubtitle => 'Gratis • 24 uur geldig • Alleen bekijken/downloaden';

  @override
  String get shareGenerateLink => 'Link genereren';

  @override
  String get shareFamilyShare => 'Gezinsdeling';

  @override
  String get shareFamilySyncSubtitle => 'Realtime synchronisatie, Rechten per lid';

  @override
  String get shareFamilyCreateJoin => 'Maak een gezin aan of sluit je aan om te delen';

  @override
  String get shareFamilyUpgradeMessage => 'Upgrade naar Cloud Sync om kookboeken en lijsten in realtime met je gezin te delen.';

  @override
  String get shareFamilySignIn => 'Log in om gezinsdeling te gebruiken';

  @override
  String get shareFamilySetupInSettings => 'Maak een gezin aan of sluit je aan in Instellingen → Gezinsdeling';

  @override
  String get shareSharedWith => 'Gedeeld met';

  @override
  String get shareRevoked => 'Deling ingetrokken';

  @override
  String get shareSignInRequired => 'Log in om deellinks te maken';

  @override
  String get shareCreateFailed => 'Link aanmaken mislukt';

  @override
  String get shareNoFamilyMembers => 'Geen andere gezinsleden om mee te delen';

  @override
  String get shareAddFamilyMembers => 'Gezinsleden toevoegen';

  @override
  String get shareWith => 'Delen met';

  @override
  String shareSharedWithMember(String name) {
    return 'Gedeeld met $name';
  }

  @override
  String get shareShareFailed => 'Delen mislukt';

  @override
  String get shareLinkCopied => 'Link gekopieerd!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Verloopt over $hours uur';
  }

  @override
  String get shareRevoke => 'Intrekken';

  @override
  String get shareUpgrade => 'Upgraden';

  @override
  String get sharePermReadOnly => 'Alleen lezen';

  @override
  String get sharePermAddOnly => 'Alleen toevoegen';

  @override
  String get sharePermFullEdit => 'Volledig bewerken';

  @override
  String get sharePermFullAccess => 'Volledige toegang';

  @override
  String get sharePermViewRecipes => 'Kan recepten bekijken';

  @override
  String get sharePermAddRecipes => 'Kan nieuwe recepten toevoegen';

  @override
  String get sharePermEditRecipes => 'Kan elk recept bewerken';

  @override
  String get sharePermViewItems => 'Kan items bekijken';

  @override
  String get sharePermAddItems => 'Kan items toevoegen, eigen items bewerken';

  @override
  String get sharePermEditItems => 'Kan items bewerken en verwijderen';

  @override
  String get shareUnknownMember => 'Onbekend';

  @override
  String get subscriptionTitle => 'Abonnement';

  @override
  String get subscriptionUpgradeToPro => 'Upgraden naar Pro';

  @override
  String get subscriptionUnlockFeatures => 'Ontgrendel cloudsynchronisatie, slim importeren en meer.';

  @override
  String get subscriptionViewPlans => 'Abonnementen bekijken';

  @override
  String get subscriptionRestored => 'Aankopen succesvol hersteld!';

  @override
  String get subscriptionNoPurchases => 'Geen eerdere aankopen gevonden.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Herstel mislukt: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Aankopen herstellen';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Geannuleerd: toegang tot $date';
  }

  @override
  String get subscriptionRenews => 'Verlengt op';

  @override
  String get subscriptionPlan => 'Abonnement';

  @override
  String get subscriptionLifetime => 'Levenslang: verloopt nooit';

  @override
  String get subscriptionManage => 'Abonnement beheren';

  @override
  String get subscriptionUnknownDate => 'Onbekend';

  @override
  String get subscriptionUpgradeToUnlock => 'Upgrade naar Pro om te ontgrendelen';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Aangepast thema';

  @override
  String get customThemeColors => 'Kleuren';

  @override
  String get customThemeBackground => 'Achtergrond';

  @override
  String get customThemeBackgroundDesc => 'App-achtergrond, scaffold';

  @override
  String get customThemePrimary => 'Primair';

  @override
  String get customThemePrimaryDesc => 'Knoppen, accenten, app-balk';

  @override
  String get customThemeAccent => 'Accent';

  @override
  String get customThemeAccentDesc => 'FAB, schakelaars, secundaire accenten';

  @override
  String get customThemeStartFromPreset => 'Begin vanuit een preset';

  @override
  String get customThemeLightMode => 'Licht';

  @override
  String get customThemeDarkMode => 'Donker';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'Kleuren worden automatisch gegenereerd op basis van je $mode thema';
  }

  @override
  String get customThemeUnlockButton => 'Kleuren aanpassen';

  @override
  String customThemeLinkButton(String mode) {
    return 'Koppelen aan $mode';
  }

  @override
  String get customThemeLivePreview => 'Live voorbeeld';

  @override
  String get settingsUserFallback => 'Gebruiker';

  @override
  String get settingsManageSection => 'Beheren';

  @override
  String get settingsExportNone => 'Niets geselecteerd';

  @override
  String get settingsExportPartial => 'Gedeeltelijke back-up';

  @override
  String get settingsSystemLanguage => 'Systeem';

  @override
  String get tierFamily => 'FAMILY';

  @override
  String get tierCreator => 'CREATOR';

  @override
  String get tierFreeName => 'Gratis';

  @override
  String get tierPremiumName => 'Premium';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Gezin';

  @override
  String get tierCreatorName => 'Creator';

  @override
  String get nutritionEstimated => 'Geschatte waarden';

  @override
  String get nutritionTipMatch => 'Tik op een ingrediënt om de USDA-match te wijzigen';

  @override
  String get nutritionTipManual => 'Voer exacte voedingswaarden in als je die kent';

  @override
  String get nutritionTipSpecific => 'Kies specifieke types (bijv. \"tarwebloem\" in plaats van alleen \"bloem\")';

  @override
  String get nutritionTipSaved => 'Je correcties worden opgeslagen voor toekomstige recepten';

  @override
  String get nutritionGotIt => 'Begrepen';

  @override
  String get nutritionScaleMultiplier => 'Schaalfactor';

  @override
  String get nutritionScaleHelper => '1,0 = volledig recept';

  @override
  String nutritionOpenRecipe(String title) {
    return '$title openen';
  }

  @override
  String get nutrientCal => 'Cal';

  @override
  String get nutrientSugar => 'Suiker';

  @override
  String get appearanceCustomThemeRequiresPremium => 'Aangepast thema vereist Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'Alle';

  @override
  String substitutionsCount(int count, String category) {
    return '$count vervangers • $category';
  }

  @override
  String get colorPickerTitle => 'Kies een kleur';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Selecteer';

  @override
  String get scanSelectPages => 'Meerdere pagina\'s selecteren';

  @override
  String get scanNoTextPdf => 'Geen tekst gevonden in PDF. Probeer een duidelijkere scan of de optie Tekst plakken.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tekens',
      one: 'teken',
    );
    return 'Heel weinig tekst gedetecteerd in PDF ($count $_temp0). De scan is mogelijk te wazig. Probeer een PDF van betere kwaliteit of gebruik de optie Tekst plakken.';
  }

  @override
  String get scanNoRecipePdf => 'Geen recept gevonden in de PDF. Controleer of de pagina\'s de ingrediënten of de stappen tonen, of plak in plaats daarvan de tekst.';

  @override
  String get scanNoTextImage => 'Geen tekst gevonden in afbeelding. Probeer de foto bij betere verlichting te nemen of gebruik de optie Tekst plakken.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tekens',
      one: 'teken',
    );
    return 'Heel weinig tekst gedetecteerd ($count $_temp0). Probeer een duidelijkere foto met betere verlichting, of gebruik de optie Tekst plakken.';
  }

  @override
  String get scanNoRecipeImage => 'Geen recept gevonden in de afbeelding. Controleer of de foto de ingrediënten of de stappen toont, of plak in plaats daarvan de tekst.';

  @override
  String scanProgress(int current, int total) {
    return 'Pagina $current van $total scannen...';
  }

  @override
  String get communityTagHint => 'Aangepaste tag toevoegen...';

  @override
  String get tagPickerOrganize => 'Tags helpen je om je recepten te organiseren';

  @override
  String get tagPickerLoadDefaults => 'Standaardtags laden';

  @override
  String get tagPickerExampleHint => 'bijv. Date Night';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Winkel';

  @override
  String get communityUnpublishDialogTitle => 'Dit kookboek depubliceren?';

  @override
  String get communityUnpublishDialogMessage => 'Het wordt verwijderd uit de community. Je recepten worden niet beïnvloed.';

  @override
  String get communityPublishAnotherCookbook => '+ Nog een kookboek publiceren';

  @override
  String get communityShareMoreWithCommunity => 'Deel meer met de community';

  @override
  String get communityUploading => 'Uploaden...';

  @override
  String get communityStatRecipes => 'recepten';

  @override
  String get communityStatDownloads => 'downloads';

  @override
  String get communityStatRating => 'beoordeling';

  @override
  String get communityRemovedByModerator => 'Dit kookboek is verwijderd door een moderator.';

  @override
  String get communityBrowseRecipes => 'Recepten';

  @override
  String get communityBrowseCookbooks => 'Kookboeken';

  @override
  String get communityNoRecipesYet => 'Nog geen communityrecepten';

  @override
  String get communityTryDifferentSearch => 'Probeer een andere zoekterm of wis je filters';

  @override
  String get communityBeFirstToShare => 'Wees de eerste om een kookboek te delen met de community!';

  @override
  String get communityPublishToShare => 'Publiceer een kookboek om je recepten met iedereen te delen!';

  @override
  String communityFromCookbook(String name) {
    return 'uit $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count ingrediënten';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return '\"$title\" opslaan naar...';
  }

  @override
  String get communityNewCookbook => 'Nieuw kookboek';

  @override
  String get communityExistingCookbook => 'Bestaand kookboek';

  @override
  String get communityAddToExistingCookbook => 'Toevoegen aan een bestaand kookboek';

  @override
  String get communityChooseCookbook => 'Kies kookboek';

  @override
  String get communityNoCookbooksYetSaveNew => 'Nog geen kookboeken. Recepten worden opgeslagen in een nieuw kookboek.';

  @override
  String get communityCreateCookbookFirstToSave => 'Maak eerst een kookboek om recepten op te slaan';

  @override
  String get communitySaveTo => 'Opslaan naar:';

  @override
  String communitySaveRecipeCount(int count) {
    return '$count recepten opslaan';
  }

  @override
  String get communityFailedToSaveRating => 'Beoordeling opslaan mislukt. Probeer het opnieuw.';

  @override
  String get communityDownloadingCookbook => 'Kookboek downloaden...';

  @override
  String get communitySavingRecipes => 'Recepten opslaan...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 opgeslagen uit \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'Je kunt je eigen publicatie niet melden';

  @override
  String get communityEditCookbook => 'Kookboek bewerken';

  @override
  String get communityEditTitle => 'Titel';

  @override
  String get communityEditDescriptionLabel => 'Beschrijving';

  @override
  String get communityEditTagsLabel => 'Tags';

  @override
  String get communityCookbookUpdated => 'Kookboek bijgewerkt';

  @override
  String get communityFailedToUpdate => 'Bijwerken mislukt';

  @override
  String get communitySaveChanges => 'Wijzigingen opslaan';

  @override
  String get communityEditTooltip => 'Bewerken';

  @override
  String get communitySelectAllRecipes => 'Alles selecteren';

  @override
  String get communityDeselectAllRecipes => 'Alles deselecteren';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected van $total geselecteerd';
  }

  @override
  String communityDownloadRecipes(int count) {
    return '$count recepten downloaden';
  }

  @override
  String get communityNotCurrentlyRated => 'Nog niet beoordeeld';

  @override
  String get communityCannotRateOwnCookbook => 'Je kunt je eigen kookboek niet beoordelen';

  @override
  String get communitySelectIndividualRecipes => 'Individuele recepten selecteren';

  @override
  String communityWithImages(String size) {
    return '$size met afbeeldingen';
  }

  @override
  String get communitySaveRecipe => 'Recept opslaan';

  @override
  String get communityNoCookbooksYetCreate => 'Nog geen kookboeken';

  @override
  String get communityCreateCookbookFirst => 'Maak eerst een kookboek';

  @override
  String get communitySavingRecipe => 'Recept opslaan...';

  @override
  String communityRecipeSaved(String title) {
    return '\"$title\" opgeslagen!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Opslaan mislukt: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Opslaan in mijn kookboeken';

  @override
  String get communityViewCookbook => 'Kookboek bekijken';

  @override
  String get communityPublishInProgress => 'Publicatie bezig, annuleer eerst de upload';

  @override
  String get communityUnknownError => 'Onbekende fout';

  @override
  String get communityUploadCancelled => 'Upload geannuleerd';

  @override
  String get communityCancelUpload => 'Upload annuleren';

  @override
  String get communityCancelling => 'Annuleren...';

  @override
  String get communityPublishingFailed => 'Publiceren mislukt';

  @override
  String communityTagsSummary(int count) {
    return '$count tags';
  }

  @override
  String get creatorNotFound => 'Maker niet gevonden';

  @override
  String creatorMemberSince(String date) {
    return 'Lid sinds $date';
  }

  @override
  String get creatorStatRecipes => 'Recepten';

  @override
  String get creatorStatCookbooks => 'Kookboeken';

  @override
  String get creatorStatDownloads => 'Downloads';

  @override
  String get creatorStatAvgRating => 'Gem. beoordeling';

  @override
  String get creatorPublishedCookbooks => 'Gepubliceerde kookboeken';

  @override
  String get creatorNoCookbooksYet => 'Nog geen gepubliceerde kookboeken';

  @override
  String creatorRecipesCount(int count) {
    return '$count recepten';
  }

  @override
  String get follow => 'Volgen';

  @override
  String get following => 'Volgend';

  @override
  String get unfollow => 'Ontvolgen';

  @override
  String get followers => 'Volgers';

  @override
  String get followingLabel => 'Volgend';

  @override
  String get cannotFollowSelf => 'Je kunt jezelf niet volgen';

  @override
  String get paywallUpgradeTitle => 'Recipe Spellbook upgraden';

  @override
  String get paywallSubtitle => 'Je recepten op elk apparaat.\nVoor altijd.';

  @override
  String get paywallPremiumTitle => 'Premium';

  @override
  String get paywallFamilyTitle => 'Familie';

  @override
  String get paywallPremiumFeature1 => 'Cloudsynchronisatie op al je apparaten';

  @override
  String get paywallPremiumFeature2 => 'Stap-voor-stap foto\'s';

  @override
  String get paywallPremiumFeature3 => 'Automatische back-ups';

  @override
  String get paywallFamilyFeature1 => 'Alles in Premium';

  @override
  String get paywallFamilyFeature2 => 'Tot 30 gezinsleden samen synchroniseren';

  @override
  String get paywallFamilyFeature3 => 'Gedeelde kookboeken & boodschappenlijsten';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return '$planName kiezen: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Aankopen herstellen';

  @override
  String get paywallCompleteYourPurchase => 'Voltooi je aankoop';

  @override
  String get paywallCompleteMessage => 'Tik na het voltooien van je aankoop hieronder op \"Vernieuwen\" om te activeren.';

  @override
  String get paywallRefresh => 'Vernieuwen';

  @override
  String get paywallYoureAllSet => 'Je bent helemaal klaar!';

  @override
  String get paywallPurchaseNotDetected => 'Aankoop nog niet gedetecteerd. Probeer opnieuw te vernieuwen.';

  @override
  String get paywallWebComingSoon => 'Webaankopen binnenkort beschikbaar';

  @override
  String get paywallWebMessage => 'Upgrade in de tussentijd op Android of iOS en het synchroniseert overal.';

  @override
  String get paywallFreeLabel => 'Gratis';

  @override
  String get paywallPremiumLabel => 'Premium';

  @override
  String get paywallFamilyLabel => 'Familie';

  @override
  String get paywallUnlimitedRecipes => 'Onbeperkt recepten';

  @override
  String get paywallCloudSync => 'Cloudsynchronisatie';

  @override
  String get paywallFamilySharing => 'Delen met familie';

  @override
  String get adminModerationPanel => 'Moderatiepaneel';

  @override
  String get adminPendingReview => 'Wacht op beoordeling';

  @override
  String get adminPendingFlags => 'Openstaande markeringen';

  @override
  String get adminPendingReports => 'Openstaande meldingen';

  @override
  String get adminUserReports => 'Gebruikersmeldingen';

  @override
  String get adminAllClear => 'Alles in orde!';

  @override
  String get adminNoPendingItems => 'Geen openstaande items om te beoordelen.';

  @override
  String get adminFailedToApprove => 'Goedkeuren mislukt';

  @override
  String get adminFailedToRemove => 'Verwijderen mislukt';

  @override
  String get adminFlagApproved => 'Markering goedgekeurd (publicatie verwijderd)';

  @override
  String get adminFailedToApproveFlag => 'Markering goedkeuren mislukt';

  @override
  String get adminFlagRejected => 'Markering afgewezen (publicatie behouden)';

  @override
  String get adminFailedToRejectFlag => 'Markering afwijzen mislukt';

  @override
  String get adminContentRemovedResolved => 'Inhoud verwijderd & melding opgelost';

  @override
  String get adminReportDismissed => 'Melding afgewezen';

  @override
  String get adminFailedToResolveReport => 'Melding oplossen mislukt';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return 'Door $name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Goedkeuren';

  @override
  String get adminRemove => 'Verwijderen';

  @override
  String adminReportedBy(String name) {
    return 'Gemeld door: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Reden: $reason';
  }

  @override
  String get adminRemoveContent => 'Inhoud verwijderen';

  @override
  String get adminDismissReport => 'Melding afwijzen';

  @override
  String get adminDismissFlag => 'Markering afwijzen';

  @override
  String get accountProfileUpdated => 'Profiel bijgewerkt';

  @override
  String get accountProfileUpdateFailed => 'Profiel bijwerken mislukt';

  @override
  String get accountProfilePictureUpdated => 'Profielfoto bijgewerkt';

  @override
  String get accountProfilePictureUpdateFailed => 'Profielfoto bijwerken mislukt';

  @override
  String get accountFailedToUploadImage => 'Afbeelding uploaden mislukt';

  @override
  String get accountDisplayNameHint => 'Weergavenaam';

  @override
  String get menuDrawerYourStuff => 'Jouw spullen';

  @override
  String get menuDrawerOrganize => 'Organiseer je receptenverzamelingen';

  @override
  String get menuDrawerImportSubtitle => 'Van elke URL, foto of bestand';

  @override
  String get menuDrawerTransferSubtitle => 'Verplaats recepten tussen apparaten';

  @override
  String get menuDrawerApp => 'App';

  @override
  String get menuDrawerSettingsSubtitle => 'Thema, taal & voorkeuren';

  @override
  String get moreAddRecipes => 'Recepten toevoegen';

  @override
  String get moreSharing => 'Delen & gezin';

  @override
  String get moreScanProduct => 'Productbarcode scannen';

  @override
  String get moreScanProductSubtitle => 'Een verpakt product opzoeken';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'Kan $url niet openen';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'Kan link niet openen: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'Kan e-mailclient niet openen';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'Kan e-mail niet openen: $error';
  }

  @override
  String get menuDrawerGuest => 'Gast';

  @override
  String get menuDrawerCommunity => 'COMMUNITY';

  @override
  String get menuDrawerPublishToBuildStats => 'Publiceer een kookboek om hier je statistieken op te bouwen';

  @override
  String get menuDrawerRecipesUploaded => 'recepten\ngeüpload';

  @override
  String get menuDrawerDownloads => 'downloads';

  @override
  String get menuDrawerRating => 'beoordeling';

  @override
  String get recipeListCopyToCookbook => 'Kopieer naar kookboek';

  @override
  String get recipeListMoveToCookbook => 'Verplaats naar kookboek';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 kopiëren...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verplaatsen...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Maak eerst een ander kookboek';

  @override
  String get recipeListSortNewest => 'Nieuwste';

  @override
  String get recipeListSortOldest => 'Oudste';

  @override
  String get recipeListSortRating => 'Beoordeling';

  @override
  String get recipeListSortQuickest => 'Snelste';

  @override
  String get recipeListSizeSmall => 'Klein';

  @override
  String get recipeListSizeMedium => 'Middel';

  @override
  String get recipeListSizeLarge => 'Groot';

  @override
  String get recipeListPinned => 'Vastgepind';

  @override
  String get recipeListDeselectAll => 'Alles deselecteren';

  @override
  String get recipeListSelectAll => 'Alles selecteren';

  @override
  String get plannerPreviousWeek => 'Vorige week';

  @override
  String get plannerNextWeek => 'Volgende week';

  @override
  String get plannerMoreOptions => 'Meer opties';

  @override
  String get homeScreenSwitchCookbook => 'Wissel van kookboek';

  @override
  String get homeScreenNewCookbook => 'Nieuw kookboek';

  @override
  String get shareViewerSharedRecipe => 'Gedeeld recept';

  @override
  String get shareViewerGoHome => 'Naar startpagina';

  @override
  String shareViewerSharedBy(String name) {
    return 'Gedeeld door $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Verloopt: $date';
  }

  @override
  String get importIssues => 'Importproblemen';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 permanent verwijderen? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return '$count recepten verwijderen...';
  }

  @override
  String get trashDeletingAllRecipes => 'Recepten verwijderen...';

  @override
  String cookbooksError(String error) {
    return 'Fout: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Gedeeld vanuit Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Publiceren mislukt';

  @override
  String get displayName => 'Weergavenaam';

  @override
  String get editDisplayName => 'Weergavenaam bewerken';

  @override
  String get displayNameHelper => 'Wordt gebruikt op je profiel en in de community.';

  @override
  String get saveName => 'Naam opslaan';

  @override
  String get nameContainsUnsupported => 'Naam bevat niet-ondersteunde tekens';

  @override
  String get nameTooShort => 'Naam moet minstens 2 tekens lang zijn';

  @override
  String get communitySection => 'Community';

  @override
  String get subscriptionSection => 'Abonnement';

  @override
  String get integrationsSection => 'INTEGRATIES';

  @override
  String get dangerZoneSection => 'GEVARENZONE';

  @override
  String get unlockPremium => 'Premium ontgrendelen';

  @override
  String get oneTimePurchaseDesc => 'Eenmalige aankoop, voor altijd van jou, geen abonnement';

  @override
  String get viewPlansPrice => 'Plannen bekijken: \$ 6,99';

  @override
  String get premiumActive => 'Premium: actief';

  @override
  String get familyActive => 'Familie: actief';

  @override
  String get cloudSyncEnabled => 'Cloudsynchronisatie ingeschakeld';

  @override
  String get sharedWithMembers => 'Gedeeld met maximaal 30 leden';

  @override
  String get yourForever => 'voor altijd van jou';

  @override
  String get publishCookbookToStart => 'Publiceer een kookboek om hier je statistieken op te bouwen';

  @override
  String get removePhoto => 'Foto verwijderen';

  @override
  String get chooseFromLibrary => 'Kies uit bibliotheek';

  @override
  String get deleteAccountTitle => 'Account permanent verwijderen?';

  @override
  String get deleteAccountWarning => 'Dit verwijdert:\n· Al je opgeslagen recepten\n· Al je kookboeken\n· Je communitypublicaties\n· Alle accountgegevens\n\nDit kan niet ongedaan worden gemaakt.';

  @override
  String get typeDeleteToConfirmAccount => 'Typ VERWIJDER om te bevestigen:';

  @override
  String get deleteForever => 'Permanent verwijderen';

  @override
  String nameCooldownMessage(String date) {
    return 'Je kunt je naam weer wijzigen op $date';
  }

  @override
  String get reportAccount => 'Dit account melden';

  @override
  String get reportAccountTitle => 'Waarom meld je dit account?';

  @override
  String get reportSpam => 'Spam of nep-account';

  @override
  String get reportInappropriate => 'Ongepaste inhoud';

  @override
  String get reportStolen => 'Gestolen recepten / auteursrecht';

  @override
  String get reportHarassment => 'Intimidatie';

  @override
  String get reportOther => 'Anders';

  @override
  String get submitReport => 'Melding indienen';

  @override
  String get reportSubmitted => 'Bedankt voor je melding. We bekijken het binnenkort.';

  @override
  String get alreadyReportedRecently => 'Je hebt dit account al recent gemeld';

  @override
  String get cannotReportSelf => 'Je kunt jezelf niet melden';

  @override
  String get pendingAccountReports => 'Accountmeldingen';

  @override
  String get accountReportsResolved => 'Accountmelding opgelost';

  @override
  String get accountReportDismissed => 'Accountmelding afgewezen';

  @override
  String get communityTrending => 'TRENDING';

  @override
  String get communitySearchTags => 'Tags zoeken...';

  @override
  String communityNoTagsFound(String query) {
    return 'Geen tags gevonden voor \"$query\"';
  }

  @override
  String get communityConfirm => 'Bevestigen';

  @override
  String get cravingCardTitle => 'Waar heb je trek in?';

  @override
  String get cravingCardSubtitle => 'Vind recepten die bij je stemming passen';

  @override
  String get cravingStep1Title => 'Waar heb je zin in?';

  @override
  String get cravingStep2Title => 'Iets specifieker?';

  @override
  String get cravingStep3Title => 'Waar moeten we zoeken?';

  @override
  String get cravingResultsTitle => 'Dit hebben we gevonden';

  @override
  String get cravingPickOneOrMore => 'Kies een of meer';

  @override
  String get cravingMoodHint => 'We vinden iets dat je lekker vindt';

  @override
  String cravingCountSelected(int count) {
    return '$count geselecteerd';
  }

  @override
  String get cravingCategoryHint => 'Optioneel, sla over als je voor alles openstaat';

  @override
  String get cravingCategoryNarrowHint => 'Verfijn of sla over';

  @override
  String get cravingMoodSweet => 'Zoet';

  @override
  String get cravingMoodSavory => 'Hartig';

  @override
  String get cravingMoodLight => 'Licht';

  @override
  String get cravingMoodFilling => 'Stevig';

  @override
  String get cravingMoodQuick => 'Snel';

  @override
  String get cravingMoodSpecial => 'Iets speciaals';

  @override
  String get cravingCatDessert => 'Dessert';

  @override
  String get cravingCatPastry => 'Gebak';

  @override
  String get cravingCatBakedGoods => 'Gebak';

  @override
  String get cravingCatBreakfast => 'Ontbijt';

  @override
  String get cravingCatDinner => 'Avondeten';

  @override
  String get cravingCatLunch => 'Lunch';

  @override
  String get cravingCatAppetizer => 'Voorgerecht';

  @override
  String get cravingCatSoup => 'Soep';

  @override
  String get cravingCatSauce => 'Saus';

  @override
  String get cravingCatSalad => 'Salade';

  @override
  String get cravingCatSnack => 'Snack';

  @override
  String get cravingCatMainDish => 'Hoofdgerecht';

  @override
  String get cravingCatPasta => 'Pasta';

  @override
  String get cravingCatRice => 'Rijstgerechten';

  @override
  String get cravingCatCasserole => 'Ovenschotel';

  @override
  String get cravingCatUnder20 => 'Onder 20 min';

  @override
  String get cravingCatUnder30 => 'Onder 30 min';

  @override
  String get cravingCat5Ings => '5 ingrediënten of minder';

  @override
  String get cravingCatImpressive => 'Indrukwekkend';

  @override
  String get cravingCatCrowdPleaser => 'Publiekslieveling';

  @override
  String get cravingCatFavorites => 'Favorieten';

  @override
  String get cravingSourceMyRecipesTitle => 'Mijn opgeslagen recepten';

  @override
  String get cravingSourceMyRecipesSubtitle => 'Uit je persoonlijke bibliotheek';

  @override
  String get cravingSourceCommunityTitle => 'Ontdek iets nieuws';

  @override
  String get cravingSourceCommunitySubtitle => 'Van de community';

  @override
  String get cravingSourceBothTitle => 'Beide: verras me';

  @override
  String get cravingSourceBothSubtitle => 'Mix van jouw recepten en community';

  @override
  String get cravingReshuffle => 'Opnieuw schudden';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'die bij je passen',
      one: 'dat bij je past',
    );
    return '$count $_temp0 gevonden $_temp1';
  }

  @override
  String get cravingNothingFound => 'Niets gevonden voor deze filters';

  @override
  String get cravingTryBroader => 'Probeer bredere opties of schud opnieuw';

  @override
  String get cravingAdjustFilters => 'Filters aanpassen';

  @override
  String get cravingCookThis => 'Dit recept koken';

  @override
  String get cravingViewRecipe => 'Recept bekijken';

  @override
  String get cravingNext => 'Volgende';

  @override
  String get cravingBack => 'Terug';

  @override
  String get cravingSkipStep => 'Deze stap overslaan →';

  @override
  String get cravingFindRecipes => 'Recepten zoeken';

  @override
  String get mergeCookbooksMenu => 'Kookboeken samenvoegen';

  @override
  String get mergeCookbooksTitle => 'Kookboeken samenvoegen';

  @override
  String get mergeCookbooksNameLabel => 'Nieuwe kookboeknaam';

  @override
  String get mergeCookbooksDefaultName => 'Samengevoegd kookboek';

  @override
  String get mergeCookbooksNeedTwo => 'Je hebt minstens 2 kookboeken nodig om samen te voegen';

  @override
  String get mergeCookbooksNoRecipes => 'Geen recepten om samen te voegen';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 samenvoegen...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '\"$name\" aangemaakt met $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Samenvoegen mislukt: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kookboeken',
      one: 'kookboek',
    );
    return '$count $_temp0 samenvoegen';
  }

  @override
  String get mergeCookbooksCancel => 'Annuleren';

  @override
  String get combinedIngredients => 'Gecombineerde ingrediënten';

  @override
  String get communitySubRecipe => 'Subrecept';

  @override
  String get copyToCookbook => 'Kopieer naar kookboek';

  @override
  String get moveToCookbook => 'Verplaats naar kookboek';

  @override
  String get hintCookbookSwitcher => 'Tik op de kookboeknaam bovenaan om te wisselen tussen je kookboeken!';

  @override
  String get paywallPlanPremium => 'Premium';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'eenmalig, voor altijd van jou';

  @override
  String get paywallFeatureCloudSync => 'Cloudsynchronisatie tussen apparaten';

  @override
  String get paywallFeatureStepPhotos => 'Stap-voor-stap foto\'s';

  @override
  String get paywallFeatureAutoBackups => 'Automatische back-ups';

  @override
  String get paywallPlanFamily => 'Familie';

  @override
  String get paywallSublineFamily => 'eenmalig, delen met 30 personen';

  @override
  String get paywallFeatureEverythingPremium => 'Alles in Premium';

  @override
  String get paywallFeatureFamilySync => 'Tot 30 gezinsleden samen synchroniseren';

  @override
  String get paywallFeatureSharedCookbooks => 'Gedeelde kookboeken & boodschappenlijsten';

  @override
  String get paywallPriceAnchor => 'De meeste receptenapps kosten \$5-10/maand. Dit is anders.';

  @override
  String get paywallTrustLine => 'Eenmaal betalen, voor altijd van jou.';

  @override
  String get paywallPrivacyPolicy => 'Privacybeleid';

  @override
  String get paywallTerms => 'Voorwaarden';

  @override
  String get paywallPurchaseSuccess => 'Aankoop geslaagd!';

  @override
  String get paywallCheckoutOpened => 'Voltooi je aankoop in het browservenster dat zojuist is geopend.';

  @override
  String get paywallWebComingSoonDesc => 'In-app aankopen voor web komen binnenkort. Gebruik de mobiele app om te abonneren.';

  @override
  String get paywallCompareFree => 'Gratis';

  @override
  String get paywallCompareUnlimitedRecipes => 'Onbeperkt recepten';

  @override
  String get paywallCompareCloudSync => 'Cloudsynchronisatie';

  @override
  String get paywallCompareFamilySharing => 'Delen met familie';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count momenteel gekoppeld';
  }

  @override
  String get linkSearchRecipes => 'Recepten zoeken...';

  @override
  String linkAvailable(int count) {
    return '$count beschikbaar';
  }

  @override
  String linkNoMatch(String query) {
    return 'Geen resultaat voor \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'Geen recepten beschikbaar';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count gevonden in andere kookboeken';
  }

  @override
  String get linkCopyToCookbookNote => 'Recepten uit andere kookboeken worden gekopieerd naar dit kookboek wanneer gekoppeld.';

  @override
  String get linkWillBeCopied => 'Wordt gekopieerd naar dit kookboek';

  @override
  String get bulkCopyLabel => 'Kopieer';

  @override
  String get bulkDeleteLabel => 'Verwijder';

  @override
  String get bulkMoveLabel => 'Verplaats';

  @override
  String get bulkPinned => 'Vastgepind';

  @override
  String get recipeListCreateCookbookFirst => 'Maak eerst een ander kookboek';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 gekopieerd';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verplaatst';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$selectedCount van $totalCount geselecteerd';
  }

  @override
  String get sortAToZ => 'A tot Z';

  @override
  String get sortZToA => 'Z tot A';

  @override
  String get sortNewest => 'Nieuwste';

  @override
  String get sortOldest => 'Oudste';

  @override
  String get sortRating => 'Beoordeling';

  @override
  String get sortQuickest => 'Snelste';

  @override
  String get sortFavorites => 'Favorieten';

  @override
  String get viewSizeSmall => 'Klein';

  @override
  String get viewSizeMedium => 'Middel';

  @override
  String get viewSizeLarge => 'Groot';

  @override
  String trashSelectedCount(int count) {
    return '$count geselecteerd';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 hersteld';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 permanent verwijderen? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verwijderen...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0 verwijderd';
  }

  @override
  String get shareViewerExpired => 'Deze deellink is verlopen';

  @override
  String get shareViewerExpiredLabel => 'Verlopen';

  @override
  String get shareViewerFailed => 'Gedeelde recepten laden mislukt';

  @override
  String get shareViewerNoConnection => 'Geen internetverbinding';

  @override
  String shareViewerHoursRemaining(int hours) {
    return '${hours}u resterend';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return '${minutes}m resterend';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Naamloos recept';

  @override
  String get subRecipeSheetCopyTitle => 'Kopiëren met subrecepten?';

  @override
  String get subRecipeSheetMoveTitle => 'Verplaatsen met subrecepten?';

  @override
  String get subRecipeSheetDeleteTitle => 'Recept en subrecepten verwijderen?';

  @override
  String get subRecipeSheetPublishTitle => 'Publiceren met subrecepten?';

  @override
  String get subRecipeSheetDownloadTitle => 'Downloaden met subrecepten?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit recept koppelt $count subrecepten',
      one: 'Dit recept koppelt 1 subrecept',
    );
    return '$_temp0. Vink uit wat je niet wilt opnemen.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere recepten',
      one: '1 ander recept',
    );
    return 'Gebruikt in $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'Niet gebruikt in andere recepten';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count subrecepten automatisch gekoppeld',
      one: '1 subrecept automatisch gekoppeld',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Vergelijkbaar bestaat';

  @override
  String get importNearDuplicateInternal => 'Vergelijkbaar in batch';

  @override
  String get backupReminderTitle => 'Cloudsynchronisatie staat uit';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Laatste back-up was $count dagen geleden',
      one: 'Laatste back-up was 1 dag geleden',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Meld je aan om je recepten gesynchroniseerd te houden, of maak handmatig een back-up.';

  @override
  String get backupReminderAction => 'Aanmelden';

  @override
  String get backupReminderSnooze => 'Later herinneren';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'Gekoppelde subrecepten opnemen?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De geselecteerde recepten verwijzen naar $count subrecepten. Opnemen zodat de koppelingen niet breken?',
      one: 'De geselecteerde recepten verwijzen naar 1 subrecept. Opnemen zodat de koppeling niet breekt?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Subrecepten opnemen';

  @override
  String get communityDownloadSkipSubRecipes => 'Overslaan';

  @override
  String get actionMove => 'Verplaatsen';

  @override
  String get communityDownload => 'Downloaden';

  @override
  String get exportFullZip => 'Volledige back-up (ZIP)';

  @override
  String get exportFullZipSubtitle => 'Alle gegevens + afbeeldingen in een draagbaar archief';

  @override
  String get importFromFileSubtitle => 'Ondersteunt .json en .zip back-upbestanden';

  @override
  String get importErrorNoPicker => 'De bestandskiezer kon niet worden geopend. Probeer het opnieuw.';

  @override
  String get importErrorUnreadable => 'Dit back-upbestand kon niet worden gelezen. Het is mogelijk beschadigd of onvolledig.';

  @override
  String get importErrorNotABackup => 'Dit bestand is geen Recipe Spellbook-back-up.';

  @override
  String get importErrorMissingData => 'Dit zipbestand is geen Recipe Spellbook-back-up. Er zit geen data.json in.';

  @override
  String get importErrorRestoreFailed => 'Deze back-up kon niet worden hersteld. Er is niets geïmporteerd.';

  @override
  String get exportAdvanced => 'Geavanceerde opties';

  @override
  String get exportCurrentCookbookSubtitle => 'JSON-bestand van alleen het huidige kookboek';

  @override
  String get exportJsonCustom => 'Aangepaste JSON-export';

  @override
  String get editAsText => 'Als tekst bewerken';

  @override
  String get editAsList => 'Als lijst bewerken';

  @override
  String get stepsBulkEditHint => 'Scheid elke stap met een lege regel';

  @override
  String get stepsBulkEditImagesWarning => 'Sommige stapfoto\'s kunnen verloren gaan als je het aantal stappen wijzigt.';

  @override
  String get publishToCommunity => 'Publiceren naar community';

  @override
  String get publishSingleRecipeTitle => 'Recept publiceren';

  @override
  String get publishSingleRecipeBody => 'Deel dit recept in de communityfeed. Updates worden niet gesynchroniseerd, dus publiceer opnieuw om wijzigingen door te voeren.';

  @override
  String get publishSingleRecipeAction => 'Publiceren';

  @override
  String get publishSingleRecipeSuccess => 'Gepubliceerd!';

  @override
  String get creatorsYouFollow => 'Makers die je volgt';

  @override
  String get noCreatorsYouFollow => 'Volg makers om hier hun nieuwste publicaties te zien.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Ook aan maaltijdplan toevoegen';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten aan maaltijdplan toegevoegd',
      one: '1 recept aan maaltijdplan toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount recepten',
      one: '1 recept',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: '$ingredientCount ingrediënten geselecteerd',
      one: '1 ingrediënt geselecteerd',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount items',
      one: '1 item',
    );
    String _temp1 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount recepten',
      one: '1 recept',
    );
    return '$_temp0 uit $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items aan lijst toevoegen',
      one: '1 item aan lijst toevoegen',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Toevoegen…';

  @override
  String get shoppingMarkBought => 'Markeren als gekocht';

  @override
  String get shoppingDeleteChecked => 'Aangevinkte verwijderen';

  @override
  String get shareLinkEditDesc => 'Iedereen met de link kan meedoen en deze lijst bewerken';

  @override
  String get shareLinkCheckDesc => 'Iedereen met de link kan meedoen en items afvinken';

  @override
  String get shareLinkViewDesc => 'Iedereen met de link kan deze lijst bekijken';

  @override
  String get communityICookedThis => 'Ik heb dit gekookt';

  @override
  String get communityICookedThisActive => 'Gekookt';

  @override
  String get communitySignInToMarkCooked => 'Log in om recepten te markeren die je hebt gekookt en ze mee te tellen.';

  @override
  String get communityRepublishRecipes => 'Gepubliceerde versie bijwerken';

  @override
  String get communityRepublishRecipesBody => 'Vervangt de gepubliceerde receptinhoud door je huidige versie. Beoordelingen en downloads blijven behouden.';

  @override
  String get communityRepublishRecipesAction => 'Bijwerken';

  @override
  String get communityRepublishSuccess => 'Gepubliceerde versie bijgewerkt';

  @override
  String get shoppingItemRemoved => 'Item verwijderd';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items verwijderd',
      one: '1 item verwijderd',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Niet gepubliceerd';

  @override
  String get cookModeVoiceTitle => 'Spraakbesturing';

  @override
  String get cookModeVoiceListening => 'Aan het luisteren… zeg \"next\", \"back\", \"pause\" of \"set timer\"';

  @override
  String get cookModeVoiceUnavailable => 'Spraakbesturing niet beschikbaar op dit apparaat';

  @override
  String get communityRepublishSourceMissing => 'Het originele recept is niet gevonden op dit apparaat. Publiceer het opnieuw vanuit het recept om een bijgewerkte versie te delen.';

  @override
  String get importNothingSaved => 'Importeren mislukt: er is niets opgeslagen. Probeer het opnieuw.';

  @override
  String get unsavedChangesBody => 'Je hebt niet-opgeslagen wijzigingen. Weggaan zonder op te slaan?';

  @override
  String get unsavedKeepEditing => 'Blijven bewerken';

  @override
  String get unsavedDiscard => 'Negeren';

  @override
  String get ingredientMakeHeader => 'Sectiekop maken';

  @override
  String get ingredientMakeIngredient => 'Ingrediënt maken';

  @override
  String get shoppingMoveToList => 'Naar lijst verplaatsen';

  @override
  String get shoppingNoOtherLists => 'Geen andere lijsten om naartoe te verplaatsen';

  @override
  String shoppingMovedToList(String name) {
    return 'Verplaatst naar $name';
  }

  @override
  String get exportSaveToDevice => 'Op apparaat opslaan';

  @override
  String get exportSaveToDeviceSubtitle => 'Sla de back-upzip op in je bestanden of Downloads';

  @override
  String get exportShareZip => 'Back-up delen';

  @override
  String get exportShareZipSubtitle => 'Stuur de back-up naar een andere app of apparaat';

  @override
  String get exportSaved => 'Back-up opgeslagen';

  @override
  String get exportZipIncludeShopping => 'Boodschappenlijsten opnemen';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Voeg je boodschappenlijsten toe aan de volledige back-up';

  @override
  String get communityPublishCookbookOption => 'Een kookboek publiceren';

  @override
  String get communityPublishCookbookOptionSub => 'Deel een heel kookboek (5+ recepten)';

  @override
  String get communityPublishSingleRecipeOption => 'Eén recept publiceren';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Deel één recept, geen kookboek nodig';

  @override
  String get communityPickRecipeToPublish => 'Kies een recept om te publiceren';

  @override
  String get communitySearchYourRecipes => 'Zoek in je recepten…';

  @override
  String get chartCompactDonut => 'Compact';

  @override
  String get nutritionPaletteTitle => 'Kleurenpalet';

  @override
  String get paletteClassic => 'Klassiek';

  @override
  String get paletteWarm => 'Warm';

  @override
  String get paletteCool => 'Koel';

  @override
  String get paletteMono => 'Mono';

  @override
  String get plannerMonth => 'Maand';

  @override
  String get plannerWeek => 'Week';

  @override
  String get plannerDay => 'Dag';

  @override
  String get addItem => 'Item toevoegen';

  @override
  String get quickAddHint => 'Een item toevoegen…';

  @override
  String get recentlyAdded => 'Zojuist toegevoegd';

  @override
  String get recipeEditIngredientsSteps => 'Ingrediënten & bereiding';

  @override
  String get plannerPrevMonth => 'Vorige maand';

  @override
  String get plannerNextMonth => 'Volgende maand';

  @override
  String get plannerPrevDay => 'Vorige dag';

  @override
  String get plannerNextDay => 'Volgende dag';

  @override
  String get joinLinkMenuLabel => 'Deelnemen met uitnodigingslink';

  @override
  String get joinLinkMenuSubtitle => 'Gedeelde lijst, kookboek of gezin';

  @override
  String get joinLinkTitle => 'Deelnemen met een uitnodigingslink';

  @override
  String get joinLinkTitleList => 'Deelnemen aan een gedeelde lijst';

  @override
  String get joinLinkTitleCookbook => 'Deelnemen aan een gedeeld kookboek';

  @override
  String get joinLinkTitleFamily => 'Deelnemen aan een gezin';

  @override
  String get joinLinkListSubtitle => 'Plak een uitnodigingslink die iemand je heeft gestuurd';

  @override
  String get joinLinkBody => 'Plak de uitnodigingslink of code die iemand je heeft gestuurd. Dit werkt voor gedeelde boodschappenlijsten, kookboeken en gezinsuitnodigingen.';

  @override
  String get joinLinkHint => 'Plak een uitnodigingslink of code';

  @override
  String get joinLinkFromClipboard => 'Ingevuld vanaf je klembord';

  @override
  String get joinLinkInvalid => 'Dat lijkt geen uitnodigingslink of code';

  @override
  String get joinLinkOffline => 'Kon die code niet controleren. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get inviteTryAnother => 'Probeer een andere link';

  @override
  String get inviteErrorNetwork => 'Geen verbinding. Controleer je internet en probeer het opnieuw.';

  @override
  String get inviteErrorSessionExpired => 'Je sessie is verlopen. Log opnieuw in om door te gaan.';

  @override
  String get shareViewerTitleList => 'Gedeelde boodschappenlijst';

  @override
  String get shareViewerTitleCookbook => 'Gedeeld kookboek';

  @override
  String get shareViewerTitleLink => 'Gedeelde link';

  @override
  String get shareViewerLoadFailed => 'Kon deze link niet laden';

  @override
  String get shareViewerExpiredHint => 'Vraag degene die hem heeft gedeeld om een nieuwe link, of plak een andere.';

  @override
  String get shareViewerJoinList => 'Deelnemen aan deze lijst';

  @override
  String get shareViewerAddToLists => 'Toevoegen aan mijn lijsten';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Deelnemen aan ‘$name’';
  }

  @override
  String get shareViewerSignInToJoinList => 'Log in om deel te nemen aan deze boodschappenlijst. Je wordt toegevoegd zodra je bent ingelogd.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Log in om samen aan dit kookboek te werken. Je wordt toegevoegd zodra je bent ingelogd.';

  @override
  String get shareViewerJoinedList => 'Gelukt! Je vindt de lijst onder Boodschappen.';

  @override
  String get shareViewerJoinedCookbook => 'Gelukt! Je vindt het bij je kookboeken.';

  @override
  String get shareViewerOwnItem => 'Dit is van jou. Je hebt het al.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Samenwerken aan kookboeken vereist een abonnement.';

  @override
  String get shareViewerOwnerLapsed => 'Het abonnement van de eigenaar is niet meer actief, dus dit kookboek kan nu niet worden gedeeld.';

  @override
  String get shareViewerNotCollab => 'Deze link is een eenmalige kopie, geen live uitnodiging.';

  @override
  String get shareViewerJoinFailed => 'Deelnemen mislukt. Probeer het opnieuw.';

  @override
  String get familyJoinWithCodeOrLink => 'Deelnemen met code of link';

  @override
  String get familySignInToUse => 'Log in om een gezin aan te maken of eraan deel te nemen.';

  @override
  String get familyInviteMember => 'Gezinslid uitnodigen';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Uitnodigen voor $familyName';
  }

  @override
  String get familyInviteSheetBody => 'Laat ze deze code scannen met de camera van hun telefoon, of stuur ze de link. Ze kunnen de link of code ook plakken via Gezin → Deelnemen met code of link.';

  @override
  String get familyInviteCode => 'Uitnodigingscode';

  @override
  String get familyInviteLink => 'Uitnodigingslink';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog $count plekken vrij',
      one: 'Nog 1 plek vrij',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'Je gezin is vol';

  @override
  String familyFullOwnerBody(int max) {
    return 'Alle $max plekken zijn bezet. Verwijder een lid of upgrade je abonnement om iemand nieuw uit te nodigen.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'Alle $max plekken zijn bezet. Vraag de eigenaar van het gezin om ruimte te maken.';
  }

  @override
  String get familyAloneHint => 'Er doet nog niemand anders mee. Nodig iemand uit om te beginnen met delen.';

  @override
  String get familyYou => 'Jij';

  @override
  String get familyPantrySwitch => 'Mijn voorraadkast delen met het gezin';

  @override
  String get familyPantryHint => 'Iedereen die dit aanzet, gebruikt één voorraadkast: wat de een toevoegt of opmaakt, zien de anderen.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Delen de voorraadkast: $names';
  }

  @override
  String get familyPantryNobody => 'Nog niemand deelt zijn voorraadkast.';

  @override
  String get familyPantryOn => 'Je voorraadkast is nu de gezinsvoorraadkast.';

  @override
  String get familyPantryOff => 'Je voorraadkast is weer van jou, met een kopie van wat er in de gezinsvoorraadkast stond.';

  @override
  String get familyPantryFailed => 'Het delen van de voorraadkast kon niet worden gewijzigd. Probeer het opnieuw.';

  @override
  String get pantryFamilyShared => 'Dit is de voorraadkast van je gezin: wijzigingen hier ziet iedereen die hem deelt.';

  @override
  String get familyErrorSubscription => 'Je hebt een Premium-abonnement nodig om een gezin aan te maken.';

  @override
  String get familyErrorFull => 'Dit gezin is vol.';

  @override
  String get familyErrorAlreadyInFamily => 'Je zit al in een gezin. Verlaat het eerst om aan een ander deel te nemen.';

  @override
  String get familyErrorInvalidCode => 'Die uitnodigingscode is niet geldig. Controleer hem of vraag om een nieuwe link.';

  @override
  String get familyJoinScreenTitle => 'Gezinsuitnodiging';

  @override
  String familyJoinPrompt(String familyName) {
    return 'Deelnemen aan $familyName?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name heeft je uitgenodigd om kookboeken, boodschappenlijsten en maaltijdplannen te delen.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return 'Deelnemen aan het gezin met uitnodigingscode $code?';
  }

  @override
  String get familyJoinSignIn => 'Log in om deel te nemen aan dit gezin. Je doet mee zodra je bent ingelogd.';

  @override
  String get familyJoinConfirm => 'Deelnemen aan gezin';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'Je zit al in $familyName.';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'Je zit al in $familyName. Verlaat dat gezin eerst om aan dit gezin deel te nemen.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return '$familyName is vol ($max van $max leden). Vraag de eigenaar om iemand te verwijderen of het abonnement te upgraden.';
  }

  @override
  String get familyJoinOpenFamily => 'Gezin openen';

  @override
  String get familyJoinInvalid => 'Deze gezinsuitnodiging is niet meer geldig';

  @override
  String get familyJoinInvalidHint => 'De uitnodigingscode is misschien gewijzigd. Vraag om een nieuwe link of plak een andere.';

  @override
  String get importLinksNotSaved => 'koppelingen tussen recepten konden niet worden opgeslagen';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'recepten',
      one: 'recept',
    );
    return '$imported van $total $_temp0 geïmporteerd, $failed mislukt';
  }

  @override
  String get importDuplicateCheckFailed => 'duplicaten konden niet worden gecontroleerd';

  @override
  String scanProductFrom(String brand) {
    return 'Gescand product van $brand';
  }

  @override
  String get scanProductNoName => 'Dit product heeft geen naam om aan de boodschappenlijst toe te voegen.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gebruikt in $count recepten',
      one: 'Gebruikt in 1 recept',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s konden niet worden gedownload',
      one: '1 foto kon niet worden gedownload',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return '$selected van $total geselecteerd';
  }

  @override
  String get communityPublishUnderReview => 'Je publicatie wordt beoordeeld. Ze is zichtbaar zodra ze is goedgekeurd.';

  @override
  String communityTagsSelected(int count, int max) {
    return '$count/$max tags geselecteerd';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s zijn door de moderatie geweigerd en weggelaten bij:',
      one: '1 foto is door de moderatie geweigerd en weggelaten bij:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Sommige foto\'s zijn niet geüpload';

  @override
  String get communityPublishPhotosFailedBody => 'Er is niets gepubliceerd. Deze recepten hebben foto\'s die niet konden worden geüpload:';

  @override
  String get communityRetryFailedPhotos => 'Mislukte foto\'s opnieuw proberen';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Uploadlimiet bereikt. Verder over $seconds seconden',
      one: 'Uploadlimiet bereikt. Verder over 1 seconde',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Er wordt nog een andere upload verwerkt. Probeer het over een paar minuten opnieuw.';

  @override
  String get communityPublishDailyLimit => 'Hiermee ga je over de uploadlimiet voor foto\'s van vandaag. Probeer het morgen opnieuw of publiceer zonder foto\'s.';

  @override
  String get communityFeedLoadMoreFailed => 'Kon niet meer laden';

  @override
  String get notifDownloadsOffer => 'Meld me downloads';

  @override
  String get notifDownloadsOn => 'Je krijgt een melding als iemand het downloadt.';

  @override
  String get notifPermissionDenied => 'Meldingen voor Recipe Spellbook staan uit. Zet ze aan in de instellingen van je apparaat.';

  @override
  String get notifPushUnavailable => 'Dit apparaat kon niet worden aangemeld voor meldingen. Probeer het later opnieuw.';

  @override
  String get signInFailed => 'Inloggen is mislukt. Probeer het opnieuw.';

  @override
  String get signInTransferExpired => 'De aanmelding van je andere apparaat is verlopen. Log opnieuw in op dit apparaat.';

  @override
  String get paywallPurchasePending => 'Je aankoop wordt verwerkt. Premium wordt ontgrendeld zodra de store deze bevestigt.';

  @override
  String get syncNotInPlan => 'Cloudsynchronisatie zit niet in je abonnement';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items konden niet op dit apparaat worden opgeslagen.',
      one: '1 item kon niet op dit apparaat worden opgeslagen.',
    );
    return '$_temp0 Voer binnen een dag dezelfde code opnieuw in om het nog eens te proberen.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Back-up opgeslagen, maar er ontbreken $count foto\'s in.',
      one: 'Back-up opgeslagen, maar er ontbreekt 1 foto in.',
    );
    return '$_temp0 Foto\'s die alleen in de cloud staan, hebben een internetverbinding nodig. Maak verbinding en maak de back-up opnieuw om ze mee te nemen.';
  }

  @override
  String get deleteAllDataAccountFailed => 'Je account kon niet worden verwijderd, dus er is niets verwijderd. Controleer je internetverbinding en probeer het opnieuw.';

  @override
  String get addRecipeSheetTitle => 'Recept toevoegen';

  @override
  String get addRecipeSheetSubtitle => 'Plak een link van Instagram, TikTok, een website of waar dan ook.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return '$platform-link';
  }

  @override
  String get addRecipeSheetLinkHint => 'Plak een receptlink…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Link plakken vanaf klembord';

  @override
  String get addRecipeSheetImportFromLink => 'Recept importeren via link';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Importeren van $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Recept importeren';

  @override
  String get addRecipeSheetOtherWay => 'of op een andere manier';

  @override
  String get addRecipeSheetPhoto => 'Foto';

  @override
  String get addRecipeSheetPasteText => 'Tekst plakken';

  @override
  String get addRecipeSheetAi => 'AI';

  @override
  String get addRecipeSheetScan => 'Scannen';

  @override
  String get addRecipeSheetHowToImport => 'Zo importeer je';

  @override
  String get addRecipeSheetTypeItIn => 'Zelf intypen';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Recept ophalen van $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'Niets om te plakken. Kopieer eerst een receptlink.';

  @override
  String get addRecipePasteLinkFirst => 'Plak eerst een receptlink.';

  @override
  String get addRecipeNotALink => 'Dat lijkt geen receptlink. Plak een link die begint met https://, of gebruik hieronder ‘Tekst plakken’.';

  @override
  String get addRecipeNoRecipeInJson => 'We konden geen recept uit die JSON lezen. Gebruik voor recepten van een AI hieronder de optie ‘AI’.';

  @override
  String get addRecipeInvalidJson => 'Dat lijkt op receptgegevens, maar het is geen geldige JSON. Kopieer alles en probeer het opnieuw.';

  @override
  String get addRecipeNoRecipeInText => 'We konden geen recept vinden in die tekst. Gebruik voor lange recepten hieronder ‘Tekst plakken’.';

  @override
  String get addRecipeLinkUnreachable => 'Kon die link niet bereiken. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get addRecipeLinkNeedsLogin => 'Voor die pagina moet je inloggen, dus we kunnen hem niet lezen. Probeer een openbare link.';

  @override
  String get addRecipeLinkNotFound => 'Die link kon niet worden gevonden. Controleer de URL nog eens.';

  @override
  String get addRecipeLinkUnreadable => 'We konden geen recept uit die link lezen. Probeer een andere link, of plak de recepttekst hieronder.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Toegevoegd aan boodschappenlijst: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'Toevoegen aan boodschappenlijst mislukt: $error';
  }

  @override
  String get paywallHeadline => 'Synchroniseer recepten, kookboeken\nen meer met je gezin';

  @override
  String get recipeEnhanceWithAi => 'Verbeteren met AI';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Vereist $tier of hoger';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'Deze functie vereist $tier of hoger. Upgrade om $feature en meer te gebruiken.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Makerspagina';

  @override
  String get gatedFeatureCustomDomain => 'Eigen domein';

  @override
  String get storageLimitReachedTitle => 'Opslaglimiet bereikt';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'Je hebt $used MB van je $limit gebruikt. Verwijder wat foto\'s of upgrade voor meer opslag.';
  }

  @override
  String get familySheetPermCanEdit => 'Kan bewerken';

  @override
  String get familySheetPermCanEditDesc => 'Recepten toevoegen & bewerken';

  @override
  String get familySheetPermViewOnly => 'Alleen bekijken';

  @override
  String get familySheetPermViewOnlyDesc => 'Kan niets wijzigen';

  @override
  String get familySheetPermEditItems => 'Items bewerken';

  @override
  String get familySheetPermEditItemsDesc => 'Toevoegen, verwijderen & afvinken';

  @override
  String get familySheetPermCheckItems => 'Items afvinken';

  @override
  String get familySheetPermCheckItemsDesc => 'Alleen items afvinken';

  @override
  String get familySheetCollaborateLive => 'Live samenwerken';

  @override
  String get familySheetInviteViewCookbook => 'Nodig mensen uit om dit kookboek te bekijken';

  @override
  String get familySheetInviteEditCookbook => 'Nodig mensen uit om dit kookboek te bekijken of te bewerken';

  @override
  String get familySheetCookbookNeedsPlan => 'Live samenwerken aan kookboeken vereist een abonnement. Boodschappenlijsten delen is gratis.';

  @override
  String get familySheetPeopleWithAccess => 'Mensen met toegang';

  @override
  String get familySheetInviteWithLink => 'Uitnodigen met een link';

  @override
  String get familySheetCreateInviteLink => 'Uitnodigingslink maken';

  @override
  String get familySheetSendCopy => 'Een kopie sturen';

  @override
  String get familySheetSendCopySubtitle => 'Een eenmalige momentopname die ze kunnen importeren (verloopt na 24 uur)';

  @override
  String get familySheetInviteCopied => 'Uitnodigingslink gekopieerd. Stuur hem naar wie je maar wilt.';

  @override
  String get familySheetAnyoneCanJoin => 'Iedereen met deze link kan meedoen';

  @override
  String get enhanceCopied => 'Gekopieerd! Plak het in ChatGPT, Claude of een andere AI.';

  @override
  String get enhanceRecipeUpdated => 'Recept bijgewerkt.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'Kon het recept niet bijwerken: $error';
  }

  @override
  String get enhanceBackToEdit => 'Terug naar bewerken';

  @override
  String get enhanceLoadFailed => 'Kon dit recept niet laden.';

  @override
  String get enhanceIntroTitle => 'Ruim dit recept op met een AI naar keuze';

  @override
  String get enhanceIntroBody => 'De AI voegt kopjes toe, zet de exacte hoeveelheden in elke stap en maakt de opmaak netjes, zonder je ingrediënten of werkwijze te veranderen. Je foto\'s, beoordeling en notities blijven bewaard.';

  @override
  String get enhanceStep1Title => 'Kopieer je recept + de instructies';

  @override
  String get enhanceCopyButton => 'Recept + prompt kopiëren';

  @override
  String get enhanceStep2Title => 'Plak het in ChatGPT, Claude of een andere AI';

  @override
  String get enhanceStep2Body => 'De AI geeft bijgewerkte recept-JSON terug. Kopieer die JSON.';

  @override
  String get enhanceStep3Title => 'Plak de JSON van de AI hier terug';

  @override
  String get enhancePreviewChanges => 'Wijzigingen bekijken';

  @override
  String get enhanceAccept => 'Accepteren & recept bijwerken';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count secties',
      one: '+1 sectie',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Ingrediënten $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Stappen $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Gang toegevoegd';

  @override
  String get enhanceCategoryAdded => 'Categorie toegevoegd';

  @override
  String get enhanceFormattingRefined => 'Opmaak verbeterd';

  @override
  String get enhanceWhatChanged => 'Wat er is veranderd';

  @override
  String get enhanceIngredientCountWarning => 'Let op: het aantal ingrediënten is veranderd. Controleer voor het accepteren of er niets is weggevallen.';

  @override
  String get enhanceResult => 'Resultaat';

  @override
  String get enhanceCompare => 'Vergelijken';

  @override
  String get enhanceAdded => 'Toegevoegd';

  @override
  String get enhanceRemoved => 'Verwijderd';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten gevonden',
      one: '1 recept gevonden',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Kopieer deze prompt, plak hem samen met je recept in een AI (ChatGPT, Claude, Gemini) en plak het antwoord hieronder.';

  @override
  String get aiWeirdFormatTip => 'Heb je recepten in een vreemd formaat? Plak ze met deze prompt in een gratis AI (ChatGPT, Claude, enz.) en die zet ze voor je om. Werkt met spreadsheets, e-mails, screenshots en meer!';

  @override
  String get aiPasteResponseTitle => 'AI-antwoord plakken';

  @override
  String get aiTipsBody => 'Werkt met elke AI. Je kunt ook een foto van een recept maken en die met de prompt plakken. Als de JSON fouten bevat, vraag de AI dan om ze te verbeteren.';

  @override
  String get nutriSheetReviewTitle => 'Voedingswaarden controleren';

  @override
  String get nutriSheetReviewHint => 'Tik hieronder op ingrediënten om hun USDA-koppeling te wijzigen of waarden handmatig in te voeren.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return '$count handmatig bewerkt';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count kcal';
  }

  @override
  String get nutritionCalUnit => 'kcal';

  @override
  String get nutriSheetTapIngredientHint => 'Tik op een ingrediënt om de USDA-koppeling te wijzigen of voedingswaarden handmatig in te voeren.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count resultaten gevonden',
      one: '1 resultaat gevonden',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count kcal per portie';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Gekoppeld recept';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten gekoppeld',
      one: '1 recept gekoppeld',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '$count kcal totaal';
  }

  @override
  String get nutriSheetNoData => 'Geen voedingswaarden';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Voedingswaarden uit $recipe';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Voedingswaarden uit gekoppeld recept';

  @override
  String get nutriSheetNoDataOpenRecipe => 'Geen voedingswaarden. Open eerst het recept om ze te berekenen.';

  @override
  String get nutriSheetRecipeScale => 'Hoeveelheid recept';

  @override
  String get nutriSheetRecipeScaleHint => 'Hoeveel van het gekoppelde recept gebruikt dit ingrediënt?';

  @override
  String get nutritionFactsTitle => 'Voedingswaarden';

  @override
  String get recipeEditDetailedNutrition => 'Uitgebreide voedingswaarden';

  @override
  String get listGenExitBody => 'Weet je zeker dat je de boodschappenlijstgenerator wilt verlaten? Niet-opgeslagen wijzigingen gaan verloren.';

  @override
  String get listGenChooseLinked => 'Gekoppelde recepten kiezen';

  @override
  String get listGenChooseLinkedBody => 'Sommige ingrediënten zijn gekoppeld aan meerdere recepten. Kies welke je wilt opnemen.';

  @override
  String get listGenSelectIngredients => 'Ingrediënten selecteren';

  @override
  String get listGenReviewAdd => 'Controleren & toevoegen';

  @override
  String listGenInRecipe(String recipe) {
    return 'in $recipe';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Gekoppeld aan $count recepten. Kies wat je wilt opnemen:',
      one: 'Gekoppeld aan 1 recept. Kies wat je wilt opnemen:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'ingrediënten',
      one: 'ingrediënt',
    );
    return '$selected/$total $_temp0';
  }

  @override
  String get listGenLinkedBadge => 'gekoppeld';

  @override
  String get listGenPantryBadge => 'voorraad';

  @override
  String listGenSeeBelow(String title) {
    return 'Zie ‘$title’ hieronder';
  }

  @override
  String get shoppingSharingStopped => 'Delen gestopt';

  @override
  String get shoppingStopSharingOnly => 'Alleen delen stoppen';

  @override
  String get shoppingShopOnInstacart => 'Winkelen bij Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return '$name verwijderd';
  }

  @override
  String get exportLinkedTitle => 'Gekoppelde recepten exporteren?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit recept heeft $count gekoppelde recepten:',
      one: 'Dit recept heeft 1 gekoppeld recept:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'Wil je ze meenemen in de export, zodat de koppelingen bij het importeren behouden blijven?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Alleen $title';
  }

  @override
  String get exportLinkedAll => 'Alles exporteren';

  @override
  String get pdfLinkedRecipes => 'Gekoppelde recepten';

  @override
  String taxonomyCourseExists(String name) {
    return 'Gang ‘$name’ bestaat al';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'Categorie ‘$name’ bestaat al';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Fout bij aanmaken: $error';
  }

  @override
  String get shareViewerLiveCollab => 'live samenwerken';

  @override
  String get shareViewerAddedToLists => 'Toegevoegd aan je lijsten';

  @override
  String get cookbookPeopleTitle => 'Mensen in dit kookboek';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ nog $count stappen',
      one: '+ nog 1 stap',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Ingelogd als $name';
  }

  @override
  String get authSignedOut => 'Uitgelogd';

  @override
  String get accountStatFollowers => 'volgers';

  @override
  String get accountStatFollowing => 'volgend';

  @override
  String get settingsSwitchedToImported => 'Overgeschakeld naar geïmporteerd kookboek';

  @override
  String get resetFailedNothingDeleted => 'Resetten mislukt: er zijn geen gegevens verwijderd.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected van $total';
  }

  @override
  String get platformStripSemantics => 'Werkt met Instagram, TikTok, YouTube, Pinterest en elke receptwebsite';

  @override
  String get previewRecipeTitle => 'Oma\'s beroemde chocoladetaart';

  @override
  String get previewRecipeIngredients => '250 g bloem, 200 g suiker, 3 eieren';

  @override
  String get previewIngredientFlour => '• 250 g tarwebloem';

  @override
  String get previewIngredientVanilla => '• 1 tl vanille-extract';

  @override
  String get themePreviewRecipe => 'Butter chicken';

  @override
  String get themePreviewPrimary => 'Primair';

  @override
  String get themePreviewSecondary => 'Secundair';

  @override
  String get nutriSheetEditedStatus => 'Handmatig bewerkt';

  @override
  String get nutriSheetZeroWater => 'Water, geen calorieën';

  @override
  String get nutriSheetZeroBones => 'Botten voor bouillon, worden niet gegeten';

  @override
  String get nutriSheetZeroNotEaten => 'Wordt niet gegeten, geen calorieën';

  @override
  String get nutriSheetZeroToTaste => 'Naar smaak, te weinig om te tellen';

  @override
  String get nutriSheetZeroPinch => 'Een snufje, te weinig om te tellen';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: geen voedingswaarden';
  }

  @override
  String get productReportMismatch => 'Klopt het niet met het etiket? Bekijken of verbeteren';

  @override
  String get clipScreenTitle => 'Recept uit je browser';

  @override
  String get clipChooseCookbookTitle => 'In welk kookboek opslaan?';

  @override
  String get clipChooseCookbookMessage => 'Kies het kookboek voor het recept uit je browser.';

  @override
  String get clipNoCookbook => 'Er is geen kookboek om het recept in op te slaan. Maak er een aan en sla het recept daarna opnieuw op.';

  @override
  String get webClipperGuideTitle => 'Webclipper';

  @override
  String get webClipperGuideSubtitle => 'Sla recepten uit Chrome, Edge, Brave of Firefox op met één klik';

  @override
  String get webClipperStep1Title => 'Voeg de extensie toe';

  @override
  String get webClipperStep1Desc => 'Installeer de Recipe Spellbook Web Clipper in Chrome, Edge, Brave of Firefox op je computer.';

  @override
  String get webClipperStep2Title => 'Open een recept';

  @override
  String get webClipperStep2Desc => 'Ga in die browser naar een willekeurige receptpagina.';

  @override
  String get webClipperStep3Title => 'Klik op Save';

  @override
  String get webClipperStep3Desc => 'Klik op de Recipe Spellbook-knop in de werkbalk en daarna op Save. Of klik met de rechtermuisknop op de pagina en kies ‘Save to Recipe Spellbook’.';

  @override
  String get webClipperStep4Title => 'Controleer en sla op';

  @override
  String get webClipperStep4Desc => 'Laat de browser Recipe Spellbook openen, kies een kookboek en sla het recept op vanuit het voorbeeld.';

  @override
  String get webClipperTip => 'Werkt met de Recipe Spellbook-app voor Windows en Mac. De extensie leest een pagina alleen als je klikt en stuurt niets naar een server.';

  @override
  String get webClipperGetExtension => 'Extensie downloaden';

  @override
  String get videoImportFromDescription => 'Uit de videobeschrijving';

  @override
  String get videoImportFromCaptions => 'Uit de ondertiteling';

  @override
  String get videoImportCheckText => 'Gelezen uit de tekst van de video. Controleer de ingrediënten en stappen voordat je opslaat.';

  @override
  String get videoImportNoRecipeTitle => 'Geen geschreven recept gevonden';

  @override
  String get videoImportNoRecipeBody => 'De videobeschrijving noemt geen ingrediënten. De AI-import kan de tekst van de video lezen en er een recept van maken.';

  @override
  String get videoImportUseAi => 'AI-import gebruiken';

  @override
  String get videoImportNoRecipe => 'Geen recept gevonden in de beschrijving of ondertiteling van deze video.';

  @override
  String get videoImportUnavailable => 'Deze video is privé, verwijderd of niet beschikbaar.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform beperkt op dit moment het aantal verzoeken. Probeer het over een paar minuten opnieuw.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'Kon $platform niet bereiken. Controleer je internetverbinding en probeer het opnieuw.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform deed er te lang over om te antwoorden. Probeer het opnieuw.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform liet de app deze video niet lezen. Kopieer de beschrijving en gebruik daarna Tekst plakken.';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram heeft het bijschrift van dit bericht niet gedeeld. Open het bericht, kopieer het bijschrift en gebruik daarna Tekst plakken.';

  @override
  String get videoImportUnreadable => 'Kon de pagina van deze video niet lezen. Probeer het later opnieuw, of kopieer de beschrijving en gebruik Tekst plakken.';

  @override
  String get aiVideoTextIncluded => 'De tekst van de video wordt samen met de prompt gekopieerd. Plak beide in je AI-chat en plak het antwoord hieronder.';

  @override
  String get plannedServingsHeading => 'Voor hoeveel personen';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count personen',
      one: '1 persoon',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Porties volgens recept';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'Volgens recept: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'Voor $count';
  }

  @override
  String get plannedServingsSaveUsual => 'Als standaard opslaan';

  @override
  String get plannedServingsUsual => 'Standaard';

  @override
  String get plannedServingsFewer => 'Minder personen';

  @override
  String get plannedServingsMore => 'Meer personen';

  @override
  String get settingsHouseholdServings => 'Huishoudgrootte';

  @override
  String get settingsHouseholdServingsUnset => 'De porties van elk recept';

  @override
  String get settingsHouseholdServingsHint => 'Nieuwe maaltijden in de planner beginnen bij dit aantal personen, en hun boodschappenlijsten schalen mee.';

  @override
  String get cookbookUpdateAvailable => 'Update beschikbaar';

  @override
  String get cookbookUpdateBannerBody => 'De maker heeft dit kookboek gewijzigd sinds je het hebt gedownload.';

  @override
  String get cookbookUpdateReview => 'Bekijken';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return '“$name” bijwerken';
  }

  @override
  String get cookbookUpdateChecking => 'Wijzigingen controleren…';

  @override
  String get cookbookUpdateLoadFailed => 'De update kon niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get cookbookUpdateUpToDate => 'Dit kookboek is al bijgewerkt.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nieuwe recepten',
      one: '1 nieuw recept',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gewijzigde recepten',
      one: '1 gewijzigd recept',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten verwijderd door de maker',
      one: '1 recept verwijderd door de maker',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'Nieuwe titel of beschrijving van de maker';

  @override
  String get cookbookUpdateWillUpdate => 'Wordt bijgewerkt naar de nieuwe versie';

  @override
  String get cookbookUpdateYoursDiffers => 'Jouw kopie heeft eigen wijzigingen';

  @override
  String get cookbookUpdateKeepMine => 'Mijne houden';

  @override
  String get cookbookUpdateUseNew => 'Nieuwe versie gebruiken';

  @override
  String get cookbookUpdateRemovedHint => 'Vink aan welke naar de prullenbak moeten. De rest blijft in je kookboek.';

  @override
  String get cookbookUpdateApply => 'Kookboek bijwerken';

  @override
  String get cookbookUpdateSkip => 'Deze update overslaan';

  @override
  String get cookbookUpdateApplying => 'Kookboek wordt bijgewerkt…';

  @override
  String cookbookUpdateDone(String name) {
    return '“$name” is bijgewerkt';
  }

  @override
  String get cookbookUpdateFailed => 'De update kon niet worden opgeslagen. Er is niets in je kookboek veranderd.';

  @override
  String get widgetTodaysMealsTitle => 'Maaltijden van vandaag';

  @override
  String get widgetTodaysMealsEmpty => 'Niets gepland vandaag';

  @override
  String get widgetTodaysMealsDescription => 'De maaltijden die voor vandaag gepland zijn. Tik op een maaltijd om het recept te openen.';

  @override
  String get widgetShoppingListTitle => 'Boodschappenlijst';

  @override
  String get widgetShoppingListEmpty => 'Je lijst is leeg';

  @override
  String get widgetShoppingListDescription => 'Wat je nog moet kopen van je boodschappenlijst.';

  @override
  String get pantryCookTitle => 'Wat kan ik maken?';

  @override
  String get pantryCookHomeEmpty => 'Voeg toe wat je in je voorraadkast hebt en zie welke recepten je kunt koken';

  @override
  String get pantryCookHomeSetUp => 'Items toevoegen';

  @override
  String get pantryCookHomeOpen => 'Recepten bekijken';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count direct te maken',
      one: '1 direct te maken',
      zero: 'Nog niets direct te maken',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missen nog 1 of 2 dingen',
      one: '1 mist nog 1 of 2 dingen',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in je voorraadkast',
      one: '1 item in je voorraadkast',
      zero: 'Je voorraadkast is leeg',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten gebruiken ze',
      one: '1 recept gebruikt ze',
      zero: 'Nog geen recepten gebruiken ze',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Voorraadkast bewerken';

  @override
  String get pantryCookEmptyTitle => 'Wat zit er in je voorraadkast?';

  @override
  String get pantryCookEmptyBody => 'Voeg toe wat je in huis hebt en zie welke van je recepten je nu kunt koken en wat je voor de rest nog mist.';

  @override
  String get pantryCookFilterAll => 'Alle';

  @override
  String get pantryCookFilterReady => 'Direct te maken';

  @override
  String get pantryCookFilterFew => '1 tot 2 missen';

  @override
  String get pantryCookAllCourses => 'Alle gangen';

  @override
  String get pantryCookAllCookbooks => 'Alle kookboeken';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count van $total';
  }

  @override
  String get pantryCookNoResults => 'Nog geen recepten gebruiken je voorraadkast';

  @override
  String get pantryCookNoResultsHint => 'Voeg nog een paar dingen toe die je hebt om hier recepten te zien.';

  @override
  String get pantryCookNoFilterResults => 'Geen recepten voor deze filters';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered van $total in je voorraadkast';
  }

  @override
  String get pantryCookMissingLabel => 'Mist:';

  @override
  String pantryCookHaveIt(String item) {
    return 'Heb je $item? Tik om het aan je voorraadkast toe te voegen';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return '+$count meer';
  }

  @override
  String get pantryCookAddMissing => 'Ontbrekende toevoegen';

  @override
  String get pantryCookAddMissingTooltip => 'Ontbrekende op de boodschappenlijst zetten';

  @override
  String pantryCookAddedToPantry(String item) {
    return '$item toegevoegd aan je voorraadkast';
  }

  @override
  String get pantryCookRecentlyBought => 'Onlangs gekocht';

  @override
  String get pantryCookAddAll => 'Alles toevoegen';

  @override
  String get pantryCookAlwaysHave => 'Altijd in huis';

  @override
  String get pantryCookAlwaysHaveHint => 'Tellen in geen enkel recept mee, dus ze ontbreken nooit.';

  @override
  String get pantryCookAddBasicHint => 'Basisproduct toevoegen';

  @override
  String get pantryCookPaletteSubtitle => 'Recepten die je kunt koken met wat je hebt';

  @override
  String get pantryCookSeeRecipes => 'Bekijk wat je kunt maken';

  @override
  String get dinnerTitle => 'Wat eten we vanavond?';

  @override
  String get dinnerShowOthers => 'Andere tonen';

  @override
  String get dinnerPlannerSuggestions => 'Suggesties';

  @override
  String get dinnerReasonAllInPantry => 'Alles in je voorraadkast';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Een favoriet die je al $weeks weken niet hebt gemaakt',
      one: 'Een favoriet die je al 1 week niet hebt gemaakt',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'Een van je favorieten';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nog maar $count dingen te kopen',
      one: 'Nog maar 1 ding te kopen',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Snel: $minutes min';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weken geleden voor het laatst gemaakt',
      one: '1 week geleden voor het laatst gemaakt',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weken niet geopend',
      one: '1 week niet geopend',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Beoordeeld met $stars sterren',
      one: 'Beoordeeld met 1 ster',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Nog niet geprobeerd';

  @override
  String get dinnerReasonFromLibrary => 'Uit je kookboeken';

  @override
  String get pantryNowTitle => 'Nu in huis';

  @override
  String get pantryNowHint => 'Wat je nu hebt. Maak het leeg na het boodschappen doen en voeg toe wat je kocht.';

  @override
  String get pantryClearNow => 'Alles wissen';

  @override
  String get pantryClearNowTitle => 'Alles wissen wat nu in huis is?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dit verwijdert $count items. Je lijst Altijd in huis blijft.',
      one: 'Dit verwijdert 1 item. Je lijst Altijd in huis blijft.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden toegevoegd',
      one: 'Gisteren toegevoegd',
      zero: 'Vandaag toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken geleden toegevoegd',
      one: '1 week geleden toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dagen geleden ingevroren',
      one: 'Gisteren ingevroren',
      zero: 'Vandaag ingevroren',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken geleden ingevroren',
      one: '1 week geleden ingevroren',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'In de vriezer';

  @override
  String get pantryTakeOutOfFreezer => 'Uit de vriezer halen';

  @override
  String get pantryMakeAlwaysHave => 'Naar Altijd in huis';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return '$item staat nu bij Altijd in huis';
  }

  @override
  String get pantryFreezerSection => 'Vriezer';

  @override
  String get pantryStillHaveTitle => 'Heb je deze nog?';

  @override
  String get pantryStillHaveHint => 'Deze zijn waarschijnlijk op of bedorven. Houd wat je nog hebt.';

  @override
  String get pantryKeep => 'Houden';

  @override
  String get pantryRemoveThese => 'Deze verwijderen';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items om te controleren',
      one: '1 item om te controleren',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Veelgebruikte ingrediënten toevoegen';

  @override
  String get pantryCommonTitle => 'Veelgebruikte ingrediënten';

  @override
  String get pantryCommonHint => 'Vink aan wat je in de keuken hebt en voeg alles in één keer toe.';

  @override
  String get pantryCommonAlwaysHint => 'Altijd in huis: telt nooit als ontbrekend. Ideaal voor bloem, kruiden en olie.';

  @override
  String get pantryCommonNowHint => 'Nu in huis: telt tot het op is. Ideaal voor vers eten.';

  @override
  String get pantryCommonSelectAll => 'Alles selecteren';

  @override
  String get pantryCommonSelectNone => 'Niets selecteren';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrediënten toevoegen',
      one: '1 ingrediënt toevoegen',
      zero: 'Toevoegen',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingrediënten toegevoegd',
      one: '1 ingrediënt toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Bloem en bakken';

  @override
  String get pantryPackSpices => 'Specerijen en kruiden';

  @override
  String get pantryPackHerbs => 'Gedroogde kruiden';

  @override
  String get pantryPackOils => 'Olie en azijn';

  @override
  String get pantryPackSauces => 'Sauzen en smaakmakers';

  @override
  String get pantryPackGrains => 'Rijst, granen en pasta';

  @override
  String get pantryPackCanned => 'Blikken en bouillon';

  @override
  String get pantryPackFridge => 'Koelkastbasis';

  @override
  String get pantryPackFresh => 'Verse basis';

  @override
  String get pantryMoveToNow => 'Naar Nu in huis';

  @override
  String get moreKitchen => 'Keuken';

  @override
  String get moreMyPantrySubtitle => 'Wat je nu hebt en altijd in huis hebt';

  @override
  String get faqPantryTitle => 'Zo gebruik je je voorraadkast';

  @override
  String get faqPantrySubtitle => 'Houd bij wat je hebt en zie wat je kunt koken';

  @override
  String get faqPantryStep1Title => 'Open je voorraadkast';

  @override
  String get faqPantryStep1Desc => 'Tik onderaan op Meer en dan op Mijn voorraadkast. Wat kan ik maken? staat er direct boven, en ook op het beginscherm.';

  @override
  String get faqPantryStep2Title => 'Voeg toe wat je hebt';

  @override
  String get faqPantryStep2Desc => 'Typ wat je hebt en tik op het vinkje. Voeg er meerdere tegelijk toe met komma\'s, zoals eieren, melk, boter.';

  @override
  String get faqPantryStep3Title => 'Voeg veelgebruikte ingrediënten toe';

  @override
  String get faqPantryStep3Desc => 'Tik op Veelgebruikte ingrediënten toevoegen en vink aan wat je hebt, of tik op Alles selecteren voor een hele groep. Kies Altijd in huis voor wat zelden op raakt, zoals bloem en kruiden, of Nu in huis voor vers eten.';

  @override
  String get faqPantryStep4Title => 'Nu in huis en Altijd in huis';

  @override
  String get faqPantryStep4Desc => 'Nu in huis is wat je deze week hebt, met de dag waarop je het toevoegde. Tik op de punaise om het naar Altijd in huis te verplaatsen, of op de sneeuwvlok als het in de vriezer gaat.';

  @override
  String get faqPantryStep4Tip => 'Wat Altijd in huis is, telt nooit als ontbrekend. Recepten die het gebruiken kunnen dus klaar zijn.';

  @override
  String get faqPantryStep5Title => 'Na het boodschappen doen';

  @override
  String get faqPantryStep5Desc => 'Tik op Alles wissen en antwoord Ja, en voeg dan toe wat je kocht. Je lijst Altijd in huis blijft zoals hij is.';

  @override
  String get faqPantryStep6Title => 'Heb je deze nog?';

  @override
  String get faqPantryStep6Desc => 'Na een tijdje vraagt de app naar vers eten: na ongeveer 3 dagen voor vlees, een week voor de meeste groenten. Tik op Houden als je het nog hebt, of verwijder het. Diepvries blijft ongeveer 6 maanden goed.';

  @override
  String get faqPantryStep7Title => 'Zie wat je kunt maken';

  @override
  String get faqPantryStep7Desc => 'Wat kan ik maken? toont je recepten, die je nu meteen kunt maken eerst. Tik op Ontbrekende toevoegen om ze op je boodschappenlijst te zetten.';

  @override
  String get faqPantryQTitle => 'Wat is het verschil tussen Nu in huis en Altijd in huis?';

  @override
  String get faqPantryQSubtitle => 'De twee lijsten in je voorraadkast';

  @override
  String get faqPantryQAnswer => 'Nu in huis is eten dat opraakt, zoals melk, eieren en vlees. De app vraagt er na een tijdje naar, en na het boodschappen doen kun je alles wissen. Altijd in huis is voor wat zelden op raakt, zoals zout, bloem, kruiden en olie. Dat telt nooit als ontbrekend en wordt nooit gewist.';

  @override
  String get pantryHowItWorks => 'Hoe het werkt';

  @override
  String get shoppingPutAway => 'Opbergen';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in je voorraadkast gezet',
      one: '1 item in je voorraadkast gezet',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Van de lijst halen';

  @override
  String get shoppingPutAwayNothing => 'Niets afgevinkts hoort in de voorraadkast';

  @override
  String get guidesTipTitle => 'Nieuw hier?';

  @override
  String get guidesTipBody => 'Korte handleidingen met afbeeldingen laten zien hoe alles werkt.';

  @override
  String get guidesTipOpen => 'Bekijk de handleidingen';

  @override
  String get faqPlanTitle => 'Zo plan je je week en doe je boodschappen';

  @override
  String get faqPlanSubtitle => 'Maaltijden plannen, boodschappenlijst maken, boodschappen opbergen';

  @override
  String get faqPlanStep1Title => 'Open de Planner';

  @override
  String get faqPlanStep1Desc => 'Tik onderaan op Planner. Kies bovenaan een dag en tik op Maaltijd toevoegen.';

  @override
  String get faqPlanStep2Title => 'Kies de maaltijd en het aantal personen';

  @override
  String get faqPlanStep2Desc => 'Kies ontbijt, lunch of diner en voor hoeveel mensen je kookt, en tik dan op een recept. De boodschappenlijst volgt het aantal personen.';

  @override
  String get faqPlanStep3Title => 'Je week in één oogopslag';

  @override
  String get faqPlanStep3Desc => 'Geplande maaltijden staan op hun dag met het aantal porties. Tik erop om het recept te openen.';

  @override
  String get faqPlanStep4Title => 'Maak de boodschappenlijst';

  @override
  String get faqPlanStep4Desc => 'Tik op Boodschappen. Alles wat de recepten nodig hebben staat erop, en wat al in je voorraadkast is blijft uitgevinkt. Tik op Controleren & toevoegen.';

  @override
  String get faqPlanStep4Tip => 'Houd je voorraadkast bij, dan wordt de boodschappenlijst vanzelf korter.';

  @override
  String get faqPlanStep5Title => 'Boodschappen doen';

  @override
  String get faqPlanStep5Desc => 'De lijst is gesorteerd per afdeling. Tik op het rondje naast een item als het in je kar ligt.';

  @override
  String get faqPlanStep6Title => 'Opbergen';

  @override
  String get faqPlanStep6Desc => 'Thuis tik je boven de afgevinkte items op Opbergen. Het eten gaat met de datum van vandaag in je voorraadkast.';

  @override
  String get faqPlanStep7Title => 'Lijst leegmaken';

  @override
  String get faqPlanStep7Desc => 'Tik in de melding op Van de lijst halen om de afgevinkte items weg te halen, of verwijder ze later.';

  @override
  String get faqCommTitle => 'Zo haal je kookboeken uit de community';

  @override
  String get faqCommSubtitle => 'Download gratis kookboeken en deel je eigen';

  @override
  String get faqCommStep1Title => 'Open Community';

  @override
  String get faqCommStep1Desc => 'Tik onderaan op Community en dan op Kookboeken om hele kookboeken te zien in plaats van losse recepten.';

  @override
  String get faqCommStep2Title => 'Download een kookboek';

  @override
  String get faqCommStep2Desc => 'Open een kookboek en tik op Alle recepten downloaden. Tik op Individuele recepten selecteren als je er maar een paar wilt.';

  @override
  String get faqCommStep2Tip => 'Verbetert de maker een kookboek dat je hebt gedownload, dan biedt de app de nieuwe versie aan en houdt je eigen wijzigingen.';

  @override
  String get faqCommStep3Title => 'Kies waar het heen gaat';

  @override
  String get faqCommStep3Desc => 'Tik op het pijltje naast de download om het als Nieuw kookboek op te slaan of aan een Bestaand kookboek toe te voegen.';

  @override
  String get faqCommStep4Title => 'Kijk voor je downloadt';

  @override
  String get faqCommStep4Desc => 'Tik op een recept voor een snelle blik, of op Volledig recept bekijken om alles te zien.';

  @override
  String get faqCommStep5Title => 'Deel je eigen';

  @override
  String get faqCommStep5Desc => 'Tik op Publiceren om een van je kookboeken of recepten met iedereen te delen. Je moet ingelogd zijn.';

  @override
  String get bulkNutritionAction => 'Voedingswaarden berekenen';

  @override
  String get bulkNutritionCookbookSubtitle => 'Vul de voedingswaarden aan voor de recepten in dit kookboek';

  @override
  String get bulkNutritionAllCookbooks => 'Al je kookboeken';

  @override
  String get bulkNutritionLibraryTitle => 'Voedingswaarden voor alle recepten berekenen';

  @override
  String get bulkNutritionLibrarySubtitle => 'Vul de voedingswaarden aan in al je kookboeken';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten hebben nog geen voedingswaarden',
      one: '1 recept heeft nog geen voedingswaarden',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten hebben al voedingswaarden',
      one: '1 recept heeft al voedingswaarden',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Daarvan zijn er $count met de hand ingevoerd of met het recept meegekomen',
      one: 'Daarvan is er 1 met de hand ingevoerd of met het recept meegekomen',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'Er zijn geen recepten om te berekenen.';

  @override
  String get bulkNutritionOnlyMissing => 'Alleen recepten zonder voedingswaarden';

  @override
  String get bulkNutritionOnlyMissingHint => 'Voedingswaarden die er al zijn, blijven zoals ze zijn.';

  @override
  String get bulkNutritionAll => 'Alle recepten';

  @override
  String get bulkNutritionAllHint => 'Berekent elk recept opnieuw en vervangt de voedingswaarden, ook die met de hand zijn ingevoerd.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Recept $current van $total wordt berekend';
  }

  @override
  String get bulkNutritionStop => 'Stoppen';

  @override
  String get bulkNutritionStopped => 'Gestopt. De recepten die al berekend waren, zijn opgeslagen.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten berekend',
      one: '1 recept berekend',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten overgeslagen',
      one: '1 recept overgeslagen',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Inclusief $count subrecepten uit andere kookboeken',
      one: 'Inclusief 1 subrecept uit een ander kookboek',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Bij $count recepten is minder dan 70% van de ingrediënten herkend',
      one: 'Bij 1 recept is minder dan 70% van de ingrediënten herkend',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten konden niet worden berekend',
      one: '1 recept kon niet worden berekend',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'Geen ingrediënten';

  @override
  String get bulkNutritionNoMatch => 'Geen enkel ingrediënt herkend';

  @override
  String get pressBackAgainToExit => 'Druk nogmaals op Terug om af te sluiten';

  @override
  String get mealPlanNextWeekend => 'Volgend weekend';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Staat al in je maaltijdplan: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'Volledig recept bekijken';

  @override
  String plannerDateRange(String start, String end) {
    return '$start t/m $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'Dit verwijdert alle maaltijden die van $start tot en met $end gepland zijn. Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Deze lijst is gedeeld met $count personen. Als je hem verwijdert, stopt de synchronisatie voor iedereen.',
      one: 'Deze lijst is gedeeld met 1 persoon. Als je hem verwijdert, stopt de synchronisatie voor iedereen.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'Uit je voorraadkast: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Timer stoppen';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Timer van $duration starten';
  }

  @override
  String durationSeconds(int count) {
    return '$count sec';
  }

  @override
  String get notifChannelCookingTimers => 'Kookwekkers';

  @override
  String get notifChannelCookingTimersDesc => 'Als een timer in de kookmodus afloopt';

  @override
  String get communityFollowFailed => 'Volgen kon niet worden gewijzigd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get communityPublishPhotosUnsupported => 'Sommige foto\'s hebben een formaat dat dit apparaat niet kan lezen (zoals HEIC) en zijn daarom weggelaten bij:';

  @override
  String get communityPublishIncludeNotes => 'Mijn notities toevoegen';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Publiceert de notities die je bij elk recept hebt geschreven. Je eigen sterrenbeoordelingen worden nooit gepubliceerd.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Elk krijgt de recepten uit het kookboek op dit apparaat. Foto\'s alleen bij de publicaties met foto\'s, en je notities alleen waar je ervoor koos ze toe te voegen. Beoordelingen en downloads blijven behouden.';

  @override
  String get communityRepublishDetailsNotSaved => 'De recepten zijn bijgewerkt, maar de nieuwe titel, beschrijving of tags zijn niet opgeslagen. Probeer het opnieuw via Mijn publicaties.';

  @override
  String get communityRepublishDetailsUnavailable => 'De titel, beschrijving en tags van de publicatie konden niet worden geladen en blijven dus zoals ze zijn. De recepten worden wel bijgewerkt.';

  @override
  String get communitySaveRecipeFailed => 'Het recept kon niet worden opgeslagen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get communityRecipeNoLongerAvailable => 'Dit recept is niet meer beschikbaar in de Community.';

  @override
  String get communityLoadFailed => 'Dit kon niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get cookbookUpdateSourceGone => 'Dit kookboek is niet meer beschikbaar in de Community, dus er is niets om bij te werken. Je kopie blijft zoals ze is.';

  @override
  String get communityDownloadSelectionChanged => 'De maker heeft dit kookboek net gewijzigd. Controleer je selectie en probeer het opnieuw.';

  @override
  String get communityReportFailed => 'De melding kon niet worden verstuurd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De link bevat $count foto\'s niet, omdat het uploaden te lang duurde.',
      one: 'De link bevat 1 foto niet, omdat het uploaden te lang duurde.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'De link kon niet worden gemaakt';

  @override
  String get shareLinkFailedBody => 'Controleer je verbinding en probeer het opnieuw, of deel het recept als tekst.';

  @override
  String get shareLinkShareAsText => 'Als tekst delen';

  @override
  String get shareCookbookTooLarge => 'Dit kookboek is te groot voor een eenmalige link. Deel de recepten één voor één, of publiceer het kookboek in de Community.';

  @override
  String get nutriSheetAmountNotWeighed => 'hoeveelheid controleren';

  @override
  String get nutriSheetLookupFailed => 'Kon niet worden opgezocht';

  @override
  String get fileImportEmpty => 'Dit bestand is leeg.';

  @override
  String get fileImportUnsupported => 'Dit bestandstype wordt niet ondersteund.';

  @override
  String get fileImportNotText => 'Dit bestand is beschadigd of is geen tekstbestand.';

  @override
  String get fileImportRichText => 'In dit document staat geen tekst. Bewaar het recept als platte tekst en probeer het opnieuw.';

  @override
  String get fileImportUnknownXml => 'Dit XML-bestand is geen receptexport die de app kan lezen.';

  @override
  String get fileImportDamagedZip => 'Dit ZIP-bestand is beschadigd of onvolledig. Exporteer het opnieuw en probeer het nog eens.';

  @override
  String get fileImportOwnBackup => 'Dit is een back-up van Recipe Spellbook. Zet hem terug via Instellingen, Gegevens importeren.';

  @override
  String fileImportDamaged(String app) {
    return 'Dit $app-bestand is beschadigd of onvolledig. Exporteer het opnieuw en probeer het nog eens.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'Dit bestand bevat geen $app-recepten.';
  }

  @override
  String get fileImportTooLarge => 'Uitgepakt is dit bestand groter dan de app in één keer kan lezen. Exporteer minder recepten tegelijk en probeer het opnieuw.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, recept $number';
  }

  @override
  String get aiImportPasteFirst => 'Plak of laad eerst het antwoord van de AI.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten geïmporteerd.',
      one: '$count recept geïmporteerd.',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Recept $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'Geen recepten gevonden. Het antwoord moet minstens één recept bevatten.';

  @override
  String get aiImportErrInvalidJson => 'Dit is geen geldige recept-JSON. Controleer of het hele antwoord is gekopieerd.';

  @override
  String get aiImportErrCutOff => 'Er wordt een haakje geopend en nooit gesloten. Het antwoord is misschien afgekapt.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '\"$field\" staat buiten de haakjes van een recept. Misschien ontbreekt er een haakje of aanhalingsteken, of het is een opmerking die weg moet.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'Blok $block van $count kon niet worden gelezen. Misschien ontbreekt er een haakje of aanhalingsteken.';
  }

  @override
  String get aiImportErrMissingTitle => 'Het veld \"title\" ontbreekt.';

  @override
  String get aiImportErrMissingIngredients => 'De lijst \"ingredients\" ontbreekt.';

  @override
  String get aiImportErrNoIngredients => 'De lijst \"ingredients\" is leeg. Een recept heeft minstens één ingrediënt nodig.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'Ingrediënt $number is geen geldig object.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'Ingrediënt $number heeft geen \"name\".';
  }

  @override
  String get aiImportErrMissingSteps => 'De lijst \"steps\" ontbreekt.';

  @override
  String get aiImportErrNoSteps => 'De lijst \"steps\" is leeg. Een recept heeft minstens één stap nodig.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'Stap $number is geen geldig object.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'Stap $number heeft geen \"instruction\".';
  }

  @override
  String get barcodeDataSource => 'Gegevens van Open Food Facts (door de community aangeleverd)';

  @override
  String barcodeDataUpdated(String date) {
    return 'bijgewerkt $date';
  }

  @override
  String get barcodeRecordIncomplete => 'Dit item lijkt onvolledig. Sommige gegevens kunnen ontbreken of verouderd zijn.';

  @override
  String get importGuidePopularTag => 'POPULAIR';

  @override
  String get importGuideOpenInApp => 'Openen in Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Controleren en importeren';

  @override
  String get importGuideExportRecipes => 'Recepten exporteren';

  @override
  String importGuideOpenApp(String app) {
    return '$app openen';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Exporteren als $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Ga naar $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Open Recipe Spellbook, tik op +, kies \"Bestand importeren\" en selecteer het $file-bestand.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Open $app en ga naar Instellingen.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Log op een computer in bij je $app-installatie.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Importeer alle recepten uit Paprika 3 met foto\'s';

  @override
  String get importGuidePaprikaStep1 => 'Open Paprika 3 op je apparaat. Ga naar Instellingen of het menu Bestand.';

  @override
  String get importGuidePaprikaStep2Title => 'Alle recepten exporteren';

  @override
  String get importGuidePaprikaStep2 => 'Tik op \"Export\" en kies \"Paprika Export Format\" (.paprikarecipes). Zo ontstaat een bestand met al je recepten en foto\'s.';

  @override
  String get importGuidePaprikaStep2Tip => 'Op iOS/Android: Instellingen > Export. Op de computer: Bestand > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Bekijk je recepten, vink uit wat je niet wilt en tik op Importeren. Foto\'s gaan automatisch mee.';

  @override
  String get importGuideMelaSubtitle => 'Importeer recepten uit receptenbeheerder Mela';

  @override
  String get importGuideMelaStep2 => 'Tik op \"Export\" en kies alle recepten exporteren. Zo ontstaat een .melarecipes-bestand.';

  @override
  String get importGuideMelaStep2Tip => 'Je kunt ook losse recepten delen als .melarecipe-bestanden.';

  @override
  String get importGuideMelaStep4 => 'Bekijk en importeer je recepten. Categorieën worden tags.';

  @override
  String get importGuideCroutonSubtitle => 'Importeer recepten uit de app Crouton';

  @override
  String get importGuideCroutonStep2Title => 'Gegevens exporteren';

  @override
  String get importGuideCroutonStep2 => 'Tik op \"Export\" om een .crumb-bestand met al je recepten te maken.';

  @override
  String get importGuideCroutonStep4 => 'Bekijk je recepten en importeer ze. Ingrediëntsecties blijven behouden.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Importeer uit Recipe Keeper (ZIP of HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Open Recipe Keeper en ga naar Instellingen > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Kies \"Export as ZIP\" of \"Export as HTML\". Het ZIP-formaat bevat de foto\'s.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'Exporteren als ZIP wordt aangeraden. Daar zitten al je receptfoto\'s in.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Open Recipe Spellbook, tik op +, kies \"Bestand importeren\" en selecteer het ZIP / HTML-bestand.';

  @override
  String get importGuideRecipeKeeperStep4 => 'Alle recepten worden automatisch gevonden. Controleer ze en importeer ze met foto\'s.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Importeer uit de HTML-export van CopyMeThat';

  @override
  String get importGuideCopyMeThatStep1 => 'Log op je computer in bij CopyMeThat.com.';

  @override
  String get importGuideCopyMeThatStep2 => 'Ga naar Settings > Export en download het HTML-bestand met al je recepten.';

  @override
  String get importGuideCopyMeThatStep4 => 'Alle recepten uit het HTML-bestand worden gelezen en staan klaar om te importeren.';

  @override
  String get importGuideMealieSubtitle => 'Importeer uit Mealie, de zelfgehoste receptenbeheerder';

  @override
  String get importGuideMealieStep2 => 'Ga naar Admin > Backups en maak een nieuwe back-up. Download de JSON-export.';

  @override
  String get importGuideMealieStep2Tip => 'Je kunt losse recepten ook als JSON exporteren vanaf de receptpagina.';

  @override
  String get importGuideMealieStep4 => 'De receptgegevens van Mealie zijn goed gestructureerd. Alle velden worden nauwkeurig geïmporteerd.';

  @override
  String get importGuideTandoorSubtitle => 'Importeer uit Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Ga naar Admin > Export. Selecteer je recepten en download ze als JSON.';

  @override
  String get importGuideTandoorStep4 => 'Trefwoorden en ingrediëntdetails blijven behouden. Controleer en importeer.';

  @override
  String get importGuideCookmateSubtitle => 'Importeer uit de .mcb-export van Cookmate';

  @override
  String get importGuideCookmateStep1 => 'Open Cookmate (vroeger \"My CookBook\") en ga naar Instellingen.';

  @override
  String get importGuideCookmateStep2 => 'Tik op Export en kies het formaat .mcb. Daarin zitten recepten en foto\'s.';

  @override
  String get importGuideCookmateStep4 => 'Alle recepten worden met categorieën en foto\'s geïmporteerd.';

  @override
  String get importGuidePlanToEatSubtitle => 'Importeer uit de CSV-export van Plan to Eat';

  @override
  String get importGuidePlanToEatStep1 => 'Log op een computer in bij je Plan to Eat-account.';

  @override
  String get importGuidePlanToEatStep2 => 'Ga naar Settings > Export Data en download je recepten als CSV-bestand.';

  @override
  String get importGuidePlanToEatStep4 => 'Alle kolommen worden gelezen: titel, ingrediënten, bereiding, tags, tijden en meer.';

  @override
  String get importGuideMasterCookSubtitle => 'Importeer MasterCook-bestanden (.mxp)';

  @override
  String get importGuideMasterCookStep1 => 'Open MasterCook en selecteer de recepten die je wilt exporteren.';

  @override
  String get importGuideMasterCookStep2 => 'Ga naar Bestand > Export en kies het formaat .mxp.';

  @override
  String get importGuideMasterCookStep4 => 'De opmaak met vaste breedte wordt automatisch gelezen. Controleer en importeer je recepten.';

  @override
  String get importGuideMealMasterSubtitle => 'Importeer Meal-Master-bestanden (.mmf)';

  @override
  String get importGuideMealMasterStep1Title => 'Zoek je bestanden';

  @override
  String get importGuideMealMasterStep1 => 'Zoek je Meal-Master-bestanden (.mmf of .mk) op je computer.';

  @override
  String get importGuideMealMasterStep2Tip => 'Eén Meal-Master-bestand kan honderden recepten bevatten.';

  @override
  String get importGuideMealMasterStep3 => 'Alle recepten uit het bestand worden gelezen. Ingrediënten in twee kolommen worden ondersteund.';

  @override
  String get importGuideCooklangSubtitle => 'Importeer Cooklang-receptbestanden (.cook)';

  @override
  String get importGuideCooklangStep1Title => 'Zoek je .cook-bestanden';

  @override
  String get importGuideCooklangStep1 => 'Zoek je Cooklang-receptbestanden. Het zijn platte tekstbestanden met de extensie .cook.';

  @override
  String get importGuideCooklangStep2Tip => 'Cooklang-opmaak (@ingrediënten, #keukengerei, ~timers) wordt automatisch gelezen.';

  @override
  String get importGuideCooklangStep3 => 'De ingrediënten worden uit de opmaak gehaald en de stappen worden leesbare tekst.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Importeer Living Cookbook-bestanden (.fdx)';

  @override
  String get importGuideLivingCookbookStep1 => 'Open Living Cookbook en ga naar Bestand > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Kies het formaat FDX (Food Data Exchange) en exporteer je recepten.';

  @override
  String get importGuideLivingCookbookStep4 => 'De XML-gegevens worden geordende recepten met ingrediënten en bereiding.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Importeer uit de JSON-export van Samsung Food';

  @override
  String get importGuideSamsungFoodStep1Title => 'Vraag je gegevens op';

  @override
  String get importGuideSamsungFoodStep1 => 'Open de app of website van Samsung Food en ga naar Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Download de export';

  @override
  String get importGuideSamsungFoodStep2 => 'Je krijgt een downloadlink (dat kan even duren). Download het JSON-bestand.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'Gebruikte je eerder Whisk? Het formaat is hetzelfde.';

  @override
  String get importGuideSamsungFoodStep4 => 'De receptgegevens van Samsung Food worden gelezen en staan klaar om te importeren.';

  @override
  String get communityPublishDailyLimitReached => 'Je hebt de uploadlimiet voor foto\'s van vandaag bereikt. Probeer het morgen opnieuw.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'De server heeft $count foto\'s niet bewaard, dus die zijn weggelaten. Ze worden bij de volgende update opnieuw verstuurd.',
      one: 'De server heeft 1 foto niet bewaard, dus die is weggelaten. Hij wordt bij de volgende update opnieuw verstuurd.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'Geen bestand geselecteerd.';

  @override
  String get backupRestoreTooLarge => 'Deze back-up pakt uit tot meer dan de app aankan, dus er is niets geïmporteerd. Hij is mogelijk beschadigd.';

  @override
  String get backupRestoreNothing => 'Niets om te importeren.';

  @override
  String backupRestoreImported(String items) {
    return 'Geïmporteerd: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kookboeken',
      one: '1 kookboek',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten',
      one: '1 recept',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count boodschappenlijsten',
      one: '1 boodschappenlijst',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count geplande maaltijden',
      one: '1 geplande maaltijd',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tags',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count duplicaten overgeslagen)',
      one: '(1 duplicaat overgeslagen)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recipe Spellbook-export ($count recepten)',
      one: 'Recipe Spellbook-export (1 recept)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Onbewerkt';

  @override
  String get barcodeNovaProcessedIngredients => 'Bewerkte ingrediënten';

  @override
  String get barcodeNovaProcessedFood => 'Bewerkt voedsel';

  @override
  String get barcodeNovaUltraProcessed => 'Ultrabewerkt';

  @override
  String get barcodeScoreUnknown => 'Onbekend';

  @override
  String get barcodeNutriScoreExcellent => 'Uitstekend';

  @override
  String get barcodeNutriScoreGood => 'Goed';

  @override
  String get barcodeNutriScoreAverage => 'Gemiddeld';

  @override
  String get barcodeNutriScorePoor => 'Matig';

  @override
  String get barcodeNutriScoreBad => 'Slecht';

  @override
  String get barcodeAdditives => 'Additieven';

  @override
  String barcodeAdditivesFound(int count) {
    return '$count gevonden';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return 'Let op: $count';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return 'Matig: $count';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'Niet in de database';

  @override
  String get shoppingSharedCanTick => 'Gedeelde lijst: je kunt items afvinken, maar niet toevoegen of verwijderen';

  @override
  String get shoppingSharedViewOnly => 'Gedeelde lijst: alleen bekijken';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items geïmporteerd',
      one: '1 item geïmporteerd',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'Dit bestand is geen boodschappenlijst-export van Recipe Spellbook.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts en meer dan 1.500 andere winkels';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter en meer';

  @override
  String get webImportBlocked => 'De site heeft ons verzoek geblokkeerd. Kopieer in plaats daarvan de recepttekst en plak die.';

  @override
  String get webImportRateLimited => 'De site weigert op dit moment verzoeken. Probeer het over een minuut opnieuw.';

  @override
  String webImportSiteError(int code) {
    return 'De site heeft op dit moment problemen (HTTP $code). Probeer het later opnieuw.';
  }

  @override
  String webImportHttpError(int code) {
    return 'De pagina kon niet worden geladen (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'Geen recept gevonden: die link is een pdf, geen webpagina.',
        'image': 'Geen recept gevonden: die link is een afbeelding, geen webpagina.',
        'video': 'Geen recept gevonden: die link is een video, geen webpagina.',
        'audio': 'Geen recept gevonden: die link is een audiobestand, geen webpagina.',
        'zip': 'Geen recept gevonden: die link is een ZIP-bestand, geen webpagina.',
        'other': 'Geen recept gevonden: die link is een bestand, geen webpagina.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'Geen recept gevonden: die pagina is te groot om te lezen.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'Die pagina gebruikt een tekstcodering ($charset) die deze app niet kan lezen.';
  }

  @override
  String get webImportNoRecipeInVideo => 'Geen recept gevonden in de beschrijving van die video.';

  @override
  String get webImportTimedOut => 'De website reageerde te traag. Probeer het later opnieuw.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'Optioneel: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten in $cookbook gebruiken ze',
      one: '1 recept in $cookbook gebruikt ze',
      zero: 'Nog geen recepten in $cookbook gebruiken ze',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Startscherm';

  @override
  String get settingsHomeScreenSubtitle => 'Kies wat er op de startpagina staat';

  @override
  String get homeSettingsIntro => 'Zet uit wat je niet gebruikt, zodat de startpagina overzichtelijk blijft. De begroeting, de zoekbalk en de knop om toe te voegen blijven altijd staan.';

  @override
  String get homeSettingsGroupPlanning => 'Planning';

  @override
  String get homeSettingsGroupTips => 'Tips en herinneringen';

  @override
  String get homeSectionLibraryChips => 'Snelkoppelingen naar je verzameling';

  @override
  String get homeSectionLibraryChipsDesc => 'Alle recepten, Favorieten en Kookboeken onder de zoekbalk';

  @override
  String get homeSectionNextSevenDaysDesc => 'De maaltijden die je voor de komende week hebt gepland';

  @override
  String get homeSectionShoppingList => 'Boodschappenlijst';

  @override
  String get homeSectionShoppingListDesc => 'Hoeveel je nog moet kopen';

  @override
  String get homeSectionWhatCanIMakeDesc => 'Hoeveel recepten je voorraadkast dekt';

  @override
  String get homeSectionDinnerDesc => 'Een paar ideeën voor het avondeten, elk met een reden';

  @override
  String get homeSectionJumpBackInDesc => 'Maaltijden van vandaag, vastgepinde en recent bekeken recepten';

  @override
  String get homeSectionFavoritesDesc => 'Je favoriete recepten op een rij';

  @override
  String get homeSectionBrowse => 'Gangen en categorieën';

  @override
  String get homeSectionBrowseDesc => 'Blader door het kookboek per gang en categorie';

  @override
  String get homeSectionCookbooksDesc => 'Je kookboekenplank, om met één tik te wisselen';

  @override
  String get homeSectionCravingDesc => 'Stelt een recept voor waar je zin in hebt';

  @override
  String get homeSectionGuides => 'Tip over de handleidingen';

  @override
  String get homeSectionGuidesDesc => 'Nieuw hier? Een kaart met de handleidingen, tot je hem sluit';

  @override
  String get homeSectionBackup => 'Back-upherinnering';

  @override
  String get homeSectionBackupDesc => 'Een herinnering als cloudsynchronisatie uit staat en recepten geen back-up hebben';

  @override
  String get homeSectionCookbookUpdates => 'Kookboekupdates';

  @override
  String get homeSectionCookbookUpdatesDesc => 'Een melding als een kookboek uit de Community een update heeft';

  @override
  String get homeJumpBackInMeals => 'Vandaag geplande maaltijden';

  @override
  String get homeJumpBackInPinned => 'Vastgepinde recepten';

  @override
  String get homeJumpBackInRecent => 'Recent bekeken recepten';

  @override
  String get homeJumpBackInRecentCount => 'Hoeveel recent bekeken recepten tonen';

  @override
  String get homeEditHomeScreen => 'Startscherm aanpassen';

  @override
  String get homeAllSectionsHidden => 'Alle onderdelen van de startpagina staan uit.';

  @override
  String get cookbookPdfAction => 'Afdrukken of opslaan als pdf';

  @override
  String get cookbookPdfSubtitle => 'Een omslag, inhoudsopgave en alle recepten, klaar om af te drukken of te delen';

  @override
  String get cookbookPdfIncludePhotos => 'Foto\'s toevoegen';

  @override
  String get cookbookPdfPhotosHint => 'Zonder foto\'s is het bestand kleiner en gebruikt het minder inkt.';

  @override
  String get cookbookPdfPageSize => 'Papierformaat';

  @override
  String get cookbookPdfLetter => 'US Letter';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Pdf maken';

  @override
  String get cookbookPdfPreparing => 'Recepten worden klaargezet';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Recept $current van $total toevoegen';
  }

  @override
  String get cookbookPdfFinishing => 'Pagina\'s worden samengevoegd';

  @override
  String get cookbookPdfReady => 'Je pdf is klaar';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagina\'s',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten konden niet worden toegevoegd.',
      one: '1 recept kon niet worden toegevoegd.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'De pdf kon niet worden gemaakt. Probeer het opnieuw.';

  @override
  String get cookbookPdfNoRecipes => 'Dit kookboek heeft nog geen recepten.';

  @override
  String get cookbookPdfContents => 'Inhoud';

  @override
  String get cookbookPdfOtherRecipes => 'Overige recepten';

  @override
  String printLabelServes(String servings) {
    return 'Porties: $servings';
  }

  @override
  String get prepRemindersName => 'Herinneringen om voor te bereiden';

  @override
  String get prepRemindersDesc => 'De avond voor een geplande maaltijd: wat uit de vriezer moet, moet weken of marineren';

  @override
  String get prepReminderTitle => 'Voorbereiden voor morgen';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Voor $recipe: haal $items uit de vriezer.';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Voor $recipe: zet $items in de week.';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Voor $recipe: marineer $items.';
  }

  @override
  String prepReminderAhead(String recipe) {
    return '$recipe vraagt voorbereiding. Bekijk vanavond het recept.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items en $last';
  }

  @override
  String prepReminderMore(int count) {
    return '+$count meer';
  }

  @override
  String get prepReminderTime => 'Tijdstip van de herinnering';

  @override
  String get plannerPrepAhead => 'De dag ervoor voorbereiden';

  @override
  String get translateRecipe => 'Recept vertalen';

  @override
  String translateToLanguage(String language) {
    return 'Vertaal naar $language';
  }

  @override
  String get translatingRecipe => 'Vertalen...';

  @override
  String translatedToLanguage(String language) {
    return 'Vertaald naar $language';
  }

  @override
  String get showOriginal => 'Toon origineel';

  @override
  String get chooseLanguage => 'Kies taal';

  @override
  String get saveTranslation => 'Vertaling opslaan';

  @override
  String get saveTranslationConfirmTitle => 'Vertaling opslaan?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'Het recept in je bibliotheek verandert in de vertaling ($language). De originele tekst blijft bewaard en je kunt ernaar terug.';
  }

  @override
  String get translationSaved => 'Vertaling opgeslagen in recept';

  @override
  String get translationFailed => 'Kan het recept niet vertalen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String recipeTimePrep(String time) {
    return '$time voorbereiding';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time kooktijd';
  }

  @override
  String get cookingNextStep => 'Volgende stap';

  @override
  String cookingUpNext(String step) {
    return 'Daarna: $step';
  }

  @override
  String get homeChangeMeal => 'Maaltijd wijzigen';

  @override
  String get homeStartCooking => 'Koken';

  @override
  String get yesterday => 'Gisteren';

  @override
  String get browseShowEmpty => 'Lege tonen';

  @override
  String get browseHideEmpty => 'Lege verbergen';

  @override
  String get uncategorizedHint => 'Tik op een suggestie om een recept in te delen.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, nu open';
  }

  @override
  String get searchInPantry => 'In mijn voorraad';

  @override
  String get addSheetPhoto => 'Pagina of foto scannen';

  @override
  String get addSheetPhotoSub => 'Gedrukt of handgeschreven';

  @override
  String get addSheetText => 'Recepttekst plakken';

  @override
  String get addSheetTextSub => 'Uit notities, e-mail of een chat';

  @override
  String get addSheetFile => 'Bestand importeren';

  @override
  String get addSheetFileSub => 'Uit een andere receptenapp of een back-up';

  @override
  String get addSheetWrite => 'Zelf schrijven';

  @override
  String get addSheetPaste => 'Plakken';

  @override
  String get editChangePhoto => 'Foto wijzigen';

  @override
  String get editChangeCover => 'Omslag wijzigen';

  @override
  String get addBarIngredient => 'Ingrediënt';

  @override
  String get addBarStep => 'Stap';

  @override
  String get stepPhoto => 'Foto';

  @override
  String get editAllAsText => 'Alles als tekst bewerken';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString volgers',
      one: '1 volger',
    );
    return '$_temp0';
  }

  @override
  String communityRatedBy(String rating, int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'beoordeeld met $rating door $countString mensen',
      one: 'beoordeeld met $rating door 1 persoon',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Beoordeeld met $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString gepubliceerd, $saves in totaal',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Je laatste wijzigingen publiceren';

  @override
  String get communityChooseSome => 'Kies er een paar';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alle $count recepten opslaan',
      one: 'Dit recept opslaan',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Opslaan bij mijn recepten';

  @override
  String communityPublishStep(int current, int total) {
    return 'Stap $current van $total.';
  }

  @override
  String get communityPublishPick => 'Kies een kookboek om te delen.';

  @override
  String get communityPublishCheck => 'Controleer hoe het eruit komt te zien.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, klaar om te publiceren';
  }

  @override
  String get communityNeedsMore => 'Heeft meer recepten nodig';

  @override
  String communityNeedsMoreHint(int count) {
    return 'Een kookboek heeft er minstens $count nodig.';
  }

  @override
  String communityAddMore(int count) {
    return 'Nog $count toevoegen';
  }

  @override
  String get communityPublishSnapshot => 'Mensen krijgen een kopie zoals het nu is. Wijzigingen kun je later publiceren.';

  @override
  String get settingsGroupLook => 'Uiterlijk en tekst';

  @override
  String get settingsGroupLookSub => 'Thema, tekstgrootte, taal';

  @override
  String get settingsGroupRecipesSub => 'Eenheden, ingrediënten, voeding';

  @override
  String get settingsGroupPlanningSub => 'Schappen, voorraadkast, herinneringen';

  @override
  String get settingsGroupLabels => 'Tags en categorieën';

  @override
  String get settingsGroupLabelsSub => 'Hoe recepten zijn ingedeeld';

  @override
  String get settingsGroupData => 'Back-up en gegevens';

  @override
  String get settingsGroupDataSub => 'Exporteren, overzetten, prullenbak';

  @override
  String get settingsAllergiesNone => 'Geen ingesteld';

  @override
  String get convertUnitsSub => 'Als een recept het andere stelsel gebruikt';

  @override
  String get importUpdateTitle => 'Importeren en bestaande bijwerken';

  @override
  String get importUpdateSub => 'Werkt overeenkomende kookboeken en recepten bij en voegt nieuwe toe';

  @override
  String get getPremium => 'Premium nemen';

  @override
  String get premiumOnceNote => 'Eén betaling, geen abonnement';

  @override
  String get premiumPitch => 'Premium synchroniseert je recepten op elk apparaat en deelt ze met je gezin.';

  @override
  String get trashIntro => 'Recepten worden voorgoed verwijderd als hun tijd om is.';

  @override
  String get allergyIntro => 'Kies wat je vermijdt. Recepten die het bevatten tonen een waarschuwing.';

  @override
  String get allergyCheckLabel => 'Waarschuwingen lezen ingrediëntnamen en kunnen iets missen. Controleer altijd het etiket.';

  @override
  String get themeOthers => 'Andere thema’s';

  @override
  String get themeMakeOwn => 'Maak je eigen thema';

  @override
  String get themeMatchDevice => 'Volg apparaat';

  @override
  String get moreBringIn => 'Recepten binnenhalen';

  @override
  String get moreSharingHelp => 'Delen en hulp';

  @override
  String get substitutionsShort => 'Vervangingen';

  @override
  String get aboutWhatsNew => 'Wat is er nieuw';

  @override
  String get autoConvertTitle => 'Eenheden voor mij omrekenen';

  @override
  String get restoreAPurchase => 'Een aankoop herstellen';

  @override
  String get accountFollowersRow => 'Volgers';

  @override
  String get premiumHeadline => 'Je recepten, op elk apparaat';

  @override
  String premiumPayOnce(String price) {
    return 'Betaal één keer $price. Geen abonnement.';
  }

  @override
  String get premiumFreeStays => 'Onbeperkt recepten bewaren blijft hoe dan ook gratis.';

  @override
  String get familyHeadline => 'Eén keuken, ieders telefoon';

  @override
  String get familyPitch => 'Tot 30 mensen. Alles blijft gelijk.';

  @override
  String get familyPitchCookbooks => 'Gedeelde kookboeken';

  @override
  String get familyPitchList => 'Eén boodschappenlijst';

  @override
  String get familyPitchPlan => 'Hetzelfde weekmenu';

  @override
  String get familyHaveCode => 'Ik heb een code';

  @override
  String get familyStart => 'Gezin aanmaken';

  @override
  String get familyOwnerWord => 'Eigenaar';

  @override
  String get helpSearchHint => 'Waar heb je hulp bij nodig?';

  @override
  String get helpGetInTouch => 'Contact';

  @override
  String get helpEmailUs => 'Mail ons';

  @override
  String get helpReportProblem => 'Een probleem melden';

  @override
  String get helpSuggest => 'Iets voorstellen';

  @override
  String get helpSeeAll => 'Alle vragen bekijken';

  @override
  String get helpImportSocial => 'Importeren uit Instagram of TikTok';

  @override
  String get helpMoveDevice => 'Recepten naar een nieuwe telefoon verplaatsen';

  @override
  String get transferMoveTitle => 'Naar een ander apparaat';

  @override
  String get transferOnceNote => 'Kopieert je recepten, kookboeken en weekmenu\'s één keer.';

  @override
  String get transferThisHas => 'Mijn recepten staan op dit apparaat';

  @override
  String get transferThisHasSub => 'Toont een code voor het andere apparaat';

  @override
  String get transferThisNew => 'Dit is het nieuwe apparaat';

  @override
  String get transferThisNewSub => 'Voer de code in of scan hem';

  @override
  String get transferThisNewSubTyped => 'Voer de code van het andere apparaat in';

  @override
  String get transferStepNote => 'Moeten ze gelijk blijven? Dat is Premium-synchronisatie.';

  @override
  String get guidesFastest => 'De snelste manier';

  @override
  String get guidesFastestBody => 'Open het recept waar dan ook, tik op Delen en kies Recipe Spellbook.';

  @override
  String get guidesSocial => 'Sociale apps';

  @override
  String get guidesElse => 'Al het andere';

  @override
  String get isbnScanBack => 'Scan de achterkant';

  @override
  String get isbnFitFrame => 'Houd de barcode binnen het kader';

  @override
  String get isbnTypeInstead => 'Nummer intypen';

  @override
  String get flashLabel => 'Flitser';

  @override
  String get nutritionExample => 'Voorbeeld, per portie';

  @override
  String get nutritionChartRow => 'Grafiek';

  @override
  String get nutritionColorsRow => 'Kleuren';

  @override
  String get nutritionShownRow => 'Getoonde voedingsstoffen';

  @override
  String get nutritionFillTitle => 'Ontbrekende voedingswaarden aanvullen';

  @override
  String get nutritionFillSub => 'Voor elk recept';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'nog $count',
      one: 'nog 1',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Nog nodig: $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items en nog $count';
  }

  @override
  String get pantryCookHaveThis => 'Heb ik';

  @override
  String get pantryCookDetails => 'Bekijk wat er nodig is';

  @override
  String get plannerSetTime => 'Tijd kiezen';

  @override
  String get settingsLightOrDark => 'Licht of donker';

  @override
  String get recipeTitleMissing => 'Geef het recept eerst een titel';

  @override
  String get servingsFewer => 'Minder porties';

  @override
  String get servingsMore => 'Meer porties';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count keer gekookt, laatst op $date',
      one: 'Eén keer gekookt, op $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Kooklogboek';

  @override
  String get cookLogNote => 'Notitie (optioneel)';

  @override
  String get cookLogNoteHint => 'Volgende keer minder zout';

  @override
  String get cookLogFinished => 'Eet smakelijk';

  @override
  String get cookLogFinishedBody => 'Dit staat nu in je kooklogboek. Iets om te onthouden voor de volgende keer?';

  @override
  String get cookLogAdded => 'Toegevoegd aan je kooklogboek';

  @override
  String get cookLogDeleteConfirm => 'Dit item uit het kooklogboek verwijderen?';

  @override
  String cookLogDate(String date) {
    return 'Gekookt op $date';
  }

  @override
  String get morePhotosTitle => 'Meer foto\'s';

  @override
  String morePhotosCount(int count, int max) {
    return '$count van $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Foto $current van $total';
  }

  @override
  String get videoLinkLabel => 'Videolink';

  @override
  String get videoLinkInvalid => 'Dit is geen weblink';

  @override
  String videoWatch(String site) {
    return 'Bekijk de video op $site';
  }

  @override
  String get videoOpenFailed => 'De video kon niet worden geopend';

  @override
  String get cookingReturn => 'Terug naar koken';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Naar $recipe gaan';
  }

  @override
  String get exactAlarmTitle => 'Timers op tijd laten afgaan';

  @override
  String get exactAlarmBody => 'Als je telefoon slaapt, kan Android een timer enkele minuten vertragen. Sta op het volgende scherm wekkers en herinneringen toe voor Recipe Spellbook om op tijd een melding te krijgen.';

  @override
  String get exactAlarmAllow => 'Instellingen openen';

  @override
  String get cookModeVoiceHint => 'Ik luister. Zeg volgende, terug, stop of timer 5 minuten';

  @override
  String get communitySignInToBlock => 'Log in om iemand te blokkeren';

  @override
  String get communityBlock => 'Blokkeren';

  @override
  String communityBlockPerson(String name) {
    return '$name blokkeren';
  }

  @override
  String communityBlockTitle(String name) {
    return '$name blokkeren?';
  }

  @override
  String get communityBlockBody => 'De kookboeken en recepten van deze persoon verdwijnen uit je Community en jullie volgen elkaar niet meer. Recepten die je al hebt opgeslagen blijven in je bibliotheek. Je kunt de blokkering altijd opheffen in je account.';

  @override
  String communityBlocked(String name) {
    return '$name is geblokkeerd';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name is op dit apparaat verborgen. We konden dit nog niet in je account opslaan, dus je andere apparaten tonen misschien nog wat deze persoon deelt.';
  }

  @override
  String get communityUnblock => 'Deblokkeren';

  @override
  String communityUnblocked(String name) {
    return '$name is niet meer geblokkeerd';
  }

  @override
  String get communityUnblockFailed => 'Deblokkeren is niet gelukt. Controleer je verbinding en probeer het opnieuw.';

  @override
  String communityYouBlocked(String name) {
    return 'Je hebt $name geblokkeerd';
  }

  @override
  String get communityYouBlockedBody => 'Hef de blokkering op om weer te zien wat deze persoon deelt.';

  @override
  String get communityReportRecipeTitle => 'Dit recept melden';

  @override
  String get communityReportSentTitle => 'Melding verstuurd';

  @override
  String communityReportSentBody(String name) {
    return 'Bedankt. We bekijken het snel. Je kunt $name ook blokkeren, dan zie je niet meer wat deze persoon deelt.';
  }

  @override
  String get communityReportNote => 'Notitie (optioneel)';

  @override
  String get communityReportNoteHint => 'Vertel ons wat er mis is, dan vinden we het sneller.';

  @override
  String get communityReportSend => 'Melding versturen';

  @override
  String get blockedPeople => 'Geblokkeerde personen';

  @override
  String get blockedPeopleIntro => 'Je ziet niet wat deze personen in de Community delen.';

  @override
  String get blockedPeopleEmpty => 'Je hebt niemand geblokkeerd. Je kunt iemand blokkeren op de profielpagina of via het menu van iets dat in de Community is gedeeld.';

  @override
  String get blockedOnThisDevice => 'Voorlopig alleen op dit apparaat';

  @override
  String get adminOpenAndReview => 'Openen en bekijken';

  @override
  String get adminBan => 'Verbannen';

  @override
  String get adminWarn => 'Waarschuwen';

  @override
  String adminBanTitle(String name) {
    return '$name verbannen?';
  }

  @override
  String get adminBanBody => 'Deze persoon wordt overal uitgelogd en kan niet meer inloggen. Wat is gepubliceerd wordt verborgen in de Community. Je kunt dit ongedaan maken bij Afgehandelde accountmeldingen.';

  @override
  String adminWarnTitle(String name) {
    return '$name waarschuwen?';
  }

  @override
  String get adminWarnBody => 'De melding wordt gesloten met een genoteerde waarschuwing. Het account en de publicaties blijven zoals ze zijn.';

  @override
  String adminBanned(String name) {
    return '$name is verbannen';
  }

  @override
  String adminWarned(String name) {
    return 'Waarschuwing genoteerd voor $name';
  }

  @override
  String get adminUnban => 'Ban opheffen';

  @override
  String adminUnbanned(String name) {
    return '$name kan weer inloggen';
  }

  @override
  String get adminUnbanFailed => 'De ban kon niet worden opgeheven. Misschien ondersteunt de server dit nog niet.';

  @override
  String get adminHandledReports => 'Afgehandelde accountmeldingen';

  @override
  String adminRemoveTitle(String title) {
    return '\"$title\" verwijderen?';
  }

  @override
  String get adminRemoveBody => 'Het verdwijnt voor iedereen uit de Community. Al opgeslagen kopieën blijven bestaan.';

  @override
  String adminApprovedItem(String title) {
    return '\"$title\" is gepubliceerd';
  }

  @override
  String adminRemovedItem(String title) {
    return '\"$title\" is verwijderd';
  }

  @override
  String get adminLoadPartFailed => 'Een deel kon niet worden geladen. Vernieuw om het opnieuw te proberen.';

  @override
  String get adminReasonNone => 'Geen reden opgegeven';

  @override
  String get adminReasonBadText => 'Woorden die misschien niet mogen';

  @override
  String get adminReasonUserReport => 'Door iemand gemeld';

  @override
  String get adminReasonUnscanned => 'De foto\'s zijn niet automatisch gecontroleerd. Bekijk ze voordat je beslist.';

  @override
  String get communityUpdateUnderReview => 'Opgeslagen. Je wijziging wordt bekeken en verschijnt na goedkeuring.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString worden bekeken: $titles',
      one: '1 wordt bekeken: $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'Wie meedoet, ziet je wijzigingen meteen. De link werkt tot je hem uitzet.';

  @override
  String get shareCopyExplained => 'Een kopie zoals het nu is. Iedereen met de link kan die 24 uur openen en bewaren. Latere wijzigingen zitten er niet in.';

  @override
  String get shareNotesHint => 'Uit: je eigen notities blijven bij jou. Je beoordeling wordt nooit gedeeld.';

  @override
  String get shareTurnOff => 'Uitzetten';

  @override
  String get shareLiveLinkOff => 'De link staat uit. Wie al meedoet, blijft.';

  @override
  String get shareCopyLinkOff => 'De link werkt niet meer';

  @override
  String get shareTurnOffFailed => 'De link kon niet worden uitgezet en werkt nog. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get shareStop => 'Stoppen met delen';

  @override
  String shareStopTitle(String name) {
    return 'Stoppen met delen van \"$name\"?';
  }

  @override
  String get shareStopBody => 'De uitnodigingslink werkt niet meer en alle anderen verliezen toegang. Van je eigen apparaten wordt niets verwijderd.';

  @override
  String get shareStopFailed => 'Delen kon niet helemaal worden gestopt. Misschien heeft iemand nog toegang. Controleer je verbinding en probeer het opnieuw.';

  @override
  String shareRemovePersonTitle(String name) {
    return '$name verwijderen?';
  }

  @override
  String get shareRemovePersonBody => 'Deze persoon verliest toegang. De uitnodigingslink werkt ook niet meer, zodat die er niet mee terug kan. Maak een nieuwe link om anderen uit te nodigen.';

  @override
  String sharePersonRemoved(String name) {
    return '$name heeft geen toegang meer';
  }

  @override
  String get shareRemoveFailed => 'Deze persoon kon niet helemaal worden verwijderd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get sharePermissionFailed => 'De toestemming kon niet worden gewijzigd. Probeer het opnieuw.';

  @override
  String get shareLoadFailed => 'Kan niet laden wie toegang heeft. Controleer je verbinding.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Werkt nog $countString uur',
      one: 'Werkt nog 1 uur',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'Mijn gedeelde links';

  @override
  String get myShareLinksEmpty => 'Er zijn nu geen links actief. Links die je deelt staan hier, zodat je ze kunt uitzetten.';

  @override
  String get myShareLinksLive => 'Live links';

  @override
  String get myShareLinksCopies => 'Eenmalige links';

  @override
  String get familyLoadFailed => 'Je gezin kon niet worden geladen. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get familyActionFailed => 'Dat is niet gelukt en er is niets veranderd. Controleer je verbinding en probeer het opnieuw.';

  @override
  String familyRemoveEnds(String name) {
    return '$name verliest de kookboeken en lijsten die het gezin deelt, en het gezin verliest die van $name. Ook de gedeelde voorraadkast stopt. De gezinscode verandert, dus voor terugkeer is een nieuwe uitnodiging nodig.';
  }

  @override
  String get familyLeaveEnds => 'Je verliest de kookboeken en lijsten die het gezin met je deelt, en zij verliezen die van jou. Ook de gedeelde voorraadkast stopt voor je. Je eigen recepten houd je. Om terug te komen heb je een uitnodiging nodig.';

  @override
  String get familyDeleteEnds => 'Iedereen wordt verwijderd. De kookboeken en lijsten die jullie met elkaar delen en de gedeelde voorraadkast worden niet meer gedeeld, en de gezinscode werkt niet meer. Iedereen houdt de eigen recepten. Dit kan niet ongedaan worden gemaakt.';

  @override
  String get premiumGet => 'Premium kopen';

  @override
  String get priceBeforePay => 'Je ziet de prijs voordat je betaalt.';

  @override
  String get priceLoadAgain => 'Prijs opnieuw laden';

  @override
  String get purchaseNotAllowed => 'Aankopen staan uit op dit apparaat of voor dit winkelaccount. Controleer de winkelinstellingen.';

  @override
  String get purchaseUnavailable => 'De winkel kan Premium nu niet verkopen. Probeer het later opnieuw.';

  @override
  String get purchaseOtherAccount => 'Deze aankoop hoort bij een ander Recipe Spellbook account. Log daarmee in om die te gebruiken.';

  @override
  String get purchaseBusy => 'Er loopt nog een andere aankoop. Wacht even.';

  @override
  String get purchaseDidNotGoThrough => 'De aankoop is niet gelukt. Probeer het zo nog eens.';

  @override
  String get filterWithIngredients => 'Met deze ingrediënten';

  @override
  String get filterWithoutIngredients => 'Zonder deze ingrediënten';

  @override
  String get filterAddIngredient => 'Ingrediënt toevoegen';

  @override
  String get filterMaxTime => 'Klaar binnen';

  @override
  String get filterMinRating => 'Minstens beoordeeld met';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sterren of meer',
      one: '1 ster of meer',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Alleen favorieten';

  @override
  String get filterAllergyFree => 'Zonder mijn allergieën';

  @override
  String get filterSaved => 'Bewaarde filters';

  @override
  String get filterSave => 'Dit filter bewaren';

  @override
  String get filterName => 'Naam van het filter';

  @override
  String filterDeleted(String name) {
    return '\"$name\" verwijderd';
  }

  @override
  String get plannerCopyDay => 'Deze dag kopiëren';

  @override
  String get plannerCopyWeek => 'Deze week kopiëren';

  @override
  String get plannerCopyTo => 'Kopiëren naar';

  @override
  String get plannerCopyWeekTo => 'Kies een dag in de week waarheen je kopieert';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maaltijden toegevoegd',
      one: '1 maaltijd toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'Deze maaltijden staan daar al gepland';

  @override
  String get plannerSaveMenu => 'Deze week als menu bewaren';

  @override
  String get plannerMenus => 'Mijn menu\'s';

  @override
  String get plannerMenusEmpty => 'Nog geen menu\'s. Bewaar een week die je bevalt en plan die opnieuw wanneer je wilt.';

  @override
  String get plannerMenuName => 'Naam van het menu';

  @override
  String plannerMenuSaved(String name) {
    return '\"$name\" bij je menu\'s bewaard';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '\"$name\" verwijderd';
  }

  @override
  String get plannerMenuStart => 'Eerste dag van het menu';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count maaltijden',
      one: '1 maaltijd',
      zero: 'Geen maaltijden',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Elke week herhalen';

  @override
  String get plannerRepeatHowLong => 'Hoeveel weken nog?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weken',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Voedingswaarden';

  @override
  String get plannerNutritionPerPerson => 'Voor één persoon';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing van de $total maaltijden hebben geen voedingswaarden en tellen niet mee',
      one: '1 van de $total maaltijden heeft geen voedingswaarden en telt niet mee',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'Geen van de geplande recepten heeft al voedingswaarden. Je voegt ze toe op de receptpagina.';

  @override
  String get plannerNutritionWeekTotal => 'Hele week';

  @override
  String get plannerSendToCalendar => 'Naar agenda sturen';

  @override
  String get plannerSendToCalendarHint => 'Maakt een agendabestand (.ics) dat elke agenda-app kan openen. Opnieuw sturen werkt dezelfde afspraken bij.';

  @override
  String get plannerThisDay => 'Deze dag';

  @override
  String get plannerChooseDates => 'Datums kiezen';

  @override
  String get plannerCalendarSaved => 'Agendabestand bewaard';

  @override
  String get plannerNoMealsInDates => 'Geen maaltijden gepland op deze datums';

  @override
  String get sharedChooseCookbookMessage => 'Kies het kookboek voor wat je hebt gedeeld.';

  @override
  String get clipPastePrompt => 'Dit recept is lang, daarom heeft je browser het gekopieerd. Tik op Recept plakken om het over te nemen.';

  @override
  String get clipPasteAction => 'Recept plakken';

  @override
  String get clipReadPageInstead => 'Lees in plaats daarvan de pagina';

  @override
  String get clipPasteOther => 'Op het klembord staat nu iets anders. Bewaar het recept opnieuw vanuit je browser, of lees de pagina.';

  @override
  String get translateSentToGoogle => 'De tekst van het recept gaat naar Google om te worden vertaald.';

  @override
  String get translateIncludeNotes => 'Mijn notities ook vertalen';

  @override
  String get savedTranslationNote => 'Deze tekst is een opgeslagen vertaling.';

  @override
  String get backToOriginal => 'Terug naar origineel';

  @override
  String get backToOriginalMessage => 'Het recept krijgt de tekst van vóór de vertaling terug. Latere wijzigingen in de tekst gaan verloren.';

  @override
  String get backToOriginalDone => 'De originele tekst is terug';

  @override
  String get bringRecipesTitle => 'Mijn recepten uit een andere app halen';

  @override
  String get bringRecipesQuestion => 'Waar staan je recepten nu?';

  @override
  String get bringRecipesHaveFile => 'Ik heb het bestand al';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook op een ander apparaat';

  @override
  String get bringRecipesChooseFile => 'Bestand kiezen';

  @override
  String get guideCopyLinkTitle => 'Kopieer de link';

  @override
  String get guideCopyLinkDesc => 'Open het recept in je browser en kopieer het adres van de pagina.';

  @override
  String get guidePasteLinkTitle => 'Plak hem hier';

  @override
  String get guidePasteLinkDesc => 'Klik in Recipe Spellbook op + en dan op Plakken.';

  @override
  String get guidesFastestBodyDesktop => 'Kopieer het adres van de receptpagina, klik op + en dan op Plakken.';

  @override
  String get allergyNothingFound => 'Geen van je allergenen gevonden. Controleer altijd de etiketten.';

  @override
  String get allergyNotChecked => 'Dit recept kon niet op allergenen worden gecontroleerd. Lees zelf de ingrediënten en etiketten.';

  @override
  String get allergyPartlyChecked => 'Sommige ingrediënten konden niet worden gecontroleerd.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Bevat $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'Kan sporen bevatten van $allergens';
  }

  @override
  String get barcodeAllergyNone => 'Geen van je allergenen staat vermeld. Controleer voor de zekerheid het etiket.';

  @override
  String get barcodeAllergyUnknown => 'Geen allergeneninformatie voor dit product. Controleer het etiket.';

  @override
  String get shoppingFavoriteAdd => 'Toevoegen aan favorieten';

  @override
  String get shoppingFavoriteRemove => 'Verwijderen uit favorieten';

  @override
  String get shoppingFavoritesEmpty => 'Geef een artikel op je lijst een ster, dan voeg je het hier met één tik toe.';

  @override
  String get shoppingRepeat => 'Herhalen';

  @override
  String get shoppingRepeatNever => 'Nooit';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Elke $count dagen',
      one: 'Elke dag',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count terugkerende artikelen toegevoegd',
      one: '1 terugkerend artikel toegevoegd',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Notitie';

  @override
  String get sessionEndedMessage => 'Log opnieuw in om te blijven synchroniseren.';

  @override
  String get signOutEverywhere => 'Overal uitloggen';

  @override
  String get signOutEverywhereBody => 'Hiermee worden alle andere telefoons, tablets en computers met jouw account uitgelogd. Dit apparaat blijft ingelogd.';

  @override
  String get signOutEverywhereDone => 'Al je andere apparaten zijn uitgelogd.';

  @override
  String get signOutEverywhereFailed => 'Dat is niet gelukt. Controleer je verbinding en probeer het opnieuw.';

  @override
  String get accountSwitchTitle => 'Van wie zijn deze recepten?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Op dit apparaat staan $count recepten van een ander account.',
      one: 'Op dit apparaat staat 1 recept van een ander account.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Deze recepten aan dit account toevoegen';

  @override
  String get accountSwitchAddDetail => 'Ze worden deel van je eigen recepten en synchroniseren met je andere apparaten.';

  @override
  String get accountSwitchSeparate => 'Apart houden';

  @override
  String get accountSwitchSeparateDetail => 'Je krijgt hier een eigen verzameling. Er wordt niets verwijderd: de andere recepten komen terug zodra dat account weer inlogt.';

  @override
  String get syncStatusTitle => 'Synchronisatiestatus';

  @override
  String get syncStatusDetail => 'Bekijk wat in de cloud staat en wat niet';

  @override
  String get syncStatusLast => 'Laatst gesynchroniseerd';

  @override
  String get syncStatusNever => 'Nog niet';

  @override
  String get syncStatusAllGood => 'Alles staat in de cloud.';

  @override
  String get syncStatusOff => 'Cloud Sync staat uit. Je recepten staan alleen op dit apparaat.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s staan nog niet in de cloud',
      one: '1 foto staat nog niet in de cloud',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'Kon niet worden gesynchroniseerd';

  @override
  String get syncRefusedIntro => 'Deze staan voorlopig alleen op dit apparaat. De rest blijft synchroniseren.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Te lang: $field. Maak het korter, dan synchroniseert het wel.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Hier klopt iets niet: $field. Kijk het na en sla het recept opnieuw op.';
  }

  @override
  String get syncRefusedTooLarge => 'Dit recept is te groot om te synchroniseren. Maak het korter of splits het in tweeën.';

  @override
  String get syncRefusedOther => 'De server heeft dit recept niet geaccepteerd. Open het, kijk het na en sla het opnieuw op.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count andere items, zoals boodschappen of geplande maaltijden, zijn niet geaccepteerd',
      one: '1 ander item, zoals een boodschap of een geplande maaltijd, is niet geaccepteerd',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Automatische back-ups';

  @override
  String get autoBackupDetail => 'Een volledige kopie van je recepten en foto\'s, vanzelf bewaard';

  @override
  String get autoBackupHowOften => 'Hoe vaak';

  @override
  String get autoBackupDaily => 'Elke dag';

  @override
  String get autoBackupWeekly => 'Elke week';

  @override
  String get autoBackupKeep => 'Back-ups om te bewaren';

  @override
  String get autoBackupFolder => 'Map';

  @override
  String get autoBackupInApp => 'In de app';

  @override
  String get autoBackupInAppHint => 'Back-ups in de app gaan verloren als je de app verwijdert. Deel er af en toe een om die ergens anders te bewaren.';

  @override
  String get autoBackupChooseFolder => 'Kies een map';

  @override
  String get autoBackupUseApp => 'In de app bewaren';

  @override
  String get autoBackupLast => 'Laatste back-up';

  @override
  String get autoBackupNow => 'Nu een back-up maken';

  @override
  String get autoBackupRunning => 'Back-up maken...';

  @override
  String get autoBackupDone => 'Back-up opgeslagen.';

  @override
  String get autoBackupFailed => 'De back-up kon niet worden opgeslagen. Je oudere back-ups zijn er nog.';

  @override
  String get autoBackupNoSpace => 'Er is niet genoeg ruimte voor een back-up. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String get autoBackupNoFolder => 'De app kan niet in deze map opslaan. Kies een andere.';

  @override
  String get autoBackupList => 'Opgeslagen back-ups';

  @override
  String get autoBackupRestoreTitle => 'Deze back-up terugzetten?';

  @override
  String get autoBackupRestoreBody => 'Recepten die hier ontbreken worden toegevoegd. Recepten die hier nieuwer zijn blijven zoals ze zijn. Er wordt niets verwijderd.';

  @override
  String get safetyCopiesTitle => 'Veiligheidskopieën';

  @override
  String get safetyCopiesDetail => 'Ga terug naar hoe het was voor een update, terugzetten of wissen';

  @override
  String get safetyCopiesEmpty => 'Nog geen veiligheidskopieën. De app maakt er zelf een voor een update, terugzetten of wissen, en bewaart de laatste drie.';

  @override
  String get safetyCopyUpgrade => 'Voor een app-update';

  @override
  String get safetyCopyRestore => 'Voor het terugzetten';

  @override
  String get safetyCopyReset => 'Voor het wissen van lokale gegevens';

  @override
  String get safetyCopyGoBack => 'Voor het teruggaan naar een kopie';

  @override
  String get safetyCopyUse => 'Teruggaan';

  @override
  String get safetyCopyUseTitle => 'Teruggaan naar deze kopie?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Je recepten worden weer zoals ze waren op $date. Hoe ze nu zijn wordt ook als kopie bewaard, dus je kunt dit ongedaan maken.';
  }

  @override
  String get safetyCopyUsed => 'Klaar. Je recepten zijn terug.';

  @override
  String get safetyCopyFailed => 'Deze kopie kon niet worden gebruikt. Er is niets veranderd.';

  @override
  String get trashRecipesHeading => 'Recepten';

  @override
  String trashCookbookDelete(String name) {
    return '\"$name\" en alle recepten erin voorgoed verwijderen? Dit kan niet ongedaan worden gemaakt.';
  }

  @override
  String get resetSaving => 'Eerst alles in de cloud opslaan...';

  @override
  String get resetNotSaved => 'Niet alles kon in de cloud worden opgeslagen. Wat alleen op dit apparaat staat, zou verloren gaan.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s konden niet worden teruggezet.',
      one: '1 foto kon niet worden teruggezet.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'Er is niet genoeg ruimte op dit apparaat, dus er is niets geïmporteerd. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String get restoreAlreadyHere => 'Alles uit deze back-up staat hier al.';

  @override
  String get errorTryAgainHint => 'Probeer het opnieuw.';

  @override
  String get errorDeviceFull => 'Er is niet genoeg ruimte op dit apparaat. Maak ruimte vrij en probeer het opnieuw.';

  @override
  String get communityPublishTooLarge => 'Dit kookboek heeft te veel foto\'s om te publiceren. Laat er een paar weg en probeer het opnieuw.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten in dit bestand konden niet worden gelezen en staan niet in de lijst.',
      one: '1 recept in dit bestand kon niet worden gelezen en staat niet in de lijst.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Haal het vinkje weg bij recepten die je niet wilt importeren.';

  @override
  String aiKeepCount(int count, int total) {
    return '$count van $total worden geïmporteerd.';
  }

  @override
  String get aiNothingSelected => 'Niets geselecteerd';

  @override
  String get aiHidePrompt => 'Prompt verbergen';

  @override
  String get aiViewPrompt => 'Prompt bekijken';

  @override
  String aiIncludeRecipe(String title) {
    return '$title importeren';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return '$title weglaten';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'Standaard: $system';
  }

  @override
  String get unitsDefaultOriginal => 'Standaard: altijd zoals geschreven';

  @override
  String get unitsChangeDefault => 'Standaard wijzigen in instellingen';

  @override
  String exampleValue(String example) {
    return 'bijv. $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten verplaatst naar \"$name\"',
      one: 'Verplaatst naar \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recepten gekopieerd naar \"$name\"',
      one: 'Gekopieerd naar \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'Prioriteit';

  @override
  String get listGenPickAll => 'Kies een recept voor elk ingrediënt';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Alleen de eerste $count recepten worden gebruikt. Sommige gekoppelde recepten kunnen ontbreken.';
  }

  @override
  String get listGenLinksTooDeep => 'Deze recepten zijn over veel niveaus gekoppeld. Sommige kunnen ontbreken.';

  @override
  String get storeListTitle => 'Boodschappenlijst van Recipe Spellbook';

  @override
  String storeCreatingList(String store) {
    return 'Lijst maken op $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'Vezels ($grams g) lijken erg hoog. De meeste recepten hebben in totaal 5 tot 30 g.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'Suiker ($sugar g) is meer dan alle koolhydraten ($carbs g). Controleer de gekoppelde ingrediënten.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Eiwit ($grams g) is ongewoon hoog. Controleer de gekoppelde ingrediënten.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'De calorieën passen niet bij eiwit, koolhydraten en vet. Verwacht: ongeveer $calories kcal.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'Vet ($grams g) lijkt hoog. Controleer de hoeveelheden boter en olie.';
  }

  @override
  String importedFromSource(String source) {
    return 'Geïmporteerd van $source';
  }

  @override
  String get importedFromWeb => 'Geïmporteerd van het web';

  @override
  String get platformWeb => 'het web';

  @override
  String get backupCollecting => 'Gegevens verzamelen...';

  @override
  String backupDownloadingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto\'s downloaden...',
      one: '$count foto downloaden...',
    );
    return '$_temp0';
  }

  @override
  String get backupWriting => 'Gegevens schrijven...';

  @override
  String get backupCompressing => 'Comprimeren...';

  @override
  String backupWritingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Back-up met $count foto\'s schrijven...',
      one: 'Back-up met $count foto schrijven...',
    );
    return '$_temp0';
  }

  @override
  String get exportSaveRecipes => 'Recepten opslaan';

  @override
  String get exportSaveBackup => 'Volledige back-up opslaan';

  @override
  String get exportSubject => 'Export van Recipe Spellbook';

  @override
  String get backupSubject => 'Volledige back-up van Recipe Spellbook';

  @override
  String get importedCookbookName => 'Geïmporteerd kookboek';

  @override
  String nameImported(String name) {
    return '$name (geïmporteerd)';
  }

  @override
  String nameCopy(String name) {
    return '$name (kopie)';
  }

  @override
  String get communityAnonymousChef => 'Anonieme chef';

  @override
  String get untitled => 'Naamloos';

  @override
  String recipeRestingNote(String time) {
    return 'Rusten of koelen: $time';
  }

  @override
  String get shareSomeone => 'Iemand';

  @override
  String get cookbookMember => 'Lid';

  @override
  String guidePictureLabel(String title) {
    return 'Schermafbeelding: $title';
  }
}
