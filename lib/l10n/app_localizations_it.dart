// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get plannerPrevWeek => 'Settimana precedente';

  @override
  String get convertToSection => 'Converti in sezione';

  @override
  String get convertToStep => 'Converti in passaggio';

  @override
  String get addSection => 'Aggiungi sezione';

  @override
  String get sectionLabel => 'Sezione';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps passaggi',
      one: '1 passaggio',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections sezioni',
      one: '1 sezione',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'Home';

  @override
  String get navCookbooks => 'Ricettari';

  @override
  String get navPlanner => 'Pianificatore';

  @override
  String get navShopping => 'Spesa';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get homeGreeting => 'Bentornato!';

  @override
  String get homeQuickAccess => 'Accesso rapido';

  @override
  String get homeMealPlan => 'Pasti di oggi';

  @override
  String get homePinnedRecipes => 'Ricette pinnate';

  @override
  String get homeRecentRecipes => 'Viste di recente';

  @override
  String get homeNoMealsPlanned => 'Nessun pasto pianificato per oggi';

  @override
  String get homeNoPinnedRecipes => 'Nessuna ricetta pinnata';

  @override
  String get homeNoRecentRecipes => 'Nessuna ricetta recente';

  @override
  String get recipesTitle => 'Ricette';

  @override
  String get recipesEmpty => 'Nessuna ricetta';

  @override
  String get recipesEmptySubtitle => 'Aggiungi la tua prima ricetta per iniziare';

  @override
  String get recipeAdd => 'Aggiungi ricetta';

  @override
  String get recipeEdit => 'Modifica ricetta';

  @override
  String get recipeDelete => 'Elimina ricetta';

  @override
  String get recipeDeleteConfirm => 'Sei sicuro di voler eliminare questa ricetta?';

  @override
  String get recipeFavorite => 'Aggiungi ai preferiti';

  @override
  String get recipeUnfavorite => 'Rimuovi dai preferiti';

  @override
  String get recipePin => 'Pinna ricetta';

  @override
  String get recipeUnpin => 'Rimuovi pin';

  @override
  String get recipeShare => 'Condividi ricetta';

  @override
  String get recipePrint => 'Stampa ricetta';

  @override
  String get recipeDuplicate => 'Duplica ricetta';

  @override
  String get recipeAddToMealPlan => 'Aggiungi al piano pasti';

  @override
  String get recipeAddToShoppingList => 'Aggiungi alla lista della spesa';

  @override
  String get recipeStartCooking => 'Inizia a cucinare';

  @override
  String get recipeFieldTitle => 'Titolo';

  @override
  String get recipeFieldDescription => 'Descrizione';

  @override
  String get recipeFieldIngredients => 'Ingredienti';

  @override
  String get recipeFieldInstructions => 'Istruzioni';

  @override
  String get recipeFieldNotes => 'Note';

  @override
  String get notesTitle => 'Note';

  @override
  String get recipeFieldServings => 'Porzioni';

  @override
  String get recipeFieldPrepTime => 'Tempo di preparazione';

  @override
  String get recipeFieldCookTime => 'Tempo di cottura';

  @override
  String get recipeFieldTotalTime => 'Tempo totale';

  @override
  String get recipeFieldSource => 'Fonte';

  @override
  String get recipeFieldCourse => 'Portata';

  @override
  String get recipeFieldCategory => 'Categoria';

  @override
  String get recipeFieldTags => 'Tag';

  @override
  String get recipeFieldRating => 'Valutazione';

  @override
  String get ratingCommon => 'Comune';

  @override
  String get ratingUncommon => 'Non comune';

  @override
  String get ratingRare => 'Raro';

  @override
  String get ratingEpic => 'Epico';

  @override
  String get ratingLegendary => 'Leggendario';

  @override
  String get ratingUnrated => 'Non valutato';

  @override
  String get minutesAbbrev => 'min';

  @override
  String get hoursAbbrev => 'ore';

  @override
  String get servingsUnit => 'porzioni';

  @override
  String get ingredientsTitle => 'Ingredienti';

  @override
  String get ingredientsEmpty => 'Nessun ingrediente aggiunto';

  @override
  String get ingredientAdd => 'Aggiungi ingrediente';

  @override
  String get ingredientPlaceholder => 'es., 2 tazze di farina';

  @override
  String get instructionsTitle => 'Istruzioni';

  @override
  String get instructionsEmpty => 'Nessuna istruzione aggiunta';

  @override
  String get instructionAdd => 'Aggiungi fase';

  @override
  String get instructionPlaceholder => 'Descrivi questa fase...';

  @override
  String stepNumber(int number) {
    return 'Fase $number';
  }

  @override
  String get cookbooksTitle => 'Ricettari';

  @override
  String get cookbooksEmpty => 'Nessun ricettario';

  @override
  String get cookbookAdd => 'Nuovo ricettario';

  @override
  String get isbnScreenTitle => 'Aggiungi un ricettario dal codice a barre';

  @override
  String get isbnAddFromBarcode => 'Scansiona il codice a barre di un ricettario';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Aggiungi un ricettario stampato tramite il suo ISBN';

  @override
  String get isbnCreateBlank => 'Crea un nuovo ricettario';

  @override
  String get isbnCreateBlankSubtitle => 'Inizia una raccolta vuota';

  @override
  String get isbnPointCamera => 'Punta la fotocamera sul codice a barre sul retro della copertina';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'Oppure digita l\'ISBN stampato sopra il codice a barre';

  @override
  String get isbnLookUp => 'Cerca';

  @override
  String get isbnInvalid => 'Non sembra un ISBN valido. Controlla le 10 o 13 cifre e riprova.';

  @override
  String get isbnLookingUp => 'Ricerca del libro…';

  @override
  String get isbnNotFound => 'Non abbiamo trovato questo libro nei cataloghi. Compila i dettagli e lo aggiungeremo comunque.';

  @override
  String get isbnTitleLabel => 'Titolo';

  @override
  String get isbnAuthorLabel => 'Autore';

  @override
  String get isbnAddToLibrary => 'Aggiungi ai miei ricettari';

  @override
  String get isbnScanAnother => 'Scansiona un altro libro';

  @override
  String get isbnAlreadyAdded => 'Questo libro è già tra i tuoi ricettari.';

  @override
  String get isbnOpenCookbook => 'Apri ricettario';

  @override
  String get isbnAddedTitle => 'Aggiunto ai tuoi ricettari';

  @override
  String get isbnAddedBody => 'Ora aggiungi le ricette che cucini da questo libro.';

  @override
  String get isbnAddRecipes => 'Aggiungi ricette da questo libro';

  @override
  String isbnPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pagine',
      one: 'pagina',
    );
    return '$count $_temp0';
  }

  @override
  String get isbnScanBookDetected => 'È il codice a barre di un libro. Apro lo scanner dei ricettari.';

  @override
  String get isbnCameraUnavailable => 'Fotocamera non disponibile. Puoi comunque digitare l\'ISBN qui sotto.';

  @override
  String get bookScanAction => 'Scansiona pagine';

  @override
  String get bookScanFromBook => 'Scansiona pagine da questo libro';

  @override
  String get bookScanIntroTitle => 'Scansiona pagine da questo libro';

  @override
  String bookScanIntroBody(String book) {
    return 'Fotografa le pagine delle ricette una dopo l\'altra. Vengono lette su questo dispositivo e ogni ricetta viene archiviata in $book.';
  }

  @override
  String get bookScanTipLightTitle => 'Pagina piatta, buona luce';

  @override
  String get bookScanTipLightBody => 'Ombre e pagine incurvate sono più difficili da leggere.';

  @override
  String get bookScanTipOrderTitle => 'Una pagina dopo l\'altra';

  @override
  String get bookScanTipOrderBody => 'Se una ricetta continua sulla pagina successiva, le due parti vengono unite per te.';

  @override
  String get bookScanTipPagesTitle => 'I numeri di pagina vengono conservati';

  @override
  String get bookScanTipPagesBody => 'Ogni ricetta viene salvata con la pagina da cui proviene.';

  @override
  String get bookScanStart => 'Inizia la scansione';

  @override
  String get bookScanChoosePhotos => 'Scegli invece delle foto';

  @override
  String get bookScanChoosePhotosShort => 'Scegli foto';

  @override
  String get bookScanTile => 'Pagine di libro';

  @override
  String get bookScanMoreSubtitle => 'Trasforma le pagine di un ricettario stampato in ricette';

  @override
  String get bookScanPrivacy => 'Le pagine vengono lette su questo dispositivo. Non viene caricato nulla.';

  @override
  String get bookScanPrivacySynced => 'Le pagine vengono lette su questo dispositivo. Le ricette che aggiungi vengono sincronizzate con le loro immagini.';

  @override
  String get bookScanCameraDenied => 'L\'accesso alla fotocamera è disattivato per Recipe Spellbook. Attivalo nelle Impostazioni, oppure scegli foto che hai già scattato.';

  @override
  String get bookScanScannerFailed => 'Impossibile aprire lo scanner. Puoi comunque scegliere foto che hai già scattato.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Una scansione precedente è stata interrotta. Le sue $count pagine sono ancora su questo dispositivo.',
      one: 'Una scansione precedente è stata interrotta. La sua pagina è ancora su questo dispositivo.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Leggi le $count pagine',
      one: 'Leggi la pagina',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'Puoi solo visualizzare questo ricettario, quindi non puoi aggiungervi ricette.';

  @override
  String get bookScanReadingTitle => 'Lettura delle pagine';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Pagina $current di $total';
  }

  @override
  String get bookScanFindingRecipes => 'Ricerca delle ricette';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Trovate $count ricette',
      one: 'Trovata 1 ricetta',
      zero: 'Nessuna ricetta trovata',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return 'p. $page';
  }

  @override
  String bookScanPages(String pages) {
    return 'pp. $pages';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book, p. $page';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book, pp. $pages';
  }

  @override
  String get bookScanNoPageNumbers => 'Nessun numero di pagina trovato';

  @override
  String get bookScanSetPageNumbers => 'Imposta i numeri di pagina';

  @override
  String get bookScanChangePageNumbers => 'Numeri di pagina';

  @override
  String get bookScanPageNumbersTitle => 'Numeri di pagina';

  @override
  String get bookScanFirstPageLabel => 'Prima pagina';

  @override
  String get bookScanFirstPageHelp => 'Il numero stampato sulla prima pagina che hai scansionato. Le altre seguono in ordine.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienti',
      one: '1 ingrediente',
      zero: 'Nessun ingrediente',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '1 passaggio',
      zero: 'Nessun passaggio',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Manca il titolo';

  @override
  String get bookScanIssueIngredients => 'Nessun ingrediente trovato';

  @override
  String get bookScanIssueSteps => 'Nessun passaggio trovato';

  @override
  String get bookScanDuplicate => 'Già in questo ricettario';

  @override
  String get bookScanUntitled => 'Ricetta senza titolo';

  @override
  String get bookScanMergeNext => 'Unisci con la successiva';

  @override
  String get bookScanSplit => 'Dividi in due';

  @override
  String get bookScanDiscarded => 'Ricetta scartata';

  @override
  String get bookScanMerged => 'Ricette unite';

  @override
  String get bookScanSplitHelp => 'Tocca la riga in cui inizia la seconda ricetta.';

  @override
  String get bookScanSplitEditedNote => 'Entrambe le metà vengono rilette dalla pagina, quindi le modifiche a questa ricetta verranno sostituite.';

  @override
  String get bookScanSplitFailed => 'Quella riga non può essere l\'inizio di una seconda ricetta.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count ricette',
      one: 'Aggiungi 1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return 'Aggiunta $current di $total';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette aggiunte a $book',
      one: '1 ricetta aggiunta a $book',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile aggiungere $count ricette',
      one: 'Non è stato possibile aggiungere 1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Scegli un ricettario';

  @override
  String get bookScanChooseCookbook => 'Scegli il ricettario in cui mettere le ricette scansionate.';

  @override
  String get bookScanNoCookbook => 'Non c\'è nessun ricettario a cui aggiungere ricette.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return '$book non è più su questo dispositivo. Scegli il ricettario in cui mettere queste ricette.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return '$book non è più su questo dispositivo e non c\'è nessun altro ricettario a cui aggiungere queste ricette.';
  }

  @override
  String get bookScanMore => 'Scansiona altre pagine';

  @override
  String get bookScanEmptyTitle => 'Nessuna ricetta trovata';

  @override
  String get bookScanEmptyBody => 'Le pagine sono state lette, ma nessuna sembrava una ricetta. Riprova con l\'intera pagina nella foto.';

  @override
  String get bookScanNothingReadTitle => 'Non è stato possibile leggere nulla';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile leggere nessuna delle $count pagine. Riprova con una buona luce e l\'intera pagina nella foto.',
      one: 'Non è stato possibile leggere la pagina. Riprova con una buona luce e l\'intera pagina nella foto.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'Non resta nulla da aggiungere';

  @override
  String get bookScanNothingLeftBody => 'Ogni ricetta trovata è stata aggiunta o scartata. Scansiona altre pagine, oppure torna indietro.';

  @override
  String get bookScanTryAgain => 'Scansiona di nuovo';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile leggere $count pagine. Scansionale di nuovo per aggiungere ciò che manca.',
      one: 'Non è stato possibile leggere 1 pagina. Scansionala di nuovo per aggiungere ciò che manca.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile leggere le foto $photos. Scansiona di nuovo quelle pagine per aggiungere ciò che manca.',
      one: 'Non è stato possibile leggere la foto $photos. Scansiona di nuovo quella pagina per aggiungere ciò che manca.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'Scartare questa scansione?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le $count ricette trovate non verranno aggiunte.',
      one: 'La ricetta trovata non verrà aggiunta.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Continua a controllare';

  @override
  String get bookScanEditTitle => 'Modifica ricetta';

  @override
  String get bookScanFieldPage => 'Pagina';

  @override
  String get bookScanFieldSteps => 'Passaggi';

  @override
  String get bookScanIngredientsHelp => 'Uno per riga. Termina una riga con i due punti per farne un\'intestazione.';

  @override
  String get bookScanStepsHelp => 'Un passaggio per riga.';

  @override
  String get bookScanViewPage => 'Vedi la pagina';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Pagina $current di $total';
  }

  @override
  String get bookScanOptions => 'Altre opzioni';

  @override
  String get recipeSourceOpen => 'Apri la fonte';

  @override
  String get cookbookEdit => 'Modifica ricettario';

  @override
  String get cookbookDelete => 'Elimina ricettario';

  @override
  String get cookbookDeleteConfirm => 'Eliminare questo ricettario e tutte le ricette?';

  @override
  String cookbookRecipeCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ricette',
      one: '1 ricetta',
      zero: 'Nessuna ricetta',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Gastronomia';

  @override
  String get shoppingCannedGoods => 'Conserve e zuppe';

  @override
  String get shoppingCondiments => 'Condimenti e salse';

  @override
  String get shoppingGrainsAndPasta => 'Cereali, pasta e riso';

  @override
  String get shoppingCookingAndBaking => 'Cucina e pasticceria';

  @override
  String get shoppingBreakfastCereal => 'Colazione e cereali';

  @override
  String get shoppingBeerWineSpirits => 'Birra, vino e liquori';

  @override
  String get shoppingBaby => 'Prodotti per bambini';

  @override
  String get shoppingPet => 'Prodotti per animali';

  @override
  String get shoppingHousehold => 'Casa';

  @override
  String get shoppingPersonalCare => 'Cura personale';

  @override
  String get plannerTitle => 'Pianificatore pasti';

  @override
  String get plannerEmpty => 'Nessun pasto pianificato';

  @override
  String get plannerEmptySubtitle => 'Tocca + per aggiungere un pasto';

  @override
  String get plannerAddMeal => 'Aggiungi pasto';

  @override
  String get plannerToday => 'Oggi';

  @override
  String get plannerThisWeek => 'Questa settimana';

  @override
  String get plannerBreakfast => 'Colazione';

  @override
  String get plannerLunch => 'Pranzo';

  @override
  String get plannerDinner => 'Cena';

  @override
  String get plannerSnack => 'Spuntino';

  @override
  String get shoppingTitle => 'Lista della spesa';

  @override
  String get addFirstItem => 'Aggiungi il primo elemento';

  @override
  String get addAMeal => 'Aggiungi un pasto';

  @override
  String get clearFilters => 'Cancella filtri';

  @override
  String get shoppingEmpty => 'La tua lista è vuota';

  @override
  String get shoppingEmptySubtitle => 'Aggiungi articoli o importa dalle ricette';

  @override
  String get shoppingAddItem => 'Aggiungi articolo...';

  @override
  String get shoppingCheckedItems => 'Articoli spuntati';

  @override
  String get shoppingClearChecked => 'Rimuovi spuntati';

  @override
  String get shoppingClearAll => 'Rimuovi tutto';

  @override
  String get shoppingCategories => 'Categorie spesa';

  @override
  String get shoppingUncategorized => 'Non categorizzato';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli',
      one: '1 articolo',
      zero: 'Nessun articolo',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Condivisa';

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsAppearance => 'Aspetto';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeMode => 'Modalità tema';

  @override
  String get settingsThemeModeSystem => 'Sistema';

  @override
  String get settingsThemeModeLight => 'Chiaro';

  @override
  String get settingsThemeModeDark => 'Scuro';

  @override
  String get settingsLanguage => 'Lingua';

  @override
  String get settingsMeasurements => 'Misurazioni';

  @override
  String get settingsMeasurementsUS => 'US (tazze, oz)';

  @override
  String get settingsMeasurementsMetric => 'Metrico (ml, g)';

  @override
  String get settingsKitchenBuddy => 'Modalità RPG';

  @override
  String get settingsKitchenBuddySubtitle => 'Abilita testo e immagini in stile fantasy';

  @override
  String get settingsRecipes => 'Ricette';

  @override
  String get settingsManageCourses => 'Gestisci portate';

  @override
  String get settingsManageCategories => 'Gestisci categorie';

  @override
  String get settingsManageTags => 'Gestisci tag';

  @override
  String get settingsData => 'Dati';

  @override
  String get settingsExport => 'Esporta dati';

  @override
  String get settingsExportSubtitle => 'Backup delle tue ricette';

  @override
  String get settingsImport => 'Importa dati';

  @override
  String get settingsImportSubtitle => 'Ripristina da backup';

  @override
  String get settingsImportFromApps => 'Importa da altre app';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela e altro';

  @override
  String get settingsAbout => 'Informazioni';

  @override
  String settingsVersion(String version) {
    return 'Versione $version';
  }

  @override
  String get settingsPrivacy => 'Informativa sulla privacy';

  @override
  String get settingsTerms => 'Termini di servizio';

  @override
  String get settingsFeedback => 'Invia feedback';

  @override
  String get importTitle => 'Importa';

  @override
  String get importCreate => 'Crea';

  @override
  String get importCreateSubtitle => 'Scrivi la tua ricetta';

  @override
  String get importSubtitle => 'Da URL, immagine o file';

  @override
  String get importChooseMethod => 'Come vuoi aggiungere la tua ricetta?';

  @override
  String get importProgress => 'Importazione in corso...';

  @override
  String get importFromURL => 'Da URL';

  @override
  String get importFromImage => 'Da immagine';

  @override
  String get importFromFile => 'Importa da file';

  @override
  String get importFromText => 'Importa da testo';

  @override
  String get importProcessing => 'Elaborazione...';

  @override
  String get importSuccess => 'Ricetta importata con successo';

  @override
  String get importError => 'Importazione fallita';

  @override
  String get importBulkTitle => 'Importa ricette';

  @override
  String importBulkFound(int count) {
    return 'Trovate $count ricette';
  }

  @override
  String get importBulkImportAll => 'Importa tutto';

  @override
  String get importBulkImportFirst => 'Importa la prima';

  @override
  String get searchTitle => 'Cerca';

  @override
  String get searchHint => 'Cerca ricette...';

  @override
  String get searchNoResults => 'Nessuna ricetta trovata';

  @override
  String get searchFilters => 'Filtri';

  @override
  String get actionSave => 'Salva';

  @override
  String get actionCancel => 'Annulla';

  @override
  String get actionDelete => 'Elimina';

  @override
  String get actionEdit => 'Modifica';

  @override
  String get actionAdd => 'Aggiungi';

  @override
  String get actionDone => 'Fatto';

  @override
  String get actionClose => 'Chiudi';

  @override
  String get actionConfirm => 'Conferma';

  @override
  String get actionUndo => 'Annulla';

  @override
  String get actionRetry => 'Riprova';

  @override
  String get actionCopy => 'Copia';

  @override
  String get actionPaste => 'Incolla';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => 'Condividi';

  @override
  String get actionClear => 'Cancella';

  @override
  String get errorGeneric => 'Qualcosa è andato storto';

  @override
  String get errorNetwork => 'Errore di rete. Controlla la connessione.';

  @override
  String get errorNotFound => 'Non trovato';

  @override
  String get errorInvalidURL => 'URL non valido';

  @override
  String get successSaved => 'Salvato con successo';

  @override
  String get successDeleted => 'Eliminato con successo';

  @override
  String get successCopied => 'Copiato negli appunti';

  @override
  String get confirmDeleteTitle => 'Conferma eliminazione';

  @override
  String get confirmDeleteMessage => 'Questa azione non può essere annullata.';

  @override
  String get emptyStateTitle => 'Niente qui ancora';

  @override
  String get emptyStateSubtitle => 'Inizia aggiungendo il tuo primo elemento';

  @override
  String get dateToday => 'Oggi';

  @override
  String get dateYesterday => 'Ieri';

  @override
  String get dateTomorrow => 'Domani';

  @override
  String timeMinutes(int count) {
    return '$count min';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ore',
      one: 'ora',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Cestino';

  @override
  String get trashEmpty => 'Il cestino è vuoto';

  @override
  String get trashEmptySubtitle => 'Le ricette eliminate appaiono qui per 30 giorni';

  @override
  String get trashRestore => 'Ripristina';

  @override
  String get trashRestored => 'ripristinato';

  @override
  String get trashDeletePermanently => 'Elimina definitivamente';

  @override
  String get trashEmptyTrash => 'Svuota cestino';

  @override
  String get trashEmptyConfirm => 'Questo eliminerà definitivamente tutte le ricette nel cestino.';

  @override
  String get trashEmptied => 'Cestino svuotato';

  @override
  String get trashDeleted => 'Eliminato';

  @override
  String get trashDeletedToday => 'Eliminato oggi';

  @override
  String get trashDeletedYesterday => 'Eliminato ieri';

  @override
  String trashDeletedDaysAgo(int days) {
    return 'Eliminato $days giorni fa';
  }

  @override
  String get trashExpiresToday => 'Scade oggi';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'giorni',
      one: 'giorno',
    );
    return 'Ancora $days $_temp0';
  }

  @override
  String get cookingModeTitle => 'Modalità cucina';

  @override
  String get cookingSetTimer => 'Imposta timer';

  @override
  String get cookingTimerDone => 'Timer finito!';

  @override
  String get cookingTimerFinished => 'Il tuo timer è terminato.';

  @override
  String get cookingExitTitle => 'Uscire dalla modalità cucina?';

  @override
  String get cookingExitMessage => 'I tuoi progressi andranno persi.';

  @override
  String get cookingExit => 'Esci';

  @override
  String get cookingFinish => 'Termina';

  @override
  String get taxonomyAddCourse => 'Aggiungi portata';

  @override
  String get taxonomyEditCourse => 'Modifica portata';

  @override
  String get taxonomyDeleteCourse => 'Elimina portata?';

  @override
  String get taxonomyAddCategory => 'Aggiungi categoria';

  @override
  String get taxonomyEditCategory => 'Modifica categoria';

  @override
  String get taxonomyDeleteCategory => 'Elimina categoria?';

  @override
  String get taxonomyBuiltIn => 'Predefinito';

  @override
  String get taxonomyCustom => 'Personalizzato';

  @override
  String get taxonomyRestoreDefaults => 'Ripristina predefiniti';

  @override
  String get taxonomyDefaultsRestored => 'Predefiniti ripristinati';

  @override
  String get taxonomyCourseName => 'Nome portata';

  @override
  String get taxonomyCourseNameHint => 'es., Brunch, Antipasto';

  @override
  String get taxonomyCategoryName => 'Nome categoria';

  @override
  String get taxonomyCategoryNameHint => 'es., Senza glutine, Pochi carboidrati';

  @override
  String get taxonomyEmojiHint => 'Tocca il campo emoji per modificarlo';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return 'Eliminare \"$name\"? Le ricette con questa portata diventeranno non categorizzate.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return 'Eliminare \"$name\"? Le ricette con questa categoria diventeranno non categorizzate.';
  }

  @override
  String get settingsQuickAccess => 'Accesso rapido';

  @override
  String get settingsPlaceholders => 'Immagini segnaposto';

  @override
  String get actionView => 'Visualizza';

  @override
  String get browseViewAll => 'Vedi tutte le ricette';

  @override
  String browseRecipesTotal(int count) {
    return '$count ricette in totale';
  }

  @override
  String get browseCourses => 'Portate';

  @override
  String get browseCategories => 'Categorie';

  @override
  String get browseNoCourse => 'Senza portata';

  @override
  String get browseUncategorized => 'Non categorizzato';

  @override
  String get favoritesTitle => 'Preferiti';

  @override
  String get favoritesEmpty => 'Nessuna ricetta preferita';

  @override
  String get favoritesEmptySubtitle => 'Tocca la stella su qualsiasi ricetta per aggiungerla qui';

  @override
  String get favoritesRemoved => 'Rimosso dai preferiti';

  @override
  String get recentTitle => 'Viste di recente';

  @override
  String get recentEmpty => 'Nessuna ricetta recente';

  @override
  String get recentEmptySubtitle => 'Le ricette che visualizzi appariranno qui';

  @override
  String get recentJustNow => 'Proprio ora';

  @override
  String recentMinutesAgo(int count) {
    return '$count min fa';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count ore fa';
  }

  @override
  String get recentYesterday => 'Ieri';

  @override
  String recentDaysAgo(int count) {
    return '$count giorni fa';
  }

  @override
  String get importFromUrl => 'Importa da URL';

  @override
  String get importUrlHint => 'URL ricetta';

  @override
  String get importUrlPlaceholder => 'https://esempio.com/ricetta';

  @override
  String get importFetch => 'Recupera ricetta';

  @override
  String get importFetching => 'Recupero in corso...';

  @override
  String get importPreview => 'Anteprima';

  @override
  String get importRecipeFound => 'Ricetta trovata!';

  @override
  String get importReviewSave => 'Rivedi e salva';

  @override
  String get importEditBeforeSave => 'Puoi modificare la ricetta prima di salvare';

  @override
  String get importSupportedSites => 'Siti supportati';

  @override
  String get importSupportedSitesInfo => 'Funziona con la maggior parte dei siti di ricette!';

  @override
  String get importFromScan => 'Scansiona ricetta';

  @override
  String get importFromPdf => 'Importa da PDF';

  @override
  String get cookbookNew => 'Nuovo ricettario';

  @override
  String get cookbookNameLabel => 'Nome ricettario';

  @override
  String get cookbookNameHint => 'es., Ricette di famiglia';

  @override
  String get cookbookDescLabel => 'Descrizione';

  @override
  String get cookbookDescHint => 'Una raccolta di ricette...';

  @override
  String get cookbookAddCover => 'Aggiungi copertina';

  @override
  String get cookbookTapToAdd => 'Tocca per aggiungere immagine di copertina';

  @override
  String get cookbookDeleteTitle => 'Eliminare ricettario?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saranno spostate',
      one: 'Sarà spostata',
    );
    return 'Questo ricettario contiene $count $_temp0. $_temp1 nel cestino.';
  }

  @override
  String get cookbookCannotDelete => 'Non puoi eliminare il tuo unico ricettario';

  @override
  String get fontSizeTitle => 'Dimensione testo';

  @override
  String get fontSizeReset => 'Ripristina predefinito';

  @override
  String get fontSizeSmaller => 'Testo più piccolo';

  @override
  String get fontSizeLarger => 'Testo più grande';

  @override
  String get defaultCookbookName => 'Le mie ricette';

  @override
  String get defaultCookbookDescription => 'La tua raccolta personale di ricette';

  @override
  String get defaultShoppingListName => 'Lista della spesa';

  @override
  String get courseBreakfast => 'Colazione';

  @override
  String get courseLunch => 'Pranzo';

  @override
  String get courseDinner => 'Cena';

  @override
  String get courseAppetizer => 'Antipasto';

  @override
  String get courseSoup => 'Zuppa';

  @override
  String get courseSalad => 'Insalata';

  @override
  String get courseMain => 'Piatto principale';

  @override
  String get courseSide => 'Contorno';

  @override
  String get courseDessert => 'Dessert';

  @override
  String get courseSnack => 'Spuntino';

  @override
  String get courseBeverage => 'Bevanda';

  @override
  String get categoryQuick => 'Veloce & Facile';

  @override
  String get categoryHealthy => 'Sano';

  @override
  String get categoryComfort => 'Confortante';

  @override
  String get categoryVegetarian => 'Vegetariano';

  @override
  String get categoryVegan => 'Vegano';

  @override
  String get categoryGlutenFree => 'Senza glutine';

  @override
  String get categoryDairyFree => 'Senza latticini';

  @override
  String get categoryLowCarb => 'Pochi carboidrati';

  @override
  String get categorySpicy => 'Piccante';

  @override
  String get categoryFamilyFriendly => 'Per la famiglia';

  @override
  String get categoryParty => 'Festa';

  @override
  String get categoryHoliday => 'Festività';

  @override
  String get categoryBbq => 'Barbecue e griglia';

  @override
  String get categoryBaking => 'Pasticceria';

  @override
  String get shoppingProduce => 'Frutta & Verdura';

  @override
  String get shoppingDairy => 'Latticini & Uova';

  @override
  String get shoppingMeat => 'Carne & Pollame';

  @override
  String get shoppingSeafood => 'Pesce & Frutti di mare';

  @override
  String get shoppingBakery => 'Panetteria';

  @override
  String get shoppingFrozen => 'Surgelati';

  @override
  String get shoppingPantry => 'Dispensa';

  @override
  String get shoppingSpices => 'Spezie & Aromi';

  @override
  String get shoppingBeverages => 'Bevande';

  @override
  String get shoppingSnacks => 'Snack';

  @override
  String get shoppingInternational => 'Internazionale';

  @override
  String get shoppingOther => 'Altro';

  @override
  String get unitCup => 'tazza';

  @override
  String get unitCups => 'tazze';

  @override
  String get unitTablespoon => 'cucchiaio';

  @override
  String get unitTablespoonAbbrev => 'cucch.';

  @override
  String get unitTeaspoon => 'cucchiaino';

  @override
  String get unitTeaspoonAbbrev => 'c.';

  @override
  String get unitFluidOunce => 'oncia liquida';

  @override
  String get unitFluidOunceAbbrev => 'fl oz';

  @override
  String get unitPint => 'pinta';

  @override
  String get unitQuart => 'quarto';

  @override
  String get unitGallon => 'gallone';

  @override
  String get unitMilliliter => 'millilitro';

  @override
  String get unitMilliliterAbbrev => 'ml';

  @override
  String get unitLiter => 'litro';

  @override
  String get unitLiterAbbrev => 'L';

  @override
  String get unitOunce => 'oncia';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'libbra';

  @override
  String get unitPoundAbbrev => 'lb';

  @override
  String get unitGram => 'grammo';

  @override
  String get unitGramAbbrev => 'g';

  @override
  String get unitKilogram => 'chilogrammo';

  @override
  String get unitKilogramAbbrev => 'kg';

  @override
  String get unitPinch => 'pizzico';

  @override
  String get unitDash => 'goccio';

  @override
  String get unitClove => 'spicchio';

  @override
  String get unitCloves => 'spicchi';

  @override
  String get unitHead => 'testa';

  @override
  String get unitBunch => 'mazzo';

  @override
  String get unitCan => 'lattina';

  @override
  String get unitPackage => 'confezione';

  @override
  String get unitSlice => 'fetta';

  @override
  String get unitSlices => 'fette';

  @override
  String get unitPiece => 'pezzo';

  @override
  String get unitPieces => 'pezzi';

  @override
  String get unitWhole => 'intero';

  @override
  String get unitLarge => 'grande';

  @override
  String get unitMedium => 'medio';

  @override
  String get unitSmall => 'piccolo';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'pollice';

  @override
  String get unitInches => 'pollici';

  @override
  String get unitInchAbbrev => 'in';

  @override
  String get unitCentimeter => 'centimetro';

  @override
  String get unitCentimeterAbbrev => 'cm';

  @override
  String get unitMillimeter => 'millimetro';

  @override
  String get unitMillimeterAbbrev => 'mm';

  @override
  String get convertUnitsTitle => 'Converti unità';

  @override
  String get convertMetricToImperial => 'Metrico → Imperiale';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'Imperiale → Metrico';

  @override
  String get convertImperialToMetricDesc => 'tazze → ml, oz → g, c. → ml';

  @override
  String get convertResetToOriginal => 'Ripristina originale';

  @override
  String get settingsRecipeLayout => 'Layout ricetta';

  @override
  String get settingsRecipeLayoutDescription => 'Scegli come vengono visualizzati ingredienti e istruzioni';

  @override
  String get settingsRecipeDisplay => 'Visualizzazione ricette';

  @override
  String get layoutStacked => 'In pila';

  @override
  String get layoutStackedDescription => 'Tutto il contenuto in una lista scorrevole';

  @override
  String get layoutTabbed => 'Schede';

  @override
  String get layoutTabbedDescription => 'Scorri tra ingredienti e istruzioni';

  @override
  String get recipeSwipeHint => 'Scorri per cambiare sezione';

  @override
  String get recipeIngredients => 'Ingredienti';

  @override
  String get recipeInstructions => 'Istruzioni';

  @override
  String get dateNextWeek => 'Settimana prossima';

  @override
  String get timeJustNow => 'Proprio ora';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti fa',
      one: '1 minuto fa',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore fa',
      one: '1 ora fa',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni fa',
      one: '1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane fa',
      one: '1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mesi fa',
      one: '1 mese fa',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count anni fa',
      one: '1 anno fa',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuti',
      one: '1 minuto',
    );
    return 'tra $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ore',
      one: '1 ora',
    );
    return 'tra $_temp0';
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
      other: '$count ore',
      one: '1 ora',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String countRecipes(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString ricette',
      one: '1 ricetta',
      zero: 'Nessuna ricetta',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienti',
      one: '1 ingrediente',
      zero: 'Nessun ingrediente',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fasi',
      one: '1 fase',
      zero: 'Nessuna fase',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli',
      one: '1 articolo',
      zero: 'Nessun articolo',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'selezionati',
      one: 'selezionato',
    );
    return '$count $_temp0';
  }

  @override
  String get errorGenericTitle => 'Errore';

  @override
  String get errorGenericMessage => 'Qualcosa è andato storto. Riprova.';

  @override
  String get errorNetworkTitle => 'Errore di connessione';

  @override
  String get errorNetworkMessage => 'Controlla la connessione internet e riprova.';

  @override
  String get errorNotFoundTitle => 'Non trovato';

  @override
  String get errorNotFoundMessage => 'Il contenuto richiesto non è stato trovato.';

  @override
  String get errorInvalidUrlTitle => 'URL non valido';

  @override
  String get errorInvalidUrlMessage => 'Inserisci un URL valido che inizi con http:// o https://';

  @override
  String get errorPermissionDenied => 'Permesso negato';

  @override
  String get errorStorageFull => 'Memoria piena';

  @override
  String get errorFileNotFound => 'File non trovato';

  @override
  String get errorUnsupportedFormat => 'Formato file non supportato';

  @override
  String get errorParsingFailed => 'Impossibile elaborare il contenuto';

  @override
  String get errorSaveFailed => 'Salvataggio fallito';

  @override
  String get errorLoadFailed => 'Caricamento fallito';

  @override
  String get errorDeleteFailed => 'Eliminazione fallita';

  @override
  String get errorImportFailed => 'Importazione fallita';

  @override
  String get errorExportFailed => 'Esportazione fallita';

  @override
  String get errorCameraAccess => 'Impossibile accedere alla fotocamera';

  @override
  String get errorGalleryAccess => 'Impossibile accedere alla libreria foto';

  @override
  String get errorTimeout => 'Richiesta scaduta';

  @override
  String get errorServerError => 'Errore del server. Riprova più tardi.';

  @override
  String get errorNoRecipeFound => 'Nessuna ricetta trovata in questa pagina';

  @override
  String get errorInvalidRecipe => 'Dati della ricetta non validi';

  @override
  String get errorDuplicateRecipe => 'Questa ricetta esiste già';

  @override
  String get validationRequired => 'Questo campo è obbligatorio';

  @override
  String validationTooShort(int min) {
    return 'Deve contenere almeno $min caratteri';
  }

  @override
  String validationTooLong(int max) {
    return 'Deve contenere meno di $max caratteri';
  }

  @override
  String get validationInvalidEmail => 'Inserisci un\'email valida';

  @override
  String get validationInvalidUrl => 'Inserisci un URL valido';

  @override
  String get validationInvalidNumber => 'Inserisci un numero valido';

  @override
  String validationMinValue(int min) {
    return 'Deve essere almeno $min';
  }

  @override
  String validationMaxValue(int max) {
    return 'Deve essere al massimo $max';
  }

  @override
  String get photoTakePhoto => 'Scatta foto';

  @override
  String get photoChooseFromGallery => 'Scegli dalla galleria';

  @override
  String get photoRemoveImage => 'Rimuovi immagine';

  @override
  String get shareAsText => 'Testo';

  @override
  String get shareAsImage => 'Immagine';

  @override
  String get shareAsFile => 'Condividi come file';

  @override
  String get shareQrCode => 'QR code ricetta';

  @override
  String get languageSystem => 'Lingua di sistema';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Originale';

  @override
  String get scalingHalf => 'Metà';

  @override
  String get scalingDouble => 'Doppio';

  @override
  String get scalingTriple => 'Triplo';

  @override
  String get scalingCustom => 'Personalizzato';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porzioni',
      one: '1 porzione',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Importa ricetta';

  @override
  String get importFile => 'File';

  @override
  String get importImage => 'Immagine';

  @override
  String get importPaste => 'Incolla';

  @override
  String get importPasteUrl => 'Incolla URL ricetta';

  @override
  String get importOr => 'O';

  @override
  String get importSupportsFormats => 'Supporta Paprika, Mela, JSON, ZIP';

  @override
  String get importFromSocialMedia => 'Importa le tue ricette dai social media o da qualsiasi sito.';

  @override
  String get tagsTitle => 'Tag';

  @override
  String get tagsSelect => 'Seleziona tag';

  @override
  String get tagsNoTags => 'Nessun tag';

  @override
  String get tagsCreate => 'Crea tag';

  @override
  String get tagsCreateNew => 'Crea nuovo tag';

  @override
  String get tagsEnterName => 'Nome tag';

  @override
  String get tagsSearch => 'Cerca tag...';

  @override
  String get tagsSuggested => 'Tag suggeriti';

  @override
  String get tagsRecent => 'Usati di recente';

  @override
  String get tagsAll => 'Tutti i tag';

  @override
  String get tagVegetarian => 'Vegetariano';

  @override
  String get tagVegan => 'Vegano';

  @override
  String get tagGlutenFree => 'Senza glutine';

  @override
  String get tagDairyFree => 'Senza latticini';

  @override
  String get tagNutFree => 'Senza frutta secca';

  @override
  String get tagLowCarb => 'Pochi carboidrati';

  @override
  String get tagKeto => 'Keto';

  @override
  String get tagPaleo => 'Paleo';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Veloce';

  @override
  String get tagEasy => 'Facile';

  @override
  String get tagHealthy => 'Sano';

  @override
  String get tagComfortFood => 'Confortante';

  @override
  String get tagFamilyFriendly => 'Per la famiglia';

  @override
  String get tagKidFriendly => 'Per bambini';

  @override
  String get tagMealPrep => 'Preparazione';

  @override
  String get tagOnePot => 'Un solo tegame';

  @override
  String get tagInstantPot => 'Instant Pot';

  @override
  String get tagSlowCooker => 'Slow cooker';

  @override
  String get tagAirFryer => 'Air fryer';

  @override
  String get tagGrill => 'Griglia';

  @override
  String get tagBBQ => 'BBQ';

  @override
  String get tagHoliday => 'Festività';

  @override
  String get tagParty => 'Festa';

  @override
  String get tagBudget => 'Economico';

  @override
  String get tagSpicy => 'Piccante';

  @override
  String get tagSweet => 'Dolce';

  @override
  String get tagSavory => 'Salato';

  @override
  String get tagLight => 'Leggero';

  @override
  String get tagHearty => 'Sostanzioso';

  @override
  String get tagSummer => 'Estate';

  @override
  String get tagWinter => 'Inverno';

  @override
  String get tagFall => 'Autunno';

  @override
  String get tagSpring => 'Primavera';

  @override
  String get settingsImagePlaceholders => 'Immagini segnaposto';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Scegli cosa mostrare quando mancano le immagini';

  @override
  String get settingsQuickAccessSubtitle => 'Configura l\'accesso rapido';

  @override
  String get settingsManageCoursesSubtitle => 'Aggiungi, modifica o rimuovi portate';

  @override
  String get settingsManageCategoriesSubtitle => 'Aggiungi, modifica o rimuovi categorie';

  @override
  String get settingsShoppingCategories => 'Categorie spesa';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Organizza gli articoli per reparto';

  @override
  String get shoppingIngredientMappings => 'Mappature ingredienti';

  @override
  String shoppingPriority(int priority) {
    return 'Priorità: $priority';
  }

  @override
  String get shoppingAddCategory => 'Aggiungi categoria';

  @override
  String get shoppingEditCategory => 'Modifica categoria';

  @override
  String get shoppingDeleteCategory => 'Eliminare categoria?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return 'Eliminare \"$name\"? Gli articoli diventeranno non categorizzati.';
  }

  @override
  String get shoppingCategoryName => 'Nome';

  @override
  String get shoppingSearchIngredients => 'Cerca ingredienti...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'associazioni',
      one: 'associazione',
    );
    return 'Tocca la categoria per cambiare posizione. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Categoria per \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" spostato in $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" ripristinato al predefinito';
  }

  @override
  String get actionReset => 'Ripristina';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" spostato in $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" ripristinato al predefinito';
  }

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get addPhotoSubtitle => 'Tocca per selezionare dalla galleria o fotocamera';

  @override
  String get viewAllRecipes => 'Vedi tutte le ricette';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return '$count $_temp0 in totale';
  }

  @override
  String get coursesTitle => 'Portate';

  @override
  String get categoriesTitle => 'Categorie';

  @override
  String get courseBrunch => 'Brunch';

  @override
  String get courseMainDish => 'Piatto principale';

  @override
  String get courseSideDish => 'Contorno';

  @override
  String get courseSauce => 'Salsa';

  @override
  String get courseBread => 'Pane';

  @override
  String get categoryBean => 'Legumi';

  @override
  String get categoryBread => 'Pane';

  @override
  String get categoryBurritoTaco => 'Burrito/Taco';

  @override
  String get categoryCasserole => 'Casseruola';

  @override
  String get categoryChickenSteakMeat => 'Pollo/Bistecca/Carne';

  @override
  String get categoryDessert => 'Dessert';

  @override
  String get categoryFish => 'Pesce';

  @override
  String get categoryFruit => 'Frutta';

  @override
  String get categoryPasta => 'Pasta';

  @override
  String get categoryPizza => 'Pizza';

  @override
  String get categoryPork => 'Maiale';

  @override
  String get categoryRice => 'Riso';

  @override
  String get categorySandwich => 'Panino';

  @override
  String get categorySeafood => 'Frutti di mare';

  @override
  String get categorySoup => 'Zuppa';

  @override
  String get categoryVegetable => 'Verdura';

  @override
  String get or => 'o';

  @override
  String get and => 'e';

  @override
  String get wordOf => 'di';

  @override
  String get items => 'articoli';

  @override
  String get more => 'di più';

  @override
  String get moreLabel => 'Altro';

  @override
  String get less => 'di meno';

  @override
  String get all => 'Tutto';

  @override
  String get none => 'Niente';

  @override
  String get other => 'Altro';

  @override
  String get custom => 'Personalizzato';

  @override
  String get defaultValue => 'Predefinito';

  @override
  String get required => 'Obbligatorio';

  @override
  String get optional => 'Opzionale';

  @override
  String get photoChooseGallery => 'Scegli dalla galleria';

  @override
  String get importFirstRecipe => 'Importa la prima';

  @override
  String get importAllRecipes => 'Importa tutto';

  @override
  String get parseRecipe => 'Analizza ricetta';

  @override
  String get shareRecipe => 'Condividi ricetta';

  @override
  String get shareExport => 'Esporta';

  @override
  String shareServings(int count) {
    return 'Porzioni: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Prep.: $minutes min';
  }

  @override
  String shareCook(int minutes) {
    return 'Cottura: $minutes min';
  }

  @override
  String get shareFromApp => 'Condiviso da Recipe Spellbook ✨';

  @override
  String get shareCreatingCard => 'Creazione scheda ricetta...';

  @override
  String shareCheckRecipe(String title) {
    return 'Guarda questa ricetta: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Errore nella creazione dell\'immagine: $error';
  }

  @override
  String get editItem => 'Modifica articolo';

  @override
  String get selectAll => 'Seleziona tutto';

  @override
  String get selectNone => 'Non selezionare nulla';

  @override
  String get viewPlanner => 'Vedi pianificatore';

  @override
  String get planNow => 'Pianifica ora';

  @override
  String get loadingText => 'Caricamento...';

  @override
  String get errorText => 'Errore';

  @override
  String get errorLoadingMeals => 'Errore caricamento pasti';

  @override
  String get readingImage => 'Lettura immagine...';

  @override
  String get parsingRecipe => 'Analisi ricetta...';

  @override
  String get noTextInImage => 'Nessun testo trovato nell\'immagine';

  @override
  String failedProcessImage(String error) {
    return 'Impossibile elaborare l\'immagine: $error';
  }

  @override
  String get cookingModeExit => 'Esci dalla modalità cucina';

  @override
  String cookingModeStep(int current, int total) {
    return 'Fase $current di $total';
  }

  @override
  String get cookingModePrevious => 'Precedente';

  @override
  String get cookingModeNext => 'Successivo';

  @override
  String get cookingModeFinish => 'Termina';

  @override
  String get cookingModeCompleted => 'Ricetta completata!';

  @override
  String get cookingModeGreatJob => 'Ottimo lavoro! Buon appetito.';

  @override
  String get mealPlanBreakfast => 'Colazione';

  @override
  String get mealPlanLunch => 'Pranzo';

  @override
  String get mealPlanDinner => 'Cena';

  @override
  String get mealPlanSnack => 'Spuntino';

  @override
  String get mealPlanAddMeal => 'Aggiungi pasto';

  @override
  String get mealPlanRemove => 'Rimuovi dal piano';

  @override
  String get mealPlanNoMeals => 'Nessun pasto pianificato';

  @override
  String get mealPlanTapToAdd => 'Tocca + per aggiungere un pasto';

  @override
  String get thisWeek => 'Questa settimana';

  @override
  String get itemName => 'Nome articolo';

  @override
  String get addToShoppingList => 'Aggiungi alla lista della spesa';

  @override
  String get addToList => 'Aggiungi alla lista';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli aggiunti alla lista della spesa',
      one: '1 articolo aggiunto alla lista della spesa',
    );
    return '$_temp0';
  }

  @override
  String get scanToImport => 'Scansiona per importare la ricetta';

  @override
  String xOfY(int current, int total) {
    return '$current di $total';
  }

  @override
  String addItems(int count) {
    return 'Aggiungi $count articoli';
  }

  @override
  String failedToParse(String error) {
    return 'Analisi fallita: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Importazione fallita: $error';
  }

  @override
  String get groupBy => 'Raggruppa per';

  @override
  String get cookbookHint => 'Tocca per selezionare • Tieni premuto per modificare';

  @override
  String get rename => 'Rinomina';

  @override
  String get renameCookbook => 'Rinomina ricettario';

  @override
  String get seeAll => 'Vedi tutto';

  @override
  String get imagePlaceholders => 'Immagini predefinite';

  @override
  String get imagePlaceholdersSubtitle => 'Scegli cosa mostrare quando mancano le immagini';

  @override
  String get homeScreenSection => 'Schermata iniziale';

  @override
  String get quickAccessSubtitle => 'Configura l\'accesso rapido';

  @override
  String get manageCoursesSubtitle => 'Aggiungi, modifica o rimuovi portate';

  @override
  String get manageCategoriesSubtitle => 'Aggiungi, modifica o rimuovi categorie';

  @override
  String get shoppingCategoriesSubtitle => 'Organizza gli articoli per reparto';

  @override
  String get syncSection => 'Sincronizzazione';

  @override
  String get cloudSync => 'Sincronizzazione cloud';

  @override
  String get comingSoon => 'Prossimamente';

  @override
  String get resetApp => 'Ripristina app';

  @override
  String get resetAppSubtitle => 'Elimina definitivamente tutti i dati';

  @override
  String get trashSubtitle => 'Ricette eliminate (30 giorni di conservazione)';

  @override
  String get importRecipeTitle => 'Importa ricetta';

  @override
  String get importSocialMedia => 'Importa le tue ricette dai social media o da qualsiasi sito.';

  @override
  String get pasteRecipeUrl => 'Incolla URL ricetta';

  @override
  String get orDivider => 'O';

  @override
  String get fileOption => 'File';

  @override
  String get imageOption => 'Immagine';

  @override
  String get pasteOption => 'Incolla';

  @override
  String get supportedFormats => 'Supporta Paprika, Mela, JSON, ZIP';

  @override
  String get pasteRecipeTitle => 'Incolla ricetta';

  @override
  String get pasteRecipeHint => 'Incolla qui la tua ricetta...';

  @override
  String get quickAccessHelpIntro => 'Questi badge indicano perché le ricette appaiono qui:';

  @override
  String get quickAccessHelpMealPlan => 'Pianificato per oggi';

  @override
  String get quickAccessHelpPinned => 'Hai pinnato questa ricetta';

  @override
  String get quickAccessHelpRecent => 'Visto di recente';

  @override
  String get openCalendar => 'Apri calendario';

  @override
  String get editNotes => 'Modifica note';

  @override
  String get addNotesHint => 'Aggiungi note...';

  @override
  String get moveToAnotherDay => 'Sposta a un altro giorno';

  @override
  String get addToPlan => 'Aggiungi al piano';

  @override
  String importBulkQuestion(int count) {
    return 'Vuoi importare tutte le $count ricette o selezionare singolarmente?';
  }

  @override
  String get importingRecipes => 'Importazione ricette...';

  @override
  String importedRecipesCount(int count) {
    return '$count ricette importate';
  }

  @override
  String get extractingArchive => 'Estrazione archivio...';

  @override
  String get themeSpellbook => 'Spellbook';

  @override
  String get themeForest => 'Foresta';

  @override
  String get themeOcean => 'Oceano';

  @override
  String get themeSunset => 'Tramonto';

  @override
  String get themeMidnight => 'Mezzanotte';

  @override
  String get themeRose => 'Rosa';

  @override
  String get colorTheme => 'Tema colore';

  @override
  String get colorThemeSubtitle => 'Scegli la palette di colori';

  @override
  String get preview => 'Anteprima';

  @override
  String get previewPrimary => 'Primario';

  @override
  String get previewSecondary => 'Secondario';

  @override
  String get previewTertiary => 'Terziario';

  @override
  String get previewError => 'Errore';

  @override
  String get placeholderDescription => 'Scegli cosa mostrare quando le ricette o i ricettari non hanno immagini.';

  @override
  String get recipePlaceholders => 'Immagini ricette';

  @override
  String get cookbookPlaceholders => 'Immagini ricettari';

  @override
  String get defaultImages => 'Immagini predefinite';

  @override
  String get defaultImagesDescription => 'Illustrazioni predefinite dell\'app per ricette e ricettari';

  @override
  String get themeBased => 'Basato sul tema';

  @override
  String get themeBasedDescription => 'Sfumatura con logo secondo il tuo tema';

  @override
  String get groupBySection => 'Per reparto';

  @override
  String get groupByRecipe => 'Per ricetta';

  @override
  String get groupByUngrouped => 'Non raggruppato';

  @override
  String get copyAsText => 'Copia come testo';

  @override
  String get printList => 'Stampa lista';

  @override
  String get manageLists => 'Gestisci liste';

  @override
  String get newList => 'Nuovo';

  @override
  String get newShoppingList => 'Nuova lista della spesa';

  @override
  String get listNameHint => 'Nome lista';

  @override
  String get recipeLayoutSetting => 'Layout';

  @override
  String get recipeLayoutSettingSubtitle => 'Scegli come vengono visualizzate le ricette';

  @override
  String get layoutTabbedOption => 'Vista a schede';

  @override
  String get layoutStackedOption => 'Vista in pila';

  @override
  String get nutrientsTitle => 'Nutrizione';

  @override
  String get nutrientsSubtitle => 'Informazioni nutrizionali per porzione';

  @override
  String get addNutrients => 'Aggiungi info nutrizionali';

  @override
  String get calculateNutrients => 'Calcola dagli ingredienti';

  @override
  String get nutrientsDisclaimer => 'I valori nutrizionali sono stime.';

  @override
  String get calories => 'Calorie';

  @override
  String get protein => 'Proteine';

  @override
  String get carbohydrates => 'Carboidrati';

  @override
  String get fat => 'Grassi';

  @override
  String get fiber => 'Fibre';

  @override
  String get sugar => 'Zucchero';

  @override
  String get sodium => 'Sodio';

  @override
  String get cholesterol => 'Colesterolo';

  @override
  String get saturatedFat => 'Grassi saturi';

  @override
  String get transFat => 'Grassi trans';

  @override
  String get servingSize => 'Dimensione porzione';

  @override
  String get perServing => 'Per porzione';

  @override
  String get calculatingNutrients => 'Calcolo nutrizione...';

  @override
  String get nutrientsCalculated => 'Nutrizione calcolata';

  @override
  String nutrientsFailed(String error) {
    return 'Impossibile calcolare la nutrizione: $error';
  }

  @override
  String get premiumFeature => 'Funzione Premium';

  @override
  String get exportCurrentCookbook => 'Esporta ricettario attuale';

  @override
  String get exporting => 'Esportazione...';

  @override
  String get exportAllCookbooks => 'Esporta tutti i ricettari';

  @override
  String get importing => 'Importazione...';

  @override
  String get importFromJson => 'Importa da JSON';

  @override
  String get importFromJsonSubtitle => 'Seleziona file di backup';

  @override
  String get aboutDescription => 'Il tuo compagno magico per organizzare, pianificare e cucinare pasti deliziosi.';

  @override
  String get madeWithLove => 'Fatto con ❤️ per i cuochi di tutto il mondo';

  @override
  String get resetAppWarning => 'Questo eliminerà definitivamente tutte le tue ricette, piani pasti, liste della spesa e impostazioni.';

  @override
  String get actionContinue => 'Continua';

  @override
  String get finalConfirmation => 'Conferma finale';

  @override
  String get typeDeleteToConfirm => 'Digita ELIMINA per confermare';

  @override
  String get typeDeleteHint => 'ELIMINA';

  @override
  String get resetScopeLocal => 'i dati locali';

  @override
  String get resetScopeCloud => 'i dati cloud';

  @override
  String get resetScopeAll => 'tutti i dati e le impostazioni';

  @override
  String get resetEverything => 'Azzera tutto';

  @override
  String get resettingApp => 'Ripristino...';

  @override
  String get appResetSuccess => 'App ripristinata';

  @override
  String get resetFailed => 'Ripristino fallito';

  @override
  String get successAdded => 'Aggiunto con successo';

  @override
  String get selectToday => 'Seleziona oggi';

  @override
  String get selectTomorrow => 'Seleziona domani';

  @override
  String get addedManually => 'Aggiunto manualmente';

  @override
  String get unknownRecipe => 'Ricetta sconosciuta';

  @override
  String get shoppingListEmpty => 'La tua lista della spesa è vuota';

  @override
  String get shoppingListEmptyHint => 'Aggiungi articoli o importa dalle ricette';

  @override
  String get settingsKitchenBuddyActive => 'Invocazione testo magico...';

  @override
  String get shoppingCheckAll => 'Spunta tutto';

  @override
  String get shoppingUncheckAll => 'Deseleziona tutto';

  @override
  String get shoppingManageLists => 'Gestisci liste';

  @override
  String get shoppingNewList => 'Nuova lista della spesa';

  @override
  String get shoppingListName => 'Nome lista';

  @override
  String get shoppingLists => 'Liste della spesa';

  @override
  String get shoppingRenameList => 'Rinomina lista';

  @override
  String get shoppingDeleteList => 'Eliminare lista?';

  @override
  String get categoryProduce => 'Frutta & Verdura';

  @override
  String get categoryDairy => 'Latticini';

  @override
  String get categoryMeat => 'Carne';

  @override
  String get categoryBakery => 'Panetteria';

  @override
  String get categoryFrozen => 'Surgelati';

  @override
  String get categoryBeverages => 'Bevande';

  @override
  String get categoryPantry => 'Dispensa';

  @override
  String get categorySpices => 'Spezie';

  @override
  String get categoryInternational => 'Internazionale';

  @override
  String get categorySnacks => 'Snack';

  @override
  String get categoryOther => 'Altro';

  @override
  String get from => 'da';

  @override
  String get deleted => 'eliminato';

  @override
  String get currently => 'Attualmente in';

  @override
  String get autoDetect => 'Rilevamento automatico';

  @override
  String get category => 'Categoria';

  @override
  String get actionNew => 'Nuovo';

  @override
  String get actionCreate => 'Crea';

  @override
  String get tagsAdd => 'Aggiungi tag';

  @override
  String get tagsSearchOrCreate => 'Cerca o crea tag...';

  @override
  String get tagsNoResults => 'Nessun tag trovato';

  @override
  String get color => 'Colore';

  @override
  String get icon => 'Icona';

  @override
  String get nutritionTitle => 'Nutrizione';

  @override
  String get nutritionEmpty => 'Nessun dato nutrizionale';

  @override
  String get nutritionEmptyHint => 'Modifica questa ricetta e calcola la nutrizione dagli ingredienti';

  @override
  String get scaled => 'ridimensionato';

  @override
  String get nutritionCalculate => 'Calcola nutrizione';

  @override
  String get nutritionCalculating => 'Calcolo in corso...';

  @override
  String get nutritionMatchingIngredients => 'Corrispondenza ingredienti con database USDA';

  @override
  String get nutritionCalculationFailed => 'Impossibile calcolare la nutrizione';

  @override
  String get nutritionDisclaimer => 'I valori nutrizionali sono stime basate sui dati USDA.';

  @override
  String get nutritionPerServing => 'Per porzione';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porzioni',
      one: 'porzione',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Dettaglio per ingrediente';

  @override
  String get nutritionIngredientsMatched => 'Ingredienti corrispondenti';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched di $total corrispondenti';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count da verificare';
  }

  @override
  String get nutritionUncertain => 'verifica corrispondenza';

  @override
  String get nutritionNotFound => 'Nessuna corrispondenza - tocca per cercare';

  @override
  String get nutritionRecalculate => 'Ricalcola';

  @override
  String get nutritionOverwriteTitle => 'Sovrascrivere i dati nutrizionali?';

  @override
  String get nutritionOverwriteMessage => 'Questa ricetta ha già dati nutrizionali. Vuoi ricalcolare?';

  @override
  String get nutritionCalculated => 'Nutrizione calcolata con successo';

  @override
  String get nutritionSave => 'Salva nutrizione';

  @override
  String get nutritionSelectFood => 'Seleziona alimento USDA';

  @override
  String get nutritionSearchFood => 'Cerca alimenti...';

  @override
  String get nutritionNoResults => 'Nessun risultato';

  @override
  String get nutritionCalories => 'Calorie';

  @override
  String get nutritionProtein => 'Proteine';

  @override
  String get nutritionCarbs => 'Carboidrati';

  @override
  String get nutritionFat => 'Grassi totali';

  @override
  String get nutritionSaturatedFat => 'Grassi saturi';

  @override
  String get nutritionTransFat => 'Grassi trans';

  @override
  String get nutritionFiber => 'Fibre alimentari';

  @override
  String get nutritionSugar => 'Zuccheri';

  @override
  String get nutritionCholesterol => 'Colesterolo';

  @override
  String get nutritionSodium => 'Sodio';

  @override
  String get nutritionPotassium => 'Potassio';

  @override
  String get nutritionCalcium => 'Calcio';

  @override
  String get nutritionIron => 'Ferro';

  @override
  String get nutritionVitaminA => 'Vitamina A';

  @override
  String get nutritionVitaminC => 'Vitamina C';

  @override
  String get nutritionVitaminD => 'Vitamina D';

  @override
  String get layoutInfoText => 'I dati nutrizionali appaiono in entrambi i layout.';

  @override
  String get settingsManageTagsSubtitle => 'Crea e organizza i tag';

  @override
  String get nutritionTotal => 'Totale';

  @override
  String get nutritionAutoCalculate => 'Calcolo automatico';

  @override
  String get nutritionManualEntry => 'Inserimento manuale';

  @override
  String get nutritionManualEntryTitle => 'Inserisci i valori noti';

  @override
  String get nutritionManualEntryDescription => 'Se conosci i valori esatti, inseriscili qui.';

  @override
  String get nutritionMainNutrients => 'Nutrienti principali';

  @override
  String get nutritionOtherNutrients => 'Altri nutrienti';

  @override
  String get nutritionEnterAtLeastOne => 'Inserisci almeno le calorie o un macronutriente';

  @override
  String get nutritionHowToFix => 'Come correggere';

  @override
  String get nutritionHowToImproveAccuracy => 'Come migliorare la precisione';

  @override
  String get nutritionEditIngredient => 'Modifica ingrediente';

  @override
  String get nutritionSearchUsda => 'Cerca USDA';

  @override
  String get nutritionEnterManually => 'Inserisci manualmente';

  @override
  String get nutritionManualIngredientHint => 'Inserisci i valori nutrizionali per questo ingrediente.';

  @override
  String get nutritionApplyManual => 'Applica valori manuali';

  @override
  String get nutritionTotalRecipe => 'Nutrizione totale ricetta';

  @override
  String get nutritionMatchRate => 'Tasso di corrispondenza';

  @override
  String get allergySettingsTitle => 'Impostazioni allergie';

  @override
  String get allergyInfoText => 'Seleziona i tuoi allergeni. Recipe Spellbook ti avviserà quando le ricette li contengono.';

  @override
  String allergySelectedCount(int count) {
    return '$count allergeni selezionati';
  }

  @override
  String get allergySelectAll => 'Seleziona tutto';

  @override
  String get allergyClearAll => 'Cancella tutto';

  @override
  String get allergyMajorTitle => 'Allergeni principali';

  @override
  String get allergyMajorSubtitle => 'Allergeni alimentari riconosciuti dalla FDA';

  @override
  String get allergyAdditionalTitle => 'Allergeni aggiuntivi';

  @override
  String get allergyAdditionalSubtitle => 'Altre sensibilità alimentari comuni';

  @override
  String get allergyWillWarn => 'Sarai avvisato di questo allergene';

  @override
  String get allergyWarningTitle => '⚠️ Avviso allergia';

  @override
  String get allergyWarningTitlePossible => '⚠️ Possibili allergeni';

  @override
  String get allergyContains => 'Contiene:';

  @override
  String get allergyMayContain => 'Può contenere:';

  @override
  String get allergyContainsAllergens => 'Contiene allergeni';

  @override
  String get allergyManageSettings => 'Gestisci impostazioni allergie';

  @override
  String get allergyDetailsTitle => 'Dettagli allergeni';

  @override
  String get settingsAllergies => 'Allergie';

  @override
  String get settingsAllergiesSubtitle => 'Configura gli avvisi per allergeni';

  @override
  String get allergenMilk => 'Latte/Latticini';

  @override
  String get allergenEggs => 'Uova';

  @override
  String get allergenFish => 'Pesce';

  @override
  String get allergenShellfish => 'Crostacei';

  @override
  String get allergenTreeNuts => 'Frutta a guscio';

  @override
  String get allergenPeanuts => 'Arachidi';

  @override
  String get allergenWheat => 'Frumento/Glutine';

  @override
  String get allergenSoy => 'Soia';

  @override
  String get allergenSesame => 'Sesamo';

  @override
  String get allergenMustard => 'Senape';

  @override
  String get allergenCelery => 'Sedano';

  @override
  String get allergenLupin => 'Lupino';

  @override
  String get allergenMollusks => 'Molluschi';

  @override
  String get allergenSulfites => 'Solfiti';

  @override
  String get allergenCorn => 'Mais';

  @override
  String get allergenNightshades => 'Solanacee';

  @override
  String get nutritionCopyFromAuto => 'Copia dal calcolo automatico';

  @override
  String get nutritionEstimatedDisclaimer => 'I valori sono stime basate sui dati USDA';

  @override
  String get actionDiscard => 'Scarta';

  @override
  String get unsavedChangesTitle => 'Modifiche non salvate';

  @override
  String get unsavedChangesMessage => 'Hai modifiche non salvate. Vuoi salvarle?';

  @override
  String get tagsEmptyTitle => 'Nessun tag';

  @override
  String get tagsEmptySubtitle => 'Crea tag per organizzare le tue ricette.';

  @override
  String get tagsLoadDefaults => 'Carica tag predefiniti';

  @override
  String get tagsAddNew => 'Aggiungi tag';

  @override
  String get tagsEdit => 'Modifica tag';

  @override
  String get tagsDelete => 'Elimina tag';

  @override
  String tagsDeleteConfirm(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get tagsNameLabel => 'Nome tag';

  @override
  String get tagsIconLabel => 'Icona (emoji)';

  @override
  String get tagsColorLabel => 'Colore';

  @override
  String get settingsKitchenBuddyEnabled => 'Guadagna monete e vesti il tuo compagno!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Personalizza la visualizzazione delle ricette';

  @override
  String get shareLink => 'Link';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => 'Stampa';

  @override
  String get shareLinkDescription => 'Condividi un link affinché altri possano vedere questa ricetta.';

  @override
  String get shareLinkNote => 'I destinatari hanno bisogno di Recipe Spellbook o possono vederla sul web.';

  @override
  String get shareCreatingDocument => 'Creazione documento...';

  @override
  String get editLayoutTitle => 'Layout modifica';

  @override
  String get editLayoutStacked => 'In pila';

  @override
  String get editLayoutTabbed => 'Schede';

  @override
  String get editLayoutStackedDesc => 'Tutte le sezioni in una vista scorrevole';

  @override
  String get editLayoutTabbedDesc => 'Schede separate per dettagli, ingredienti, istruzioni';

  @override
  String get tabDetails => 'Dettagli';

  @override
  String get tabIngredients => 'Ingredienti';

  @override
  String get tabInstructions => 'Istruzioni';

  @override
  String get stepImageAdd => 'Aggiungi immagine';

  @override
  String get stepImageChange => 'Cambia immagine';

  @override
  String get stepImageRemove => 'Rimuovi immagine';

  @override
  String get stepTimer => 'Timer';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recipeAddToCookbook => 'Aggiungi al ricettario';

  @override
  String get recipeMoveToTrash => 'Sposta nel cestino';

  @override
  String get tagsEmpty => 'Nessun tag';

  @override
  String get nutritionPerServingLabel => 'Per porzione';

  @override
  String get nutritionTotalLabel => 'Ricetta intera';

  @override
  String get trendingRecipes => 'Ricette di tendenza';

  @override
  String get addShortcut => 'Aggiungi scorciatoia Recipe Spellbook';

  @override
  String get addShortcutSubtitle => 'Importa ricette con un gesto solo';

  @override
  String get importGuides => 'Leggi le nostre guide all\'importazione';

  @override
  String get useOnDesktop => 'Usa Recipe Spellbook su desktop';

  @override
  String get inviteFriends => 'Invita amici';

  @override
  String get inviteFriendsTitle => 'Condividi Recipe Spellbook';

  @override
  String get inviteFriendsSubtitle => 'Invita i tuoi amici e familiari a cucinare insieme!';

  @override
  String get shareApp => 'Condividi l\'app';

  @override
  String get maybeLater => 'Forse dopo';

  @override
  String get createAccount => 'Crea account';

  @override
  String get upgradeToPremium => 'Passa a Premium';

  @override
  String get premiumSubtitle => 'Sblocca sincronizzazione, ricette illimitate e altro';

  @override
  String get leaderboards => 'Classifiche';

  @override
  String get achievements => 'Successi';

  @override
  String get cookingStats => 'Statistiche cucina';

  @override
  String get stepByStepGuides => 'Guide passo passo';

  @override
  String get importGuidesSubtitle => 'Impara a importare dalle tue app e siti preferiti';

  @override
  String get importFromOtherApps => 'Importa da altre applicazioni';

  @override
  String get orderOnline => 'Ordina online';

  @override
  String get helpTitle => 'Aiuto';

  @override
  String get navMenu => 'Menu';

  @override
  String get mealPlanTitle => 'Il mio piano pasti';

  @override
  String get noRecipesYet => 'Nessuna ricetta';

  @override
  String get breakfast => 'Colazione';

  @override
  String get lunch => 'Pranzo';

  @override
  String get dinner => 'Cena';

  @override
  String get snack => 'Spuntino';

  @override
  String get allergenGluten => 'Glutine';

  @override
  String get allergenChocolate => 'Cioccolato & Cacao';

  @override
  String get allergenCaffeine => 'Caffeina';

  @override
  String get allergenAlcohol => 'Alcol';

  @override
  String get allergenCitrus => 'Agrumi';

  @override
  String get allergenStoneFruits => 'Frutti a nocciolo';

  @override
  String get allergenCoconut => 'Cocco';

  @override
  String get allergenGarlic => 'Aglio';

  @override
  String get allergenOnion => 'Cipolla';

  @override
  String get allergenMushrooms => 'Funghi';

  @override
  String get allergenAvocado => 'Avocado';

  @override
  String get allergenBanana => 'Banana';

  @override
  String get allergenKiwi => 'Kiwi';

  @override
  String get allergenLatexFoods => 'Reattività crociata al lattice';

  @override
  String get allergenFodmap => 'FODMAP elevato';

  @override
  String get allergenHistamine => 'Istamina elevata';

  @override
  String get allergenSalicylates => 'Salicilati';

  @override
  String get allergenMsg => 'Glutammato';

  @override
  String get allergenRedMeat => 'Carne rossa (Alpha-gal)';

  @override
  String get allergenGelatin => 'Gelatina';

  @override
  String get allergyWarningContains => 'Può contenere:';

  @override
  String get allergyDismissForRecipe => 'Ignora per questa ricetta';

  @override
  String get allergyDismissUndo => 'Annulla';

  @override
  String get allergyWarningDismissed => 'Avviso ignorato per questa ricetta';

  @override
  String get scaleCustom => 'Personalizzato';

  @override
  String get scaleCustomTitle => 'Scala personalizzata';

  @override
  String get scaleCustomHint => 'Inserisci un numero (es. 0,75 per ¾, 2,5 per 2½)';

  @override
  String get scaleApply => 'Applica';

  @override
  String get addStep => 'Aggiungi fase';

  @override
  String get noInstructionsYet => 'Nessuna istruzione';

  @override
  String get addFirstStep => 'Aggiungi prima fase';

  @override
  String get enterInstruction => 'Inserisci istruzione...';

  @override
  String get addStepImage => 'Aggiungi immagine alla fase';

  @override
  String get removeStep => 'Rimuovi fase';

  @override
  String get plannerNoMeals => 'Nessun pasto pianificato';

  @override
  String get plannerAddMealHint => 'Tocca + per aggiungere un pasto';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe aggiunto a $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Condividi piano pasti';

  @override
  String get plannerAddWeekToShopping => 'Aggiungi settimana alla lista';

  @override
  String get plannerClearWeek => 'Cancella questa settimana';

  @override
  String get plannerClearWeekConfirm => 'Questo eliminerà tutti i pasti pianificati questa settimana.';

  @override
  String get plannerWeekCleared => 'Settimana cancellata';

  @override
  String get plannerGoToToday => 'Vai a oggi';

  @override
  String get plannerAddAnother => 'Aggiungi altro pasto';

  @override
  String get plannerSearchRecipes => 'Cerca ricette...';

  @override
  String get mealTypeBreakfast => 'Colazione';

  @override
  String get mealTypeLunch => 'Pranzo';

  @override
  String get mealTypeDinner => 'Cena';

  @override
  String get mealTypeSnack => 'Spuntino';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingBySection => 'Per reparto';

  @override
  String get shoppingByRecipe => 'Per ricetta';

  @override
  String get shoppingUngrouped => 'Non raggruppato';

  @override
  String get shoppingOrderOnline => 'Ordina online';

  @override
  String get shoppingEditItem => 'Modifica articolo';

  @override
  String get shoppingItemName => 'Nome articolo';

  @override
  String get shoppingSelectCategory => 'Seleziona categoria';

  @override
  String get shoppingAddedManually => 'Aggiunto manualmente';

  @override
  String get shoppingEmptyList => 'La tua lista è vuota';

  @override
  String get shoppingEmptyHint => 'Tocca + per aggiungere articoli';

  @override
  String get shoppingAddHint => 'Premi Invio per aggiungere, poi digita il successivo';

  @override
  String get categoryDeli => 'Gastronomia';

  @override
  String get categoryBreakfast => 'Colazione & Cereali';

  @override
  String get categoryCanned => 'Conserve & Zuppe';

  @override
  String get categoryCondiments => 'Condimenti & Salse';

  @override
  String get categoryAlcohol => 'Birra, Vino & Liquori';

  @override
  String get categoryBaby => 'Neonati';

  @override
  String get categoryBeauty => 'Bellezza & Cura personale';

  @override
  String get categoryHousehold => 'Casa';

  @override
  String get categoryPet => 'Animali domestici';

  @override
  String importFromPlatform(String platform) {
    return 'Importa da $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Importa da $app';
  }

  @override
  String get helpAddingRecipes => 'Aggiungere ricette';

  @override
  String get helpAddingRecipesDesc => 'Tocca + in qualsiasi ricettario per aggiungere una ricetta.';

  @override
  String get helpImporting => 'Importare dalle app';

  @override
  String get helpImportingDesc => 'Condividi una ricetta da Instagram, TikTok o qualsiasi sito.';

  @override
  String get helpMealPlanning => 'Pianificazione pasti';

  @override
  String get helpMealPlanningDesc => 'Tocca la scheda Piano pasti per pianificare i tuoi pasti settimanali.';

  @override
  String get helpShopping => 'Liste della spesa';

  @override
  String get helpShoppingDesc => 'Aggiungi ingredienti alla tua lista. Gli articoli sono organizzati per reparto.';

  @override
  String get helpSyncing => 'Sincronizzazione';

  @override
  String get helpSyncingDesc => 'Con Premium, le tue ricette, i ricettari e le foto si sincronizzano automaticamente su tutti i tuoi dispositivi.';

  @override
  String get helpContactUs => 'Contattaci';

  @override
  String get helpContactUsDesc => 'Domande? Scrivici a support@recipespellbook.app';

  @override
  String get navCommunity => 'Community';

  @override
  String get navMore => 'Altro';

  @override
  String get navComingSoon => 'Prossimamente';

  @override
  String get keyCtrl => 'Ctrl';

  @override
  String get keyShift => 'Maiusc';

  @override
  String get keyAlt => 'Alt';

  @override
  String get keyEsc => 'Esc';

  @override
  String get keyEnter => 'Invio';

  @override
  String get keyDelete => 'Canc';

  @override
  String get keySpace => 'Spazio';

  @override
  String get sidebarLibrary => 'Libreria';

  @override
  String get sidebarPlan => 'Pianifica';

  @override
  String get sidebarDiscover => 'Scopri';

  @override
  String get sidebarAllRecipes => 'Tutte le ricette';

  @override
  String get sidebarCollapse => 'Comprimi barra laterale';

  @override
  String get sidebarExpand => 'Espandi barra laterale';

  @override
  String get sidebarSwitchCookbook => 'Cambia ricettario';

  @override
  String get sidebarManageCookbooks => 'Gestisci ricettari';

  @override
  String get sidebarSignInToSync => 'Accedi per sincronizzare';

  @override
  String get syncStatusJustNow => 'Sincronizzato ora';

  @override
  String syncStatusMinutes(int minutes) {
    return 'Sincronizzato $minutes min fa';
  }

  @override
  String syncStatusHours(int hours) {
    return 'Sincronizzato $hours h fa';
  }

  @override
  String get syncStatusLocal => 'Salvato su questo dispositivo';

  @override
  String get paletteHint => 'Cerca ricette e comandi…';

  @override
  String get paletteSectionRecent => 'Recenti';

  @override
  String get paletteSectionGoTo => 'Vai a';

  @override
  String get paletteSectionActions => 'Azioni';

  @override
  String get paletteSectionRecipes => 'Ricette';

  @override
  String get paletteImportSubtitle => 'Da un link, una foto o un file';

  @override
  String get paletteAdvancedSearch => 'Cerca con filtri';

  @override
  String get paletteToggleTheme => 'Alterna chiaro / scuro';

  @override
  String get paletteAppearance => 'Aspetto';

  @override
  String paletteSearchAll(String query) {
    return 'Cerca \"$query\" in tutte le ricette';
  }

  @override
  String get paletteNoMatches => 'Nessun risultato';

  @override
  String get paletteNavigateHint => 'Naviga';

  @override
  String get paletteOpenHint => 'Apri';

  @override
  String get shortcutsTitle => 'Scorciatoie da tastiera';

  @override
  String get shortcutsGeneral => 'Generale';

  @override
  String get shortcutsNavigation => 'Navigazione';

  @override
  String get shortcutsRecipes => 'Ricette';

  @override
  String get shortcutsShopping => 'Spesa';

  @override
  String get shortcutsEditor => 'Editor';

  @override
  String get shortcutCommandPalette => 'Riquadro comandi';

  @override
  String get shortcutNewRecipe => 'Nuova ricetta';

  @override
  String get shortcutToggleSidebar => 'Mostra/nascondi barra laterale';

  @override
  String get shortcutGoBack => 'Indietro';

  @override
  String get shortcutDismiss => 'Chiudi';

  @override
  String get shortcutMoveSelection => 'Sposta la selezione';

  @override
  String get shortcutOpenRecipe => 'Apri ricetta';

  @override
  String get shortcutAddToSelection => 'Aggiungi alla selezione';

  @override
  String get shortcutRangeSelect => 'Seleziona un intervallo';

  @override
  String get shortcutClick => 'Clic';

  @override
  String get shortcutTrash => 'Sposta nel cestino';

  @override
  String get shortcutAddItem => 'Aggiungi articolo';

  @override
  String get shortcutToggleItem => 'Spunta articolo';

  @override
  String get shortcutSaveRecipe => 'Salva ricetta';

  @override
  String get windowMinimize => 'Riduci a icona';

  @override
  String get windowMaximize => 'Ingrandisci';

  @override
  String get windowRestore => 'Ripristina';

  @override
  String get windowClose => 'Chiudi';

  @override
  String selectionCount(int count) {
    return '$count selezionato/i';
  }

  @override
  String get selectionClear => 'Annulla selezione';

  @override
  String get selectAction => 'Seleziona';

  @override
  String get homeGreetingMorning => 'Buongiorno';

  @override
  String get homeGreetingAfternoon => 'Buon pomeriggio';

  @override
  String get homeGreetingEvening => 'Buonasera';

  @override
  String get homeNextSevenDays => 'Prossimi 7 giorni';

  @override
  String get homeOpenList => 'Apri lista';

  @override
  String get homeAllCaughtUp => 'Niente da comprare';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli da comprare',
      one: '1 articolo da comprare',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return '+$count in più';
  }

  @override
  String get homeNothingPlanned => 'Niente in programma';

  @override
  String get homePlanAMeal => 'Pianifica un pasto';

  @override
  String get homeJumpBackIn => 'Riprendi da dove eri rimasto';

  @override
  String shoppingAddNamed(String name) {
    return 'Aggiungi \"$name\"';
  }

  @override
  String get shoppingUncheck => 'Rimetti nella lista';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricettari',
      one: '1 ricettario',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Scegli una ricetta';

  @override
  String get detailChooseRecipeHint => 'Selezionane una dall\'elenco per leggerla qui.';

  @override
  String get mealPlanButton => 'Piano pasti';

  @override
  String get groceriesButton => 'Spesa';

  @override
  String get shareButton => 'Condividi';

  @override
  String get scaleRecipeButton => 'Scala';

  @override
  String get convertUnitsButton => 'Converti';

  @override
  String get allergyDismissTooltip => 'Ignora avviso';

  @override
  String get allergyDisablePrompt => 'Disabilitare definitivamente questo avviso per questa ricetta?';

  @override
  String get allergyDisabledForRecipe => 'Avviso disabilitato per questa ricetta';

  @override
  String get allergyRestoreWarnings => 'Ripristina avvisi';

  @override
  String get recipeDuplicated => 'Ricetta duplicata';

  @override
  String get recipeDeleted => 'Ricetta spostata nel cestino';

  @override
  String get deleteRecipeTitle => 'Eliminare ricetta?';

  @override
  String get deleteRecipeConfirm => 'Eliminare questa ricetta? Sarà spostata nel cestino.';

  @override
  String get addToShoppingListTitle => 'Aggiungi alla lista della spesa';

  @override
  String get viewList => 'Vedi lista';

  @override
  String get selectItems => 'Seleziona articoli';

  @override
  String addToListCount(int count) {
    return 'Aggiungi $count articoli';
  }

  @override
  String get yes => 'Sì';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Annulla';

  @override
  String get delete => 'Elimina';

  @override
  String get save => 'Salva';

  @override
  String get restore => 'Ripristina';

  @override
  String get unselectAll => 'Deseleziona tutto';

  @override
  String get deleteStep => 'Elimina fase';

  @override
  String get deleteSteps => 'Elimina fasi';

  @override
  String get deleteStepConfirm => 'Eliminare questa fase?';

  @override
  String deleteStepsConfirm(int count) {
    return 'Eliminare $count fasi?';
  }

  @override
  String stepSelected(int count) {
    return '$count selezionato/i';
  }

  @override
  String get selectAllSteps => 'Seleziona tutto';

  @override
  String get gradientBased => 'Basato su sfumatura';

  @override
  String get gradientBasedDescription => 'Sfumatura di colore secondo il tuo tema';

  @override
  String get startCooking => 'Inizia a cucinare';

  @override
  String get fontSizeLabel => 'Dimensione testo';

  @override
  String get krogerLoginDenied => 'Accesso Kroger negato.';

  @override
  String get krogerNoAuthCode => 'Nessun codice di autorizzazione ricevuto da Kroger.';

  @override
  String get krogerConnected => 'Kroger connesso! Puoi inviare articoli direttamente al tuo carrello.';

  @override
  String get krogerConnectFailed => 'Connessione a Kroger fallita.';

  @override
  String get krogerConnecting => 'Connessione a Kroger…';

  @override
  String get krogerExchanging => 'Scambio autorizzazione...';

  @override
  String get krogerConnectedTitle => 'Connesso!';

  @override
  String get krogerConnectionFailed => 'Connessione fallita';

  @override
  String get goToShoppingList => 'Vai alla lista della spesa';

  @override
  String get tryAgain => 'Riprova';

  @override
  String get scannerCameraError => 'Impossibile avviare la fotocamera o il lettore di codici a barre.';

  @override
  String get scannerCameraDenied => 'Consenti l\'accesso alla fotocamera a Recipe Spellbook nelle impostazioni del telefono per scansionare.';

  @override
  String get skipForNow => 'Salta per ora';

  @override
  String get skipDuplicates => 'Salta duplicati';

  @override
  String get deselectAll => 'Deseleziona tutto';

  @override
  String get duplicate => 'Duplica';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette importate',
      one: 'ricetta importata',
    );
    return '$count $_temp0';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Importa $count $_temp0';
  }

  @override
  String get importSelectRecipes => 'Seleziona le ricette da importare';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette trovate',
      one: 'ricetta trovata',
    );
    return '$count $_temp0';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'duplicati',
      one: 'duplicato',
    );
    return '$count $_temp0';
  }

  @override
  String get importCheckingDuplicates => 'controllo dei duplicati...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'altri passaggi',
      one: 'altro passaggio',
    );
    return '+$count $_temp0';
  }

  @override
  String get importRenameRecipe => 'Rinomina ricetta';

  @override
  String get importNeedsReview => 'Alcune parti potrebbero non essere state lette correttamente. Controlla ingredienti e passaggi dopo l\'importazione.';

  @override
  String importingCount(int current, int total) {
    return 'Importazione di $current su $total...';
  }

  @override
  String get importStopping => 'Interruzione...';

  @override
  String importStoppedCount(int imported, int total) {
    return '$imported ricette su $total importate';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return '$imported importate, $failed non riuscite';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'immagini non sono state salvate',
      one: 'immagine non è stata salvata',
    );
    return '$count $_temp0';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'voci senza ingredienti né passaggi sono state escluse',
      one: 'voce senza ingredienti né passaggi è stata esclusa',
    );
    return '$count $_temp0';
  }

  @override
  String get importNothingToImport => 'Nessuna ricetta trovata. Non ci sono ingredienti né passaggi da importare.';

  @override
  String get importNoRecipeAtLink => 'Non abbiamo trovato nessuna ricetta a quel link.';

  @override
  String get importNoRecipeInText => 'Non abbiamo trovato nessuna ricetta in quel testo. Servono gli ingredienti o i passaggi.';

  @override
  String get importNoRecipeInFile => 'Nessuna ricetta trovata in quel file.';

  @override
  String get importFileUnreadable => 'Impossibile leggere quel file.';

  @override
  String get importPdfMobileOnly => 'I PDF possono essere letti solo nell\'app mobile. Su questo dispositivo, copia il testo della ricetta e incollalo come testo.';

  @override
  String get importPdfScanMobileOnly => 'Questo PDF è una scansione (immagini di pagine) che solo l\'app mobile può leggere. Su questo dispositivo, copia il testo della ricetta e usa Incolla testo.';

  @override
  String get importPhotoMobileOnly => 'Le foto possono essere lette solo nell\'app mobile.';

  @override
  String get scanProductNoRecipe => 'Questo prodotto non ha ingredienti né valori nutrizionali da salvare come ricetta.';

  @override
  String get productNotFound => 'Prodotto non trovato';

  @override
  String barcodeNotFound(String barcode) {
    return 'Nessun prodotto trovato per il codice a barre:\n$barcode';
  }

  @override
  String get manualEntryHint => 'Puoi inserire manualmente il nome del prodotto.';

  @override
  String get productLookupFailed => 'Impossibile cercare il prodotto';

  @override
  String get productLookupFailedHint => 'Il database dei prodotti non ha risposto. Controlla la connessione e riprova, oppure inserisci tu il nome del prodotto.';

  @override
  String get scanAgain => 'Scansiona di nuovo';

  @override
  String get enterManually => 'Inserisci manualmente';

  @override
  String get enterProductName => 'Inserisci nome prodotto';

  @override
  String get productName => 'Nome prodotto';

  @override
  String get scanBarcode => 'Scansiona codice a barre';

  @override
  String get lookingUpProduct => 'Ricerca prodotto...';

  @override
  String get pointCameraBarcode => 'Punta la fotocamera su un codice a barre';

  @override
  String get unknownProduct => 'Prodotto sconosciuto';

  @override
  String get nutritionPer100g => 'Nutrizione (per 100g)';

  @override
  String get findRecipesWithThis => 'Trova ricette con questo';

  @override
  String get scanAnother => 'Scansiona un altro';

  @override
  String get exportFormat => 'Formato esportazione';

  @override
  String get gotIt => 'Capito';

  @override
  String get calendar => 'Calendario';

  @override
  String get today => 'Oggi';

  @override
  String get shareMealPlan => 'Condividi piano pasti';

  @override
  String get addWeekToShoppingList => 'Aggiungi settimana alla lista';

  @override
  String get clearThisWeek => 'Cancellare questa settimana?';

  @override
  String get clearWeekWarning => 'Questo eliminerà tutti i pasti pianificati questa settimana.';

  @override
  String get goToToday => 'Vai a oggi';

  @override
  String get addAnotherMeal => 'Aggiungi altro pasto';

  @override
  String get meal => 'Pasto';

  @override
  String get noMealsPlanned => 'Nessun pasto pianificato';

  @override
  String get tapToAddMeal => 'Tocca + per aggiungere un pasto';

  @override
  String get addMeal => 'Aggiungi pasto';

  @override
  String addToDay(String dayName) {
    return 'Aggiungi a $dayName';
  }

  @override
  String get searchRecipes => 'Cerca ricette...';

  @override
  String get noRecipesFound => 'Nessuna ricetta trovata';

  @override
  String get exitShoppingListGenerator => 'Uscire dal generatore?';

  @override
  String get actionExit => 'Esci';

  @override
  String get shoppingListGenerator => 'Generatore lista della spesa';

  @override
  String reviewAndAdd(int count) {
    return 'Rivedi e aggiungi ($count articoli)';
  }

  @override
  String addItemsToList(int count) {
    return 'Aggiungi $count articoli alla lista';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '$count articoli aggiunti alla lista';
  }

  @override
  String get createNewList => 'Crea nuova lista';

  @override
  String get listName => 'Nome lista';

  @override
  String get manage => 'Gestisci';

  @override
  String get myPantry => 'La mia dispensa';

  @override
  String get itemsAlwaysOnHand => 'Articoli sempre disponibili';

  @override
  String get whatToDelete => 'Cosa vuoi eliminare?';

  @override
  String get localData => 'Dati locali';

  @override
  String get localDataDesc => 'Elimina ricette, ricettari, piani pasti e liste della spesa solo su questo dispositivo. I dati nel cloud restano intatti e verranno risincronizzati.';

  @override
  String get allData => 'Tutti i dati';

  @override
  String get allDataDesc => 'Elimina definitivamente TUTTO: dati locali, dati nel cloud e il tuo account. Un nuovo inizio completo.';

  @override
  String get allDataWarningTitle => 'Questo eliminerà tutto';

  @override
  String get allDataWarningCloudData => 'Tutte le ricette, libri di ricette e piani pasto sincronizzati';

  @override
  String get allDataWarningLocalData => 'Tutti i dati locali su questo dispositivo';

  @override
  String get allDataWarningAccount => 'Il tuo account (l\'abbonamento si ripristina automaticamente all\'accesso)';

  @override
  String get allDataWarningSettings => 'Tutte le impostazioni e preferenze dell\'app';

  @override
  String get allDataIUnderstand => 'Capisco che questo eliminerà permanentemente tutti i miei dati';

  @override
  String get allDataNoUndo => 'Capisco che questa azione non può essere annullata';

  @override
  String get localNoCloudWarning => 'Non hai Cloud Sync, quindi non c\'è nessun backup da cui recuperare';

  @override
  String permanentDeleteWarning(String scope) {
    return 'Questo eliminerà definitivamente $scope. Questa azione non può essere annullata.';
  }

  @override
  String get dataResetComplete => 'Ripristino dati completato';

  @override
  String get noThanks => 'No grazie';

  @override
  String importFailed(String error) {
    return 'Importazione fallita: $error';
  }

  @override
  String get yesAddThem => 'Sì, aggiungili';

  @override
  String get nutritionDisplay => 'Visualizzazione nutrizionale';

  @override
  String get nutritionDisplaySubtitle => 'Stile grafico, nutrienti visibili';

  @override
  String get storeIntegrations => 'Integrazioni negozi';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Connesso';

  @override
  String get setCustomApiKey => 'Imposta chiave API personalizzata';

  @override
  String get useOwnInstacartKey => 'Usa la tua chiave Instacart Connect';

  @override
  String get instacartApiKey => 'Chiave API Instacart';

  @override
  String get resetToDefaultKey => 'Ripristina chiave predefinita';

  @override
  String get removeCustomKey => 'Rimuovi chiave personalizzata';

  @override
  String get signInToKroger => 'Accedi a Kroger';

  @override
  String get connectToAddItems => 'Accedi per aggiungere articoli al tuo carrello';

  @override
  String get setPreferredStore => 'Imposta negozio preferito';

  @override
  String get searchByZipCode => 'Cerca per codice postale';

  @override
  String get disconnect => 'Disconnetti';

  @override
  String get apiKeySaved => 'Chiave API salvata';

  @override
  String get findYourKrogerStore => 'Trova il tuo negozio Kroger';

  @override
  String get enterZipCode => 'Inserisci codice postale';

  @override
  String storeSet(String name) {
    return 'Negozio impostato: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, siti web...';

  @override
  String get menuSyncToMobile => 'Sincronizza su mobile';

  @override
  String get menuSyncToDesktop => 'Sincronizza su desktop';

  @override
  String get menuTransferToPhone => 'Trasferisci dati sul tuo telefono';

  @override
  String get menuTransferToDevice => 'Trasferisci dati su un altro dispositivo';

  @override
  String get menuProfile => 'Profilo';

  @override
  String get menuProfileSubtitle => 'Vedi le tue statistiche e progressi';

  @override
  String get menuAchievementsSubtitle => 'Sblocca ricompense';

  @override
  String get menuCosmetics => 'Cosmetici';

  @override
  String get menuCosmeticsSubtitle => 'Personalizza il tuo aspetto';

  @override
  String get menuLeaderboardsSubtitle => 'Compete con gli altri';

  @override
  String get menuBossBattles => 'Boss battles';

  @override
  String get menuBossBattlesSubtitle => 'Sfide di cucina epiche';

  @override
  String get menuImportRecipes => 'Importa ricette';

  @override
  String get menuHelpSupport => 'Aiuto & Supporto';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Condividi Recipe Spellbook';

  @override
  String get menuShareSubtitle => 'Invita i tuoi amici e familiari a cucinare insieme!';

  @override
  String get menuShareMessage => 'Scopri Recipe Spellbook - la migliore app di ricette! https://recipespellbook.app/get';

  @override
  String get signIn => 'Accedi';

  @override
  String get helpFromWebsite => 'Da un sito web';

  @override
  String get helpFromWebsiteDesc => 'Tocca + in qualsiasi ricettario, poi incolla un URL ricetta.';

  @override
  String get helpFromSocial => 'Da Instagram o TikTok';

  @override
  String get helpFromSocialDesc => 'Copia il link di un post con ricetta, tocca + e incollalo.';

  @override
  String get helpFromPhoto => 'Da una foto';

  @override
  String get helpFromPhotoDesc => 'Fotografa una ricetta da un libro. Tocca + poi scegli Immagine.';

  @override
  String get helpFromPdf => 'Da un PDF';

  @override
  String get helpFromPdfDesc => 'Tocca + poi scegli File per importare un PDF.';

  @override
  String get helpFromText => 'Da testo';

  @override
  String get helpFromTextDesc => 'Copia il testo di una ricetta, tocca + poi Incolla.';

  @override
  String get helpFromPaprika => 'Da Paprika';

  @override
  String get helpFromPaprikaDesc => 'In Paprika, vai su Esporta e scegli il formato HTML.';

  @override
  String get helpFromOtherApps => 'Da altre applicazioni';

  @override
  String get helpFromOtherAppsDesc => 'La maggior parte delle app di ricette può esportare in HTML o testo.';

  @override
  String get helpCloudSync => 'Sincronizzazione cloud';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountCloudSync => 'Sincronizzazione cloud';

  @override
  String get accountSyncNow => 'Sincronizza ora';

  @override
  String get accountIntegrations => 'Integrazioni';

  @override
  String get accountDangerZone => 'Zona pericolosa';

  @override
  String get purchasesRestored => 'Acquisti ripristinati con successo!';

  @override
  String get noPurchasesFound => 'Nessun acquisto precedente trovato.';

  @override
  String get restoreFailed => 'Ripristino fallito. Riprova.';

  @override
  String get restorePurchasesLong => 'Ripristina acquisti';

  @override
  String get cancelled => 'Annullato';

  @override
  String get accessUntil => 'accesso fino al';

  @override
  String get renews => 'Rinnovo';

  @override
  String get plan => 'Piano';

  @override
  String get upgradeDescription => 'Sblocca sincronizzazione cloud, importazione intelligente e altro.';

  @override
  String get syncDescription => 'Mantieni le tue ricette sincronizzate tra i dispositivi.';

  @override
  String get sync => 'Sincronizza';

  @override
  String get signInToSync => 'Accedi per sincronizzare';

  @override
  String get signInSyncDesc => 'Salva le tue ricette, sincronizza su più dispositivi e sblocca le funzioni premium.';

  @override
  String get continueWithGoogle => 'Continua con Google';

  @override
  String get continueWithApple => 'Continua con Apple';

  @override
  String get signOut => 'Disconnetti';

  @override
  String get signOutQuestion => 'Disconnettersi?';

  @override
  String get signOutDesc => 'Le tue ricette rimangono su questo dispositivo.';

  @override
  String get deleteAccount => 'Elimina account';

  @override
  String get deleteAccountQuestion => 'Eliminare l\'account?';

  @override
  String get deleteAccountDesc => 'Questo elimina definitivamente il tuo account e tutti i dati sincronizzati.\n\nLe ricette salvate localmente NON verranno eliminate.';

  @override
  String get deletePermanently => 'Elimina definitivamente';

  @override
  String get deleteAccountFailed => 'Eliminazione account fallita.';

  @override
  String get signInToApp => 'Accesso a Recipe Spellbook';

  @override
  String get signInSyncLong => 'Sincronizza le ricette, sblocca il backup cloud e accedi alle funzioni Pro.';

  @override
  String get recipesStayOnDevice => 'Le tue ricette rimangono su questo dispositivo anche senza account.';

  @override
  String get upgradeToPro => 'Passa a Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Annullato: accesso fino al $date';
  }

  @override
  String get lifetimeNeverExpires => 'A vita: non scade mai';

  @override
  String renewsDate(String date) {
    return 'Rinnovo il $date';
  }

  @override
  String get manageSubscription => 'Gestisci abbonamento';

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierBasic => 'Base';

  @override
  String get tierFree => 'Gratuito';

  @override
  String tierPlan(String tier) {
    return 'Piano $tier';
  }

  @override
  String get upgradeArrow => 'Aggiorna →';

  @override
  String get syncNow => 'Sincronizza ora';

  @override
  String get syncing => 'Sincronizzazione...';

  @override
  String lastSynced(String time) {
    return 'Ultima sync $time';
  }

  @override
  String get notYetSynced => 'Non ancora sincronizzato';

  @override
  String get cloudSyncSection => 'CLOUD SYNC';

  @override
  String get noRecipesPlannedThisWeek => 'Nessuna ricetta pianificata questa settimana';

  @override
  String get todayBadge => 'OGGI';

  @override
  String get noCourseAssigned => 'Nessuna portata';

  @override
  String get uncategorized => 'Non categorizzato';

  @override
  String get allRecipesHaveCourse => 'Tutte le ricette hanno una portata!';

  @override
  String get allRecipesCategorized => 'Tutte le ricette sono categorizzate!';

  @override
  String get greatJobOrganizing => 'Ottimo lavoro nell\'organizzazione.';

  @override
  String countOfTotal(int count, int total) {
    return '$count di $total';
  }

  @override
  String get tapToAssignCourse => 'Tocca per assegnare una portata';

  @override
  String get tapToAssignCategory => 'Tocca per assegnare una categoria';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Eliminare $count $_temp0?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette spostate',
      one: 'ricetta spostata',
    );
    return '$count $_temp0 nel cestino';
  }

  @override
  String get setCourse => 'Imposta portata';

  @override
  String get setCategory => 'Imposta categoria';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Portata impostata per $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Categoria impostata per $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette aggiunte ai preferiti',
      one: 'ricetta aggiunta ai preferiti',
    );
    return '$count $_temp0';
  }

  @override
  String get bulkCourse => 'Portata';

  @override
  String get bulkCategory => 'Categoria';

  @override
  String get bulkFavorite => 'Preferito';

  @override
  String get aiImportTitle => 'Importa dall\'IA';

  @override
  String get aiCopyPrompt => 'Copia prompt';

  @override
  String get aiCopyPromptSubtitle => 'Incolla questo in ChatGPT, Claude, Gemini o qualsiasi IA con la tua ricetta.';

  @override
  String get aiCopied => 'Copiato!';

  @override
  String get aiCopyToClipboard => 'Copia prompt';

  @override
  String get aiPreviewPrompt => 'Anteprima prompt';

  @override
  String get aiPasteOutput => 'Incolla output IA';

  @override
  String get aiPasteSubtitle => 'Incolla il JSON fornito dall\'IA, o importa un file .json.';

  @override
  String get aiPasteFirst => 'Prima incolla o carica il JSON.';

  @override
  String aiFailedReadFile(String error) {
    return 'Lettura file fallita: $error';
  }

  @override
  String get aiUntitledRecipe => 'Ricetta senza titolo';

  @override
  String get aiImporting => 'Importazione...';

  @override
  String get aiImportToCookbook => 'Importa nel ricettario';

  @override
  String get aiImportSuccess => 'Ricetta importata con successo!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette importate in $cookbook.',
      one: 'Ricetta importata in $cookbook.',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'Non c\'è nessun ricettario in cui importare. Aggiungi prima un ricettario.';

  @override
  String get aiPreviewImport => 'Anteprima e importazione';

  @override
  String get aiPromptCopied => 'Prompt copiato! Incollalo in qualsiasi IA con la tua ricetta.';

  @override
  String get aiLoadJsonFile => 'Carica file .json';

  @override
  String get aiPaste => 'Incolla';

  @override
  String get aiTipsTitle => 'Suggerimenti';

  @override
  String get aiTip1 => 'Funziona con ChatGPT, Claude, Gemini, Copilot o qualsiasi IA';

  @override
  String get aiTip2 => 'Puoi anche fotografare una ricetta e incollarla con il prompt';

  @override
  String get aiTip3 => 'L\'IA convertirà ricette scritte a mano, stampate o dal web';

  @override
  String get aiTip4 => 'Se il JSON ha errori, chiedi all\'IA di correggerlo';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porzioni',
      one: 'porzione',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '${minutes}m prep.';
  }

  @override
  String aiCookLabel(String minutes) {
    return '${minutes}m cottura';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Ingredienti ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Fasi ($count)';
  }

  @override
  String get restoreAllWarnings => 'Ripristina tutti gli avvisi';

  @override
  String get warningsRestoredForRecipe => 'Avvisi ripristinati per questa ricetta';

  @override
  String get restoreAllWarningsQuestion => 'Ripristinare tutti gli avvisi?';

  @override
  String get restoreAll => 'Ripristina tutto';

  @override
  String get allWarningsRestored => 'Tutti gli avvisi ripristinati';

  @override
  String dismissedWarnings(int count) {
    return '$count ignorato/i';
  }

  @override
  String get restoringPurchases => 'Ripristino acquisti...';

  @override
  String get restorePurchases => 'Ripristina';

  @override
  String get compareAllPlans => 'Confronta tutti i piani';

  @override
  String get oneTimeTab => 'Una tantum';

  @override
  String get payOnceKeepForever => 'Paga una volta, tienilo per sempre';

  @override
  String get cloudSyncFreeTrial => 'Prova gratis per 1 settimana';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync+';

  @override
  String get unableToLoadProducts => 'Impossibile caricare i prodotti.';

  @override
  String get noOfferingsAvailable => 'Nessuna offerta disponibile.';

  @override
  String purchaseFailed(String error) {
    return 'Acquisto fallito: $error';
  }

  @override
  String get hintProductExample => 'es., Salsa di pomodoro bio';

  @override
  String get previewPhoto => 'Anteprima foto';

  @override
  String get retake => 'Rifai';

  @override
  String get usePhoto => 'Usa foto';

  @override
  String get takePhoto => 'Scatta foto';

  @override
  String get chooseFromGallery => 'Scegli dalla galleria';

  @override
  String get removeImage => 'Rimuovi immagine';

  @override
  String get tipsPlaceholder => 'Suggerimenti, varianti, istruzioni di conservazione...';

  @override
  String get totalCalories => 'Cal. totali';

  @override
  String get caloriesPerServing => 'Cal./porzione';

  @override
  String get totalNutrition => 'Totale';

  @override
  String get linkRecipe => 'Collega ricetta';

  @override
  String get addIngredient => 'Aggiungi ingrediente';

  @override
  String get searchRecipesToLink => 'Cerca ricette da collegare...';

  @override
  String linkToIngredient(String name) {
    return 'Collega a \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Errore durante il salvataggio: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return 'Elimina $count';
  }

  @override
  String get takeAPhoto => 'Scatta una foto';

  @override
  String get defaultLabel => 'Predefinito';

  @override
  String get scaleRecipe => 'Scala ricetta';

  @override
  String get scaleHint => 'es. 2,5';

  @override
  String get badgePinned => 'Pinnato';

  @override
  String get badgeRecentlyViewed => 'Visto di recente';

  @override
  String get displayOptions => 'Opzioni visualizzazione';

  @override
  String get showMealPlan => 'Mostra piano pasti';

  @override
  String get showMealPlanSubtitle => 'Mostra ricette pianificate per oggi';

  @override
  String get showPinnedRecipes => 'Mostra ricette pinnate';

  @override
  String get showPinnedSubtitle => 'Mostra ricette pinnate';

  @override
  String get showRecentHistory => 'Mostra cronologia recente';

  @override
  String get showRecentSubtitle => 'Mostra ricette visualizzate di recente';

  @override
  String versionLabel(String version) {
    return 'Versione $version';
  }

  @override
  String get measurementsUS => 'tazze, cucchiai, once, °F';

  @override
  String get measurementsMetric => 'millilitri, grammi, °C';

  @override
  String defaultRecipesImported(int count) {
    return '$count ricette predefinite importate!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Generatore lista della spesa';

  @override
  String get exitShoppingListGeneratorQuestion => 'Uscire dal generatore?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rivedi e aggiungi ($count articoli)',
      one: 'Rivedi e aggiungi (1 articolo)',
    );
    return '$_temp0';
  }

  @override
  String addedTotalItemsToList(int count) {
    return '$count articoli aggiunti alla lista';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Ingredienti';

  @override
  String get printInstructions => 'Istruzioni';

  @override
  String get printNotes => 'Note';

  @override
  String printPrep(int minutes) {
    return 'Prep.: $minutes min';
  }

  @override
  String printCook(int minutes) {
    return 'Cottura: $minutes min';
  }

  @override
  String get printFooter => 'Stampato da Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Pagina $current di $total';
  }

  @override
  String get menuNavigation => 'NAVIGAZIONE';

  @override
  String get menuImport => 'IMPORTA';

  @override
  String get menuKitchenBuddyMode => 'MODALITÀ RPG';

  @override
  String get menuSocial => 'SOCIAL';

  @override
  String get menuApp => 'APP';

  @override
  String get historyCount => 'Numero di cronologia';

  @override
  String get historyCountSubtitle => 'Numero massimo di ricette recenti da visualizzare';

  @override
  String get restoreAllWarningsDesc => 'Questo riabiliterà gli avvisi di allergia per tutte le ricette.';

  @override
  String get signInToContinue => 'Accedi per continuare';

  @override
  String get signInForPurchaseDesc => 'Un account è richiesto prima dell\'acquisto.';

  @override
  String get menuAchievements => 'Successi';

  @override
  String get menuLeaderboards => 'Classifiche';

  @override
  String get requiresPremium => 'Richiede Premium';

  @override
  String deleteCount(int count) {
    return 'Elimina $count';
  }

  @override
  String get tapToSelectPhoto => 'Tocca per selezionare dalla galleria o fotocamera';

  @override
  String get rating => 'Valutazione';

  @override
  String get usUnits => 'tazze, cucchiai, once, °F';

  @override
  String get metricUnits => 'millilitri, grammi, °C';

  @override
  String selectedCount(int count) {
    return '$count selezionato/i';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Eliminare $count $_temp0?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Portata impostata per $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => 'Ricetta importata con successo!';

  @override
  String get promptCopied => 'Prompt copiato! Incollalo in qualsiasi IA con la tua ricetta.';

  @override
  String get importFromAI => 'Importa dall\'IA';

  @override
  String get paste => 'Incolla';

  @override
  String get previewAndImport => 'Anteprima e importazione';

  @override
  String get signInDescription => 'Salva le tue ricette, sincronizza su più dispositivi.';

  @override
  String get signOutConfirmTitle => 'Disconnettersi?';

  @override
  String get signOutConfirmMessage => 'Le tue ricette rimangono su questo dispositivo.';

  @override
  String get deleteAccountConfirmTitle => 'Eliminare l\'account?';

  @override
  String get deleteAccountConfirmMessage => 'Questo elimina definitivamente il tuo account.\n\nLe ricette locali NON verranno eliminate.';

  @override
  String planLabel(String label) {
    return 'Piano $label';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'Questo eliminerà definitivamente $scope. Questa azione non può essere annullata.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count ricetta/e spostata/e nel cestino';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette aggiunte',
      one: 'ricetta aggiunta',
    );
    return '$count $_temp0 ai preferiti';
  }

  @override
  String get upgradeRecipeSpellbook => 'Migliora Recipe Spellbook';

  @override
  String get choosePlanSubtitle => 'Scegli il piano adatto alla tua cucina';

  @override
  String get bestValue => 'MIGLIOR VALORE';

  @override
  String get save16Badge => 'RISPARMIA 16%';

  @override
  String get monthly => 'Mensile';

  @override
  String get signInRequiredBeforePurchase => 'Accesso richiesto prima dell\'acquisto';

  @override
  String get terms => 'Termini';

  @override
  String get privacy => 'Privacy';

  @override
  String get comparePlans => 'Confronta piani';

  @override
  String get featureCloudSyncPersonal => 'Sync cloud (personale)';

  @override
  String get featurePhotosOnSteps => 'Foto sulle fasi';

  @override
  String get featureCloudStorageLimited => 'Archiviazione cloud: limitata';

  @override
  String get featureFamilySharing5 => 'Condivisione familiare (30 membri)';

  @override
  String get featureCloudStorage => 'Archiviazione cloud';

  @override
  String get featureSharedLists => 'Liste della spesa condivise';

  @override
  String get featureSharedCookbooks => 'Ricettari condivisi';

  @override
  String get featureSharedMealPlan => 'Piano pasti condiviso';

  @override
  String get featureAutoBackups => 'Backup automatici';

  @override
  String get featureFamilySharing10 => 'Condivisione familiare (10 membri)';

  @override
  String get featurePrioritySync => 'Sincronizzazione prioritaria';

  @override
  String get featureFutureAdvanced => 'Future funzioni avanzate incluse';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Prezzo';

  @override
  String get compareDeviceTransfer => 'Trasferimento dispositivo';

  @override
  String get qrCode => 'Codice QR';

  @override
  String get cloud => 'Cloud';

  @override
  String get comparePhotoStorage => 'Archiviazione foto';

  @override
  String get compareStepPhotos => 'Foto fasi';

  @override
  String get compareFamilySharing => 'Condivisione familiare';

  @override
  String get compareSharedLists => 'Liste condivise';

  @override
  String get compareSharedCookbooks => 'Ricettari condivisi';

  @override
  String get compareSharedMealPlan => 'Piano pasti condiviso';

  @override
  String get compareBackups => 'Backup';

  @override
  String get compareCloudStorage => 'Archiviazione cloud';

  @override
  String get compareCloudStorageBasic => 'Base';

  @override
  String get compareCloudStorageStandard => 'Standard';

  @override
  String get compareCloudStorageExtended => 'Esteso';

  @override
  String get printOf => 'di';

  @override
  String get printRecipe => 'Stampa';

  @override
  String get stackedLayout => 'Layout in pila';

  @override
  String get tabbedLayout => 'Layout a schede';

  @override
  String get printLabelIngredients => 'Ingredienti';

  @override
  String get printLabelInstructions => 'Istruzioni';

  @override
  String get printLabelNotes => 'Note';

  @override
  String get printLabelPrep => 'Prep.';

  @override
  String get printLabelCook => 'Cottura';

  @override
  String get printLabelFooter => 'Stampato da Recipe Spellbook';

  @override
  String get printLabelPage => 'Pagina';

  @override
  String get printLabelOf => 'di';

  @override
  String get smallerText => 'Testo più piccolo';

  @override
  String get largerText => 'Testo più grande';

  @override
  String get textSize => 'Dimensione testo';

  @override
  String get ingredientPreview => 'Anteprima ingredienti';

  @override
  String get resetToDefault => 'Ripristina predefinito';

  @override
  String get learnMore => 'Scopri di più';

  @override
  String get retry => 'Riprova';

  @override
  String get upgrade => 'Aggiorna';

  @override
  String get cookingMode => 'Modalità cucina';

  @override
  String get mealTypeDessert => 'Dessert';

  @override
  String get noContentToSave => 'Nessun contenuto da salvare';

  @override
  String get recipeSaved => 'Ricetta salvata!';

  @override
  String get qrScanningMobileOnly => 'La scansione QR è disponibile solo su mobile.';

  @override
  String get communityComingSoon => 'Funzioni community in arrivo!';

  @override
  String somethingWentWrong(String error) {
    return 'Qualcosa è andato storto: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette iniziali aggiunte',
      one: 'ricetta iniziale aggiunta',
    );
    return '$count $_temp0! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Inserisci almeno le calorie o un macronutriente';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Aggiunto a $mealType il $date';
  }

  @override
  String get noItemsFoundInText => 'Nessun articolo trovato nel testo';

  @override
  String get noTextFoundInImage => 'Nessun testo trovato nell\'immagine';

  @override
  String get addDayToShoppingList => 'Aggiungi giorno alla lista';

  @override
  String get sendDayToShoppingList => 'Invia giorno alla lista';

  @override
  String get sectionSchedule => 'Pianificazione';

  @override
  String get sectionMeal => 'Pasto';

  @override
  String get changeTime => 'Cambia orario';

  @override
  String get replaceMeal => 'Sostituisci pasto';

  @override
  String get cardColor => 'Colore scheda';

  @override
  String get mealColorAuto => 'Automatico';

  @override
  String get removeMeal => 'Rimuovi pasto';

  @override
  String removeMealConfirm(String recipeName) {
    return 'Rimuovere $recipeName da questo giorno?';
  }

  @override
  String get actionRemove => 'Rimuovi';

  @override
  String get plannerMealRemoved => 'Pasto rimosso';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti rimossi',
      one: '1 pasto rimosso',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Nuova data: $date';
  }

  @override
  String get plannerChangeMealType => 'Cambia tipo di pasto';

  @override
  String get plannerMoveToDate => 'Sposta a una data';

  @override
  String get weekStartsOn => 'La settimana inizia';

  @override
  String get monday => 'Lunedì';

  @override
  String get saturday => 'Sabato';

  @override
  String get sunday => 'Domenica';

  @override
  String get ingredientHeader => 'Intestazione';

  @override
  String get ingredientHeaderHint => 'es., Per la salsa';

  @override
  String get settingsWeekStartDay => 'La settimana inizia';

  @override
  String get settingsSurpriseMe => 'Mostra scheda \'Sorprendimi\'';

  @override
  String get settingsSurpriseMeSubtitle => 'Mostra scheda suggerimento ricette nella schermata home';

  @override
  String get settingsNotifications => 'Notifiche';

  @override
  String get settingsNotifCooking => 'Promemoria cucina';

  @override
  String get settingsNotifCookingSubtitle => 'Avvisi del piano pasti e promemoria di cucina';

  @override
  String get settingsNotifCommunity => 'Aggiornamenti community';

  @override
  String get settingsNotifCommunitySubtitle => 'Download, valutazioni e commenti sulle tue ricette';

  @override
  String get settingsNotifAchievements => 'Obiettivi';

  @override
  String get settingsNotifAchievementsSubtitle => 'Obiettivi sbloccati e avvisi traguardi';

  @override
  String get settingsNotifBuddy => 'Promemoria missioni';

  @override
  String get settingsNotifBuddySubtitle => 'Reset missioni giornaliere e promemoria XP';

  @override
  String get settingsNotifManagePreferences => 'Gestisci le preferenze di notifica';

  @override
  String get settingsNotifNewDownloads => 'Nuovi download';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'Quando qualcuno scarica la tua ricetta pubblicata';

  @override
  String get settingsNotifRatingUpdates => 'Aggiornamenti valutazioni';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'Quando la tua ricetta pubblicata riceve una nuova valutazione';

  @override
  String get settingsNotifComments => 'Commenti';

  @override
  String get settingsNotifCommentsSubtitle => 'Quando qualcuno commenta la tua ricetta';

  @override
  String get settingsNotifSyncNote => 'Le preferenze di notifica vengono sincronizzate con il tuo account.';

  @override
  String get tuesday => 'Martedì';

  @override
  String get wednesday => 'Mercoledì';

  @override
  String get thursday => 'Giovedì';

  @override
  String get friday => 'Venerdì';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$count $_temp0 aggiunto/i a \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$added $_temp0 aggiunto/i a \"$listName\", $combined combinato/i';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$count $_temp0 aggiornato/i in \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Errore: $message';
  }

  @override
  String get editCookbook => 'Modifica ricettario';

  @override
  String get newCookbook => 'Nuovo ricettario';

  @override
  String get tapToAddCoverImage => 'Tocca per aggiungere immagine di copertina';

  @override
  String get cookbookDescriptionLabel => 'Descrizione';

  @override
  String get cookbookDescriptionHint => 'Una raccolta di ricette...';

  @override
  String get cookbookNameRequired => 'Inserisci un nome';

  @override
  String get addCover => 'Aggiungi copertina';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette',
      one: '1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Saranno spostate',
      one: 'Sarà spostata',
    );
    return 'Questo ricettario contiene $count $_temp0. $_temp1 nel cestino.\n\nEliminare \"$name\"?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return 'Eliminare \"$name\"?';
  }

  @override
  String get cookbookLeave => 'Lascia il ricettario';

  @override
  String cookbookLeaveConfirm(String name) {
    return 'Lasciare \"$name\"? Sparisce da questo dispositivo e il proprietario mantiene tutte le ricette. Per riaverlo, chiedi un nuovo invito.';
  }

  @override
  String get cookbookLeaveFailed => 'Impossibile lasciare il ricettario. Controlla la connessione e riprova.';

  @override
  String get shareCookbook => 'Condividi ricettario';

  @override
  String get cookbookEmpty => 'Questo ricettario non ha ricette da condividere';

  @override
  String get recipes => 'ricette';

  @override
  String get sendSuggestion => 'Invia suggerimento';

  @override
  String get sendSuggestionSubtitle => 'Aiutaci a migliorare Recipe Spellbook';

  @override
  String get reportBug => 'Segnala bug';

  @override
  String get reportBugSubtitle => 'Qualcosa non funziona?';

  @override
  String get joinDiscord => 'Unisciti al nostro Discord';

  @override
  String get joinDiscordSubtitle => 'Ottieni aiuto e condividi ricette';

  @override
  String get mealTypeAppetizer => 'Antipasto';

  @override
  String get allergenContains => 'Contiene';

  @override
  String get settingsIngredientLayout => 'Layout ingredienti';

  @override
  String get ingredientLayoutInline => 'In linea: 1 cucch. burro';

  @override
  String get ingredientLayoutColumnar => 'Colonne: quantità allineate';

  @override
  String get settingsIngredientLayoutDescription => 'Scegli come vengono visualizzate quantità e nomi degli ingredienti.';

  @override
  String get ingredientLayoutInlineDescription => 'Quantità, unità e nome in flusso naturale';

  @override
  String get ingredientLayoutColumnarDescription => 'Quantità allineate in una colonna fissa';

  @override
  String get ingredientLayoutInfoText => 'Questa impostazione si applica alla vista ricetta, al generatore di lista e alle ricette stampate.';

  @override
  String get searchCookbooks => 'Cerca ricettari...';

  @override
  String get aboutWebsite => 'Sito web';

  @override
  String get aboutPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get aboutPrivacyPolicySub => 'Come trattiamo i tuoi dati';

  @override
  String get aboutTermsOfService => 'Termini di servizio';

  @override
  String get aboutTermsOfServiceSub => 'Termini di utilizzo';

  @override
  String get aboutCommunity => 'Community';

  @override
  String get aboutCommunitySub => 'Unisciti al nostro server Discord';

  @override
  String get aboutReportBug => 'Segnala bug';

  @override
  String get aboutReportBugSub => 'Aiutaci a migliorare l\'app';

  @override
  String get aboutRateApp => 'Valuta l\'app';

  @override
  String get aboutRateAppSub => 'Lascia una recensione sullo store';

  @override
  String get aboutLicenses => 'Licenze open source';

  @override
  String get aboutLicensesSub => 'Software di terze parti utilizzato';

  @override
  String get sortOrder => 'Ordine di ordinamento';

  @override
  String get ingredientAddHeader => 'Aggiungi intestazione';

  @override
  String get saveAsRecipe => 'Salva come ricetta';

  @override
  String get exportFullBackup => 'Backup completo';

  @override
  String get exportCookbooksRecipes => 'Libri di ricette e ricette';

  @override
  String get exportShoppingLists => 'Liste della spesa';

  @override
  String get exportMealPlans => 'Piani pasto';

  @override
  String get exportTags => 'Etichette';

  @override
  String get exportCategories => 'Categorie personalizzate';

  @override
  String get exportCourses => 'Portate personalizzate';

  @override
  String get createRecipeManually => 'O crea una ricetta manualmente';

  @override
  String get transferYourRecipes => 'Trasferisci le tue ricette';

  @override
  String get transferUpgradeBanner => 'Vuoi la sincronizzazione automatica? Passa a Premium per la sincronizzazione cloud su tutti i tuoi dispositivi.';

  @override
  String get transferCodeLength => 'Il codice deve contenere 6 caratteri';

  @override
  String get transferItemRecipes => 'Tutte le ricette';

  @override
  String get transferItemCookbooks => 'Ricettari e categorie';

  @override
  String get transferItemMealPlans => 'Piani pasto';

  @override
  String get transferItemShoppingLists => 'Liste della spesa';

  @override
  String get transferItemSettings => 'Impostazioni dell\'app';

  @override
  String get transferItemAccount => 'Accesso account (se il mittente è connesso)';

  @override
  String get codeCopied => 'Codice copiato!';

  @override
  String get transferTitle => 'Trasferisci dati';

  @override
  String get transferReceiveSubtitle => 'Inserisci un codice o scansiona il QR dal dispositivo mittente';

  @override
  String get transferPreparing => 'Preparazione dei tuoi dati...';

  @override
  String get transferFailed => 'Trasferimento fallito';

  @override
  String get transferScanDesc => 'Scansiona questo QR sull\'altro dispositivo, oppure inserisci il codice qui sotto.';

  @override
  String get transferReady => 'Pronto per il trasferimento';

  @override
  String get transferCodeExpires => 'Questo codice vale 15 minuti';

  @override
  String transferCodeExpiresAt(String time) {
    return 'Questo codice scade alle $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto non sono entrate nel trasferimento e restano su questo dispositivo.',
      one: '1 foto non è entrata nel trasferimento e resta su questo dispositivo.',
    );
    return '$_temp0 Per spostare tutto con tutte le foto, non usare questo codice. Usa invece Esporta dati nelle Impostazioni su questo dispositivo e Importa dati sull\'altro.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'Non tutte le foto ci stanno';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto non entrano in un trasferimento e resterebbero su questo dispositivo.',
      one: '1 foto non entra in un trasferimento e resterebbe su questo dispositivo.',
    );
    return '$_temp0 Un file di backup contiene tutte le foto: annulla, poi usa Esporta dati nelle Impostazioni su questo dispositivo e Importa dati sull\'altro. Usa l\'uno o l\'altro. Un backup importato dopo un trasferimento aggiunge ogni ricetta una seconda volta.';
  }

  @override
  String get transferSendWithoutPhotos => 'Invia senza';

  @override
  String get transferSignInToSend => 'Accedi per inviare le tue ricette a un altro dispositivo. Il dispositivo che le riceve non ha bisogno di un account.';

  @override
  String get transferComplete => 'Trasferimento completato!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette erano già su questo dispositivo e sono state lasciate com\'erano.',
      one: '1 ricetta era già su questo dispositivo ed è stata lasciata com\'era.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Account connesso dal mittente';

  @override
  String get transferScanQr => 'Scansiona QR code';

  @override
  String get transferScanQrDesc => 'Punta la fotocamera sul QR dell\'altro dispositivo';

  @override
  String get transferEnterCode => 'Inserisci il codice di trasferimento';

  @override
  String get transferWhatMoves => 'Cosa viene trasferito:';

  @override
  String get transferMergeNote => 'I dati esistenti su questo dispositivo verranno uniti. I duplicati vengono saltati.';

  @override
  String get transferErrorTooLarge => 'La tua libreria è troppo grande per essere inviata in un solo trasferimento. Usa Esporta dati nelle Impostazioni per creare un file di backup e Importa dati sull\'altro dispositivo.';

  @override
  String get transferErrorOffline => 'Impossibile raggiungere il server. Controlla la connessione e riprova.';

  @override
  String get transferErrorServer => 'Il server non è riuscito a completare il trasferimento. Riprova tra un momento.';

  @override
  String get transferErrorCodeNotFound => 'Codice di trasferimento non trovato. Controlla il codice e riprova.';

  @override
  String get transferErrorCodeExpired => 'Questo codice di trasferimento è scaduto. Creane uno nuovo sul dispositivo mittente.';

  @override
  String get transferErrorCodeUsed => 'Questo codice di trasferimento è già stato usato. Se il trasferimento non è terminato, crea un nuovo codice sul dispositivo mittente. Niente verrà importato due volte.';

  @override
  String get transferErrorSyncRunning => 'È in corso una sincronizzazione. Riprova tra un momento.';

  @override
  String get transferErrorUnreadable => 'Non è stato possibile leggere questo trasferimento. Crea un nuovo codice sul dispositivo mittente.';

  @override
  String get transferErrorNotSaved => 'Il trasferimento è arrivato ma non è stato possibile salvarlo. Su questo dispositivo non è cambiato nulla. Riprova con lo stesso codice.';

  @override
  String get transferPointCamera => 'Punta verso il QR code del dispositivo mittente';

  @override
  String get labelPrepMin => 'Prep. (min)';

  @override
  String get labelCookMin => 'Cottura (min)';

  @override
  String get labelTotalCal => 'Cal. totali';

  @override
  String get labelCalPerServing => 'Cal./porzione';

  @override
  String get tooltipViewSize => 'Dimensione visualizzazione';

  @override
  String get pantryClearTitle => 'Svuotare la dispensa?';

  @override
  String get pantryAddHint => 'Aggiungi articolo alla dispensa...';

  @override
  String get pantryAddStaples => 'Aggiungi tutti gli indispensabili';

  @override
  String get pantrySearchHint => 'Cerca nella dispensa...';

  @override
  String get settingsRecipesShopping => 'Ricette e spesa';

  @override
  String get settingsAdvanced => 'Impostazioni avanzate';

  @override
  String get settingsAdvancedSubtitle => 'Tag, portate, categorie e altro';

  @override
  String get settingsRestoreDefaults => 'Ripristina ricette predefinite';

  @override
  String get settingsRestoreDefaultsSubtitle => 'Aggiungi di nuovo le 10 ricette iniziali';

  @override
  String get settingsRestoreDefaultsConfirm => 'Aggiungere 10 ricette iniziali al tuo ricettario? Le ricette esistenti non verranno modificate.';

  @override
  String get settingsDeleteData => 'Elimina dati';

  @override
  String get settingsDeleteDataSubtitle => 'Cancella i dati locali o cloud';

  @override
  String get settingsUpgradeSubtitle => 'Sincronizzazione cloud, foto e altro';

  @override
  String get settingsTextSizeSubtitle => 'Regola la dimensione del testo in tutta l\'app';

  @override
  String get settingsGoogleOrApple => 'Google o Apple';

  @override
  String get alwaysVisible => 'Sempre visibile';

  @override
  String get chartNumbers => 'Numeri';

  @override
  String get chartDonut => 'Ciambella';

  @override
  String get chartBars => 'Barre';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Scala personalizzata';

  @override
  String get nutritionScaleLabel => 'Moltiplicatore di scala';

  @override
  String get nutritionScaleHint => 'es. 0.5, 1.5, 3.0';

  @override
  String get nutritionSet => 'Imposta';

  @override
  String get nutritionApplyRecalculate => 'Applica e ricalcola';

  @override
  String get calAbbrev => 'Cal';

  @override
  String get nutritionServingSizeHint => 'es. 1 tazza, 100g';

  @override
  String get shoppingExportList => 'Esporta lista';

  @override
  String get shoppingExportListSubtitle => 'Condividi come file di testo o backup';

  @override
  String get shoppingImportList => 'Importa lista';

  @override
  String get shoppingImportListSubtitle => 'Aggiungi articoli da un file, foto o testo';

  @override
  String get shoppingScanBarcodeSubtitle => 'Cerca un prodotto da aggiungere';

  @override
  String get exportBackupFile => 'File di backup';

  @override
  String get exportBackupFileSubtitle => 'Per trasferire su un altro dispositivo o app';

  @override
  String get exportFormattedList => 'Lista formattata';

  @override
  String get exportFormattedListSubtitle => 'Con caselle di spunta, ideale per le app di note';

  @override
  String get exportPlainText => 'Testo semplice';

  @override
  String get exportPlainTextSubtitle => 'Lista semplice, da incollare ovunque';

  @override
  String get importFromBackupFile => 'Da file di backup';

  @override
  String get importFromBackupSubtitle => 'Importa un backup di Recipe Spellbook';

  @override
  String get importFromTextShoppingSubtitle => 'Incolla o digita una lista di articoli';

  @override
  String get importFromPhotoOcrSubtitle => 'Scansione OCR di una lista scritta a mano o stampata';

  @override
  String get importFromPhotoGallerySubtitle => 'Scatta una foto o scegli dalla galleria';

  @override
  String get shoppingSendToStore => 'Invia al negozio';

  @override
  String get shoppingSendToCart => 'Invia al carrello';

  @override
  String get shoppingCopyToClipboard => 'Copia lista negli appunti';

  @override
  String get shoppingGoToCart => 'Vai al carrello';

  @override
  String get shoppingAddItems => 'Aggiungi articoli';

  @override
  String get shoppingAddItemHintLong => 'es. 2 tazze di farina, petto di pollo...';

  @override
  String get importReviewItems => 'Verifica articoli';

  @override
  String get importNoItemsDetected => 'Nessun articolo rilevato';

  @override
  String get mealPlanDate => 'Data';

  @override
  String get mealPlanThisWeekend => 'Questo fine settimana';

  @override
  String get menuKitchenBuddy => 'Profilo RPG';

  @override
  String get menuTools => 'Strumenti';

  @override
  String get menuSupport => 'Supporto';

  @override
  String get menuHowCanWeHelp => 'Come possiamo aiutarti?';

  @override
  String get menuGetInTouch => 'Contattaci o consulta le nostre guide.';

  @override
  String get menuVisitWebsite => 'Visita il nostro sito web';

  @override
  String get feedbackTitleLabel => 'Titolo';

  @override
  String get feedbackDetailsLabel => 'Dettagli';

  @override
  String get feedbackDescriptionLabel => 'Descrizione';

  @override
  String get menuSigningIn => 'Accesso in corso…';

  @override
  String get menuSignInSync => 'Accedi per sincronizzare e fare backup';

  @override
  String get tagsSave => 'Salva tag';

  @override
  String get recipeFieldCategories => 'Categorie';

  @override
  String get selectCategories => 'Seleziona categorie';

  @override
  String get searchOrCreateNew => 'Cerca o crea nuovo...';

  @override
  String get noMatchesFound => 'Nessuna corrispondenza trovata';

  @override
  String get taxonomyAddCategoryNew => 'Aggiungi come nuova categoria';

  @override
  String get ingredientSubstitutionsTitle => 'Sostituzioni ingredienti';

  @override
  String get ingredientSubstitutionsSearch => 'Cerca un ingrediente...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Cerca tutte le sostituzioni';

  @override
  String get ingredientName => 'Nome ingrediente';

  @override
  String get ingredientNameHint => 'es. curcuma, tahini, miso';

  @override
  String get ingredientBulkHint => 'Inserisci un ingrediente per riga:\n\n2 tazze di farina\n1 cucchiaino di sale\n3 uova';

  @override
  String get viewPlans => 'Vedi i piani';

  @override
  String get renewsLabel => 'Rinnovo';

  @override
  String get upgradeToProUnlock => 'Passa a Pro per sbloccare';

  @override
  String get kitchenBuddyTitle => 'Kitchen Buddy';

  @override
  String get kitchenBuddyCloset => 'Guardaroba';

  @override
  String get kitchenBuddyShop => 'Negozio';

  @override
  String get kitchenBuddyAchievements => 'Traguardi';

  @override
  String kitchenBuddyStreakDays(int count) {
    return 'Giorni di fila: $count';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'Ancora nessun articolo! Visita il negozio per iniziare.';

  @override
  String get kitchenBuddyShopOwnEverything => 'Hai già tutto!';

  @override
  String get kitchenBuddyShopCheckBack => 'Torna quando verranno aggiunti nuovi articoli.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return 'Acquistare $itemName?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'Costerà 🪙 $price Monete Spezia.';
  }

  @override
  String get kitchenBuddyBuy => 'Acquista';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return '$itemName acquistato!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'Monete insufficienti';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Richiede: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Dai un nome al tuo compagno';

  @override
  String get kitchenBuddyIntroTitle => 'Ecco il tuo Kitchen Buddy!';

  @override
  String get kitchenBuddyIntroDescription => 'Questo piccolo chef ti farà compagnia in cucina.\nCucina ricette e guadagna monete per vestirlo!';

  @override
  String get kitchenBuddyNameLabel => 'Nome del compagno';

  @override
  String get kitchenBuddyNameHint => 'Inserisci un nome...';

  @override
  String get kitchenBuddyCreate => 'Crea compagno';

  @override
  String get settingsNoMatchingSettings => 'Nessuna impostazione corrispondente';

  @override
  String get settingsSearchHint => 'Cerca impostazioni...';

  @override
  String get textSizeSmall => 'Piccolo';

  @override
  String get textSizeDefault => 'Predefinito';

  @override
  String get textSizeMedium => 'Medio';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Molto grande';

  @override
  String get resetDataClearedDesc => 'Tutti i dati sono stati cancellati con successo.\n\nVuoi importare le 10 ricette iniziali predefinite?';

  @override
  String get yesImport => 'Sì, importa';

  @override
  String get importingDefaultRecipes => 'Importazione ricette predefinite...';

  @override
  String get checking => 'Verifica...';

  @override
  String get connectedTapToManage => 'Connesso • Tocca per gestire';

  @override
  String get notConnected => 'Non connesso';

  @override
  String get tapToSignIn => 'Tocca per accedere';

  @override
  String get noneSelected => 'Nessuna selezione';

  @override
  String get partialBackup => 'Backup parziale';

  @override
  String get settingsShopping => 'Spesa e pianificazione';

  @override
  String get settingsManage => 'Gestisci';

  @override
  String get manageTags => 'Gestisci tag';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'applicati',
      one: 'applicato',
    );
    return '$count tag $_temp0';
  }

  @override
  String tagsEditTitle(String name) {
    return 'Modifica \"$name\"';
  }

  @override
  String get tagsEditComingSoon => 'Modifica tag in arrivo!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'Le mie pubblicazioni';

  @override
  String get communitySearchCookbooks => 'Cerca ricettari...';

  @override
  String get communitySortRecent => 'Recenti';

  @override
  String get communitySortPopular => 'Popolari';

  @override
  String get communitySortMostDownloaded => 'Più scaricati';

  @override
  String communityNoResultsFor(String query) {
    return 'Nessun risultato per \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'Nessun ricettario per ora';

  @override
  String get communityClearSearch => 'Cancella ricerca';

  @override
  String get communityPublish => 'Pubblica';

  @override
  String communityByPublisher(String name) {
    return 'di $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count ricette';
  }

  @override
  String get communityPublishCookbook => 'Pubblica ricettario';

  @override
  String get communitySignInToPublish => 'Accedi per pubblicare';

  @override
  String get communitySignInToPublishMessage => 'Hai bisogno di un account per condividere ricettari con la community.';

  @override
  String get communityGoToSettings => 'Vai alle impostazioni';

  @override
  String get communityNoCookbooksToPublish => 'Nessun ricettario da pubblicare';

  @override
  String get communityPublishInfo => 'I ricettari devono contenere almeno 5 ricette per essere pubblicati. Le tue ricette saranno condivise come istantanea, gli aggiornamenti non verranno sincronizzati.';

  @override
  String get communitySelectCookbook => 'Seleziona un ricettario da pubblicare';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Servono almeno 5 ricette per pubblicare (ne ha $count)';
  }

  @override
  String get communityPublishConfirmTitle => 'Pubblicare nella community?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return 'Questo condividerà \"$name\" ($count ricette) pubblicamente. Chiunque potrà sfogliarlo e scaricarlo.\n\nPuoi rimuoverlo in qualsiasi momento.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '\"$name\" pubblicato nella community!';
  }

  @override
  String get communityPublishFailed => 'Pubblicazione fallita';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count ricette (servono 5+)';
  }

  @override
  String get communityNoPublicationsYet => 'Nessuna pubblicazione per ora';

  @override
  String get communityNoPublicationsMessage => 'Pubblica un ricettario per condividerlo con la community.';

  @override
  String get communityUnpublish => 'Rimuovi pubblicazione';

  @override
  String get communityUnpublishConfirmTitle => 'Rimuovere la pubblicazione?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return 'Rimuovere \"$title\" dalla community? Chi l\'ha già scaricato manterrà la propria copia.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" rimosso dalla community';
  }

  @override
  String get communityUnpublishFailed => 'Rimozione pubblicazione fallita';

  @override
  String get communityRemovedByModeration => 'Rimosso dalla moderazione';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount ricette, $downloadCount download, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Pubblicazione non trovata';

  @override
  String get communityReport => 'Segnala';

  @override
  String get communityReportTitle => 'Segnala questo ricettario';

  @override
  String get communityReportSpam => 'Spam o bassa qualità';

  @override
  String get communityReportInappropriate => 'Contenuto inappropriato';

  @override
  String get communityReportStolen => 'Ricette rubate / copiate';

  @override
  String get communityReportOther => 'Altro';

  @override
  String get communityReportSuccess => 'Segnalazione inviata. Grazie!';

  @override
  String get communitySignInToReport => 'Accedi per segnalare contenuti';

  @override
  String get communityDownloadFailed => 'Download fallito';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette aggiunte',
      one: 'ricetta aggiunta',
    );
    return '\"$title\" scaricato, $count $_temp0!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Download fallito: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count download';
  }

  @override
  String get communityDownloading => 'Download in corso...';

  @override
  String get communityDownloadToMyCookbooks => 'Scarica nei miei ricettari';

  @override
  String communityPrepTime(int minutes) {
    return '${minutes}m prep.';
  }

  @override
  String communityCookTime(int minutes) {
    return '${minutes}m cottura';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porzioni',
      one: 'porzione',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredienti',
      one: 'ingrediente',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Le ricette saranno spostate nel cestino. Puoi ripristinarle in seguito.';

  @override
  String get hintTitleExample => 'es. Torta di mele della nonna';

  @override
  String get hintDescription => 'Una breve descrizione della ricetta';

  @override
  String get hintServingsExample => 'es. 4';

  @override
  String get prepMin => 'Prep. (min)';

  @override
  String get cookMin => 'Cottura (min)';

  @override
  String get hintNotes => 'Consigli, varianti, istruzioni di conservazione...';

  @override
  String get pinchToZoomCropped => 'Pizzica per ingrandire. L\'area ritagliata verrà salvata';

  @override
  String get pinchToZoomOrUseAsIs => 'Pizzica per ingrandire e ritagliare. Oppure usa così com\'è';

  @override
  String get savingLabel => 'Salvataggio...';

  @override
  String get emptyHeader => '(intestazione vuota)';

  @override
  String get emptyIngredient => '(ingrediente vuoto)';

  @override
  String get recipeUpdated => 'Ricetta aggiornata!';

  @override
  String get nutritionLessInfo => 'Meno info';

  @override
  String get nutritionMoreInfo => 'Più info';

  @override
  String scaleOriginal(String servings) {
    return 'Originale: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Regola le quantità degli ingredienti';

  @override
  String get scaleOriginalLabel => '1x (Originale)';

  @override
  String get stepWillBeRemoved => 'Questa fase verrà eliminata definitivamente.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Queste $count fasi verranno eliminate',
      one: 'Questa fase verrà eliminata',
    );
    return '$_temp0 definitivamente.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fasi',
      one: '1 fase',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'Nessuna istruzione per ora';

  @override
  String get instructionsAddStepsGuide => 'Aggiungi fasi per guidare la ricetta';

  @override
  String get pinchToZoomPreview => 'Pizzica per ingrandire. Ecco come apparirà la tua foto';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienti',
      one: '1 ingrediente',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Inserisci un ingrediente per riga:\n\n2 tazze di farina\n1 cucchiaino di sale\n3 uova';

  @override
  String get ingredientTip => 'Suggerimento: Inserisci un ingrediente per riga. Premi Invio dopo ogni ingrediente.';

  @override
  String get cookbookEditSubtitle => 'Rinomina, foto di copertina';

  @override
  String get shareCookbookSubtitle => 'Link, famiglia o community';

  @override
  String shareNamedCookbook(String name) {
    return 'Condividi \"$name\"';
  }

  @override
  String shareNamedList(String name) {
    return 'Condividi \"$name\"';
  }

  @override
  String get shareAsTextDescription => 'Invia gli elementi della lista come testo';

  @override
  String get oneTimeLink => 'Link usa e getta';

  @override
  String get oneTimeLinkDescription => 'Gratuito • Scade in 24h • Chiunque può scaricarlo';

  @override
  String get familyShare => 'Condivisione familiare';

  @override
  String get familyShareDescription => 'Sincronizzazione in tempo reale con i membri della famiglia';

  @override
  String get postToCommunity => 'Pubblica nella community';

  @override
  String get postToCommunityDescription => 'Pubblica per far scoprire e scaricare a tutti';

  @override
  String get signInToShare => 'Accedi per creare link di condivisione';

  @override
  String get generatingLink => 'Generazione link...';

  @override
  String get failedToCreateLink => 'Creazione link fallita';

  @override
  String get linkCreated => 'Link creato!';

  @override
  String get expiresIn24Hours => 'Scade tra 24 ore';

  @override
  String get linkCopied => 'Link copiato!';

  @override
  String unlockFeature(String feature) {
    return 'Sblocca $feature';
  }

  @override
  String get notNow => 'Non ora';

  @override
  String get upgradeButton => 'Aggiorna';

  @override
  String publishMinRecipes(int count) {
    return 'Servono almeno 10 ricette per pubblicare (ne ha $count)';
  }

  @override
  String get publishConfirmTitle => 'Pubblicare nella community?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count ricette) sarà visibile pubblicamente. Chiunque potrà sfogliarlo e scaricarlo.\n\nPuoi rimuoverlo in qualsiasi momento da Community → Le mie pubblicazioni.';
  }

  @override
  String get publishButton => 'Pubblica';

  @override
  String get selectCourse => 'Seleziona portata';

  @override
  String get selectCategory => 'Seleziona categoria';

  @override
  String get taxonomyNone => 'Nessuno';

  @override
  String createTaxonomy(String name) {
    return 'Crea \"$name\"';
  }

  @override
  String get addAsNewCourse => 'Aggiungi come nuova portata';

  @override
  String get addAsNewCategory => 'Aggiungi come nuova categoria';

  @override
  String doneWithCount(int count) {
    return 'Fatto ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'Nessuna ricetta ad accesso rapido';

  @override
  String get quickAccessEmptyMealPlan => 'Nessun pasto pianificato';

  @override
  String get quickAccessEmptyPinned => 'Nessuna ricetta pinnata';

  @override
  String get quickAccessEmptyRecent => 'Nessuna ricetta recente';

  @override
  String get importingRecipe => 'Importazione ricetta…';

  @override
  String errorWithMessage(String message) {
    return 'Errore: $message';
  }

  @override
  String get minutesPrepSuffix => 'm prep.';

  @override
  String get minutesCookSuffix => 'm cottura';

  @override
  String couldNotOpenUrl(String url) {
    return 'Impossibile aprire $url';
  }

  @override
  String get familyCodeCopied => 'Codice invito copiato!';

  @override
  String get familyCopyLink => 'Copia link';

  @override
  String get familyCreate => 'Crea famiglia';

  @override
  String get familyCreateFailed => 'Creazione famiglia fallita';

  @override
  String get familyCreateTitle => 'Crea famiglia';

  @override
  String get familyCreated => 'Famiglia creata!';

  @override
  String get familyDelete => 'Elimina famiglia';

  @override
  String get familyDeleteConfirm => 'Sei sicuro di voler eliminare questa famiglia? Tutti i membri verranno rimossi.';

  @override
  String get familyDeleted => 'Famiglia eliminata';

  @override
  String get familyEnterInviteCode => 'Inserisci codice invito';

  @override
  String get familyInvite => 'Invita membri';

  @override
  String get familyJoinAction => 'Unisciti';

  @override
  String get familyJoinFailed => 'Impossibile unirsi alla famiglia';

  @override
  String get familyJoinTitle => 'Unisciti alla famiglia';

  @override
  String get familyJoinWithCode => 'Unisciti con un codice';

  @override
  String familyJoined(String familyName) {
    return 'Ti sei unito a $familyName!';
  }

  @override
  String get familyLeave => 'Lascia la famiglia';

  @override
  String get familyLeaveAction => 'Lascia';

  @override
  String get familyLeaveConfirm => 'Sei sicuro di voler lasciare questa famiglia?';

  @override
  String get familyLeft => 'Famiglia lasciata';

  @override
  String get familyLinkCopied => 'Link invito copiato!';

  @override
  String get familyManage => 'Gestisci la tua famiglia';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName rimosso';
  }

  @override
  String get familyMembers => 'Membri';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'membri',
      one: 'membro',
    );
    return '$current di $max $_temp0';
  }

  @override
  String get familyNameHint => 'Nome famiglia';

  @override
  String get familyNewCodeGenerated => 'Nuovo codice invito generato';

  @override
  String get familyOwner => 'PROPRIETARIO';

  @override
  String get familyRegenerateCode => 'Rigenera codice';

  @override
  String get familyRemoveMember => 'Rimuovi membro';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return 'Rimuovere $displayName dalla famiglia?';
  }

  @override
  String get familyRename => 'Rinomina famiglia';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Unisciti alla mia famiglia su Recipe Spellbook! Codice: $inviteCode oppure usa questo link: $shareLink';
  }

  @override
  String get familyShareSubject => 'Unisciti alla mia famiglia Recipe Spellbook';

  @override
  String get familyShareUpgradeMessage => 'Passa a Premium per condividere ricettari con i membri della famiglia in tempo reale.';

  @override
  String get familySharing => 'Condivisione familiare';

  @override
  String get familySharingDescription => 'Condividi ricettari, liste della spesa e piani pasto con la tua famiglia.';

  @override
  String get familySharingSubtitle => 'Condividi ricettari, liste e piani pasto';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Sostituti per $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'Nessuna sostituzione trovata';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'Nessuna sostituzione trovata per $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Prova un ingrediente diverso';

  @override
  String get integrationsChecking => 'Verifica...';

  @override
  String get integrationsConnectedManage => 'Connesso - Tocca per gestire';

  @override
  String get integrationsNotConnected => 'Non connesso';

  @override
  String get integrationsTapToSignIn => 'Tocca per accedere';

  @override
  String get nutritionCalculateFromEdit => 'Calcola dalla schermata di modifica';

  @override
  String get nutritionCaloriesAlwaysShow => 'Mostra sempre le calorie';

  @override
  String get nutritionChartStyle => 'Stile grafico';

  @override
  String get nutritionResetDefaults => 'Ripristina valori predefiniti';

  @override
  String get nutritionSettingsLink => 'Impostazioni nutrizionali';

  @override
  String get nutritionTapToCalculate => 'Tocca per calcolare la nutrizione';

  @override
  String get nutritionVisibleNutrients => 'Nutrienti visibili';

  @override
  String pantryAddedStaples(int count) {
    return '$count indispensabili aggiunti alla dispensa';
  }

  @override
  String get pantryClearAll => 'Cancella tutto';

  @override
  String get pantryClearMessage => 'Rimuovere tutti gli articoli dalla dispensa?';

  @override
  String get pantryCommonStaples => 'Indispensabili comuni';

  @override
  String get pantryEmpty => 'La tua dispensa è vuota';

  @override
  String get pantryEmptySubtitle => 'Aggiungi gli articoli che hai sempre a disposizione';

  @override
  String get pantryInfoMessage => 'Gli articoli nella dispensa saranno esclusi dalle liste della spesa quando aggiungi ingredienti delle ricette.';

  @override
  String pantryItemCount(int count) {
    return '$count articoli';
  }

  @override
  String get mealPlanAddTitle => 'Aggiungi al piano pasti';

  @override
  String get mealPlanMealLabel => 'Pasto';

  @override
  String get mealPlanAdding => 'Aggiunta in corso...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday, $day $month';
  }

  @override
  String get splashRecipe => 'Ricetta';

  @override
  String get splashSpellbook => 'Grimorio';

  @override
  String get splashTagline => 'La tua avventura culinaria ti aspetta';

  @override
  String get servingSizeHint => 'es. 1 tazza, 100g';

  @override
  String get mainNutrients => 'Nutrienti principali';

  @override
  String get additionalNutrients => 'Nutrienti aggiuntivi';

  @override
  String get onboardingWelcomeTo => 'Benvenuto su';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 ricette selezionate da tutto il mondo per iniziare.';

  @override
  String get onboardingDeleteLater => 'Potrai sempre eliminarle in seguito.';

  @override
  String get onboardingAdding => 'Aggiunta in corso...';

  @override
  String get onboardingAddStarter => 'Aggiungi ricette di avvio';

  @override
  String get onboardingBlankCookbook => 'Inizia con un ricettario vuoto';

  @override
  String get onboardingBlankConfirmTitle => 'Iniziare da zero?';

  @override
  String get onboardingBlankConfirmBody => 'Puoi sempre aggiungere le ricette iniziali più tardi dalle Impostazioni.';

  @override
  String get onboardingBlankConfirmYes => 'Sì, parti da zero';

  @override
  String get onboardingSpellbookAwaits => 'Il tuo libro degli incantesimi ti aspetta';

  @override
  String get onboardingYourSpellbookAwaits => 'Il tuo libro degli incantesimi ti aspetta...';

  @override
  String get onboardingSummoning => 'Evocazione...';

  @override
  String get onboardingBlankSpellbook => 'Inizia con un libro degli incantesimi vuoto';

  @override
  String get onboardingSkip => 'Salta';

  @override
  String get communitySearchHint => 'Cerca ricette e ricettari';

  @override
  String get badgeNewThisWeek => 'Novità della settimana';

  @override
  String bylineByAuthor(String author) {
    return 'di $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porzioni',
      one: '1 porzione',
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
      other: '$countString salvataggi',
      one: '1 salvataggio',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto',
      one: '1 foto',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration di preparazione';
  }

  @override
  String durationCook(String duration) {
    return '$duration di cottura';
  }

  @override
  String get filterHasPhotosOnly => 'Solo con foto';

  @override
  String get filterHasPhotosOnlySub => 'Nascondi le ricette senza immagine';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'risultati',
      one: 'risultato',
    );
    return 'Mostra $count $_temp0';
  }

  @override
  String get filterNoMatches => 'Nessun risultato';

  @override
  String get previewSavedRecipe => 'Salvata';

  @override
  String cookbookDownloadAll(int count) {
    return 'Scarica tutte le $count ricette';
  }

  @override
  String get cookbookChooseRecipes => 'Scegli le ricette';

  @override
  String get cookbookInside => 'IN QUESTO RICETTARIO';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => 'Pubblicato';

  @override
  String get publicationStatePending => 'In revisione';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Aggiornato $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Pubblica aggiornamento';

  @override
  String get publicationChanged => 'Modificato';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricettari modificati dopo la pubblicazione',
      one: '1 ricettario modificato dopo la pubblicazione',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Aggiorna tutti i modificati';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiornare $count ricettari?',
      one: 'Aggiornare 1 ricettario?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Aggiornamento dei tuoi ricettari pubblicati';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Ricerca delle modifiche ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Ricettario $current di $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Interrompi';

  @override
  String get publicationsUpdateAllStopping => 'Interruzione in corso...';

  @override
  String get publicationsUpdateAllDone => 'Aggiornamento completato';

  @override
  String get publicationsUpdateAllStopped => 'Aggiornamento interrotto';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count aggiornati',
      one: '1 aggiornato',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count già aggiornati',
      one: '1 già aggiornato',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non sono collegati a un ricettario su questo dispositivo. Aggiornali uno alla volta con Pubblica aggiornamento.',
      one: '1 non è collegato a un ricettario su questo dispositivo. Aggiornalo da solo con Pubblica aggiornamento.',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count non sono stati aggiornati:',
      one: '1 non è stato aggiornato:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Altri $count non sono stati aggiornati. Usa di nuovo Aggiorna tutti i modificati per finire.',
      one: 'Un altro non è stato aggiornato. Usa di nuovo Aggiorna tutti i modificati per finire.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'La Community sta limitando i caricamenti in questo momento. Riprova più tardi per il resto.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'Le ricette sono state aggiornate, ma il nuovo nome non è stato salvato.';

  @override
  String get publicationsUpdateAllNothing => 'Non c\'era niente da aggiornare.';

  @override
  String get publicationNotRated => 'Senza valutazione';

  @override
  String get publicationStatRecipes => 'ricette';

  @override
  String get publicationStatSaves => 'salvataggi';

  @override
  String get publicationStatRating => 'valutazione';

  @override
  String unpublishConfirmTitle(String name) {
    return 'Ritirare $name?';
  }

  @override
  String get unpublishCancel => 'Mantieni pubblicato';

  @override
  String get communityKindRecipe => 'Ricetta';

  @override
  String get communityKindCookbook => 'Ricettario';

  @override
  String get preparationTitle => 'Preparazione';

  @override
  String get settingsBrowseCommunity => 'Esplora la community';

  @override
  String get settingsBrowseCommunitySubtitle => 'Scopri ricettari pubblici';

  @override
  String get settingsCommunity => 'Community';

  @override
  String get settingsFamily => 'Famiglia';

  @override
  String get settingsIntegrations => 'Integrazioni';

  @override
  String get settingsMyPublications => 'Le mie pubblicazioni';

  @override
  String get settingsMyPublicationsSubtitle => 'Gestisci i tuoi ricettari pubblicati';

  @override
  String get settingsShoppingPlanning => 'Spesa e pianificazione';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return 'Aggiungi $count $_temp0';
  }

  @override
  String get shoppingAddIngredient => 'Aggiungi ingrediente';

  @override
  String shoppingAddedItemName(String name) {
    return '\"$name\" aggiunto';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added aggiunto/i, $failed non trovato/i';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Aggiunta a $provider…';
  }

  @override
  String get shoppingCamera => 'fotocamera';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Articoli spuntati ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'Impossibile accedere a $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count aggiunto/i';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Creazione lista su $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$current di $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return 'Sei sicuro di voler eliminare \"$name\"?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Errore lettura immagine: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Esportazione fallita: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return 'Esporta \"$name\"';
  }

  @override
  String get shoppingFamilyShare => 'Condivisione familiare';

  @override
  String get shoppingFamilyShareSubtitle => 'Condividi la lista con la famiglia o con un link usa e getta';

  @override
  String get shoppingFromPhoto => 'Da foto';

  @override
  String get shoppingFromText => 'Da testo';

  @override
  String get shoppingGallery => 'galleria';

  @override
  String get shoppingImportItems => 'Importa articoli';

  @override
  String get shoppingImportShoppingList => 'Importa lista della spesa';

  @override
  String get shoppingImportTextHint => '2 tazze di farina\npetto di pollo\n500g di carne macinata\nlatte\n...';

  @override
  String get shoppingImportedList => 'Lista importata';

  @override
  String get shoppingIngredientHint => 'es. petto di pollo, olio d\'oliva';

  @override
  String get shoppingIngredientName => 'Nome ingrediente';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredienti disponibili',
      one: 'ingrediente disponibile',
    );
    return '$count $_temp0';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli aggiunti',
      one: 'articolo aggiunto',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingItemsAddedSuccess => 'Articoli aggiunti!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli copiati',
      one: 'articolo copiato',
    );
    return '$count $_temp0 negli appunti';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$count $_temp0 nel tuo carrello $provider';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'articoli',
      one: 'articolo',
    );
    return '$count $_temp0 nella tua lista Instacart';
  }

  @override
  String get shoppingJustAdded => 'Appena aggiunto';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'Lista copiata! Apertura di $name...';
  }

  @override
  String get shoppingListReady => 'Lista della spesa pronta!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'Non trovati: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'Un articolo per riga';

  @override
  String get shoppingPartiallyAdded => 'Aggiunto parzialmente';

  @override
  String get shoppingProviderConnected => 'Connesso';

  @override
  String get shoppingRemoveFromList => 'Rimuovi dalla lista';

  @override
  String get shoppingStartTyping => 'Inizia a digitare per vedere i suggerimenti';

  @override
  String get shoppingTapToAddToCart => 'Tocca per aggiungere articoli direttamente al carrello';

  @override
  String get shoppingTapToCreateShoppableList => 'Tocca per creare una lista acquisti';

  @override
  String get swipeToSwitch => 'Scorri per cambiare sezione';

  @override
  String get syncFailed => 'Sincronizzazione fallita';

  @override
  String get syncPhotosStuck => 'Le foto non si caricano';

  @override
  String get syncPhotosStuckDetail => 'Le tue ricette sono sincronizzate, ma alcune foto non si possono caricare ora. Il caricamento verrà ritentato automaticamente.';

  @override
  String get syncHealthSharedPush => 'Le tue modifiche ai ricettari condivisi non sono ancora state inviate. La prossima sincronizzazione le invierà.';

  @override
  String get syncHealthSharedPull => 'Non è stato possibile aggiornare ricettari e liste condivisi. La prossima sincronizzazione riproverà.';

  @override
  String get syncHealthPantry => 'La dispensa non è stata sincronizzata. La prossima sincronizzazione riproverà.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Sincronizzato: $pushed inviati, $pulled ricevuti';
  }

  @override
  String get textSizePreview => 'Anteprima';

  @override
  String get transferDeviceDesktop => 'desktop';

  @override
  String get transferDeviceMobileApp => 'app mobile';

  @override
  String get transferDeviceThisDevice => 'questo dispositivo';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Sposta tutte le tue ricette, ricettari e piani pasto da $currentDevice al tuo $targetDevice. Questa è una copia unica, non una sincronizzazione.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi importati correttamente.',
      one: '1 elemento importato correttamente.',
      zero: 'Non è stato importato nulla di nuovo.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'OPPURE';

  @override
  String transferReceiveOn(String device) {
    return 'Ricevi su $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Invia da $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Genera un codice perché il tuo $device possa ricevere';
  }

  @override
  String get importGuidesTitle => 'Guide all\'importazione';

  @override
  String get importGuidesOpenInBrowser => 'Apri le guide nel browser';

  @override
  String get importGuideHeroTitle => 'Importa le tue ricette da ovunque';

  @override
  String get importGuideHeroSubtitle => 'Tocca una guida qui sotto per istruzioni passo passo con screenshot.';

  @override
  String get importGuideQuickTipLabel => 'Suggerimento rapido';

  @override
  String get importGuideQuickTipText => 'Il modo più veloce? Copia un link di ricetta e condividilo con Recipe Spellbook. Funziona da quasi tutte le app.';

  @override
  String get importGuideWebButton => 'Web';

  @override
  String get importGuideFollowInBrowser => 'Segui nel browser';

  @override
  String get importGuideTagPopular => 'Popolare';

  @override
  String get importGuideTagEasiest => 'Più facile';

  @override
  String get importGuideDifficultyEasy => 'Facile';

  @override
  String get importGuideDifficultyMedium => 'Medio';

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
      other: 'passaggi',
      one: 'passaggio',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Social media';

  @override
  String get importGuideCategoryWebsites => 'Siti web';

  @override
  String get importGuideCategoryPhotos => 'Foto e file';

  @override
  String get importGuideCategoryOtherApps => 'Altre app di ricette';

  @override
  String get importGuideCategoryAi => 'Importazione IA';

  @override
  String get importGuideTagNew => 'Nuovo';

  @override
  String get importGuideScreenshotNeeded => 'Screenshot necessario';

  @override
  String get importGuideGifNeeded => 'GIF necessaria';

  @override
  String get importGuideVideoNeeded => 'Video necessario';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Importa da Reels, post e storie';

  @override
  String get importGuideInstagramStep1Title => 'Trova un post o Reel di ricetta';

  @override
  String get importGuideInstagramStep1Desc => 'Apri Instagram e trova una ricetta che vuoi salvare. Funziona con i post del feed, i Reels e i caroselli.';

  @override
  String get importGuideInstagramStep2Title => 'Tocca il pulsante di condivisione';

  @override
  String get importGuideInstagramStep2Desc => 'Tocca l\'icona dell\'aeroplano di carta (condividi) sotto il post.';

  @override
  String get importGuideInstagramStep3Title => 'Condividi con Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Scorri la riga delle app e tocca Recipe Spellbook. Se non lo vedi, tocca \"Altro\" e trovalo nella lista.';

  @override
  String get importGuideInstagramStep3Tip => 'Puoi anche copiare il link, toccare + nell’app e incollarlo.';

  @override
  String get importGuideInstagramStep4Title => 'Verifica la ricetta estratta';

  @override
  String get importGuideInstagramStep4Desc => 'La nostra IA legge la didascalia, gli hashtag e qualsiasi testo nell\'immagine per creare la tua ricetta. Controlla ingredienti e passaggi, poi salva.';

  @override
  String get importGuideInstagramStep5Title => 'Scegli un ricettario e salva';

  @override
  String get importGuideInstagramStep5Desc => 'Scegli in quale ricettario salvare, aggiungi dei tag e tocca Salva. Fatto!';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Salva ricette dai video di cucina';

  @override
  String get importGuideTiktokStep1Title => 'Trova una ricetta su TikTok';

  @override
  String get importGuideTiktokStep1Desc => 'Apri TikTok e trova un video di cucina che vuoi salvare.';

  @override
  String get importGuideTiktokStep2Title => 'Tocca la freccia di condivisione';

  @override
  String get importGuideTiktokStep2Desc => 'Tocca l\'icona della freccia sul lato destro del video.';

  @override
  String get importGuideTiktokStep3Title => 'Scegli \"Copia link\" o condividi direttamente';

  @override
  String get importGuideTiktokStep3Desc => 'Tocca \"Copia link\" e incolla in Recipe Spellbook, oppure trova Recipe Spellbook nelle opzioni di condivisione.';

  @override
  String get importGuideTiktokStep3Tip => '\"Copia link\" è spesso il metodo più affidabile per TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Incolla il link in Recipe Spellbook';

  @override
  String get importGuideTiktokStep4Desc => 'Apri Recipe Spellbook, tocca +, scegli \"Da sito web/link\" e incolla l\'URL di TikTok.';

  @override
  String get importGuideTiktokStep5Title => 'Verifica e salva';

  @override
  String get importGuideTiktokStep5Desc => 'L\'IA estrae la ricetta dalla descrizione del video e dai commenti. Verifica e salva nel tuo ricettario.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Importa dai canali di cucina e dagli Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Trova un video di ricetta';

  @override
  String get importGuideYoutubeStep1Desc => 'Apri YouTube e trova un video di cucina. Funziona con video normali, Shorts e replay di dirette.';

  @override
  String get importGuideYoutubeStep2Title => 'Tocca Condividi';

  @override
  String get importGuideYoutubeStep2Desc => 'Tocca il pulsante Condividi sotto il titolo del video.';

  @override
  String get importGuideYoutubeStep3Title => 'Copia link o condividi con l\'app';

  @override
  String get importGuideYoutubeStep3Desc => 'Tocca \"Copia link\" o trova Recipe Spellbook nel menu di condivisione.';

  @override
  String get importGuideYoutubeStep3Tip => 'Molti creator di YouTube mettono la ricetta completa nella descrizione del video, il che rende l\'estrazione più precisa.';

  @override
  String get importGuideYoutubeStep4Title => 'Incolla e importa';

  @override
  String get importGuideYoutubeStep4Desc => 'In Recipe Spellbook, tocca + > \"Da sito web/link\" e incolla. L\'IA legge la descrizione del video per ingredienti e passaggi.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Salva le ricette pinnate nel tuo ricettario';

  @override
  String get importGuidePinterestStep1Title => 'Apri un pin di ricetta';

  @override
  String get importGuidePinterestStep1Desc => 'Tocca un pin di ricetta per aprirlo. La maggior parte dei pin rimanda al sito web originale della ricetta.';

  @override
  String get importGuidePinterestStep2Title => 'Tocca il link della fonte';

  @override
  String get importGuidePinterestStep2Desc => 'Tocca il link in alto o in basso nel pin per visitare la pagina originale della ricetta.';

  @override
  String get importGuidePinterestStep2Tip => 'Se il pin non ha un link alla fonte, prova il metodo di condivisione qui sotto.';

  @override
  String get importGuidePinterestStep3Title => 'Copia l\'URL del sito web';

  @override
  String get importGuidePinterestStep3Desc => 'Una volta aperto il sito della ricetta nel browser, copia l\'URL dalla barra degli indirizzi.';

  @override
  String get importGuidePinterestStep4Title => 'Importa in Recipe Spellbook';

  @override
  String get importGuidePinterestStep4Desc => 'Tocca + > \"Da sito web/link\", incolla l\'URL e la ricetta viene estratta automaticamente.';

  @override
  String get importGuideWebsiteTitle => 'Qualsiasi sito di ricette';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, blog e altro';

  @override
  String get importGuideWebsiteStep1Title => 'Apri la pagina della ricetta';

  @override
  String get importGuideWebsiteStep1Desc => 'Vai su qualsiasi ricetta su siti come AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking o qualsiasi blog di cucina.';

  @override
  String get importGuideWebsiteStep2Title => 'Copia l\'URL';

  @override
  String get importGuideWebsiteStep2Desc => 'Tocca la barra degli indirizzi e copia l\'URL completo della ricetta.';

  @override
  String get importGuideWebsiteStep3Title => 'Tocca + in Recipe Spellbook';

  @override
  String get importGuideWebsiteStep3Desc => 'Apri l\'app e tocca il pulsante + per iniziare ad aggiungere una nuova ricetta.';

  @override
  String get importGuideWebsiteStep4Title => 'Scegli \"Da sito web/link\"';

  @override
  String get importGuideWebsiteStep4Desc => 'Seleziona l\'opzione di importazione dal sito web e incolla l\'URL copiato.';

  @override
  String get importGuideWebsiteStep5Title => 'Verifica e salva';

  @override
  String get importGuideWebsiteStep5Desc => 'Controlla la ricetta estratta e tocca Importa per salvarla nel tuo ricettario.';

  @override
  String get importGuideWebsiteStep5Tip => 'Funziona con oltre 10.000 siti di ricette. Se l\'estrazione fallisce, prova il metodo \"Da testo\".';

  @override
  String get importGuidePhotoTitle => 'Foto / Fotocamera';

  @override
  String get importGuidePhotoSubtitle => 'Scansiona ricette da libri, riviste o schede scritte a mano';

  @override
  String get importGuidePhotoStep1Title => 'Fotografa la ricetta';

  @override
  String get importGuidePhotoStep1Desc => 'Scatta una foto chiara e ben illuminata di una ricetta da un libro di cucina, una pagina di rivista o una scheda di ricetta scritta a mano. Assicurati che tutto il testo sia leggibile.';

  @override
  String get importGuidePhotoStep1Tip => 'Per risultati migliori: buona illuminazione, mantieni fermo e assicurati che l\'intera ricetta sia nell\'inquadratura. Evita le ombre.';

  @override
  String get importGuidePhotoStep2Title => 'Tocca +, poi \"Scansiona una pagina o una foto\"';

  @override
  String get importGuidePhotoStep2Desc => 'Apri Recipe Spellbook, tocca + e scegli \"Scansiona una pagina o una foto\".';

  @override
  String get importGuidePhotoStep3Title => 'L\'IA scansiona il testo';

  @override
  String get importGuidePhotoStep3Desc => 'La tecnologia OCR legge il testo nella foto e l\'IA separa intelligentemente il titolo, gli ingredienti e le istruzioni.';

  @override
  String get importGuidePhotoStep4Title => 'Verifica e correggi eventuali errori';

  @override
  String get importGuidePhotoStep4Desc => 'Controlla la ricetta estratta. L\'OCR a volte legge male i caratteri: \"1/2\" potrebbe diventare \"1l2\". Correggi gli errori e salva.';

  @override
  String get importGuidePhotoStep4Tip => 'Le ricette scritte a mano funzionano, ma il testo stampato dà i risultati migliori.';

  @override
  String get importGuidePdfTitle => 'Documento PDF';

  @override
  String get importGuidePdfSubtitle => 'Importa da libri di ricette PDF o download';

  @override
  String get importGuidePdfStep1Title => 'Prepara un PDF di ricetta';

  @override
  String get importGuidePdfStep1Desc => 'Funziona con PDF di ricette scaricati, ebook di cucina, documenti scansionati o PDF condivisi via email.';

  @override
  String get importGuidePdfStep2Title => 'Tocca +, poi \"Importa un file\"';

  @override
  String get importGuidePdfStep2Desc => 'Apri Recipe Spellbook, tocca + e scegli \"Importa un file\".';

  @override
  String get importGuidePdfStep3Title => 'Scegli le ricette';

  @override
  String get importGuidePdfStep3Desc => 'Sono elencate tutte le ricette trovate nel PDF. Togli la spunta a quelle che non vuoi.';

  @override
  String get importGuidePdfStep4Title => 'Verifica e salva';

  @override
  String get importGuidePdfStep4Desc => 'La ricetta viene estratta dal PDF. Verifica ingredienti e passaggi, poi salva nel tuo ricettario.';

  @override
  String get importGuideTextTitle => 'Testo / Incolla';

  @override
  String get importGuideTextSubtitle => 'Incolla una ricetta da messaggi, email o note';

  @override
  String get importGuideTextStep1Title => 'Copia il testo della ricetta';

  @override
  String get importGuideTextStep1Desc => 'Copia il testo della ricetta da un messaggio, email, app di note, WhatsApp o qualsiasi altra fonte.';

  @override
  String get importGuideTextStep2Title => 'Tocca +, poi \"Incolla il testo della ricetta\"';

  @override
  String get importGuideTextStep2Desc => 'Apri Recipe Spellbook, tocca + e scegli \"Incolla il testo della ricetta\".';

  @override
  String get importGuideTextStep3Title => 'Incolla la ricetta';

  @override
  String get importGuideTextStep3Desc => 'Incolla il testo copiato nel campo. L’app lo divide in titolo, ingredienti e passaggi.';

  @override
  String get importGuideTextStep3Tip => 'Funziona anche senza formattazione. Titoli come Ingredienti e Preparazione aumentano la precisione.';

  @override
  String get importGuideTextStep4Title => 'Verifica e salva';

  @override
  String get importGuideTextStep4Desc => 'Controlla la ricetta analizzata, apporta le modifiche necessarie e salva.';

  @override
  String get importGuideAiTitle => 'IA (ChatGPT, Claude, ecc.)';

  @override
  String get importGuideAiSubtitle => 'Genera ricette con l\'IA e importale istantaneamente';

  @override
  String get importGuideAiStep1Title => 'Apri importazione IA';

  @override
  String get importGuideAiStep1Desc => 'Tocca + per aggiungere una ricetta, poi scegli \"IA (ChatGPT, Claude, ecc.)\".';

  @override
  String get importGuideAiStep2Title => 'Copia il prompt';

  @override
  String get importGuideAiStep2Desc => 'Tocca il pulsante per copiare il prompt. Poi apri la tua IA preferita, ChatGPT, Claude, Gemini o altra, e incolla il prompt.';

  @override
  String get importGuideAiStep3Title => 'Copia la risposta dell\'IA';

  @override
  String get importGuideAiStep3Desc => 'L\'IA genererà una ricetta in formato JSON. Copia l\'intera risposta.';

  @override
  String get importGuideAiStep4Title => 'Incolla in Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Torna a Recipe Spellbook, tocca Incolla, poi Anteprima per vedere la ricetta elaborata.';

  @override
  String get importGuideAiStep5Title => 'Anteprima e importazione';

  @override
  String get importGuideAiStep5Desc => 'Verifica che tutto sia corretto, poi tocca Importa per salvare la ricetta.';

  @override
  String get importGuideOtherAppsTitle => 'Altre app di ricette';

  @override
  String get importGuideOtherAppsSubtitle => 'Qualsiasi app che possa esportare le ricette';

  @override
  String get importGuideOtherAppsStep1Title => 'Esporta dalla tua app attuale';

  @override
  String get importGuideOtherAppsStep1Desc => 'La maggior parte delle app di ricette supporta l\'esportazione in JSON, HTML o testo. Controlla in Impostazioni > Esporta o Backup.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON conserva più dati. Vanno bene anche HTML, PDF, Word e testo semplice. Se la tua app non esporta, copia il testo di una ricetta e usa \"Incolla il testo della ricetta\".';

  @override
  String get importGuideOtherAppsStep2Title => 'Recupera il file sul tuo dispositivo';

  @override
  String get importGuideOtherAppsStep2Desc => 'Salva o trasferisci il file esportato sul tuo telefono tramite email, cloud storage o un altro metodo di trasferimento.';

  @override
  String get importGuideOtherAppsStep3Title => 'Importa tramite le impostazioni';

  @override
  String get importGuideOtherAppsStep3Desc => 'In Recipe Spellbook, tocca +, scegli \"Importa un file\" e seleziona il file esportato.';

  @override
  String get importGuideOtherAppsStep4Title => 'Controlla le tue ricette';

  @override
  String get importGuideOtherAppsStep4Desc => 'Le ricette vanno nel ricettario aperto. Potrai spostarle in altri ricettari in seguito.';

  @override
  String get importGuideDeviceTransferTitle => 'Trasferimento dispositivo';

  @override
  String get importGuideDeviceTransferSubtitle => 'Copia le tue ricette su un nuovo dispositivo con un codice';

  @override
  String get importGuideDeviceTransferStep1Title => 'Apri il trasferimento sul VECCHIO dispositivo';

  @override
  String get importGuideDeviceTransferStep1Desc => 'Sul vecchio dispositivo accedi, apri Impostazioni, Trasferisci dati, e scegli \"Questo dispositivo ha le mie ricette\".';

  @override
  String get importGuideDeviceTransferStep2Title => 'Ottieni il codice di trasferimento';

  @override
  String get importGuideDeviceTransferStep2Desc => 'Appare un codice di 6 caratteri. Vale 15 minuti.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Inserisci il codice sul NUOVO dispositivo';

  @override
  String get importGuideDeviceTransferStep3Desc => 'Sul nuovo dispositivo apri Impostazioni, Trasferisci dati, scegli \"Questo è il nuovo dispositivo\" e inserisci il codice. Lì non serve un account.';

  @override
  String get importGuideDeviceTransferStep4Title => 'Ricette trasferite!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'Tutte le tue ricette, ricettari, liste della spesa e piani pasto sono trasferiti sul nuovo dispositivo.';

  @override
  String get importGuideDeviceTransferStep4Tip => 'Hai un account a pagamento? Accedi semplicemente sul nuovo dispositivo e tutto si sincronizza automaticamente.';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqHeroTitle => 'Domande frequenti';

  @override
  String get faqHeroSubtitle => 'Trova risposte e guide passo passo per le funzionalità più comuni.';

  @override
  String get faqHowToGuides => 'Guide pratiche';

  @override
  String get faqCommonQuestions => 'Domande frequenti';

  @override
  String get faqSeeHowTo => 'Vedi la guida';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'passaggi',
      one: 'passaggio',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'Come aggiungere intestazioni';

  @override
  String get faqAddHeadersSubtitle => 'Organizza ingredienti e passaggi in sezioni';

  @override
  String get faqAddHeadersStep1Title => 'Apri l\'editor della ricetta';

  @override
  String get faqAddHeadersStep1Desc => 'Apri una ricetta e tocca l\'icona di modifica.';

  @override
  String get faqAddHeadersStep2Title => 'Aggiungi un\'intestazione';

  @override
  String get faqAddHeadersStep2Desc => 'Tocca il pulsante \'Aggiungi intestazione\' per inserire un\'intestazione di sezione.';

  @override
  String get faqAddHeadersStep3Title => 'Apri il menu dell\'intestazione';

  @override
  String get faqAddHeadersStep3Desc => 'Tocca i tre puntini (⋮) accanto all\'intestazione per altre opzioni.';

  @override
  String get faqAddHeadersStep4Title => 'Riordina le intestazioni';

  @override
  String get faqAddHeadersStep4Desc => 'Tocca Ordine per riorganizzare. Trascina la maniglia ≡ per spostare le intestazioni.';

  @override
  String get faqAddHeadersStep4Tip => 'Puoi trascinare le intestazioni tenendo premuta la maniglia ≡ (due linee) sul lato sinistro.';

  @override
  String get faqAddHeadersStep5Title => 'Salva le modifiche';

  @override
  String get faqAddHeadersStep5Desc => 'Tocca il pulsante Salva per mantenere le nuove intestazioni.';

  @override
  String get faqAddHeadersStep6Title => 'Fatto!';

  @override
  String get faqAddHeadersStep6Desc => 'La tua ricetta ora ha sezioni organizzate con intestazioni.';

  @override
  String get faqAddSublinkedTitle => 'Come aggiungere ricette collegate';

  @override
  String get faqAddSublinkedSubtitle => 'Collega ricette correlate per un accesso rapido';

  @override
  String get faqAddSublinkedStep1Title => 'Apri l\'editor della ricetta';

  @override
  String get faqAddSublinkedStep1Desc => 'Apri una ricetta e tocca l\'icona di modifica.';

  @override
  String get faqAddSublinkedStep2Title => 'Apri il menu';

  @override
  String get faqAddSublinkedStep2Desc => 'Tocca i tre puntini (⋮) nella schermata di modifica.';

  @override
  String get faqAddSublinkedStep3Title => 'Tocca Collega ricetta';

  @override
  String get faqAddSublinkedStep3Desc => 'Seleziona \'Collega ricetta\' dal menu.';

  @override
  String get faqAddSublinkedStep4Title => 'Scegli una ricetta da collegare';

  @override
  String get faqAddSublinkedStep4Desc => 'Tocca l\'icona del link accanto alla ricetta che vuoi collegare (es. Impasto per pizza).';

  @override
  String get faqAddSublinkedStep5Title => 'Salva le modifiche';

  @override
  String get faqAddSublinkedStep5Desc => 'Tocca Salva per mantenere la ricetta collegata.';

  @override
  String get faqAddSublinkedStep6Title => 'Fatto!';

  @override
  String get faqAddSublinkedStep6Desc => 'La ricetta collegata appare ora nella tua ricetta, pronta per essere consultata.';

  @override
  String get faqWhatAreHeadersTitle => 'Cosa sono le intestazioni?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Organizza le ricette in sezioni';

  @override
  String get faqWhatAreHeadersAnswer => 'Le intestazioni ti permettono di dividere gli ingredienti e i passaggi della ricetta in sezioni. Ad esempio, puoi avere sezioni separate per \'Salsa\', \'Impasto\' e \'Condimento\' in una ricetta per la pizza. Rendono le ricette lunghe molto più facili da seguire.';

  @override
  String get faqWhatAreSublinkedTitle => 'Cosa sono le ricette collegate?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Collega ricette correlate';

  @override
  String get faqWhatAreSublinkedAnswer => 'Le ricette collegate ti permettono di connettere ricette correlate. Ad esempio, una ricetta della Pizza Margherita può collegarsi alla tua ricetta dell\'Impasto per pizza. Mentre visualizzi la ricetta principale, puoi toccare la ricetta collegata per accedervi direttamente.';

  @override
  String get faqMacroCalcTitle => 'Come usare il Calcolatore di Macro';

  @override
  String get faqMacroCalcSubtitle => 'Calcola automaticamente calorie e macro per qualsiasi ricetta';

  @override
  String get faqMacroCalcStep1Title => 'Apri una ricetta';

  @override
  String get faqMacroCalcStep1Desc => 'Apri una ricetta qualsiasi e scorri fino alla sezione Nutrizione.';

  @override
  String get faqMacroCalcStep2Title => 'Tocca per calcolare';

  @override
  String get faqMacroCalcStep2Desc => 'Tocca la sezione nutrizione vuota per aprire il calcolatore. Dice \"Tocca per calcolare\".';

  @override
  String get faqMacroCalcStep3Title => 'Analisi automatica';

  @override
  String get faqMacroCalcStep3Desc => 'Il calcolatore abbina automaticamente i tuoi ingredienti al database alimentare USDA e calcola calorie, proteine, carboidrati, grassi e altro.';

  @override
  String get faqMacroCalcStep4Title => 'Inserisci manualmente';

  @override
  String get faqMacroCalcStep4Desc => 'Tocca \'Inserisci manualmente\' per modificare i valori nutrizionali a mano.';

  @override
  String get faqMacroCalcStep5Title => 'Verifica le corrispondenze';

  @override
  String get faqMacroCalcStep5Desc => 'Scorri verso il basso per vedere ogni ingrediente associato a un alimento USDA. Le ricette collegate (come Impasto per pizza) usano i propri dati nutrizionali.';

  @override
  String get faqMacroCalcStep5Tip => 'Non sai cos\'è una ricetta collegata? Consulta la sezione \'Cosa sono le ricette collegate?\' nelle FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'Cerca nel database USDA';

  @override
  String get faqMacroCalcStep6Desc => 'Tocca un ingrediente per cercare una corrispondenza migliore nel database USDA.';

  @override
  String get faqMacroCalcStep7Title => 'Nutrizione ricette collegate';

  @override
  String get faqMacroCalcStep7Desc => 'Gli ingredienti collegati ad altre ricette mostrano i dati nutrizionali della ricetta collegata. Puoi regolare la scala.';

  @override
  String get faqMacroCalcStep8Title => 'Salva i risultati';

  @override
  String get faqMacroCalcStep8Desc => 'Tocca Salva per memorizzare i dati nutrizionali. I macro appariranno nella tua ricetta con grafici e dettagli per porzione.';

  @override
  String get faqMacroCalcStep9Title => 'Personalizza la visualizzazione';

  @override
  String get faqMacroCalcStep9Desc => 'Vai su Impostazioni > Visualizzazione nutrizione per scegliere quali nutrienti mostrare e come vengono visualizzati i grafici.';

  @override
  String get faqWhatIsMacroCalcTitle => 'Cos\'è il Calcolatore di Macro?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Stima nutrizionale automatica per le ricette';

  @override
  String get faqWhatIsMacroCalcAnswer => 'Il Calcolatore di Macro stima automaticamente il contenuto nutrizionale delle tue ricette abbinando ogni ingrediente al database alimentare USDA. Calcola calorie, proteine, carboidrati, grassi, fibre, zuccheri, sodio e altro, tutto per porzione. Lo trovi nella sezione Nutrizione di qualsiasi ricetta.';

  @override
  String get faqImportFailedTitle => 'Perché la mia importazione è fallita?';

  @override
  String get faqImportFailedSubtitle => 'Cause comuni e soluzioni';

  @override
  String get faqImportFailedAnswer => 'Le importazioni possono fallire per diversi motivi:\n\n• Il sito web potrebbe bloccare l\'accesso automatico. Prova a copiare il testo della ricetta e usa l\'importazione di testo.\n• Il link potrebbe essere scaduto o privato. Assicurati che sia pubblico.\n• Alcuni siti usano formati difficili da leggere. Prova l\'importazione IA.\n• Controlla la connessione internet e riprova.';

  @override
  String get faqDeviceTransferTitle => 'Posso importare da altri dispositivi?';

  @override
  String get faqDeviceTransferSubtitle => 'Trasferisci ricette tra telefoni e tablet';

  @override
  String get faqDeviceTransferAnswer => 'Sì! Usa la funzione Trasferimento dispositivo in Impostazioni > Dati > Trasferimento. Genera un codice sul vecchio dispositivo e inseriscilo sul nuovo. Tutte le ricette, i ricettari e le immagini verranno trasferiti.';

  @override
  String get themeFrost => 'Gelo';

  @override
  String get themeEmber => 'Brace';

  @override
  String get themeSpring => 'Primavera';

  @override
  String get themeAlchemist => 'Alchimista';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeCustom => 'Personalizzato';

  @override
  String get communitySortTopRated => 'Più votati';

  @override
  String get communityHasImages => 'Con immagini';

  @override
  String get communityListView => 'Vista a elenco';

  @override
  String get communityGridView => 'Vista a griglia';

  @override
  String get communityDownloadOptions => 'Opzioni di download';

  @override
  String communityDownloadWithImages(String size) {
    return 'Con immagini ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'incluse',
      one: 'inclusa',
    );
    return '$count foto $_temp0';
  }

  @override
  String get communityDownloadTextOnly => 'Solo testo';

  @override
  String get communityDownloadTextOnlySubtitle => 'Solo ricette, nessuna immagine';

  @override
  String get communityTapToPreview => 'Tocca una ricetta per l\'anteprima';

  @override
  String communityImageCountLabel(int count) {
    return '$count foto';
  }

  @override
  String get communityYourRating => 'La tua valutazione';

  @override
  String get communityRateThis => 'Valuta questo';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Download delle immagini... ($current/$total)';
  }

  @override
  String get communityViewFullRecipe => 'Vedi ricetta completa';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count altri';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passaggi',
      one: '1 passaggio',
    );
    return '$_temp0';
  }

  @override
  String get communityNotes => 'Note';

  @override
  String get communityStatPrep => 'Preparazione';

  @override
  String get communityStatCook => 'Cottura';

  @override
  String get communityStatTotal => 'Totale';

  @override
  String get communityStatServings => 'Porzioni';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get communityEditPublication => 'Modifica pubblicazione';

  @override
  String get communityEditDescription => 'Descrizione';

  @override
  String get communityEditDescriptionHint => 'Aggiungi una descrizione...';

  @override
  String get communityEditTags => 'Tag';

  @override
  String get communityEditSuccess => 'Pubblicazione aggiornata';

  @override
  String get communityEditFailed => 'Aggiornamento fallito';

  @override
  String get communityNoRatingsYet => 'Nessuna valutazione ancora';

  @override
  String get communityStatusPublished => 'Pubblicato';

  @override
  String get communityStatusUnderReview => 'In revisione';

  @override
  String get communityStatusRemoved => 'Rimosso';

  @override
  String get communityUnderReview => 'Questo libro è in fase di revisione dal nostro team di moderazione.';

  @override
  String get communityPublishPreparing => 'Preparazione...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Caricamento immagini ($current/$total)...';
  }

  @override
  String get communityPublishPublishing => 'Pubblicazione...';

  @override
  String get communityPublishBackground => 'Puoi continuare a navigare mentre la pubblicazione è in corso.\nTieni l\'app aperta, cambiare app potrebbe causare errori di caricamento.';

  @override
  String get communityPublishDone => 'Pubblicato!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count immagini non sono state caricate (caricamento fallito o rifiutato)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'immagini non sono state caricate',
      one: 'immagine non è stata caricata',
    );
    return '$count $_temp0';
  }

  @override
  String get communityConfigurePublication => 'Configura pubblicazione';

  @override
  String get communityPublishTitle => 'Titolo';

  @override
  String get communityPublishTitleHint => 'Titolo del libro';

  @override
  String get communityPublishDescription => 'Descrizione';

  @override
  String get communityPublishDescriptionHint => 'Descrivi il tuo libro di ricette...';

  @override
  String get communityPublishTags => 'Tag';

  @override
  String get communityPublishIncludeImages => 'Includi immagini';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Carica le foto delle ricette con il libro';

  @override
  String get communityPublishSummary => 'Riepilogo';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count ricette verranno pubblicate';
  }

  @override
  String get communityPublishImagesWillUpload => 'Le immagini verranno caricate';

  @override
  String get communityPublishTextOnlyNoImages => 'Solo testo, nessuna immagine';

  @override
  String get communityPublishTryAgain => 'Riprova';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Caricamento in corso ($current/$total). Attendi il completamento prima di pubblicare di nuovo.';
  }

  @override
  String get surpriseMeTitle => 'Sorprendimi!';

  @override
  String get surpriseMeSubtitle => 'Cosa dovrei cucinare?';

  @override
  String get hintNutritionCalculator => 'Lo sapevi? Tocca l\'icona nutrizione per calcolare automaticamente i valori nutrizionali di qualsiasi ricetta.';

  @override
  String get hintCookingScreen => 'Prova la modalità cucina! Tocca \'Cucina\' su qualsiasi ricetta per istruzioni passo-passo a mani libere.';

  @override
  String get hintIngredientHeaders => 'Suggerimento: Scrivi una riga che termina con \':\' negli ingredienti per creare un\'intestazione di sezione.';

  @override
  String get hintImportMethods => 'Importa ricette da URL, foto, PDF o persino Instagram e TikTok!';

  @override
  String get hintMealPlanAutoFill => 'Trascina le ricette nel tuo piano pasti, o tocca un giorno per scegliere dalla tua collezione.';

  @override
  String get hintRecipeScaling => 'Tocca il numero di porzioni su qualsiasi ricetta per regolare gli ingredienti.';

  @override
  String get hintShoppingListGen => 'Aggiungi gli ingredienti della ricetta alla tua lista della spesa con un solo tocco.';

  @override
  String get hintRecipeNotes => 'Aggiungi note personali a qualsiasi ricetta: consigli, modifiche o ricordi.';

  @override
  String get hintCookbookOrganization => 'Crea più libri di cucina per organizzare le tue ricette per tema o occasione.';

  @override
  String get hintTagSystem => 'Tagga le ricette per un filtraggio facile: crea tag personalizzati come \'Veloce\', \'Preferito\', ecc.';

  @override
  String get allergyMyAllergies => 'Le mie Allergie';

  @override
  String get allergyDisabledTab => 'Disattivate';

  @override
  String get allergyNoDisabledTitle => 'Nessun avviso disattivato';

  @override
  String get allergyNoDisabledSubtitle => 'Quando disattivi gli avvisi di allergia sulle ricette, appariranno qui per poterli ripristinare.';

  @override
  String get allergyDisabledInfo => 'Queste ricette hanno gli avvisi di allergia disattivati. Tocca per ripristinare.';

  @override
  String trashRestoredMessage(String title) {
    return '\"$title\" ripristinata';
  }

  @override
  String get nutrientCalories => 'Calorie';

  @override
  String get nutrientTotalFat => 'Grassi Totali';

  @override
  String get nutrientSaturatedFat => 'Grassi Saturi';

  @override
  String get nutrientTransFat => 'Grassi Trans';

  @override
  String get nutrientMonounsaturatedFat => 'Grassi Monoinsaturi';

  @override
  String get nutrientPolyunsaturatedFat => 'Grassi Polinsaturi';

  @override
  String get nutrientCarbohydrates => 'Carboidrati';

  @override
  String get nutrientFiber => 'Fibra Alimentare';

  @override
  String get nutrientSugars => 'Zuccheri';

  @override
  String get nutrientProtein => 'Proteine';

  @override
  String get nutrientCholesterol => 'Colesterolo';

  @override
  String get nutrientSodium => 'Sodio';

  @override
  String get nutrientPotassium => 'Potassio';

  @override
  String get nutrientCalcium => 'Calcio';

  @override
  String get nutrientIron => 'Ferro';

  @override
  String get nutrientMagnesium => 'Magnesio';

  @override
  String get nutrientPhosphorus => 'Fosforo';

  @override
  String get nutrientZinc => 'Zinco';

  @override
  String get nutrientCopper => 'Rame';

  @override
  String get nutrientManganese => 'Manganese';

  @override
  String get nutrientSelenium => 'Selenio';

  @override
  String get nutrientVitaminA => 'Vitamina A';

  @override
  String get nutrientVitaminC => 'Vitamina C';

  @override
  String get nutrientVitaminD => 'Vitamina D';

  @override
  String get nutrientVitaminE => 'Vitamina E';

  @override
  String get nutrientVitaminK => 'Vitamina K';

  @override
  String get nutrientThiaminB1 => 'Tiamina (B1)';

  @override
  String get nutrientRiboflavinB2 => 'Riboflavina (B2)';

  @override
  String get nutrientNiacinB3 => 'Niacina (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'Acido Pantotenico (B5)';

  @override
  String get nutrientVitaminB6 => 'Vitamina B6';

  @override
  String get nutrientVitaminB12 => 'Vitamina B12';

  @override
  String get nutrientFolate => 'Folato';

  @override
  String get nutrientCholine => 'Colina';

  @override
  String get nutrientCategoryMacronutrients => 'Macronutrienti';

  @override
  String get nutrientCategoryMinerals => 'Minerali';

  @override
  String get nutrientCategoryVitamins => 'Vitamine';

  @override
  String get nutrientCarbs => 'Carboidrati';

  @override
  String get nutrientFat => 'Grassi';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal per porzione';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal totali';
  }

  @override
  String get shareShoppingList => 'Condividi lista della spesa';

  @override
  String get shareOneTimeLink => 'Link monouso';

  @override
  String get shareOneTimeLinkSubtitle => 'Gratuito • Scadenza 24 ore • Solo visualizzazione/download';

  @override
  String get shareGenerateLink => 'Genera link';

  @override
  String get shareFamilyShare => 'Condivisione familiare';

  @override
  String get shareFamilySyncSubtitle => 'Sincronizzazione in tempo reale, Permessi per membro';

  @override
  String get shareFamilyCreateJoin => 'Crea o unisciti a una famiglia per condividere';

  @override
  String get shareFamilyUpgradeMessage => 'Passa a Cloud Sync per condividere ricettari e liste con la tua famiglia in tempo reale.';

  @override
  String get shareFamilySignIn => 'Accedi per usare la condivisione familiare';

  @override
  String get shareFamilySetupInSettings => 'Crea o unisciti a una famiglia in Impostazioni → Condivisione familiare';

  @override
  String get shareSharedWith => 'Condiviso con';

  @override
  String get shareRevoked => 'Condivisione revocata';

  @override
  String get shareSignInRequired => 'Accedi per creare link di condivisione';

  @override
  String get shareCreateFailed => 'Impossibile creare il link';

  @override
  String get shareNoFamilyMembers => 'Nessun altro membro della famiglia con cui condividere';

  @override
  String get shareAddFamilyMembers => 'Aggiungi membri della famiglia';

  @override
  String get shareWith => 'Condividi con';

  @override
  String shareSharedWithMember(String name) {
    return 'Condiviso con $name';
  }

  @override
  String get shareShareFailed => 'Condivisione fallita';

  @override
  String get shareLinkCopied => 'Link copiato!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Scade tra $hours ore';
  }

  @override
  String get shareRevoke => 'Revoca';

  @override
  String get shareUpgrade => 'Aggiorna';

  @override
  String get sharePermReadOnly => 'Solo lettura';

  @override
  String get sharePermAddOnly => 'Solo aggiunta';

  @override
  String get sharePermFullEdit => 'Modifica completa';

  @override
  String get sharePermFullAccess => 'Accesso completo';

  @override
  String get sharePermViewRecipes => 'Può visualizzare le ricette';

  @override
  String get sharePermAddRecipes => 'Può aggiungere nuove ricette';

  @override
  String get sharePermEditRecipes => 'Può modificare qualsiasi ricetta';

  @override
  String get sharePermViewItems => 'Può visualizzare gli elementi';

  @override
  String get sharePermAddItems => 'Può aggiungere elementi, modificare i propri';

  @override
  String get sharePermEditItems => 'Può modificare ed eliminare elementi';

  @override
  String get shareUnknownMember => 'Sconosciuto';

  @override
  String get subscriptionTitle => 'Abbonamento';

  @override
  String get subscriptionUpgradeToPro => 'Passa a Pro';

  @override
  String get subscriptionUnlockFeatures => 'Sblocca sincronizzazione cloud, importazione intelligente e altro.';

  @override
  String get subscriptionViewPlans => 'Vedi piani';

  @override
  String get subscriptionRestored => 'Acquisti ripristinati con successo!';

  @override
  String get subscriptionNoPurchases => 'Nessun acquisto precedente trovato.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Ripristino fallito: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Ripristina acquisti';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Annullato: accesso fino al $date';
  }

  @override
  String get subscriptionRenews => 'Si rinnova';

  @override
  String get subscriptionPlan => 'Piano';

  @override
  String get subscriptionLifetime => 'A vita: non scade mai';

  @override
  String get subscriptionManage => 'Gestisci abbonamento';

  @override
  String get subscriptionUnknownDate => 'Sconosciuto';

  @override
  String get subscriptionUpgradeToUnlock => 'Passa a Pro per sbloccare';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Tema personalizzato';

  @override
  String get customThemeColors => 'Colori';

  @override
  String get customThemeBackground => 'Sfondo';

  @override
  String get customThemeBackgroundDesc => 'Sfondo dell\'app, scaffold';

  @override
  String get customThemePrimary => 'Primario';

  @override
  String get customThemePrimaryDesc => 'Pulsanti, evidenziazioni, barra dell\'app';

  @override
  String get customThemeAccent => 'Accento';

  @override
  String get customThemeAccentDesc => 'FAB, interruttori, evidenziazioni secondarie';

  @override
  String get customThemeStartFromPreset => 'Parti da un preset';

  @override
  String get customThemeLightMode => 'Chiaro';

  @override
  String get customThemeDarkMode => 'Scuro';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'I colori vengono generati automaticamente dal tema $mode';
  }

  @override
  String get customThemeUnlockButton => 'Personalizza colori';

  @override
  String customThemeLinkButton(String mode) {
    return 'Collega a $mode';
  }

  @override
  String get customThemeLivePreview => 'Anteprima dal vivo';

  @override
  String get settingsUserFallback => 'Utente';

  @override
  String get settingsManageSection => 'Gestisci';

  @override
  String get settingsExportNone => 'Nessuna selezione';

  @override
  String get settingsExportPartial => 'Backup parziale';

  @override
  String get settingsSystemLanguage => 'Sistema';

  @override
  String get tierFamily => 'FAMIGLIA';

  @override
  String get tierCreator => 'CREATOR';

  @override
  String get tierFreeName => 'Gratuito';

  @override
  String get tierPremiumName => 'Premium';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Famiglia';

  @override
  String get tierCreatorName => 'Creator';

  @override
  String get nutritionEstimated => 'Valori stimati';

  @override
  String get nutritionTipMatch => 'Tocca un ingrediente per cambiare la corrispondenza USDA';

  @override
  String get nutritionTipManual => 'Inserisci i valori nutrizionali esatti se li conosci';

  @override
  String get nutritionTipSpecific => 'Scegli tipi specifici (es. \"farina 00\" anziché solo \"farina\")';

  @override
  String get nutritionTipSaved => 'Le tue correzioni vengono salvate per le ricette future';

  @override
  String get nutritionGotIt => 'Ho capito';

  @override
  String get nutritionScaleMultiplier => 'Moltiplicatore di scala';

  @override
  String get nutritionScaleHelper => '1,0 = ricetta intera';

  @override
  String nutritionOpenRecipe(String title) {
    return 'Apri $title';
  }

  @override
  String get nutrientCal => 'Cal';

  @override
  String get nutrientSugar => 'Zucchero';

  @override
  String get appearanceCustomThemeRequiresPremium => 'Il tema personalizzato richiede Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'Tutti';

  @override
  String substitutionsCount(int count, String category) {
    return '$count sostituti • $category';
  }

  @override
  String get colorPickerTitle => 'Scegli un colore';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Seleziona';

  @override
  String get scanSelectPages => 'Seleziona più pagine';

  @override
  String get scanNoTextPdf => 'Nessun testo trovato nel PDF. Prova una scansione più nitida o l\'opzione Incolla testo.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'caratteri',
      one: 'carattere',
    );
    return 'Pochissimo testo rilevato nel PDF ($count $_temp0). La scansione potrebbe essere troppo sfocata. Prova con un PDF di qualità migliore oppure usa l\'opzione Incolla testo.';
  }

  @override
  String get scanNoRecipePdf => 'Nessuna ricetta trovata nel PDF. Verifica che le pagine mostrino gli ingredienti o i passaggi, oppure incolla il testo.';

  @override
  String get scanNoTextImage => 'Nessun testo trovato nell\'immagine. Prova a scattare la foto con migliore illuminazione, oppure usa l\'opzione Incolla testo.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'caratteri',
      one: 'carattere',
    );
    return 'Pochissimo testo rilevato ($count $_temp0). Prova con una foto più nitida e migliore illuminazione, oppure usa l\'opzione Incolla testo.';
  }

  @override
  String get scanNoRecipeImage => 'Nessuna ricetta trovata nell\'immagine. Verifica che la foto mostri gli ingredienti o i passaggi, oppure incolla il testo.';

  @override
  String scanProgress(int current, int total) {
    return 'Scansione pagina $current di $total...';
  }

  @override
  String get communityTagHint => 'Aggiungi tag personalizzato...';

  @override
  String get tagPickerOrganize => 'I tag ti aiutano a organizzare le tue ricette';

  @override
  String get tagPickerLoadDefaults => 'Carica tag predefiniti';

  @override
  String get tagPickerExampleHint => 'es. Serata romantica';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Negozio';

  @override
  String get communityUnpublishDialogTitle => 'Ritirare questo libro di ricette?';

  @override
  String get communityUnpublishDialogMessage => 'Verrà rimosso dalla comunità. Le tue ricette non saranno modificate.';

  @override
  String get communityPublishAnotherCookbook => '+ Pubblica un altro libro di ricette';

  @override
  String get communityShareMoreWithCommunity => 'Condividi di più con la comunità';

  @override
  String get communityUploading => 'Caricamento...';

  @override
  String get communityStatRecipes => 'ricette';

  @override
  String get communityStatDownloads => 'download';

  @override
  String get communityStatRating => 'valutazione';

  @override
  String get communityRemovedByModerator => 'Questo libro è stato rimosso da un moderatore.';

  @override
  String get communityBrowseRecipes => 'Ricette';

  @override
  String get communityBrowseCookbooks => 'Libri di ricette';

  @override
  String get communityNoRecipesYet => 'Ancora nessuna ricetta della comunità';

  @override
  String get communityTryDifferentSearch => 'Prova un altro termine di ricerca o cancella i filtri';

  @override
  String get communityBeFirstToShare => 'Sii il primo a condividere un libro di ricette con la comunità!';

  @override
  String get communityPublishToShare => 'Pubblica un libro di ricette per condividere le tue ricette con tutti!';

  @override
  String communityFromCookbook(String name) {
    return 'da $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count ingredienti';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return 'Salva \"$title\" in...';
  }

  @override
  String get communityNewCookbook => 'Nuovo libro di ricette';

  @override
  String get communityExistingCookbook => 'Libro esistente';

  @override
  String get communityAddToExistingCookbook => 'Aggiungi a uno dei tuoi libri';

  @override
  String get communityChooseCookbook => 'Scegli libro';

  @override
  String get communityNoCookbooksYetSaveNew => 'Ancora nessun libro. Le ricette verranno salvate in uno nuovo.';

  @override
  String get communityCreateCookbookFirstToSave => 'Crea prima un libro di ricette per salvare le ricette';

  @override
  String get communitySaveTo => 'Salva in:';

  @override
  String communitySaveRecipeCount(int count) {
    return 'Salva $count ricette';
  }

  @override
  String get communityFailedToSaveRating => 'Impossibile salvare la valutazione. Riprova.';

  @override
  String get communityDownloadingCookbook => 'Download del libro in corso...';

  @override
  String get communitySavingRecipes => 'Salvataggio delle ricette...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette salvate',
      one: 'ricetta salvata',
    );
    return '$count $_temp0 da \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'Non puoi segnalare la tua pubblicazione';

  @override
  String get communityEditCookbook => 'Modifica libro';

  @override
  String get communityEditTitle => 'Titolo';

  @override
  String get communityEditDescriptionLabel => 'Descrizione';

  @override
  String get communityEditTagsLabel => 'Tag';

  @override
  String get communityCookbookUpdated => 'Libro aggiornato';

  @override
  String get communityFailedToUpdate => 'Aggiornamento fallito';

  @override
  String get communitySaveChanges => 'Salva modifiche';

  @override
  String get communityEditTooltip => 'Modifica';

  @override
  String get communitySelectAllRecipes => 'Seleziona tutto';

  @override
  String get communityDeselectAllRecipes => 'Deseleziona tutto';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected di $total selezionate';
  }

  @override
  String communityDownloadRecipes(int count) {
    return 'Scarica $count ricette';
  }

  @override
  String get communityNotCurrentlyRated => 'Non ancora valutato';

  @override
  String get communityCannotRateOwnCookbook => 'Non puoi valutare il tuo libro';

  @override
  String get communitySelectIndividualRecipes => 'Seleziona ricette singole';

  @override
  String communityWithImages(String size) {
    return '$size con immagini';
  }

  @override
  String get communitySaveRecipe => 'Salva ricetta';

  @override
  String get communityNoCookbooksYetCreate => 'Ancora nessun libro';

  @override
  String get communityCreateCookbookFirst => 'Crea prima un libro';

  @override
  String get communitySavingRecipe => 'Salvataggio della ricetta...';

  @override
  String communityRecipeSaved(String title) {
    return '\"$title\" salvata!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Salvataggio fallito: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Salva nei miei libri';

  @override
  String get communityViewCookbook => 'Vedi libro';

  @override
  String get communityPublishInProgress => 'Pubblicazione in corso, annulla prima il caricamento';

  @override
  String get communityUnknownError => 'Errore sconosciuto';

  @override
  String get communityUploadCancelled => 'Caricamento annullato';

  @override
  String get communityCancelUpload => 'Annulla caricamento';

  @override
  String get communityCancelling => 'Annullamento...';

  @override
  String get communityPublishingFailed => 'Pubblicazione fallita';

  @override
  String communityTagsSummary(int count) {
    return '$count tag';
  }

  @override
  String get creatorNotFound => 'Creatore non trovato';

  @override
  String creatorMemberSince(String date) {
    return 'Membro dal $date';
  }

  @override
  String get creatorStatRecipes => 'Ricette';

  @override
  String get creatorStatCookbooks => 'Libri';

  @override
  String get creatorStatDownloads => 'Download';

  @override
  String get creatorStatAvgRating => 'Valutazione media';

  @override
  String get creatorPublishedCookbooks => 'Libri pubblicati';

  @override
  String get creatorNoCookbooksYet => 'Ancora nessun libro pubblicato';

  @override
  String creatorRecipesCount(int count) {
    return '$count ricette';
  }

  @override
  String get follow => 'Segui';

  @override
  String get following => 'Segui già';

  @override
  String get unfollow => 'Smetti di seguire';

  @override
  String get followers => 'Follower';

  @override
  String get followingLabel => 'Seguiti';

  @override
  String get cannotFollowSelf => 'Non puoi seguire te stesso';

  @override
  String get paywallUpgradeTitle => 'Migliora Recipe Spellbook';

  @override
  String get paywallSubtitle => 'Le tue ricette su ogni dispositivo.\nPer sempre.';

  @override
  String get paywallPremiumTitle => 'Premium';

  @override
  String get paywallFamilyTitle => 'Famiglia';

  @override
  String get paywallPremiumFeature1 => 'Sincronizzazione cloud su tutti i dispositivi';

  @override
  String get paywallPremiumFeature2 => 'Foto passo per passo';

  @override
  String get paywallPremiumFeature3 => 'Backup automatici';

  @override
  String get paywallFamilyFeature1 => 'Tutto quello di Premium';

  @override
  String get paywallFamilyFeature2 => 'Fino a 30 membri della famiglia sincronizzati';

  @override
  String get paywallFamilyFeature3 => 'Libri di ricette e liste della spesa condivisi';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return 'Ottieni $planName: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Ripristina acquisti';

  @override
  String get paywallCompleteYourPurchase => 'Completa il tuo acquisto';

  @override
  String get paywallCompleteMessage => 'Dopo aver completato l\'acquisto, tocca \"Aggiorna\" qui sotto per attivarlo.';

  @override
  String get paywallRefresh => 'Aggiorna';

  @override
  String get paywallYoureAllSet => 'Tutto pronto!';

  @override
  String get paywallPurchaseNotDetected => 'Acquisto non ancora rilevato. Prova ad aggiornare di nuovo.';

  @override
  String get paywallWebComingSoon => 'Acquisti web in arrivo';

  @override
  String get paywallWebMessage => 'Nel frattempo, esegui l\'upgrade su Android o iOS e si sincronizzerà ovunque.';

  @override
  String get paywallFreeLabel => 'Gratis';

  @override
  String get paywallPremiumLabel => 'Premium';

  @override
  String get paywallFamilyLabel => 'Famiglia';

  @override
  String get paywallUnlimitedRecipes => 'Ricette illimitate';

  @override
  String get paywallCloudSync => 'Sincronizzazione cloud';

  @override
  String get paywallFamilySharing => 'Condivisione familiare';

  @override
  String get adminModerationPanel => 'Pannello di moderazione';

  @override
  String get adminPendingReview => 'In attesa di revisione';

  @override
  String get adminPendingFlags => 'Segnalazioni in sospeso';

  @override
  String get adminPendingReports => 'Rapporti in sospeso';

  @override
  String get adminUserReports => 'Rapporti utenti';

  @override
  String get adminAllClear => 'Tutto a posto!';

  @override
  String get adminNoPendingItems => 'Nessun elemento in attesa di revisione.';

  @override
  String get adminFailedToApprove => 'Approvazione fallita';

  @override
  String get adminFailedToRemove => 'Rimozione fallita';

  @override
  String get adminFlagApproved => 'Segnalazione approvata (pubblicazione rimossa)';

  @override
  String get adminFailedToApproveFlag => 'Impossibile approvare la segnalazione';

  @override
  String get adminFlagRejected => 'Segnalazione respinta (pubblicazione mantenuta)';

  @override
  String get adminFailedToRejectFlag => 'Impossibile respingere la segnalazione';

  @override
  String get adminContentRemovedResolved => 'Contenuto rimosso e rapporto risolto';

  @override
  String get adminReportDismissed => 'Rapporto archiviato';

  @override
  String get adminFailedToResolveReport => 'Impossibile risolvere il rapporto';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Di $name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Approva';

  @override
  String get adminRemove => 'Rimuovi';

  @override
  String adminReportedBy(String name) {
    return 'Segnalato da: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Motivo: $reason';
  }

  @override
  String get adminRemoveContent => 'Rimuovi contenuto';

  @override
  String get adminDismissReport => 'Archivia rapporto';

  @override
  String get adminDismissFlag => 'Archivia segnalazione';

  @override
  String get accountProfileUpdated => 'Profilo aggiornato';

  @override
  String get accountProfileUpdateFailed => 'Aggiornamento del profilo fallito';

  @override
  String get accountProfilePictureUpdated => 'Immagine del profilo aggiornata';

  @override
  String get accountProfilePictureUpdateFailed => 'Aggiornamento dell\'immagine del profilo fallito';

  @override
  String get accountFailedToUploadImage => 'Caricamento dell\'immagine fallito';

  @override
  String get accountDisplayNameHint => 'Nome visualizzato';

  @override
  String get menuDrawerYourStuff => 'Le tue cose';

  @override
  String get menuDrawerOrganize => 'Organizza le tue collezioni di ricette';

  @override
  String get menuDrawerImportSubtitle => 'Da qualsiasi URL, foto o file';

  @override
  String get menuDrawerTransferSubtitle => 'Trasferisci ricette tra dispositivi';

  @override
  String get menuDrawerApp => 'App';

  @override
  String get menuDrawerSettingsSubtitle => 'Tema, lingua e preferenze';

  @override
  String get moreAddRecipes => 'Aggiungi ricette';

  @override
  String get moreSharing => 'Condivisione e famiglia';

  @override
  String get moreScanProduct => 'Scansiona il codice a barre di un prodotto';

  @override
  String get moreScanProductSubtitle => 'Cerca un prodotto confezionato';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'Impossibile aprire $url';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'Impossibile aprire il link: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'Impossibile aprire il client email';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'Impossibile aprire l\'email: $error';
  }

  @override
  String get menuDrawerGuest => 'Ospite';

  @override
  String get menuDrawerCommunity => 'COMUNITÀ';

  @override
  String get menuDrawerPublishToBuildStats => 'Pubblica un libro per iniziare a costruire le tue statistiche qui';

  @override
  String get menuDrawerRecipesUploaded => 'ricette\ncaricate';

  @override
  String get menuDrawerDownloads => 'download';

  @override
  String get menuDrawerRating => 'valutazione';

  @override
  String get recipeListCopyToCookbook => 'Copia in un libro';

  @override
  String get recipeListMoveToCookbook => 'Sposta in un libro';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Copia di $count $_temp0...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Spostamento di $count $_temp0...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Crea prima un altro libro';

  @override
  String get recipeListSortNewest => 'Più recenti';

  @override
  String get recipeListSortOldest => 'Più vecchie';

  @override
  String get recipeListSortRating => 'Valutazione';

  @override
  String get recipeListSortQuickest => 'Più veloci';

  @override
  String get recipeListSizeSmall => 'Piccolo';

  @override
  String get recipeListSizeMedium => 'Medio';

  @override
  String get recipeListSizeLarge => 'Grande';

  @override
  String get recipeListPinned => 'Fissata';

  @override
  String get recipeListDeselectAll => 'Deseleziona tutto';

  @override
  String get recipeListSelectAll => 'Seleziona tutto';

  @override
  String get plannerPreviousWeek => 'Settimana precedente';

  @override
  String get plannerNextWeek => 'Settimana successiva';

  @override
  String get plannerMoreOptions => 'Altre opzioni';

  @override
  String get homeScreenSwitchCookbook => 'Cambia libro';

  @override
  String get homeScreenNewCookbook => 'Nuovo libro';

  @override
  String get shareViewerSharedRecipe => 'Ricetta condivisa';

  @override
  String get shareViewerGoHome => 'Vai alla home';

  @override
  String shareViewerSharedBy(String name) {
    return 'Condiviso da $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Scade il: $date';
  }

  @override
  String get importIssues => 'Problemi di importazione';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Eliminare definitivamente $count $_temp0? Non è possibile annullare.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return 'Eliminazione di $count ricette...';
  }

  @override
  String get trashDeletingAllRecipes => 'Eliminazione delle ricette...';

  @override
  String cookbooksError(String error) {
    return 'Errore: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Condiviso da Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Pubblicazione fallita';

  @override
  String get displayName => 'Nome visualizzato';

  @override
  String get editDisplayName => 'Modifica nome';

  @override
  String get displayNameHelper => 'Usato nel tuo profilo e nella comunità.';

  @override
  String get saveName => 'Salva nome';

  @override
  String get nameContainsUnsupported => 'Il nome contiene caratteri non supportati';

  @override
  String get nameTooShort => 'Il nome deve avere almeno 2 caratteri';

  @override
  String get communitySection => 'Comunità';

  @override
  String get subscriptionSection => 'Abbonamento';

  @override
  String get integrationsSection => 'INTEGRAZIONI';

  @override
  String get dangerZoneSection => 'ZONA PERICOLOSA';

  @override
  String get unlockPremium => 'Sblocca Premium';

  @override
  String get oneTimePurchaseDesc => 'Acquisto unico, tuo per sempre, nessun abbonamento';

  @override
  String get viewPlansPrice => 'Vedi piani: \$6.99';

  @override
  String get premiumActive => 'Premium: attivo';

  @override
  String get familyActive => 'Famiglia: attivo';

  @override
  String get cloudSyncEnabled => 'Sincronizzazione cloud attiva';

  @override
  String get sharedWithMembers => 'Condiviso con fino a 30 membri';

  @override
  String get yourForever => 'tuo per sempre';

  @override
  String get publishCookbookToStart => 'Pubblica un libro per iniziare a costruire le tue statistiche qui';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String get chooseFromLibrary => 'Scegli dalla libreria';

  @override
  String get deleteAccountTitle => 'Eliminare definitivamente il tuo account?';

  @override
  String get deleteAccountWarning => 'Questo eliminerà:\n· Tutte le ricette salvate\n· Tutti i libri di ricette\n· Le tue pubblicazioni nella comunità\n· Tutti i dati dell\'account\n\nNon è possibile annullare.';

  @override
  String get typeDeleteToConfirmAccount => 'Digita ELIMINA per confermare:';

  @override
  String get deleteForever => 'Elimina per sempre';

  @override
  String nameCooldownMessage(String date) {
    return 'Potrai cambiare il nome di nuovo il $date';
  }

  @override
  String get reportAccount => 'Segnala questo account';

  @override
  String get reportAccountTitle => 'Perché segnali questo account?';

  @override
  String get reportSpam => 'Spam o account falso';

  @override
  String get reportInappropriate => 'Contenuto inappropriato';

  @override
  String get reportStolen => 'Ricette rubate / copyright';

  @override
  String get reportHarassment => 'Molestie';

  @override
  String get reportOther => 'Altro';

  @override
  String get submitReport => 'Invia segnalazione';

  @override
  String get reportSubmitted => 'Grazie per la segnalazione. La esamineremo a breve.';

  @override
  String get alreadyReportedRecently => 'Hai già segnalato questo account di recente';

  @override
  String get cannotReportSelf => 'Non puoi segnalare te stesso';

  @override
  String get pendingAccountReports => 'Segnalazioni account';

  @override
  String get accountReportsResolved => 'Segnalazione account risolta';

  @override
  String get accountReportDismissed => 'Segnalazione account archiviata';

  @override
  String get communityTrending => 'DI TENDENZA';

  @override
  String get communitySearchTags => 'Cerca tag...';

  @override
  String communityNoTagsFound(String query) {
    return 'Nessun tag trovato per \"$query\"';
  }

  @override
  String get communityConfirm => 'Conferma';

  @override
  String get cravingCardTitle => 'Cosa ti va?';

  @override
  String get cravingCardSubtitle => 'Trova ricette che si adattano al tuo umore';

  @override
  String get cravingStep1Title => 'Cosa ti va?';

  @override
  String get cravingStep2Title => 'Qualcosa di più specifico?';

  @override
  String get cravingStep3Title => 'Dove cerchiamo?';

  @override
  String get cravingResultsTitle => 'Ecco cosa abbiamo trovato';

  @override
  String get cravingPickOneOrMore => 'Scegline una o più';

  @override
  String get cravingMoodHint => 'Troveremo qualcosa che adorerai';

  @override
  String cravingCountSelected(int count) {
    return '$count selezionate';
  }

  @override
  String get cravingCategoryHint => 'Facoltativo, salta se sei aperto a tutto';

  @override
  String get cravingCategoryNarrowHint => 'Restringi o salta avanti';

  @override
  String get cravingMoodSweet => 'Dolce';

  @override
  String get cravingMoodSavory => 'Salato';

  @override
  String get cravingMoodLight => 'Leggero';

  @override
  String get cravingMoodFilling => 'Sostanzioso';

  @override
  String get cravingMoodQuick => 'Veloce';

  @override
  String get cravingMoodSpecial => 'Qualcosa di speciale';

  @override
  String get cravingCatDessert => 'Dessert';

  @override
  String get cravingCatPastry => 'Pasticceria';

  @override
  String get cravingCatBakedGoods => 'Prodotti da forno';

  @override
  String get cravingCatBreakfast => 'Colazione';

  @override
  String get cravingCatDinner => 'Cena';

  @override
  String get cravingCatLunch => 'Pranzo';

  @override
  String get cravingCatAppetizer => 'Antipasto';

  @override
  String get cravingCatSoup => 'Zuppa';

  @override
  String get cravingCatSauce => 'Salsa';

  @override
  String get cravingCatSalad => 'Insalata';

  @override
  String get cravingCatSnack => 'Spuntino';

  @override
  String get cravingCatMainDish => 'Piatto principale';

  @override
  String get cravingCatPasta => 'Pasta';

  @override
  String get cravingCatRice => 'Piatti di riso';

  @override
  String get cravingCatCasserole => 'Sformato';

  @override
  String get cravingCatUnder20 => 'Sotto 20 min';

  @override
  String get cravingCatUnder30 => 'Sotto 30 min';

  @override
  String get cravingCat5Ings => '5 ingredienti o meno';

  @override
  String get cravingCatImpressive => 'Da impressionare';

  @override
  String get cravingCatCrowdPleaser => 'Piace a tutti';

  @override
  String get cravingCatFavorites => 'Preferiti';

  @override
  String get cravingSourceMyRecipesTitle => 'Le mie ricette salvate';

  @override
  String get cravingSourceMyRecipesSubtitle => 'Dalla tua libreria personale';

  @override
  String get cravingSourceCommunityTitle => 'Scopri qualcosa di nuovo';

  @override
  String get cravingSourceCommunitySubtitle => 'Dalla comunità';

  @override
  String get cravingSourceBothTitle => 'Entrambi: sorprendimi';

  @override
  String get cravingSourceBothSubtitle => 'Mix delle tue e della comunità';

  @override
  String get cravingReshuffle => 'Rimescola';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette trovate che rispecchiano',
      one: 'ricetta trovata che rispecchia',
    );
    return '$count $_temp0 il tuo umore';
  }

  @override
  String get cravingNothingFound => 'Niente trovato per questi filtri';

  @override
  String get cravingTryBroader => 'Prova opzioni più ampie o rimescola';

  @override
  String get cravingAdjustFilters => 'Modifica filtri';

  @override
  String get cravingCookThis => 'Cucina questa ricetta';

  @override
  String get cravingViewRecipe => 'Vedi ricetta';

  @override
  String get cravingNext => 'Avanti';

  @override
  String get cravingBack => 'Indietro';

  @override
  String get cravingSkipStep => 'Salta questo passaggio →';

  @override
  String get cravingFindRecipes => 'Trova ricette';

  @override
  String get mergeCookbooksMenu => 'Unisci libri di ricette';

  @override
  String get mergeCookbooksTitle => 'Unisci libri di ricette';

  @override
  String get mergeCookbooksNameLabel => 'Nome del nuovo libro';

  @override
  String get mergeCookbooksDefaultName => 'Libro unito';

  @override
  String get mergeCookbooksNeedTwo => 'Servono almeno 2 libri per unire';

  @override
  String get mergeCookbooksNoRecipes => 'Nessuna ricetta da unire';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Unione di $count $_temp0...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return '\"$name\" creato con $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Unione fallita: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'libri',
      one: 'libro',
    );
    return 'Unisci $count $_temp0';
  }

  @override
  String get mergeCookbooksCancel => 'Annulla';

  @override
  String get combinedIngredients => 'Ingredienti combinati';

  @override
  String get communitySubRecipe => 'Sotto-ricetta';

  @override
  String get copyToCookbook => 'Copia in un libro';

  @override
  String get moveToCookbook => 'Sposta in un libro';

  @override
  String get hintCookbookSwitcher => 'Tocca il nome del libro in alto per passare da un libro all\'altro!';

  @override
  String get paywallPlanPremium => 'Premium';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'acquisto unico, tuo per sempre';

  @override
  String get paywallFeatureCloudSync => 'Sincronizzazione cloud su tutti i dispositivi';

  @override
  String get paywallFeatureStepPhotos => 'Foto passo per passo';

  @override
  String get paywallFeatureAutoBackups => 'Backup automatici';

  @override
  String get paywallPlanFamily => 'Famiglia';

  @override
  String get paywallSublineFamily => 'acquisto unico, condividi con 30 persone';

  @override
  String get paywallFeatureEverythingPremium => 'Tutto quello di Premium';

  @override
  String get paywallFeatureFamilySync => 'Fino a 30 membri della famiglia sincronizzati';

  @override
  String get paywallFeatureSharedCookbooks => 'Libri di ricette e liste della spesa condivisi';

  @override
  String get paywallPriceAnchor => 'La maggior parte delle app di ricette costa \$5-10/mese. Questa no.';

  @override
  String get paywallTrustLine => 'Paga una volta, tuo per sempre.';

  @override
  String get paywallPrivacyPolicy => 'Informativa sulla privacy';

  @override
  String get paywallTerms => 'Termini';

  @override
  String get paywallPurchaseSuccess => 'Acquisto riuscito!';

  @override
  String get paywallCheckoutOpened => 'Completa l\'acquisto nella finestra del browser appena aperta.';

  @override
  String get paywallWebComingSoonDesc => 'Gli acquisti in-app per il web arriveranno presto. Usa l\'app mobile per abbonarti.';

  @override
  String get paywallCompareFree => 'Gratis';

  @override
  String get paywallCompareUnlimitedRecipes => 'Ricette illimitate';

  @override
  String get paywallCompareCloudSync => 'Sincronizzazione cloud';

  @override
  String get paywallCompareFamilySharing => 'Condivisione familiare';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count attualmente collegate';
  }

  @override
  String get linkSearchRecipes => 'Cerca ricette...';

  @override
  String linkAvailable(int count) {
    return '$count disponibili';
  }

  @override
  String linkNoMatch(String query) {
    return 'Nessun risultato per \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'Nessuna ricetta disponibile';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count trovate in altri libri';
  }

  @override
  String get linkCopyToCookbookNote => 'Le ricette di altri libri verranno copiate in questo libro quando collegate.';

  @override
  String get linkWillBeCopied => 'Verrà copiata in questo libro';

  @override
  String get bulkCopyLabel => 'Copia';

  @override
  String get bulkDeleteLabel => 'Elimina';

  @override
  String get bulkMoveLabel => 'Sposta';

  @override
  String get bulkPinned => 'Fissata';

  @override
  String get recipeListCreateCookbookFirst => 'Crea prima un altro libro';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette copiate',
      one: 'ricetta copiata',
    );
    return '$count $_temp0';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette spostate',
      one: 'ricetta spostata',
    );
    return '$count $_temp0';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$selectedCount di $totalCount selezionate';
  }

  @override
  String get sortAToZ => 'A a Z';

  @override
  String get sortZToA => 'Z a A';

  @override
  String get sortNewest => 'Più recenti';

  @override
  String get sortOldest => 'Più vecchie';

  @override
  String get sortRating => 'Valutazione';

  @override
  String get sortQuickest => 'Più veloci';

  @override
  String get sortFavorites => 'Preferiti';

  @override
  String get viewSizeSmall => 'Piccolo';

  @override
  String get viewSizeMedium => 'Medio';

  @override
  String get viewSizeLarge => 'Grande';

  @override
  String trashSelectedCount(int count) {
    return '$count selezionate';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette ripristinate',
      one: 'ricetta ripristinata',
    );
    return '$count $_temp0';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Eliminare definitivamente $count $_temp0? Non è possibile annullare.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return 'Eliminazione di $count $_temp0...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette eliminate',
      one: 'ricetta eliminata',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerExpired => 'Questo link di condivisione è scaduto';

  @override
  String get shareViewerExpiredLabel => 'Scaduto';

  @override
  String get shareViewerFailed => 'Impossibile caricare le ricette condivise';

  @override
  String get shareViewerNoConnection => 'Nessuna connessione internet';

  @override
  String shareViewerHoursRemaining(int hours) {
    return '${hours}h rimanenti';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return '${minutes}m rimanenti';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ricette',
      one: 'ricetta',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Ricetta senza titolo';

  @override
  String get subRecipeSheetCopyTitle => 'Copiare con le sotto-ricette?';

  @override
  String get subRecipeSheetMoveTitle => 'Spostare con le sotto-ricette?';

  @override
  String get subRecipeSheetDeleteTitle => 'Eliminare la ricetta e le sotto-ricette?';

  @override
  String get subRecipeSheetPublishTitle => 'Pubblicare con le sotto-ricette?';

  @override
  String get subRecipeSheetDownloadTitle => 'Scaricare con le sotto-ricette?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Questa ricetta collega $count sotto-ricette',
      one: 'Questa ricetta collega 1 sotto-ricetta',
    );
    return '$_temp0. Deseleziona quelle che non vuoi includere.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre ricette',
      one: '1 altra ricetta',
    );
    return 'Usata in $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'Non usata in nessun\'altra ricetta';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'collegate automaticamente $count sotto-ricette',
      one: 'collegata automaticamente 1 sotto-ricetta',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Esiste una simile';

  @override
  String get importNearDuplicateInternal => 'Simile nel lotto';

  @override
  String get backupReminderTitle => 'La sincronizzazione cloud è disattivata';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ultimo backup $count giorni fa',
      one: 'Ultimo backup 1 giorno fa',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Accedi per mantenere le ricette sincronizzate, o esegui un backup manuale.';

  @override
  String get backupReminderAction => 'Accedi';

  @override
  String get backupReminderSnooze => 'Ricordamelo più tardi';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'Includere le sotto-ricette collegate?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Le ricette selezionate fanno riferimento a $count sotto-ricette. Includerle per non interrompere i collegamenti?',
      one: 'Le ricette selezionate fanno riferimento a 1 sotto-ricetta. Includerla per non interrompere il collegamento?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Includi le sotto-ricette';

  @override
  String get communityDownloadSkipSubRecipes => 'Ignorale';

  @override
  String get actionMove => 'Sposta';

  @override
  String get communityDownload => 'Scarica';

  @override
  String get exportFullZip => 'Backup completo (ZIP)';

  @override
  String get exportFullZipSubtitle => 'Tutti i dati + immagini in un archivio portabile';

  @override
  String get importFromFileSubtitle => 'Supporta file .json e .zip di backup';

  @override
  String get importErrorNoPicker => 'Impossibile aprire la selezione dei file. Riprova.';

  @override
  String get importErrorUnreadable => 'Impossibile leggere questo file di backup. Potrebbe essere danneggiato o incompleto.';

  @override
  String get importErrorNotABackup => 'Questo file non è un backup di Recipe Spellbook.';

  @override
  String get importErrorMissingData => 'Questo file zip non è un backup di Recipe Spellbook. Non contiene data.json.';

  @override
  String get importErrorRestoreFailed => 'Impossibile ripristinare questo backup. Non è stato importato nulla.';

  @override
  String get exportAdvanced => 'Opzioni avanzate';

  @override
  String get exportCurrentCookbookSubtitle => 'File JSON solo del libro attuale';

  @override
  String get exportJsonCustom => 'Esportazione JSON personalizzata';

  @override
  String get editAsText => 'Modifica come testo';

  @override
  String get editAsList => 'Modifica come elenco';

  @override
  String get stepsBulkEditHint => 'Separa ogni passaggio con una riga vuota';

  @override
  String get stepsBulkEditImagesWarning => 'Alcune foto dei passaggi potrebbero andare perse se cambi il numero di passaggi.';

  @override
  String get publishToCommunity => 'Pubblica nella community';

  @override
  String get publishSingleRecipeTitle => 'Pubblica ricetta';

  @override
  String get publishSingleRecipeBody => 'Condividi questa ricetta nel feed della community. Gli aggiornamenti non si sincronizzano, quindi ripubblica per applicare le modifiche.';

  @override
  String get publishSingleRecipeAction => 'Pubblica';

  @override
  String get publishSingleRecipeSuccess => 'Pubblicata!';

  @override
  String get creatorsYouFollow => 'Creator che segui';

  @override
  String get noCreatorsYouFollow => 'Segui dei creator per vedere qui le loro ultime pubblicazioni.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Aggiungi anche al piano dei pasti';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette aggiunte al piano dei pasti',
      one: '1 ricetta aggiunta al piano dei pasti',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount ricette',
      one: '1 ricetta',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: '$ingredientCount ingredienti selezionati',
      one: '1 ingrediente selezionato',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount articoli',
      one: '1 articolo',
    );
    String _temp1 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount ricette',
      one: '1 ricetta',
    );
    return '$_temp0 da $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count articoli alla lista',
      one: 'Aggiungi 1 articolo alla lista',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Aggiunta in corso…';

  @override
  String get shoppingMarkBought => 'Segna come comprato';

  @override
  String get shoppingDeleteChecked => 'Elimina articoli spuntati';

  @override
  String get shareLinkEditDesc => 'Chiunque abbia il link può unirsi e modificare questa lista';

  @override
  String get shareLinkCheckDesc => 'Chiunque abbia il link può unirsi e spuntare gli articoli';

  @override
  String get shareLinkViewDesc => 'Chiunque abbia il link può vedere questa lista';

  @override
  String get communityICookedThis => 'L\'ho cucinata';

  @override
  String get communityICookedThisActive => 'Cucinata';

  @override
  String get communitySignInToMarkCooked => 'Accedi per segnare le ricette che hai cucinato e aggiungerti al loro conteggio.';

  @override
  String get communityRepublishRecipes => 'Aggiorna la versione pubblicata';

  @override
  String get communityRepublishRecipesBody => 'Sostituisce il contenuto della ricetta pubblicata con la tua versione attuale. Valutazioni e download vengono mantenuti.';

  @override
  String get communityRepublishRecipesAction => 'Aggiorna';

  @override
  String get communityRepublishSuccess => 'Versione pubblicata aggiornata';

  @override
  String get shoppingItemRemoved => 'Articolo rimosso';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli rimossi',
      one: '1 articolo rimosso',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Rimossa dalla pubblicazione';

  @override
  String get cookModeVoiceTitle => 'Controllo vocale';

  @override
  String get cookModeVoiceListening => 'In ascolto… di\' \"next\", \"back\", \"pause\" o \"set timer\"';

  @override
  String get cookModeVoiceUnavailable => 'Controllo vocale non disponibile su questo dispositivo';

  @override
  String get communityRepublishSourceMissing => 'Impossibile trovare la ricetta originale su questo dispositivo. Pubblicala di nuovo dalla ricetta per condividere una versione aggiornata.';

  @override
  String get importNothingSaved => 'Importazione non riuscita: nessun dato salvato. Riprova.';

  @override
  String get unsavedChangesBody => 'Hai modifiche non salvate. Uscire senza salvare?';

  @override
  String get unsavedKeepEditing => 'Continua a modificare';

  @override
  String get unsavedDiscard => 'Annulla le modifiche';

  @override
  String get ingredientMakeHeader => 'Trasforma in intestazione di sezione';

  @override
  String get ingredientMakeIngredient => 'Trasforma in ingrediente';

  @override
  String get shoppingMoveToList => 'Sposta nell\'elenco';

  @override
  String get shoppingNoOtherLists => 'Nessun altro elenco in cui spostare';

  @override
  String shoppingMovedToList(String name) {
    return 'Spostato in $name';
  }

  @override
  String get exportSaveToDevice => 'Salva sul dispositivo';

  @override
  String get exportSaveToDeviceSubtitle => 'Salva lo zip del backup nei tuoi file o nei Download';

  @override
  String get exportShareZip => 'Condividi il backup';

  @override
  String get exportShareZipSubtitle => 'Invia il backup a un\'altra app o dispositivo';

  @override
  String get exportSaved => 'Backup salvato';

  @override
  String get exportZipIncludeShopping => 'Includi le liste della spesa';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Aggiungi le tue liste della spesa al backup completo';

  @override
  String get communityPublishCookbookOption => 'Pubblica un ricettario';

  @override
  String get communityPublishCookbookOptionSub => 'Condividi un intero ricettario (5+ ricette)';

  @override
  String get communityPublishSingleRecipeOption => 'Pubblica una singola ricetta';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Condividi una sola ricetta, senza bisogno di un ricettario';

  @override
  String get communityPickRecipeToPublish => 'Scegli una ricetta da pubblicare';

  @override
  String get communitySearchYourRecipes => 'Cerca tra le tue ricette…';

  @override
  String get chartCompactDonut => 'Compatto';

  @override
  String get nutritionPaletteTitle => 'Tavolozza colori';

  @override
  String get paletteClassic => 'Classica';

  @override
  String get paletteWarm => 'Calda';

  @override
  String get paletteCool => 'Fredda';

  @override
  String get paletteMono => 'Mono';

  @override
  String get plannerMonth => 'Mese';

  @override
  String get plannerWeek => 'Settimana';

  @override
  String get plannerDay => 'Giorno';

  @override
  String get addItem => 'Aggiungi articolo';

  @override
  String get quickAddHint => 'Aggiungi un articolo…';

  @override
  String get recentlyAdded => 'Appena aggiunto';

  @override
  String get recipeEditIngredientsSteps => 'Ingredienti e istruzioni';

  @override
  String get plannerPrevMonth => 'Mese precedente';

  @override
  String get plannerNextMonth => 'Mese successivo';

  @override
  String get plannerPrevDay => 'Giorno precedente';

  @override
  String get plannerNextDay => 'Giorno successivo';

  @override
  String get joinLinkMenuLabel => 'Unisciti con un link invito';

  @override
  String get joinLinkMenuSubtitle => 'Lista condivisa, ricettario o famiglia';

  @override
  String get joinLinkTitle => 'Unisciti con un link invito';

  @override
  String get joinLinkTitleList => 'Unisciti a una lista condivisa';

  @override
  String get joinLinkTitleCookbook => 'Unisciti a un ricettario condiviso';

  @override
  String get joinLinkTitleFamily => 'Unisciti a una famiglia';

  @override
  String get joinLinkListSubtitle => 'Incolla un link invito che ti hanno inviato';

  @override
  String get joinLinkBody => 'Incolla il link o il codice invito che ti hanno inviato. Funziona per liste della spesa condivise, ricettari e inviti famiglia.';

  @override
  String get joinLinkHint => 'Incolla un link o un codice invito';

  @override
  String get joinLinkFromClipboard => 'Compilato dagli appunti';

  @override
  String get joinLinkInvalid => 'Non sembra un link o un codice invito';

  @override
  String get joinLinkOffline => 'Impossibile verificare il codice. Controlla la connessione e riprova.';

  @override
  String get inviteTryAnother => 'Prova un altro link';

  @override
  String get inviteErrorNetwork => 'Nessuna connessione. Controlla internet e riprova.';

  @override
  String get inviteErrorSessionExpired => 'La sessione è scaduta. Accedi di nuovo per continuare.';

  @override
  String get shareViewerTitleList => 'Lista della spesa condivisa';

  @override
  String get shareViewerTitleCookbook => 'Ricettario condiviso';

  @override
  String get shareViewerTitleLink => 'Link condiviso';

  @override
  String get shareViewerLoadFailed => 'Impossibile caricare questo link';

  @override
  String get shareViewerExpiredHint => 'Chiedi un nuovo link alla persona che l\'ha condiviso, oppure incollane un altro.';

  @override
  String get shareViewerJoinList => 'Unisciti a questa lista';

  @override
  String get shareViewerAddToLists => 'Aggiungi alle mie liste';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Unisciti a \"$name\"';
  }

  @override
  String get shareViewerSignInToJoinList => 'Accedi per unirti a questa lista della spesa. Verrai aggiunto non appena avrai effettuato l\'accesso.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Accedi per collaborare a questo ricettario. Verrai aggiunto non appena avrai effettuato l\'accesso.';

  @override
  String get shareViewerJoinedList => 'Fatto! La trovi nella scheda Spesa.';

  @override
  String get shareViewerJoinedCookbook => 'Fatto! Lo trovi tra i tuoi ricettari.';

  @override
  String get shareViewerOwnItem => 'È tuo. Ce l\'hai già.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Per collaborare ai ricettari serve un abbonamento.';

  @override
  String get shareViewerOwnerLapsed => 'L\'abbonamento del proprietario non è più attivo, quindi al momento questo ricettario non può essere condiviso.';

  @override
  String get shareViewerNotCollab => 'Questo link è una copia singola, non un invito attivo.';

  @override
  String get shareViewerJoinFailed => 'Impossibile unirsi. Riprova.';

  @override
  String get familyJoinWithCodeOrLink => 'Unisciti con codice o link';

  @override
  String get familySignInToUse => 'Accedi per creare una famiglia o unirti a una.';

  @override
  String get familyInviteMember => 'Invita un familiare';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Invita in $familyName';
  }

  @override
  String get familyInviteSheetBody => 'Chiedi di scansionare questo codice con la fotocamera del telefono, oppure invia il link. Si può anche incollare il link o il codice in Famiglia → Unisciti con codice o link.';

  @override
  String get familyInviteCode => 'Codice invito';

  @override
  String get familyInviteLink => 'Link invito';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posti liberi',
      one: '1 posto libero',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'La tua famiglia è al completo';

  @override
  String familyFullOwnerBody(int max) {
    return 'Tutti i $max posti sono occupati. Rimuovi un membro o passa a un piano superiore per invitare qualcun altro.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'Tutti i $max posti sono occupati. Chiedi al proprietario della famiglia di fare spazio.';
  }

  @override
  String get familyAloneHint => 'Nessun altro si è ancora unito. Invita qualcuno per iniziare a condividere.';

  @override
  String get familyYou => 'Tu';

  @override
  String get familyPantrySwitch => 'Condividi la mia dispensa con la famiglia';

  @override
  String get familyPantryHint => 'Chi attiva questa opzione usa un\'unica dispensa: ciò che uno aggiunge o finisce, gli altri lo vedono.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Condividono la dispensa: $names';
  }

  @override
  String get familyPantryNobody => 'Nessuno condivide ancora la propria dispensa.';

  @override
  String get familyPantryOn => 'La tua dispensa ora è la dispensa di famiglia.';

  @override
  String get familyPantryOff => 'La tua dispensa torna tua, con una copia di ciò che c\'era nella dispensa di famiglia.';

  @override
  String get familyPantryFailed => 'Impossibile modificare la condivisione della dispensa. Riprova.';

  @override
  String get pantryFamilyShared => 'Questa è la dispensa della tua famiglia: le modifiche qui le vede chi la condivide.';

  @override
  String get familyErrorSubscription => 'Serve un piano Premium per creare una famiglia.';

  @override
  String get familyErrorFull => 'Questa famiglia è al completo.';

  @override
  String get familyErrorAlreadyInFamily => 'Fai già parte di una famiglia. Lasciala prima di unirti a un\'altra.';

  @override
  String get familyErrorInvalidCode => 'Questo codice invito non è valido. Controllalo o chiedi un nuovo link.';

  @override
  String get familyJoinScreenTitle => 'Invito famiglia';

  @override
  String familyJoinPrompt(String familyName) {
    return 'Unirti a $familyName?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name ti ha invitato a condividere ricettari, liste della spesa e piani pasti.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return 'Unirti alla famiglia con il codice invito $code?';
  }

  @override
  String get familyJoinSignIn => 'Accedi per unirti a questa famiglia. Ti unirai non appena avrai effettuato l\'accesso.';

  @override
  String get familyJoinConfirm => 'Unisciti alla famiglia';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'Fai già parte di $familyName.';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'Fai già parte di $familyName. Lascia prima quella famiglia per unirti a questa.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return '$familyName è al completo ($max membri su $max). Chiedi al proprietario di rimuovere qualcuno o di passare a un piano superiore.';
  }

  @override
  String get familyJoinOpenFamily => 'Apri famiglia';

  @override
  String get familyJoinInvalid => 'Questo invito famiglia non è più valido';

  @override
  String get familyJoinInvalidHint => 'Il codice invito potrebbe essere stato cambiato. Chiedi un nuovo link, oppure incollane un altro.';

  @override
  String get importLinksNotSaved => 'non è stato possibile salvare i collegamenti tra le ricette';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    return '$imported ricette su $total importate, $failed non riuscite';
  }

  @override
  String get importDuplicateCheckFailed => 'impossibile controllare i duplicati';

  @override
  String scanProductFrom(String brand) {
    return 'Prodotto scansionato di $brand';
  }

  @override
  String get scanProductNoName => 'Questo prodotto non ha un nome da aggiungere alla lista della spesa.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usata in $count ricette',
      one: 'Usata in 1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile scaricare $count foto',
      one: 'Non è stato possibile scaricare 1 foto',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return '$selected di $total selezionate';
  }

  @override
  String get communityPublishUnderReview => 'La tua pubblicazione è in revisione. Sarà visibile una volta approvata.';

  @override
  String communityTagsSelected(int count, int max) {
    return '$count/$max tag selezionati';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto non sono state accettate dalla moderazione e sono state escluse da:',
      one: '1 foto non è stata accettata dalla moderazione ed è stata esclusa da:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Alcune foto non sono state caricate';

  @override
  String get communityPublishPhotosFailedBody => 'Non è stato pubblicato nulla. Queste ricette hanno foto che non è stato possibile caricare:';

  @override
  String get communityRetryFailedPhotos => 'Riprova le foto non riuscite';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Limite di caricamento raggiunto. Si riprende tra $seconds secondi',
      one: 'Limite di caricamento raggiunto. Si riprende tra 1 secondo',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Un altro caricamento è ancora in elaborazione. Riprova tra qualche minuto.';

  @override
  String get communityPublishDailyLimit => 'Così supereresti il limite giornaliero di caricamento foto. Riprova domani o pubblica senza foto.';

  @override
  String get communityFeedLoadMoreFailed => 'Impossibile caricare altri elementi';

  @override
  String get notifDownloadsOffer => 'Avvisami dei download';

  @override
  String get notifDownloadsOn => 'Riceverai una notifica quando qualcuno lo scarica.';

  @override
  String get notifPermissionDenied => 'Le notifiche di Recipe Spellbook sono disattivate. Attivale nelle impostazioni del dispositivo.';

  @override
  String get notifPushUnavailable => 'Non è stato possibile registrare questo dispositivo per le notifiche. Riprova più tardi.';

  @override
  String get signInFailed => 'Accesso non riuscito. Riprova.';

  @override
  String get signInTransferExpired => 'L\'accesso dall\'altro dispositivo è scaduto. Accedi di nuovo su questo dispositivo.';

  @override
  String get paywallPurchasePending => 'Il tuo acquisto è in elaborazione. Premium si sbloccherà non appena lo store lo confermerà.';

  @override
  String get syncNotInPlan => 'La sincronizzazione cloud non è inclusa nel tuo piano';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count elementi non sono stati salvati su questo dispositivo.',
      one: '1 elemento non è stato salvato su questo dispositivo.',
    );
    return '$_temp0 Per riprovare, inserisci di nuovo lo stesso codice entro un giorno.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup salvato, ma mancano $count foto.',
      one: 'Backup salvato, ma manca 1 foto.',
    );
    return '$_temp0 Le foto che si trovano solo nel cloud richiedono una connessione a internet. Connettiti e rifai il backup per includerle.';
  }

  @override
  String get deleteAllDataAccountFailed => 'Non è stato possibile eliminare il tuo account, quindi non è stato eliminato nulla. Controlla la connessione a internet e riprova.';

  @override
  String get addRecipeSheetTitle => 'Aggiungi una ricetta';

  @override
  String get addRecipeSheetSubtitle => 'Incolla un link da Instagram, TikTok, un sito web, ovunque.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return 'Link $platform';
  }

  @override
  String get addRecipeSheetLinkHint => 'Incolla il link di una ricetta…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Incolla il link dagli appunti';

  @override
  String get addRecipeSheetImportFromLink => 'Importa la ricetta dal link';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Importa da $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Importa ricetta';

  @override
  String get addRecipeSheetOtherWay => 'o in un altro modo';

  @override
  String get addRecipeSheetPhoto => 'Foto';

  @override
  String get addRecipeSheetPasteText => 'Incolla testo';

  @override
  String get addRecipeSheetAi => 'IA';

  @override
  String get addRecipeSheetScan => 'Scansiona';

  @override
  String get addRecipeSheetHowToImport => 'Come importare';

  @override
  String get addRecipeSheetTypeItIn => 'Scrivila a mano';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Recupero della ricetta da $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'Niente da incollare: copia prima il link di una ricetta.';

  @override
  String get addRecipePasteLinkFirst => 'Incolla prima il link di una ricetta.';

  @override
  String get addRecipeNotALink => 'Non sembra il link di una ricetta. Incolla un link che inizia con https://, oppure usa “Incolla testo” qui sotto.';

  @override
  String get addRecipeNoRecipeInJson => 'Non siamo riusciti a leggere una ricetta da quel JSON. Per le ricette generate con l\'IA, usa l\'opzione “IA” qui sotto.';

  @override
  String get addRecipeInvalidJson => 'Sembrano dati di una ricetta, ma non è un JSON valido. Copia tutto il contenuto e riprova.';

  @override
  String get addRecipeNoRecipeInText => 'Non abbiamo trovato una ricetta in quel testo. Per le ricette lunghe, usa “Incolla testo” qui sotto.';

  @override
  String get addRecipeLinkUnreachable => 'Impossibile raggiungere quel link. Controlla la connessione e riprova.';

  @override
  String get addRecipeLinkNeedsLogin => 'Quella pagina richiede l\'accesso, quindi non possiamo leggerla. Prova un link pubblico.';

  @override
  String get addRecipeLinkNotFound => 'Quel link non è stato trovato. Ricontrolla l\'URL.';

  @override
  String get addRecipeLinkUnreadable => 'Non siamo riusciti a leggere una ricetta da quel link. Prova un altro link, oppure incolla qui sotto il testo della ricetta.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Aggiunto alla lista della spesa: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'Impossibile aggiungere alla lista della spesa: $error';
  }

  @override
  String get paywallHeadline => 'Sincronizza ricette, ricettari e altro\ncon la tua famiglia';

  @override
  String get recipeEnhanceWithAi => 'Migliora con l\'IA';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Richiede $tier o superiore';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'Questa funzione richiede $tier o superiore. Esegui l\'upgrade per accedere a $feature e altro.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Pagina creator';

  @override
  String get gatedFeatureCustomDomain => 'Dominio personalizzato';

  @override
  String get storageLimitReachedTitle => 'Limite di spazio raggiunto';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'Hai usato $used MB del tuo limite di $limit. Elimina alcune foto o esegui l\'upgrade per avere più spazio.';
  }

  @override
  String get familySheetPermCanEdit => 'Può modificare';

  @override
  String get familySheetPermCanEditDesc => 'Aggiungere e modificare ricette';

  @override
  String get familySheetPermViewOnly => 'Solo visualizzazione';

  @override
  String get familySheetPermViewOnlyDesc => 'Non può apportare modifiche';

  @override
  String get familySheetPermEditItems => 'Modifica articoli';

  @override
  String get familySheetPermEditItemsDesc => 'Aggiungere, rimuovere e spuntare';

  @override
  String get familySheetPermCheckItems => 'Spunta articoli';

  @override
  String get familySheetPermCheckItemsDesc => 'Solo spuntare gli articoli';

  @override
  String get familySheetCollaborateLive => 'Collabora in tempo reale';

  @override
  String get familySheetInviteViewCookbook => 'Invita persone a visualizzare questo ricettario';

  @override
  String get familySheetInviteEditCookbook => 'Invita persone a visualizzare o modificare questo ricettario';

  @override
  String get familySheetCookbookNeedsPlan => 'La collaborazione in tempo reale sui ricettari richiede un abbonamento. La condivisione delle liste della spesa è gratuita.';

  @override
  String get familySheetPeopleWithAccess => 'Persone con accesso';

  @override
  String get familySheetInviteWithLink => 'Invita con un link';

  @override
  String get familySheetCreateInviteLink => 'Crea link invito';

  @override
  String get familySheetSendCopy => 'Invia una copia';

  @override
  String get familySheetSendCopySubtitle => 'Un\'istantanea singola da importare (scade tra 24 ore)';

  @override
  String get familySheetInviteCopied => 'Link invito copiato. Invialo a chi vuoi.';

  @override
  String get familySheetAnyoneCanJoin => 'Chiunque abbia questo link può unirsi';

  @override
  String get enhanceCopied => 'Copiato! Incollalo in ChatGPT, Claude o qualsiasi IA.';

  @override
  String get enhanceRecipeUpdated => 'Ricetta aggiornata.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'Impossibile aggiornare la ricetta: $error';
  }

  @override
  String get enhanceBackToEdit => 'Torna alla modifica';

  @override
  String get enhanceLoadFailed => 'Impossibile caricare questa ricetta.';

  @override
  String get enhanceIntroTitle => 'Riordina questa ricetta con qualsiasi IA';

  @override
  String get enhanceIntroBody => 'Aggiunge intestazioni di sezione, scrive le quantità esatte in ogni passaggio e sistema la formattazione, senza cambiare ingredienti o procedimento. Foto, valutazione e note vengono mantenute.';

  @override
  String get enhanceStep1Title => 'Copia la ricetta + le istruzioni';

  @override
  String get enhanceCopyButton => 'Copia ricetta + prompt';

  @override
  String get enhanceStep2Title => 'Incollala in ChatGPT, Claude o qualsiasi IA';

  @override
  String get enhanceStep2Body => 'L\'IA restituisce il JSON della ricetta aggiornata. Copia quel JSON.';

  @override
  String get enhanceStep3Title => 'Incolla qui il JSON dell\'IA';

  @override
  String get enhancePreviewChanges => 'Anteprima delle modifiche';

  @override
  String get enhanceAccept => 'Accetta e aggiorna la ricetta';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count sezioni',
      one: '+1 sezione',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Ingredienti $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Passaggi $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Portata aggiunta';

  @override
  String get enhanceCategoryAdded => 'Categoria aggiunta';

  @override
  String get enhanceFormattingRefined => 'Formattazione migliorata';

  @override
  String get enhanceWhatChanged => 'Cosa è cambiato';

  @override
  String get enhanceIngredientCountWarning => 'Attenzione: il numero di ingredienti è cambiato. Controlla che non manchi nulla prima di accettare.';

  @override
  String get enhanceResult => 'Risultato';

  @override
  String get enhanceCompare => 'Confronta';

  @override
  String get enhanceAdded => 'Aggiunto';

  @override
  String get enhanceRemoved => 'Rimosso';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette trovate',
      one: '1 ricetta trovata',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Copia questo prompt, incollalo in qualsiasi IA (ChatGPT, Claude, Gemini) insieme alla tua ricetta, poi incolla la risposta qui sotto.';

  @override
  String get aiWeirdFormatTip => 'Hai ricette in un formato strano? Incollale in qualsiasi IA gratuita (ChatGPT, Claude, ecc.) con questo prompt e le convertirà per te. Funziona con fogli di calcolo, email, screenshot e altro!';

  @override
  String get aiPasteResponseTitle => 'Incolla la risposta dell\'IA';

  @override
  String get aiTipsBody => 'Funziona con qualsiasi IA. Puoi anche fotografare una ricetta e incollarla con il prompt. Se il JSON contiene errori, chiedi all\'IA di correggerlo.';

  @override
  String get nutriSheetReviewTitle => 'Revisione nutrizionale';

  @override
  String get nutriSheetReviewHint => 'Tocca gli ingredienti qui sotto per cambiare la corrispondenza USDA o inserire i valori manualmente.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return 'Modificati manualmente: $count';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count cal';
  }

  @override
  String get nutritionCalUnit => 'cal';

  @override
  String get nutriSheetTapIngredientHint => 'Tocca un ingrediente per cambiare la corrispondenza USDA o inserire i valori nutrizionali manualmente.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count risultati trovati',
      one: '1 risultato trovato',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count cal per porzione';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Ricetta collegata';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette collegate',
      one: '1 ricetta collegata',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '$count cal in totale';
  }

  @override
  String get nutriSheetNoData => 'Nessun dato nutrizionale';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Valori nutrizionali da $recipe';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Valori nutrizionali dalla ricetta collegata';

  @override
  String get nutriSheetNoDataOpenRecipe => 'Nessun dato nutrizionale. Apri prima la ricetta per calcolarli.';

  @override
  String get nutriSheetRecipeScale => 'Scala della ricetta';

  @override
  String get nutriSheetRecipeScaleHint => 'Quanta parte della ricetta collegata usa questo ingrediente?';

  @override
  String get nutritionFactsTitle => 'Valori nutrizionali';

  @override
  String get recipeEditDetailedNutrition => 'Nutrizione dettagliata';

  @override
  String get listGenExitBody => 'Vuoi davvero uscire dal generatore della lista della spesa? Le modifiche non salvate andranno perse.';

  @override
  String get listGenChooseLinked => 'Scegli le ricette collegate';

  @override
  String get listGenChooseLinkedBody => 'Alcuni ingredienti sono collegati a più ricette. Seleziona quali includere.';

  @override
  String get listGenSelectIngredients => 'Seleziona ingredienti';

  @override
  String get listGenReviewAdd => 'Rivedi e aggiungi';

  @override
  String listGenInRecipe(String recipe) {
    return 'in $recipe';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Collegato a $count ricette. Seleziona quali includere:',
      one: 'Collegato a 1 ricetta. Seleziona cosa includere:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'ingredienti',
      one: 'ingrediente',
    );
    return '$selected/$total $_temp0';
  }

  @override
  String get listGenLinkedBadge => 'collegato';

  @override
  String get listGenPantryBadge => 'dispensa';

  @override
  String listGenSeeBelow(String title) {
    return 'Vedi \"$title\" qui sotto';
  }

  @override
  String get shoppingSharingStopped => 'Condivisione interrotta';

  @override
  String get shoppingStopSharingOnly => 'Interrompi solo la condivisione';

  @override
  String get shoppingShopOnInstacart => 'Acquista su Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return '$name rimosso';
  }

  @override
  String get exportLinkedTitle => 'Esportare le ricette collegate?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Questa ricetta ha $count ricette collegate:',
      one: 'Questa ricetta ha 1 ricetta collegata:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'Vuoi includerle nell\'esportazione, così i collegamenti restano intatti quando vengono importate?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Solo $title';
  }

  @override
  String get exportLinkedAll => 'Esporta tutto';

  @override
  String get pdfLinkedRecipes => 'Ricette collegate';

  @override
  String taxonomyCourseExists(String name) {
    return 'La portata \"$name\" esiste già';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'La categoria \"$name\" esiste già';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Errore durante la creazione: $error';
  }

  @override
  String get shareViewerLiveCollab => 'collaborazione in tempo reale';

  @override
  String get shareViewerAddedToLists => 'Aggiunta alle tue liste';

  @override
  String get cookbookPeopleTitle => 'Persone in questo ricettario';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count altri passaggi',
      one: '+ 1 altro passaggio',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Accesso effettuato come $name';
  }

  @override
  String get authSignedOut => 'Disconnesso';

  @override
  String get accountStatFollowers => 'follower';

  @override
  String get accountStatFollowing => 'seguiti';

  @override
  String get settingsSwitchedToImported => 'Passato al ricettario importato';

  @override
  String get resetFailedNothingDeleted => 'Ripristino non riuscito: nessun dato è stato eliminato.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected di $total';
  }

  @override
  String get platformStripSemantics => 'Funziona con Instagram, TikTok, YouTube, Pinterest e qualsiasi sito di ricette';

  @override
  String get previewRecipeTitle => 'La famosa torta al cioccolato della nonna';

  @override
  String get previewRecipeIngredients => '250 g di farina, 200 g di zucchero, 3 uova';

  @override
  String get previewIngredientFlour => '• 250 g di farina 00';

  @override
  String get previewIngredientVanilla => '• 1 cucchiaino di estratto di vaniglia';

  @override
  String get themePreviewRecipe => 'Pollo al burro';

  @override
  String get themePreviewPrimary => 'Primario';

  @override
  String get themePreviewSecondary => 'Secondario';

  @override
  String get nutriSheetEditedStatus => 'Modificato manualmente';

  @override
  String get nutriSheetZeroWater => 'Acqua, nessuna caloria';

  @override
  String get nutriSheetZeroBones => 'Ossa per il brodo, non si mangiano';

  @override
  String get nutriSheetZeroNotEaten => 'Non si mangia, nessuna caloria';

  @override
  String get nutriSheetZeroToTaste => 'A piacere, troppo poco per contare';

  @override
  String get nutriSheetZeroPinch => 'Un pizzico, troppo poco per contare';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: nessun dato nutrizionale';
  }

  @override
  String get productReportMismatch => 'Non corrisponde all\'etichetta? Visualizza o correggi';

  @override
  String get clipScreenTitle => 'Ricetta dal tuo browser';

  @override
  String get clipChooseCookbookTitle => 'In quale ricettario?';

  @override
  String get clipChooseCookbookMessage => 'Scegli il ricettario per la ricetta dal tuo browser.';

  @override
  String get clipNoCookbook => 'Non c’è nessun ricettario in cui salvare la ricetta. Creane uno, poi salva di nuovo la ricetta.';

  @override
  String get webClipperGuideTitle => 'Web Clipper';

  @override
  String get webClipperGuideSubtitle => 'Salva ricette da Chrome, Edge, Brave o Firefox con un clic';

  @override
  String get webClipperStep1Title => 'Aggiungi l’estensione';

  @override
  String get webClipperStep1Desc => 'Installa Recipe Spellbook Web Clipper in Chrome, Edge, Brave o Firefox sul tuo computer.';

  @override
  String get webClipperStep2Title => 'Apri una ricetta';

  @override
  String get webClipperStep2Desc => 'Vai su una qualsiasi pagina di ricette in quel browser.';

  @override
  String get webClipperStep3Title => 'Fai clic su Save';

  @override
  String get webClipperStep3Desc => 'Fai clic sul pulsante Recipe Spellbook nella barra degli strumenti, poi su Save. Oppure fai clic destro sulla pagina e scegli «Save to Recipe Spellbook».';

  @override
  String get webClipperStep4Title => 'Controlla e salva';

  @override
  String get webClipperStep4Desc => 'Lascia che il browser apra Recipe Spellbook, scegli un ricettario e salva la ricetta dall’anteprima.';

  @override
  String get webClipperTip => 'Funziona con l’app Recipe Spellbook per Windows e Mac. L’estensione legge una pagina solo quando fai clic e non invia nulla a nessun server.';

  @override
  String get webClipperGetExtension => 'Scarica l’estensione';

  @override
  String get videoImportFromDescription => 'Dalla descrizione del video';

  @override
  String get videoImportFromCaptions => 'Dai sottotitoli';

  @override
  String get videoImportCheckText => 'Letto dal testo del video. Controlla ingredienti e passaggi prima di salvare.';

  @override
  String get videoImportNoRecipeTitle => 'Nessuna ricetta scritta trovata';

  @override
  String get videoImportNoRecipeBody => 'La descrizione del video non elenca gli ingredienti. L\'importazione con IA può leggere il testo del video e trasformarlo in una ricetta.';

  @override
  String get videoImportUseAi => 'Usa l\'importazione con IA';

  @override
  String get videoImportNoRecipe => 'Nessuna ricetta trovata nella descrizione o nei sottotitoli di questo video.';

  @override
  String get videoImportUnavailable => 'Questo video è privato, è stato rimosso o non è disponibile.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform sta limitando le richieste in questo momento. Riprova tra qualche minuto.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'Impossibile raggiungere $platform. Controlla la connessione a Internet e riprova.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform ha impiegato troppo tempo a rispondere. Riprova.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform non ha permesso all\'app di leggere questo video. Copia la descrizione, poi usa Incolla testo.';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram non ha condiviso la didascalia di questo post. Apri il post, copia la didascalia, poi usa Incolla testo.';

  @override
  String get videoImportUnreadable => 'Impossibile leggere la pagina di questo video. Riprova più tardi, oppure copia la descrizione e usa Incolla testo.';

  @override
  String get aiVideoTextIncluded => 'Il testo del video viene copiato insieme al prompt. Incolla entrambi nella chat della tua IA, poi incolla la risposta qui sotto.';

  @override
  String get plannedServingsHeading => 'Per quante persone';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count persone',
      one: '1 persona',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Porzioni della ricetta';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'Come da ricetta: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'Per $count';
  }

  @override
  String get plannedServingsSaveUsual => 'Salva come abituale';

  @override
  String get plannedServingsUsual => 'Il solito';

  @override
  String get plannedServingsFewer => 'Meno persone';

  @override
  String get plannedServingsMore => 'Più persone';

  @override
  String get settingsHouseholdServings => 'Persone in casa';

  @override
  String get settingsHouseholdServingsUnset => 'Le porzioni di ogni ricetta';

  @override
  String get settingsHouseholdServingsHint => 'I nuovi pasti nel planner partono da questo numero di persone e le liste della spesa si adeguano di conseguenza.';

  @override
  String get cookbookUpdateAvailable => 'Aggiornamento disponibile';

  @override
  String get cookbookUpdateBannerBody => 'Il creatore ha modificato questo ricettario da quando l\'hai scaricato.';

  @override
  String get cookbookUpdateReview => 'Vedi';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return 'Aggiorna «$name»';
  }

  @override
  String get cookbookUpdateChecking => 'Controllo delle modifiche…';

  @override
  String get cookbookUpdateLoadFailed => 'Impossibile caricare l\'aggiornamento. Controlla la connessione e riprova.';

  @override
  String get cookbookUpdateUpToDate => 'Questo ricettario è già aggiornato.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nuove ricette',
      one: '1 nuova ricetta',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette modificate',
      one: '1 ricetta modificata',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette rimosse dal creatore',
      one: '1 ricetta rimossa dal creatore',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'Nuovo titolo o descrizione dal creatore';

  @override
  String get cookbookUpdateWillUpdate => 'Passa alla nuova versione';

  @override
  String get cookbookUpdateYoursDiffers => 'La tua copia ha modifiche tue';

  @override
  String get cookbookUpdateKeepMine => 'Tieni la mia';

  @override
  String get cookbookUpdateUseNew => 'Usa la nuova versione';

  @override
  String get cookbookUpdateRemovedHint => 'Seleziona quelle da spostare nel cestino. Le altre restano nel tuo ricettario.';

  @override
  String get cookbookUpdateApply => 'Aggiorna ricettario';

  @override
  String get cookbookUpdateSkip => 'Salta questo aggiornamento';

  @override
  String get cookbookUpdateApplying => 'Aggiornamento del ricettario…';

  @override
  String cookbookUpdateDone(String name) {
    return '«$name» è aggiornato';
  }

  @override
  String get cookbookUpdateFailed => 'Impossibile salvare l\'aggiornamento. Nel tuo ricettario non è cambiato nulla.';

  @override
  String get widgetTodaysMealsTitle => 'Pasti di oggi';

  @override
  String get widgetTodaysMealsEmpty => 'Niente in programma oggi';

  @override
  String get widgetTodaysMealsDescription => 'I pasti in programma oggi. Toccane uno per aprire la ricetta.';

  @override
  String get widgetShoppingListTitle => 'Lista della spesa';

  @override
  String get widgetShoppingListEmpty => 'La tua lista è vuota';

  @override
  String get widgetShoppingListDescription => 'Quello che resta da comprare nella tua lista della spesa.';

  @override
  String get pantryCookTitle => 'Cosa posso cucinare?';

  @override
  String get pantryCookHomeEmpty => 'Aggiungi quello che hai in dispensa e scopri quali ricette puoi cucinare';

  @override
  String get pantryCookHomeSetUp => 'Aggiungi articoli';

  @override
  String get pantryCookHomeOpen => 'Vedi ricette';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pronte subito',
      one: '1 pronta subito',
      zero: 'Nessuna pronta per ora',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'A $count mancano 1 o 2 cose',
      one: 'A 1 mancano 1 o 2 cose',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli in dispensa',
      one: '1 articolo in dispensa',
      zero: 'La tua dispensa è vuota',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette li usano',
      one: '1 ricetta li usa',
      zero: 'Nessuna ricetta li usa ancora',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Modifica dispensa';

  @override
  String get pantryCookEmptyTitle => 'Cosa c\'è nella tua dispensa?';

  @override
  String get pantryCookEmptyBody => 'Aggiungi quello che hai a portata di mano e scopri quali delle tue ricette puoi cucinare subito e cosa manca per le altre.';

  @override
  String get pantryCookFilterAll => 'Tutte';

  @override
  String get pantryCookFilterReady => 'Pronte subito';

  @override
  String get pantryCookFilterFew => 'Ne mancano 1 o 2';

  @override
  String get pantryCookAllCourses => 'Tutte le portate';

  @override
  String get pantryCookAllCookbooks => 'Tutti i ricettari';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count su $total';
  }

  @override
  String get pantryCookNoResults => 'Nessuna ricetta usa ancora la tua dispensa';

  @override
  String get pantryCookNoResultsHint => 'Aggiungi qualche altra cosa che hai per vedere le ricette qui.';

  @override
  String get pantryCookNoFilterResults => 'Nessuna ricetta corrisponde a questi filtri';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered su $total in dispensa';
  }

  @override
  String get pantryCookMissingLabel => 'Manca:';

  @override
  String pantryCookHaveIt(String item) {
    return 'Hai $item? Tocca per aggiungerlo alla dispensa';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return '+$count altri';
  }

  @override
  String get pantryCookAddMissing => 'Aggiungi ciò che manca';

  @override
  String get pantryCookAddMissingTooltip => 'Aggiungi ciò che manca alla lista della spesa';

  @override
  String pantryCookAddedToPantry(String item) {
    return '$item aggiunto alla dispensa';
  }

  @override
  String get pantryCookRecentlyBought => 'Acquistati di recente';

  @override
  String get pantryCookAddAll => 'Aggiungi tutto';

  @override
  String get pantryCookAlwaysHave => 'Sempre in casa';

  @override
  String get pantryCookAlwaysHaveHint => 'Esclusi da ogni ricetta, quindi non risultano mai mancanti.';

  @override
  String get pantryCookAddBasicHint => 'Aggiungi un essenziale';

  @override
  String get pantryCookPaletteSubtitle => 'Ricette che puoi cucinare con quello che hai';

  @override
  String get pantryCookSeeRecipes => 'Scopri cosa puoi cucinare';

  @override
  String get dinnerTitle => 'Cosa si mangia stasera?';

  @override
  String get dinnerShowOthers => 'Mostra altre';

  @override
  String get dinnerPlannerSuggestions => 'Suggerimenti';

  @override
  String get dinnerReasonAllInPantry => 'Tutto in dispensa';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Un preferito che non cucini da $weeks settimane',
      one: 'Un preferito che non cucini da 1 settimana',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'Uno dei tuoi preferiti';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Solo $count cose da comprare',
      one: 'Solo 1 cosa da comprare',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Veloce: $minutes min';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Cucinata $weeks settimane fa',
      one: 'Cucinata 1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Non aperta da $weeks settimane',
      one: 'Non aperta da 1 settimana',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Valutata $stars stelle',
      one: 'Valutata 1 stella',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Non ancora provata';

  @override
  String get dinnerReasonFromLibrary => 'Dai tuoi ricettari';

  @override
  String get pantryNowTitle => 'In casa ora';

  @override
  String get pantryNowHint => 'Quello che hai adesso. Dopo la spesa, svuota e aggiungi quello che hai comprato.';

  @override
  String get pantryClearNow => 'Svuota tutto';

  @override
  String get pantryClearNowTitle => 'Svuotare tutto quello che hai in casa?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Verranno rimossi $count articoli. La lista Sempre in casa resta.',
      one: 'Verrà rimosso 1 articolo. La lista Sempre in casa resta.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunto $count giorni fa',
      one: 'Aggiunto ieri',
      zero: 'Aggiunto oggi',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiunto $count settimane fa',
      one: 'Aggiunto 1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Congelato $count giorni fa',
      one: 'Congelato ieri',
      zero: 'Congelato oggi',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Congelato $count settimane fa',
      one: 'Congelato 1 settimana fa',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'Metti in freezer';

  @override
  String get pantryTakeOutOfFreezer => 'Togli dal freezer';

  @override
  String get pantryMakeAlwaysHave => 'Sposta in Sempre in casa';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return '$item spostato in Sempre in casa';
  }

  @override
  String get pantryFreezerSection => 'Freezer';

  @override
  String get pantryStillHaveTitle => 'Hai ancora questi?';

  @override
  String get pantryStillHaveHint => 'Probabilmente sono finiti o scaduti. Tieni quello che hai ancora.';

  @override
  String get pantryKeep => 'Tieni';

  @override
  String get pantryRemoveThese => 'Rimuovi questi';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli da controllare',
      one: '1 articolo da controllare',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Aggiungi ingredienti comuni';

  @override
  String get pantryCommonTitle => 'Ingredienti comuni';

  @override
  String get pantryCommonHint => 'Spunta quello che hai in cucina e aggiungi tutto in una volta.';

  @override
  String get pantryCommonAlwaysHint => 'Sempre in casa: non conta mai come mancante. Ideale per farina, spezie e oli.';

  @override
  String get pantryCommonNowHint => 'In casa ora: conta finché non lo finisci. Ideale per i freschi.';

  @override
  String get pantryCommonSelectAll => 'Seleziona tutto';

  @override
  String get pantryCommonSelectNone => 'Deseleziona tutto';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aggiungi $count ingredienti',
      one: 'Aggiungi 1 ingrediente',
      zero: 'Aggiungi',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredienti aggiunti',
      one: '1 ingrediente aggiunto',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Farina e dolci';

  @override
  String get pantryPackSpices => 'Spezie e condimenti';

  @override
  String get pantryPackHerbs => 'Erbe secche';

  @override
  String get pantryPackOils => 'Oli e aceti';

  @override
  String get pantryPackSauces => 'Salse e condimenti';

  @override
  String get pantryPackGrains => 'Riso, cereali e pasta';

  @override
  String get pantryPackCanned => 'Scatolame e brodi';

  @override
  String get pantryPackFridge => 'Base del frigo';

  @override
  String get pantryPackFresh => 'Freschi di base';

  @override
  String get pantryMoveToNow => 'Sposta in In casa ora';

  @override
  String get moreKitchen => 'Cucina';

  @override
  String get moreMyPantrySubtitle => 'Quello che hai in casa e tieni sempre';

  @override
  String get faqPantryTitle => 'Come usare la dispensa';

  @override
  String get faqPantrySubtitle => 'Tieni traccia di quello che hai e scopri cosa puoi cucinare';

  @override
  String get faqPantryStep1Title => 'Apri la dispensa';

  @override
  String get faqPantryStep1Desc => 'Tocca Altro in basso, poi La mia dispensa. Cosa posso cucinare? è subito sopra, e anche nella schermata Home.';

  @override
  String get faqPantryStep2Title => 'Aggiungi quello che hai';

  @override
  String get faqPantryStep2Desc => 'Scrivi quello che hai e tocca la spunta. Aggiungi più cose insieme con le virgole, per esempio uova, latte, burro.';

  @override
  String get faqPantryStep3Title => 'Aggiungi ingredienti comuni';

  @override
  String get faqPantryStep3Desc => 'Tocca Aggiungi ingredienti comuni e spunta quello che hai, oppure tocca Seleziona tutto per un gruppo intero. Scegli Sempre in casa per ciò che finisce di rado, come farina e spezie, o In casa ora per i freschi.';

  @override
  String get faqPantryStep4Title => 'In casa ora e Sempre in casa';

  @override
  String get faqPantryStep4Desc => 'In casa ora è quello che hai questa settimana, con il giorno in cui l\'hai aggiunto. Tocca la puntina per spostarlo in Sempre in casa, o il fiocco di neve quando va nel freezer.';

  @override
  String get faqPantryStep4Tip => 'Ciò che è in Sempre in casa non conta mai come mancante, quindi le ricette che lo usano possono essere pronte.';

  @override
  String get faqPantryStep5Title => 'Dopo la spesa';

  @override
  String get faqPantryStep5Desc => 'Tocca Svuota tutto e rispondi Sì, poi aggiungi quello che hai comprato. La lista Sempre in casa resta com\'è.';

  @override
  String get faqPantryStep6Title => 'Hai ancora questi?';

  @override
  String get faqPantryStep6Desc => 'Dopo un po\' l\'app chiede dei freschi: circa 3 giorni per la carne, una settimana per quasi tutte le verdure. Tocca Tieni se lo hai ancora, o rimuovilo. I surgelati durano circa 6 mesi.';

  @override
  String get faqPantryStep7Title => 'Scopri cosa puoi cucinare';

  @override
  String get faqPantryStep7Desc => 'Cosa posso cucinare? mostra le tue ricette, prima quelle che puoi fare subito. Tocca Aggiungi ciò che manca per metterli nella lista della spesa.';

  @override
  String get faqPantryQTitle => 'Che differenza c\'è tra In casa ora e Sempre in casa?';

  @override
  String get faqPantryQSubtitle => 'Le due liste della dispensa';

  @override
  String get faqPantryQAnswer => 'In casa ora è il cibo che si consuma, come latte, uova e carne. L\'app ne chiede dopo un po\', e dopo la spesa puoi svuotare tutto. Sempre in casa è per ciò che finisce di rado, come sale, farina, spezie e olio. Non conta mai come mancante e non viene mai svuotato.';

  @override
  String get pantryHowItWorks => 'Come funziona';

  @override
  String get shoppingPutAway => 'Metti via';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli messi in dispensa',
      one: '1 articolo messo in dispensa',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Togli dalla lista';

  @override
  String get shoppingPutAwayNothing => 'Niente di spuntato va in dispensa';

  @override
  String get guidesTipTitle => 'Sei nuovo?';

  @override
  String get guidesTipBody => 'Brevi guide con immagini mostrano come funziona tutto.';

  @override
  String get guidesTipOpen => 'Vedi le guide';

  @override
  String get faqPlanTitle => 'Come pianificare la settimana e fare la spesa';

  @override
  String get faqPlanSubtitle => 'Pianifica i pasti, fai la lista, metti via la spesa';

  @override
  String get faqPlanStep1Title => 'Apri il Pianificatore';

  @override
  String get faqPlanStep1Desc => 'Tocca Pianificatore in basso. Scegli un giorno in alto, poi tocca Aggiungi pasto.';

  @override
  String get faqPlanStep2Title => 'Scegli il pasto e le persone';

  @override
  String get faqPlanStep2Desc => 'Scegli colazione, pranzo o cena e per quante persone cucini, poi tocca una ricetta. La lista della spesa segue il numero di persone.';

  @override
  String get faqPlanStep3Title => 'La settimana a colpo d\'occhio';

  @override
  String get faqPlanStep3Desc => 'I pasti pianificati compaiono nel loro giorno con il numero di porzioni. Toccane uno per aprire la ricetta.';

  @override
  String get faqPlanStep4Title => 'Fai la lista della spesa';

  @override
  String get faqPlanStep4Desc => 'Tocca Spesa. C\'è tutto ciò che serve alle ricette, e ciò che è già in dispensa resta senza spunta. Tocca Rivedi e aggiungi.';

  @override
  String get faqPlanStep4Tip => 'Tieni aggiornata la dispensa e la lista della spesa si accorcia da sola.';

  @override
  String get faqPlanStep5Title => 'Fai la spesa';

  @override
  String get faqPlanStep5Desc => 'La lista è ordinata per reparto. Tocca il cerchio accanto a un articolo quando è nel carrello.';

  @override
  String get faqPlanStep6Title => 'Metti via';

  @override
  String get faqPlanStep6Desc => 'A casa, tocca Metti via sopra gli articoli spuntati. Il cibo va in dispensa con la data di oggi.';

  @override
  String get faqPlanStep7Title => 'Svuota la lista';

  @override
  String get faqPlanStep7Desc => 'Tocca Togli dalla lista nel messaggio per togliere gli articoli spuntati, oppure eliminali più tardi.';

  @override
  String get faqCommTitle => 'Come avere libri di ricette dalla community';

  @override
  String get faqCommSubtitle => 'Scarica libri di ricette gratis e condividi i tuoi';

  @override
  String get faqCommStep1Title => 'Apri Community';

  @override
  String get faqCommStep1Desc => 'Tocca Community in basso, poi Libri di ricette per vedere libri interi invece di singole ricette.';

  @override
  String get faqCommStep2Title => 'Scarica un libro';

  @override
  String get faqCommStep2Desc => 'Apri un libro e tocca Scarica tutte le ricette. Tocca Seleziona ricette singole se ne vuoi solo alcune.';

  @override
  String get faqCommStep2Tip => 'Quando l\'autore migliora un libro che hai scaricato, l\'app ti offre la nuova versione e mantiene le tue modifiche.';

  @override
  String get faqCommStep3Title => 'Scegli dove va';

  @override
  String get faqCommStep3Desc => 'Tocca la freccia accanto al download per salvarlo come Nuovo libro di ricette o aggiungerlo a un Libro esistente.';

  @override
  String get faqCommStep4Title => 'Guarda prima di scaricare';

  @override
  String get faqCommStep4Desc => 'Tocca una ricetta per un\'occhiata veloce, o Vedi ricetta completa per vederla tutta.';

  @override
  String get faqCommStep5Title => 'Condividi i tuoi';

  @override
  String get faqCommStep5Desc => 'Tocca Pubblica per condividere un tuo libro o ricetta con tutti. Devi aver effettuato l\'accesso.';

  @override
  String get bulkNutritionAction => 'Calcola valori nutrizionali';

  @override
  String get bulkNutritionCookbookSubtitle => 'Completa i valori nutrizionali delle ricette di questo ricettario';

  @override
  String get bulkNutritionAllCookbooks => 'Tutti i tuoi ricettari';

  @override
  String get bulkNutritionLibraryTitle => 'Calcola i valori nutrizionali di tutte le ricette';

  @override
  String get bulkNutritionLibrarySubtitle => 'Completa i valori nutrizionali in tutti i tuoi ricettari';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette non hanno ancora valori nutrizionali',
      one: '1 ricetta non ha ancora valori nutrizionali',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette hanno già valori nutrizionali',
      one: '1 ricetta ha già valori nutrizionali',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count di queste sono state inserite a mano o sono arrivate con la ricetta',
      one: '1 di queste è stata inserita a mano o è arrivata con la ricetta',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'Non ci sono ricette da calcolare.';

  @override
  String get bulkNutritionOnlyMissing => 'Solo ricette senza valori nutrizionali';

  @override
  String get bulkNutritionOnlyMissingHint => 'I valori già presenti restano come sono.';

  @override
  String get bulkNutritionAll => 'Tutte le ricette';

  @override
  String get bulkNutritionAllHint => 'Ricalcola ogni ricetta e sostituisce i suoi valori nutrizionali, anche quelli inseriti a mano.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Calcolo della ricetta $current di $total';
  }

  @override
  String get bulkNutritionStop => 'Interrompi';

  @override
  String get bulkNutritionStopped => 'Interrotto. Le ricette calcolate finora sono salvate.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette calcolate',
      one: '1 ricetta calcolata',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette saltate',
      one: '1 ricetta saltata',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Comprese $count sottoricette di altri ricettari',
      one: 'Compresa 1 sottoricetta di un altro ricettario',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count ricette è stato riconosciuto meno del 70% degli ingredienti',
      one: 'In 1 ricetta è stato riconosciuto meno del 70% degli ingredienti',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile calcolare $count ricette',
      one: 'Non è stato possibile calcolare 1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'Nessun ingrediente';

  @override
  String get bulkNutritionNoMatch => 'Nessun ingrediente riconosciuto';

  @override
  String get pressBackAgainToExit => 'Premi di nuovo Indietro per uscire';

  @override
  String get mealPlanNextWeekend => 'Prossimo fine settimana';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Già nel piano dei pasti: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'Vedi ricetta completa';

  @override
  String plannerDateRange(String start, String end) {
    return 'Dal $start al $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'Questo eliminerà tutti i pasti pianificati dal $start al $end. Non si può annullare.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Questa lista è condivisa con $count persone. Eliminandola, la sincronizzazione si interrompe per tutti.',
      one: 'Questa lista è condivisa con 1 persona. Eliminandola, la sincronizzazione si interrompe per tutti.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'Dalla tua dispensa: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Ferma il timer';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Avvia un timer di $duration';
  }

  @override
  String durationSeconds(int count) {
    return '$count s';
  }

  @override
  String get notifChannelCookingTimers => 'Timer di cucina';

  @override
  String get notifChannelCookingTimersDesc => 'Quando finisce un timer della modalità cucina';

  @override
  String get communityFollowFailed => 'Impossibile aggiornare chi segui. Controlla la connessione e riprova.';

  @override
  String get communityPublishPhotosUnsupported => 'Alcune foto sono in un formato che questo dispositivo non sa leggere (come HEIC) e sono state escluse da:';

  @override
  String get communityPublishIncludeNotes => 'Includi le mie note';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Pubblica le note che hai scritto su ogni ricetta. Le tue valutazioni a stelle non vengono mai pubblicate.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Ognuna riceve le ricette dal suo libro su questo dispositivo. Le foto vanno solo a quelle pubblicate con foto, e le tue note solo dove hai scelto di includerle. Valutazioni e download vengono mantenuti.';

  @override
  String get communityRepublishDetailsNotSaved => 'Le ricette sono state aggiornate, ma il nuovo titolo, la descrizione o i tag non sono stati salvati. Riprova da Le mie pubblicazioni.';

  @override
  String get communityRepublishDetailsUnavailable => 'Non è stato possibile caricare titolo, descrizione e tag della pubblicazione, quindi restano come sono. Le ricette vengono comunque aggiornate.';

  @override
  String get communitySaveRecipeFailed => 'Impossibile salvare la ricetta. Controlla la connessione e riprova.';

  @override
  String get communityRecipeNoLongerAvailable => 'Questa ricetta non è più disponibile nella Community.';

  @override
  String get communityLoadFailed => 'Impossibile caricare. Controlla la connessione e riprova.';

  @override
  String get cookbookUpdateSourceGone => 'Questo ricettario non è più disponibile nella Community, quindi non c\'è nulla da aggiornare. La tua copia resta com\'è.';

  @override
  String get communityDownloadSelectionChanged => 'Il creatore ha appena modificato questo ricettario. Controlla la selezione e riprova.';

  @override
  String get communityReportFailed => 'Impossibile inviare la segnalazione. Controlla la connessione e riprova.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il link non include $count foto che impiegavano troppo a caricarsi.',
      one: 'Il link non include 1 foto che impiegava troppo a caricarsi.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'Impossibile creare il link';

  @override
  String get shareLinkFailedBody => 'Controlla la connessione e riprova, oppure condividi la ricetta come testo.';

  @override
  String get shareLinkShareAsText => 'Condividi come testo';

  @override
  String get shareCookbookTooLarge => 'Questo ricettario è troppo grande per un link monouso. Condividi le ricette una alla volta o pubblica il ricettario nella Community.';

  @override
  String get nutriSheetAmountNotWeighed => 'verifica la quantità';

  @override
  String get nutriSheetLookupFailed => 'Ricerca non riuscita';

  @override
  String get fileImportEmpty => 'Questo file è vuoto.';

  @override
  String get fileImportUnsupported => 'Questo tipo di file non è supportato.';

  @override
  String get fileImportNotText => 'Questo file è danneggiato o non è un file di testo.';

  @override
  String get fileImportRichText => 'Questo documento non contiene testo. Salva la ricetta come testo semplice e riprova.';

  @override
  String get fileImportUnknownXml => 'Questo file XML non è un\'esportazione di ricette che l\'app può leggere.';

  @override
  String get fileImportDamagedZip => 'Questo file ZIP è danneggiato o incompleto. Esportalo di nuovo e riprova.';

  @override
  String get fileImportOwnBackup => 'Questo è un backup di Recipe Spellbook. Ripristinalo da Impostazioni, Importa dati.';

  @override
  String fileImportDamaged(String app) {
    return 'Questo file di $app è danneggiato o incompleto. Esportalo di nuovo e riprova.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'Questo file non contiene ricette di $app.';
  }

  @override
  String get fileImportTooLarge => 'Una volta estratto, questo file supera ciò che l\'app può leggere in una volta. Esporta meno ricette alla volta e riprova.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, ricetta $number';
  }

  @override
  String get aiImportPasteFirst => 'Prima incolla o carica la risposta dell\'IA.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette importate.',
      one: '$count ricetta importata.',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Ricetta $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'Nessuna ricetta trovata. La risposta deve contenere almeno una ricetta.';

  @override
  String get aiImportErrInvalidJson => 'Questo non è un JSON di ricetta valido. Controlla di aver copiato tutta la risposta.';

  @override
  String get aiImportErrCutOff => 'Una parentesi viene aperta e mai chiusa. La risposta potrebbe essere stata troncata.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '\"$field\" si trova fuori dalle parentesi di una ricetta. Forse manca una parentesi o una virgoletta, oppure è un commento da togliere.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'Impossibile leggere il blocco $block di $count. Forse manca una parentesi o una virgoletta.';
  }

  @override
  String get aiImportErrMissingTitle => 'Manca il campo \"title\".';

  @override
  String get aiImportErrMissingIngredients => 'Manca l\'elenco \"ingredients\".';

  @override
  String get aiImportErrNoIngredients => 'L\'elenco \"ingredients\" è vuoto. Una ricetta deve avere almeno un ingrediente.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'L\'ingrediente $number non è un oggetto valido.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'L\'ingrediente $number non ha \"name\".';
  }

  @override
  String get aiImportErrMissingSteps => 'Manca l\'elenco \"steps\".';

  @override
  String get aiImportErrNoSteps => 'L\'elenco \"steps\" è vuoto. Una ricetta deve avere almeno un passaggio.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'Il passaggio $number non è un oggetto valido.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'Il passaggio $number non ha \"instruction\".';
  }

  @override
  String get barcodeDataSource => 'Dati da Open Food Facts (forniti dalla community)';

  @override
  String barcodeDataUpdated(String date) {
    return 'aggiornato: $date';
  }

  @override
  String get barcodeRecordIncomplete => 'Questa scheda sembra incompleta. Alcuni dati potrebbero mancare o non essere aggiornati.';

  @override
  String get importGuidePopularTag => 'POPOLARE';

  @override
  String get importGuideOpenInApp => 'Apri in Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Controlla e importa';

  @override
  String get importGuideExportRecipes => 'Esporta le ricette';

  @override
  String importGuideOpenApp(String app) {
    return 'Apri $app';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Esporta come $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Vai su $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Apri Recipe Spellbook, tocca +, scegli \"Importa un file\" e seleziona il file $file.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Apri $app e vai nelle Impostazioni.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Accedi alla tua istanza di $app da un computer.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Importa tutte le ricette da Paprika 3 con le foto';

  @override
  String get importGuidePaprikaStep1 => 'Apri Paprika 3 sul tuo dispositivo. Vai nelle Impostazioni o nel menu File.';

  @override
  String get importGuidePaprikaStep2Title => 'Esporta tutte le ricette';

  @override
  String get importGuidePaprikaStep2 => 'Tocca \"Export\" e scegli \"Paprika Export Format\" (.paprikarecipes). Viene creato un file con tutte le tue ricette e foto.';

  @override
  String get importGuidePaprikaStep2Tip => 'Su iOS/Android: Impostazioni > Export. Su computer: File > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Visualizza l\'anteprima delle ricette, deseleziona quelle che non vuoi e tocca Importa. Le foto vengono incluse automaticamente.';

  @override
  String get importGuideMelaSubtitle => 'Importa ricette dal gestore di ricette Mela';

  @override
  String get importGuideMelaStep2 => 'Tocca \"Export\" e scegli di esportare tutte le ricette. Viene creato un file .melarecipes.';

  @override
  String get importGuideMelaStep2Tip => 'Puoi anche condividere singole ricette come file .melarecipe.';

  @override
  String get importGuideMelaStep4 => 'Visualizza l\'anteprima e importa le ricette. Le categorie diventano tag.';

  @override
  String get importGuideCroutonSubtitle => 'Importa ricette dall\'app Crouton';

  @override
  String get importGuideCroutonStep2Title => 'Esporta i dati';

  @override
  String get importGuideCroutonStep2 => 'Tocca \"Export\" per creare un file .crumb con tutte le tue ricette.';

  @override
  String get importGuideCroutonStep4 => 'Visualizza l\'anteprima delle ricette e importale. Le sezioni degli ingredienti vengono mantenute.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Importa da Recipe Keeper (ZIP o HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Apri Recipe Keeper e vai in Impostazioni > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Scegli \"Export as ZIP\" o \"Export as HTML\". Il formato ZIP include le foto.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'Si consiglia l\'esportazione ZIP. Include tutte le foto delle ricette.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Apri Recipe Spellbook, tocca +, scegli \"Importa un file\" e seleziona il file ZIP / HTML.';

  @override
  String get importGuideRecipeKeeperStep4 => 'Tutte le ricette vengono rilevate automaticamente. Controllale e importale con le foto.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Importa dall\'esportazione HTML di CopyMeThat';

  @override
  String get importGuideCopyMeThatStep1 => 'Accedi a CopyMeThat.com dal computer.';

  @override
  String get importGuideCopyMeThatStep2 => 'Vai in Settings > Export e scarica il file HTML con tutte le tue ricette.';

  @override
  String get importGuideCopyMeThatStep4 => 'Tutte le ricette del file HTML vengono lette e sono pronte da importare.';

  @override
  String get importGuideMealieSubtitle => 'Importa da Mealie, il gestore di ricette self-hosted';

  @override
  String get importGuideMealieStep2 => 'Vai in Admin > Backups e crea un nuovo backup. Scarica l\'esportazione JSON.';

  @override
  String get importGuideMealieStep2Tip => 'Puoi anche esportare singole ricette in JSON dalla pagina della ricetta.';

  @override
  String get importGuideMealieStep4 => 'I dati delle ricette di Mealie sono ben strutturati. Tutti i campi vengono importati con precisione.';

  @override
  String get importGuideTandoorSubtitle => 'Importa da Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Vai in Admin > Export. Seleziona le ricette e scaricale in JSON.';

  @override
  String get importGuideTandoorStep4 => 'Parole chiave e dettagli degli ingredienti vengono mantenuti. Controlla e importa.';

  @override
  String get importGuideCookmateSubtitle => 'Importa dall\'esportazione .mcb di Cookmate';

  @override
  String get importGuideCookmateStep1 => 'Apri Cookmate (prima \"My CookBook\") e vai nelle Impostazioni.';

  @override
  String get importGuideCookmateStep2 => 'Tocca Export e scegli il formato .mcb. Include ricette e foto.';

  @override
  String get importGuideCookmateStep4 => 'Tutte le ricette vengono importate con categorie e foto.';

  @override
  String get importGuidePlanToEatSubtitle => 'Importa dall\'esportazione CSV di Plan to Eat';

  @override
  String get importGuidePlanToEatStep1 => 'Accedi al tuo account Plan to Eat da un computer.';

  @override
  String get importGuidePlanToEatStep2 => 'Vai in Settings > Export Data e scarica le ricette come file CSV.';

  @override
  String get importGuidePlanToEatStep4 => 'Tutte le colonne vengono lette: titolo, ingredienti, procedimento, tag, tempi e altro.';

  @override
  String get importGuideMasterCookSubtitle => 'Importa file .mxp di MasterCook';

  @override
  String get importGuideMasterCookStep1 => 'Apri MasterCook e seleziona le ricette da esportare.';

  @override
  String get importGuideMasterCookStep2 => 'Vai in File > Export e scegli il formato .mxp.';

  @override
  String get importGuideMasterCookStep4 => 'La formattazione a larghezza fissa viene letta automaticamente. Controlla e importa le ricette.';

  @override
  String get importGuideMealMasterSubtitle => 'Importa file .mmf di Meal-Master';

  @override
  String get importGuideMealMasterStep1Title => 'Trova i tuoi file';

  @override
  String get importGuideMealMasterStep1 => 'Trova i file .mmf o .mk di Meal-Master sul tuo computer.';

  @override
  String get importGuideMealMasterStep2Tip => 'Un file Meal-Master può contenere centinaia di ricette.';

  @override
  String get importGuideMealMasterStep3 => 'Tutte le ricette del file vengono lette. Gli ingredienti su due colonne sono supportati.';

  @override
  String get importGuideCooklangSubtitle => 'Importa file di ricette .cook di Cooklang';

  @override
  String get importGuideCooklangStep1Title => 'Trova i tuoi file .cook';

  @override
  String get importGuideCooklangStep1 => 'Trova i file di ricette Cooklang. Sono file di testo semplice con estensione .cook.';

  @override
  String get importGuideCooklangStep2Tip => 'I marcatori Cooklang (@ingredienti, #utensili, ~timer) vengono letti automaticamente.';

  @override
  String get importGuideCooklangStep3 => 'Gli ingredienti vengono estratti dai marcatori e i passaggi diventano testo leggibile.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Importa file .fdx di Living Cookbook';

  @override
  String get importGuideLivingCookbookStep1 => 'Apri Living Cookbook e vai in File > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Scegli il formato FDX (Food Data Exchange) ed esporta le ricette.';

  @override
  String get importGuideLivingCookbookStep4 => 'I dati XML diventano ricette strutturate con ingredienti e procedimento.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Importa dall\'esportazione JSON di Samsung Food';

  @override
  String get importGuideSamsungFoodStep1Title => 'Richiedi i tuoi dati';

  @override
  String get importGuideSamsungFoodStep1 => 'Apri l\'app o il sito di Samsung Food e vai in Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Scarica l\'esportazione';

  @override
  String get importGuideSamsungFoodStep2 => 'Riceverai un link per il download (può richiedere un po\' di tempo). Scarica il file JSON.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'Se prima usavi Whisk, il formato è lo stesso.';

  @override
  String get importGuideSamsungFoodStep4 => 'I dati delle ricette di Samsung Food vengono letti e sono pronti da importare.';

  @override
  String get communityPublishDailyLimitReached => 'Hai raggiunto il limite giornaliero di caricamento foto. Riprova domani.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Il server non ha conservato $count foto, quindi sono state escluse. Verranno inviate di nuovo al prossimo aggiornamento.',
      one: 'Il server non ha conservato 1 foto, quindi è stata esclusa. Verrà inviata di nuovo al prossimo aggiornamento.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'Nessun file selezionato.';

  @override
  String get backupRestoreTooLarge => 'Questo backup, una volta estratto, supera quanto l\'app può gestire, quindi non è stato importato nulla. Potrebbe essere danneggiato.';

  @override
  String get backupRestoreNothing => 'Niente da importare.';

  @override
  String backupRestoreImported(String items) {
    return 'Importato: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricettari',
      one: '1 ricettario',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette',
      one: '1 ricetta',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count liste della spesa',
      one: '1 lista della spesa',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti pianificati',
      one: '1 pasto pianificato',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tag',
      one: '1 tag',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '($count duplicati saltati)',
      one: '(1 duplicato saltato)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Esportazione di Recipe Spellbook ($count ricette)',
      one: 'Esportazione di Recipe Spellbook (1 ricetta)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Non trasformato';

  @override
  String get barcodeNovaProcessedIngredients => 'Ingredienti trasformati';

  @override
  String get barcodeNovaProcessedFood => 'Alimento trasformato';

  @override
  String get barcodeNovaUltraProcessed => 'Ultra-trasformato';

  @override
  String get barcodeScoreUnknown => 'Sconosciuto';

  @override
  String get barcodeNutriScoreExcellent => 'Eccellente';

  @override
  String get barcodeNutriScoreGood => 'Buono';

  @override
  String get barcodeNutriScoreAverage => 'Nella media';

  @override
  String get barcodeNutriScorePoor => 'Scarso';

  @override
  String get barcodeNutriScoreBad => 'Pessimo';

  @override
  String get barcodeAdditives => 'Additivi';

  @override
  String barcodeAdditivesFound(int count) {
    return 'Trovati: $count';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return 'Attenzione: $count';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return 'Moderato: $count';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'Non presente nel database';

  @override
  String get shoppingSharedCanTick => 'Lista condivisa: puoi spuntare gli articoli, ma non aggiungerli o rimuoverli';

  @override
  String get shoppingSharedViewOnly => 'Lista condivisa: sola lettura';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli importati',
      one: '1 articolo importato',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'Questo file non è una lista della spesa esportata da Recipe Spellbook.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts e oltre 1.500 altri negozi';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter e altri';

  @override
  String get webImportBlocked => 'Il sito ha bloccato la nostra richiesta. Copia invece il testo della ricetta e incollalo.';

  @override
  String get webImportRateLimited => 'Il sito sta rifiutando le richieste per ora. Riprova tra un minuto.';

  @override
  String webImportSiteError(int code) {
    return 'Il sito ha dei problemi in questo momento (HTTP $code). Riprova più tardi.';
  }

  @override
  String webImportHttpError(int code) {
    return 'Impossibile caricare la pagina (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'Nessuna ricetta trovata: quel link è un PDF, non una pagina web.',
        'image': 'Nessuna ricetta trovata: quel link è un\'immagine, non una pagina web.',
        'video': 'Nessuna ricetta trovata: quel link è un video, non una pagina web.',
        'audio': 'Nessuna ricetta trovata: quel link è un file audio, non una pagina web.',
        'zip': 'Nessuna ricetta trovata: quel link è un file ZIP, non una pagina web.',
        'other': 'Nessuna ricetta trovata: quel link è un file, non una pagina web.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'Nessuna ricetta trovata: quella pagina è troppo grande da leggere.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'Quella pagina usa una codifica del testo ($charset) che l\'app non sa leggere.';
  }

  @override
  String get webImportNoRecipeInVideo => 'Nessuna ricetta trovata nella descrizione di quel video.';

  @override
  String get webImportTimedOut => 'Il sito ha impiegato troppo tempo a rispondere. Riprova più tardi.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'Facoltativo: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette di $cookbook li usano',
      one: '1 ricetta di $cookbook li usa',
      zero: 'Nessuna ricetta di $cookbook li usa ancora',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Schermata Home';

  @override
  String get settingsHomeScreenSubtitle => 'Scegli cosa mostrare nella Home';

  @override
  String get homeSettingsIntro => 'Disattiva ciò che non usi per tenere la Home in ordine. Il saluto, la barra di ricerca e il pulsante per aggiungere restano sempre.';

  @override
  String get homeSettingsGroupPlanning => 'Pianificazione';

  @override
  String get homeSettingsGroupTips => 'Suggerimenti e promemoria';

  @override
  String get homeSectionLibraryChips => 'Scorciatoie della raccolta';

  @override
  String get homeSectionLibraryChipsDesc => 'Tutte le ricette, Preferiti e Ricettari sotto la barra di ricerca';

  @override
  String get homeSectionNextSevenDaysDesc => 'I pasti pianificati per la settimana';

  @override
  String get homeSectionShoppingList => 'Lista della spesa';

  @override
  String get homeSectionShoppingListDesc => 'Quanto resta da comprare';

  @override
  String get homeSectionWhatCanIMakeDesc => 'Quante ricette copre la tua dispensa';

  @override
  String get homeSectionDinnerDesc => 'Qualche idea per cena, ognuna con il suo motivo';

  @override
  String get homeSectionJumpBackInDesc => 'Pasti di oggi, ricette fissate e viste di recente';

  @override
  String get homeSectionFavoritesDesc => 'Le tue ricette preferite in fila';

  @override
  String get homeSectionBrowse => 'Portate e categorie';

  @override
  String get homeSectionBrowseDesc => 'Sfoglia il ricettario per portata e categoria';

  @override
  String get homeSectionCookbooksDesc => 'Lo scaffale dei ricettari, per cambiare con un tocco';

  @override
  String get homeSectionCravingDesc => 'Suggerisce una ricetta secondo la tua voglia';

  @override
  String get homeSectionGuides => 'Suggerimento sulle guide';

  @override
  String get homeSectionGuidesDesc => 'Sei nuovo? Una scheda con le guide, finché non la chiudi';

  @override
  String get homeSectionBackup => 'Promemoria di backup';

  @override
  String get homeSectionBackupDesc => 'Un promemoria quando la sincronizzazione cloud è disattivata e le ricette non hanno un backup';

  @override
  String get homeSectionCookbookUpdates => 'Aggiornamenti dei ricettari';

  @override
  String get homeSectionCookbookUpdatesDesc => 'Un avviso quando un ricettario della Community ha un aggiornamento';

  @override
  String get homeJumpBackInMeals => 'Pasti pianificati per oggi';

  @override
  String get homeJumpBackInPinned => 'Ricette fissate';

  @override
  String get homeJumpBackInRecent => 'Ricette viste di recente';

  @override
  String get homeJumpBackInRecentCount => 'Quante ricette recenti mostrare';

  @override
  String get homeEditHomeScreen => 'Modifica la Home';

  @override
  String get homeAllSectionsHidden => 'Tutte le sezioni della Home sono disattivate.';

  @override
  String get cookbookPdfAction => 'Stampa o salva come PDF';

  @override
  String get cookbookPdfSubtitle => 'Copertina, indice e tutte le ricette, pronto da stampare o condividere';

  @override
  String get cookbookPdfIncludePhotos => 'Includi le foto';

  @override
  String get cookbookPdfPhotosHint => 'Senza foto il file è più leggero e usa meno inchiostro.';

  @override
  String get cookbookPdfPageSize => 'Formato pagina';

  @override
  String get cookbookPdfLetter => 'Lettera US';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Crea PDF';

  @override
  String get cookbookPdfPreparing => 'Preparazione delle ricette';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Aggiunta della ricetta $current di $total';
  }

  @override
  String get cookbookPdfFinishing => 'Composizione delle pagine';

  @override
  String get cookbookPdfReady => 'Il tuo PDF è pronto';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pagine',
      one: '1 pagina',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile aggiungere $count ricette.',
      one: 'Non è stato possibile aggiungere 1 ricetta.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'Impossibile creare il PDF. Riprova.';

  @override
  String get cookbookPdfNoRecipes => 'Questo ricettario non ha ancora ricette.';

  @override
  String get cookbookPdfContents => 'Indice';

  @override
  String get cookbookPdfOtherRecipes => 'Altre ricette';

  @override
  String printLabelServes(String servings) {
    return 'Porzioni: $servings';
  }

  @override
  String get prepRemindersName => 'Promemoria di preparazione';

  @override
  String get prepRemindersDesc => 'La sera prima di un pasto in programma: cosa togliere dal congelatore, mettere in ammollo o marinare';

  @override
  String get prepReminderTitle => 'Da preparare per domani';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Per $recipe: togli dal congelatore $items.';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Per $recipe: metti in ammollo $items.';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Per $recipe: metti a marinare $items.';
  }

  @override
  String prepReminderAhead(String recipe) {
    return 'Per $recipe serve una preparazione in anticipo. Dai un\'occhiata alla ricetta stasera.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items e $last';
  }

  @override
  String prepReminderMore(int count) {
    return '+$count altri';
  }

  @override
  String get prepReminderTime => 'Ora del promemoria';

  @override
  String get plannerPrepAhead => 'Da preparare il giorno prima';

  @override
  String get translateRecipe => 'Traduci ricetta';

  @override
  String translateToLanguage(String language) {
    return 'Traduci in $language';
  }

  @override
  String get translatingRecipe => 'Traduzione...';

  @override
  String translatedToLanguage(String language) {
    return 'Tradotto in $language';
  }

  @override
  String get showOriginal => 'Mostra originale';

  @override
  String get chooseLanguage => 'Scegli lingua';

  @override
  String get saveTranslation => 'Salva traduzione';

  @override
  String get saveTranslationConfirmTitle => 'Salvare la traduzione?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'La ricetta nella tua libreria passa alla traduzione ($language). Il testo originale viene conservato e puoi tornare indietro.';
  }

  @override
  String get translationSaved => 'Traduzione salvata nella ricetta';

  @override
  String get translationFailed => 'Impossibile tradurre la ricetta. Controlla la connessione e riprova.';

  @override
  String recipeTimePrep(String time) {
    return '$time di preparazione';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time di cottura';
  }

  @override
  String get cookingNextStep => 'Passo successivo';

  @override
  String cookingUpNext(String step) {
    return 'Poi: $step';
  }

  @override
  String get homeChangeMeal => 'Cambia pasto';

  @override
  String get homeStartCooking => 'Cucina';

  @override
  String get yesterday => 'Ieri';

  @override
  String get browseShowEmpty => 'Mostra quelle vuote';

  @override
  String get browseHideEmpty => 'Nascondi quelle vuote';

  @override
  String get uncategorizedHint => 'Tocca un suggerimento per classificare una ricetta.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, aperto ora';
  }

  @override
  String get searchInPantry => 'Nella mia dispensa';

  @override
  String get addSheetPhoto => 'Scansiona una pagina o una foto';

  @override
  String get addSheetPhotoSub => 'Stampata o scritta a mano';

  @override
  String get addSheetText => 'Incolla il testo della ricetta';

  @override
  String get addSheetTextSub => 'Da note, email o chat';

  @override
  String get addSheetFile => 'Importa un file';

  @override
  String get addSheetFileSub => 'Da un\'altra app di ricette o da un backup';

  @override
  String get addSheetWrite => 'Scrivila tu';

  @override
  String get addSheetPaste => 'Incolla';

  @override
  String get editChangePhoto => 'Cambia foto';

  @override
  String get editChangeCover => 'Cambia copertina';

  @override
  String get addBarIngredient => 'Ingrediente';

  @override
  String get addBarStep => 'Passaggio';

  @override
  String get stepPhoto => 'Foto';

  @override
  String get editAllAsText => 'Modifica tutto come testo';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString follower',
      one: '1 follower',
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
      other: 'valutato $rating da $countString persone',
      one: 'valutato $rating da 1 persona',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Valutazione: $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString pubblicazioni, $saves in totale',
      one: '1 pubblicazione, $saves in totale',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Pubblica le ultime modifiche';

  @override
  String get communityChooseSome => 'Scegline alcune';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Salva tutte le $count ricette',
      one: 'Salva questa ricetta',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Salva nelle mie ricette';

  @override
  String communityPublishStep(int current, int total) {
    return 'Passaggio $current di $total.';
  }

  @override
  String get communityPublishPick => 'Scegli un ricettario da condividere.';

  @override
  String get communityPublishCheck => 'Controlla come apparirà.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, pronto da pubblicare';
  }

  @override
  String get communityNeedsMore => 'Servono altre ricette';

  @override
  String communityNeedsMoreHint(int count) {
    return 'Un ricettario ne richiede almeno $count.';
  }

  @override
  String communityAddMore(int count) {
    return 'Aggiungine $count';
  }

  @override
  String get communityPublishSnapshot => 'Gli altri ricevono una copia com’è oggi. Potrai pubblicare le modifiche in seguito.';

  @override
  String get settingsGroupLook => 'Aspetto e testo';

  @override
  String get settingsGroupLookSub => 'Tema, dimensione del testo, lingua';

  @override
  String get settingsGroupRecipesSub => 'Unità, ingredienti, valori nutrizionali';

  @override
  String get settingsGroupPlanningSub => 'Reparti, dispensa, promemoria';

  @override
  String get settingsGroupLabels => 'Tag e categorie';

  @override
  String get settingsGroupLabelsSub => 'Come sono ordinate le ricette';

  @override
  String get settingsGroupData => 'Backup e dati';

  @override
  String get settingsGroupDataSub => 'Esporta, trasferisci, cestino';

  @override
  String get settingsAllergiesNone => 'Nessuna';

  @override
  String get convertUnitsSub => 'Quando una ricetta usa l’altro sistema';

  @override
  String get importUpdateTitle => 'Importa e aggiorna gli esistenti';

  @override
  String get importUpdateSub => 'Aggiorna i ricettari e le ricette corrispondenti e aggiunge i nuovi';

  @override
  String get getPremium => 'Ottieni Premium';

  @override
  String get premiumOnceNote => 'Un solo pagamento, nessun abbonamento';

  @override
  String get premiumPitch => 'Premium sincronizza le tue ricette su ogni dispositivo e le condivide con la famiglia.';

  @override
  String get trashIntro => 'Le ricette vengono eliminate per sempre allo scadere del tempo.';

  @override
  String get allergyIntro => 'Scegli cosa evitare. Le ricette che lo contengono mostrano un avviso.';

  @override
  String get allergyCheckLabel => 'Gli avvisi leggono i nomi degli ingredienti e possono sfuggire qualcosa. Controlla sempre l’etichetta.';

  @override
  String get themeOthers => 'Altri temi';

  @override
  String get themeMakeOwn => 'Crea il tuo tema';

  @override
  String get themeMatchDevice => 'Come il dispositivo';

  @override
  String get moreBringIn => 'Porta qui le ricette';

  @override
  String get moreSharingHelp => 'Condivisione e aiuto';

  @override
  String get substitutionsShort => 'Sostituzioni';

  @override
  String get aboutWhatsNew => 'Novità';

  @override
  String get autoConvertTitle => 'Converti le unità per me';

  @override
  String get restoreAPurchase => 'Ripristina un acquisto';

  @override
  String get accountFollowersRow => 'Follower';

  @override
  String get premiumHeadline => 'Le tue ricette, su ogni dispositivo';

  @override
  String premiumPayOnce(String price) {
    return 'Paghi $price una volta sola. Nessun abbonamento.';
  }

  @override
  String get premiumFreeStays => 'Le ricette illimitate restano gratuite in ogni caso.';

  @override
  String get familyHeadline => 'Una cucina, il telefono di tutti';

  @override
  String get familyPitch => 'Fino a 30 persone. Tutto resta aggiornato.';

  @override
  String get familyPitchCookbooks => 'Ricettari condivisi';

  @override
  String get familyPitchList => 'Un\'unica lista della spesa';

  @override
  String get familyPitchPlan => 'Lo stesso piano dei pasti';

  @override
  String get familyHaveCode => 'Ho un codice';

  @override
  String get familyStart => 'Crea una famiglia';

  @override
  String get familyOwnerWord => 'Proprietario';

  @override
  String get helpSearchHint => 'Con cosa ti serve aiuto?';

  @override
  String get helpGetInTouch => 'Contattaci';

  @override
  String get helpEmailUs => 'Scrivici';

  @override
  String get helpReportProblem => 'Segnala un problema';

  @override
  String get helpSuggest => 'Suggerisci qualcosa';

  @override
  String get helpSeeAll => 'Vedi tutte le domande';

  @override
  String get helpImportSocial => 'Importa da Instagram o TikTok';

  @override
  String get helpMoveDevice => 'Sposta le ricette su un nuovo telefono';

  @override
  String get transferMoveTitle => 'Passa a un altro dispositivo';

  @override
  String get transferOnceNote => 'Copia una volta le tue ricette, i ricettari e i piani dei pasti.';

  @override
  String get transferThisHas => 'Questo dispositivo ha le mie ricette';

  @override
  String get transferThisHasSub => 'Mostra un codice per l\'altro';

  @override
  String get transferThisNew => 'Questo è il nuovo dispositivo';

  @override
  String get transferThisNewSub => 'Inserisci il codice o scansionalo';

  @override
  String get transferThisNewSubTyped => 'Inserisci il codice dell\'altro';

  @override
  String get transferStepNote => 'Vuoi che restino allineati? È la sincronizzazione Premium.';

  @override
  String get guidesFastest => 'Il modo più veloce';

  @override
  String get guidesFastestBody => 'Apri la ricetta ovunque, tocca Condividi e scegli Recipe Spellbook.';

  @override
  String get guidesSocial => 'App social';

  @override
  String get guidesElse => 'Tutto il resto';

  @override
  String get isbnScanBack => 'Scansiona il retro';

  @override
  String get isbnFitFrame => 'Inquadra il codice a barre';

  @override
  String get isbnTypeInstead => 'Digita il numero';

  @override
  String get flashLabel => 'Flash';

  @override
  String get nutritionExample => 'Esempio, per porzione';

  @override
  String get nutritionChartRow => 'Grafico';

  @override
  String get nutritionColorsRow => 'Colori';

  @override
  String get nutritionShownRow => 'Nutrienti mostrati';

  @override
  String get nutritionFillTitle => 'Completa i valori mancanti';

  @override
  String get nutritionFillSub => 'Per tutte le ricette';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altre opzioni',
      one: '1 altra opzione',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Manca: $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items e altri $count';
  }

  @override
  String get pantryCookHaveThis => 'Ce l\'ho';

  @override
  String get pantryCookDetails => 'Vedi cosa manca';

  @override
  String get plannerSetTime => 'Imposta un orario';

  @override
  String get settingsLightOrDark => 'Chiaro o scuro';

  @override
  String get recipeTitleMissing => 'Dai prima un titolo alla ricetta';

  @override
  String get servingsFewer => 'Meno porzioni';

  @override
  String get servingsMore => 'Più porzioni';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cucinata $count volte, l\'ultima il $date',
      one: 'Cucinata una volta, il $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Diario di cucina';

  @override
  String get cookLogNote => 'Nota (facoltativa)';

  @override
  String get cookLogNoteHint => 'La prossima volta meno sale';

  @override
  String get cookLogFinished => 'Buon appetito';

  @override
  String get cookLogFinishedBody => 'Ora è nel tuo diario di cucina. Qualcosa da ricordare per la prossima volta?';

  @override
  String get cookLogAdded => 'Aggiunto al tuo diario di cucina';

  @override
  String get cookLogDeleteConfirm => 'Eliminare questa voce dal diario di cucina?';

  @override
  String cookLogDate(String date) {
    return 'Cucinata il $date';
  }

  @override
  String get morePhotosTitle => 'Altre foto';

  @override
  String morePhotosCount(int count, int max) {
    return '$count di $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Foto $current di $total';
  }

  @override
  String get videoLinkLabel => 'Link al video';

  @override
  String get videoLinkInvalid => 'Questo non è un link web';

  @override
  String videoWatch(String site) {
    return 'Guarda il video su $site';
  }

  @override
  String get videoOpenFailed => 'Impossibile aprire il video';

  @override
  String get cookingReturn => 'Torna a cucinare';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Passa a $recipe';
  }

  @override
  String get exactAlarmTitle => 'Fai suonare i timer in orario';

  @override
  String get exactAlarmBody => 'Quando il telefono è in standby, Android può ritardare un timer di diversi minuti. Consenti sveglie e promemoria per Recipe Spellbook nella schermata successiva per essere avvisato in orario.';

  @override
  String get exactAlarmAllow => 'Apri impostazioni';

  @override
  String get cookModeVoiceHint => 'In ascolto. Di\' avanti, indietro, ferma o timer 5 minuti';

  @override
  String get communitySignInToBlock => 'Accedi per bloccare qualcuno';

  @override
  String get communityBlock => 'Blocca';

  @override
  String communityBlockPerson(String name) {
    return 'Blocca $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Bloccare $name?';
  }

  @override
  String get communityBlockBody => 'I suoi ricettari e le sue ricette spariscono dalla tua Community e smettete di seguirvi. Le ricette che hai già salvato restano nella tua raccolta. Puoi sbloccare questa persona in qualsiasi momento dal tuo account.';

  @override
  String communityBlocked(String name) {
    return '$name è nella lista dei bloccati';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name è nascosto su questo dispositivo. Non è stato ancora possibile salvarlo nel tuo account, quindi gli altri tuoi dispositivi potrebbero mostrare ancora ciò che condivide.';
  }

  @override
  String get communityUnblock => 'Sblocca';

  @override
  String communityUnblocked(String name) {
    return '$name non è più nella lista dei bloccati';
  }

  @override
  String get communityUnblockFailed => 'Impossibile sbloccare. Controlla la connessione e riprova.';

  @override
  String communityYouBlocked(String name) {
    return 'Hai bloccato $name';
  }

  @override
  String get communityYouBlockedBody => 'Sblocca questa persona per rivedere ciò che condivide.';

  @override
  String get communityReportRecipeTitle => 'Segnala questa ricetta';

  @override
  String get communityReportSentTitle => 'Segnalazione inviata';

  @override
  String communityReportSentBody(String name) {
    return 'Grazie. Lo esamineremo presto. Puoi anche bloccare $name per non vedere più ciò che condivide.';
  }

  @override
  String get communityReportNote => 'Nota (facoltativa)';

  @override
  String get communityReportNoteHint => 'Dicci cosa non va, così lo troviamo prima.';

  @override
  String get communityReportSend => 'Invia segnalazione';

  @override
  String get blockedPeople => 'Persone bloccate';

  @override
  String get blockedPeopleIntro => 'Non vedi ciò che queste persone condividono nella Community.';

  @override
  String get blockedPeopleEmpty => 'Non hai bloccato nessuno. Puoi bloccare qualcuno dalla sua pagina o dal menu di ciò che ha condiviso nella Community.';

  @override
  String get blockedOnThisDevice => 'Per ora solo su questo dispositivo';

  @override
  String get adminOpenAndReview => 'Apri ed esamina';

  @override
  String get adminBan => 'Escludi';

  @override
  String get adminWarn => 'Ammonisci';

  @override
  String adminBanTitle(String name) {
    return 'Escludere $name?';
  }

  @override
  String get adminBanBody => 'Viene disconnesso ovunque e non può più accedere. Ciò che ha pubblicato viene nascosto nella Community. Puoi annullare da Segnalazioni di account gestite.';

  @override
  String adminWarnTitle(String name) {
    return 'Ammonire $name?';
  }

  @override
  String get adminWarnBody => 'La segnalazione viene chiusa con un\'ammonizione registrata. L\'account e ciò che ha pubblicato restano come sono.';

  @override
  String adminBanned(String name) {
    return 'Account escluso: $name';
  }

  @override
  String adminWarned(String name) {
    return 'Ammonizione registrata per $name';
  }

  @override
  String get adminUnban => 'Revoca esclusione';

  @override
  String adminUnbanned(String name) {
    return '$name può accedere di nuovo';
  }

  @override
  String get adminUnbanFailed => 'Impossibile revocare l\'esclusione. Forse il server non lo supporta ancora.';

  @override
  String get adminHandledReports => 'Segnalazioni di account gestite';

  @override
  String adminRemoveTitle(String title) {
    return 'Rimuovere \"$title\"?';
  }

  @override
  String get adminRemoveBody => 'Sparisce dalla Community per tutti. Le copie già salvate restano a chi le ha.';

  @override
  String adminApprovedItem(String title) {
    return '\"$title\" è pubblicato';
  }

  @override
  String adminRemovedItem(String title) {
    return '\"$title\" è stato rimosso';
  }

  @override
  String get adminLoadPartFailed => 'Una parte non è stata caricata. Aggiorna per riprovare.';

  @override
  String get adminReasonNone => 'Nessun motivo indicato';

  @override
  String get adminReasonBadText => 'Parole che potrebbero non essere consentite';

  @override
  String get adminReasonUserReport => 'Segnalato da qualcuno';

  @override
  String get adminReasonUnscanned => 'Le foto non sono state controllate automaticamente. Guardale prima di decidere.';

  @override
  String get communityUpdateUnderReview => 'Salvato. La modifica è in revisione e comparirà una volta approvata.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString sono in revisione: $titles',
      one: '1 è in revisione: $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'Chi si unisce vede le tue modifiche mentre le fai. Il link funziona finché non lo disattivi.';

  @override
  String get shareCopyExplained => 'Una copia com\'è adesso. Chiunque abbia il link può aprirla e salvarla per 24 ore. Le modifiche successive non sono incluse.';

  @override
  String get shareNotesHint => 'Disattivato: le tue note restano a te. La tua valutazione non viene mai condivisa.';

  @override
  String get shareTurnOff => 'Disattiva';

  @override
  String get shareLiveLinkOff => 'Il link è disattivato. Chi si è già unito resta.';

  @override
  String get shareCopyLinkOff => 'Il link non funziona più';

  @override
  String get shareTurnOffFailed => 'Impossibile disattivare il link, che funziona ancora. Controlla la connessione e riprova.';

  @override
  String get shareStop => 'Interrompi condivisione';

  @override
  String shareStopTitle(String name) {
    return 'Interrompere la condivisione di \"$name\"?';
  }

  @override
  String get shareStopBody => 'Il link d\'invito smette di funzionare e tutti gli altri perdono l\'accesso. Dai tuoi dispositivi non viene eliminato nulla.';

  @override
  String get shareStopFailed => 'Impossibile interrompere del tutto la condivisione. Qualcuno potrebbe avere ancora accesso. Controlla la connessione e riprova.';

  @override
  String shareRemovePersonTitle(String name) {
    return 'Rimuovere $name?';
  }

  @override
  String get shareRemovePersonBody => 'Perde l\'accesso. Anche il link d\'invito smette di funzionare, così non può rientrare. Crea un nuovo link per invitare altri.';

  @override
  String sharePersonRemoved(String name) {
    return '$name non ha più accesso';
  }

  @override
  String get shareRemoveFailed => 'Impossibile rimuovere del tutto questa persona. Controlla la connessione e riprova.';

  @override
  String get sharePermissionFailed => 'Impossibile cambiare il permesso. Riprova.';

  @override
  String get shareLoadFailed => 'Impossibile caricare chi ha accesso. Controlla la connessione.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Vale ancora $countString ore',
      one: 'Vale ancora 1 ora',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'I miei link condivisi';

  @override
  String get myShareLinksEmpty => 'Al momento non ci sono link attivi. I link che condividi compaiono qui, così puoi disattivarli.';

  @override
  String get myShareLinksLive => 'Link dal vivo';

  @override
  String get myShareLinksCopies => 'Link temporanei';

  @override
  String get familyLoadFailed => 'Impossibile caricare la tua famiglia. Controlla la connessione e riprova.';

  @override
  String get familyActionFailed => 'Non ha funzionato e nulla è cambiato. Controlla la connessione e riprova.';

  @override
  String familyRemoveEnds(String name) {
    return '$name perde i ricettari e le liste condivisi dalla famiglia, e la famiglia perde i suoi. Esce anche dalla dispensa di famiglia. Il codice della famiglia cambia, quindi per tornare serve un nuovo invito.';
  }

  @override
  String get familyLeaveEnds => 'Perdi i ricettari e le liste che la famiglia condivide con te, e loro perdono i tuoi. Esci anche dalla dispensa di famiglia. Le tue ricette restano a te. Per tornare ti serve un invito.';

  @override
  String get familyDeleteEnds => 'Tutti vengono rimossi. I ricettari e le liste che condividete e la dispensa di famiglia non sono più condivisi e il codice della famiglia smette di funzionare. Ognuno conserva le proprie ricette. Non si può annullare.';

  @override
  String get premiumGet => 'Ottieni Premium';

  @override
  String get priceBeforePay => 'Vedrai il prezzo prima di pagare.';

  @override
  String get priceLoadAgain => 'Ricarica il prezzo';

  @override
  String get purchaseNotAllowed => 'Gli acquisti sono disattivati su questo dispositivo o per questo account dello store. Controlla le impostazioni dello store.';

  @override
  String get purchaseUnavailable => 'Lo store non può vendere Premium al momento. Riprova più tardi.';

  @override
  String get purchaseOtherAccount => 'Questo acquisto appartiene a un altro account Recipe Spellbook. Accedi con quello per usarlo.';

  @override
  String get purchaseBusy => 'È in corso un altro acquisto. Attendi un momento.';

  @override
  String get purchaseDidNotGoThrough => 'L\'acquisto non è andato a buon fine. Riprova tra poco.';

  @override
  String get filterWithIngredients => 'Con questi ingredienti';

  @override
  String get filterWithoutIngredients => 'Senza questi ingredienti';

  @override
  String get filterAddIngredient => 'Aggiungi un ingrediente';

  @override
  String get filterMaxTime => 'Pronto entro';

  @override
  String get filterMinRating => 'Voto minimo';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stelle o più',
      one: '1 stella o più',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Solo preferiti';

  @override
  String get filterAllergyFree => 'Senza le mie allergie';

  @override
  String get filterSaved => 'Filtri salvati';

  @override
  String get filterSave => 'Salva questo filtro';

  @override
  String get filterName => 'Nome del filtro';

  @override
  String filterDeleted(String name) {
    return '\"$name\" eliminato';
  }

  @override
  String get plannerCopyDay => 'Copia questo giorno';

  @override
  String get plannerCopyWeek => 'Copia questa settimana';

  @override
  String get plannerCopyTo => 'Copia in';

  @override
  String get plannerCopyWeekTo => 'Scegli un giorno della settimana di destinazione';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti aggiunti',
      one: '1 pasto aggiunto',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'Questi pasti sono già previsti lì';

  @override
  String get plannerSaveMenu => 'Salva questa settimana come menu';

  @override
  String get plannerMenus => 'I miei menu';

  @override
  String get plannerMenusEmpty => 'Ancora nessun menu. Salva una settimana che ti piace e pianificala di nuovo quando vuoi.';

  @override
  String get plannerMenuName => 'Nome del menu';

  @override
  String plannerMenuSaved(String name) {
    return '\"$name\" salvato nei tuoi menu';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '\"$name\" eliminato';
  }

  @override
  String get plannerMenuStart => 'Primo giorno del menu';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasti',
      one: '1 pasto',
      zero: 'Nessun pasto',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Ripeti ogni settimana';

  @override
  String get plannerRepeatHowLong => 'Per quante altre settimane?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count settimane',
      one: '1 settimana',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Valori nutrizionali';

  @override
  String get plannerNutritionPerPerson => 'Per una persona';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing pasti su $total non hanno valori nutrizionali e non sono conteggiati',
      one: '1 pasto su $total non ha valori nutrizionali e non è conteggiato',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'Nessuna delle ricette pianificate ha ancora valori nutrizionali. Puoi aggiungerli nella pagina della ricetta.';

  @override
  String get plannerNutritionWeekTotal => 'Tutta la settimana';

  @override
  String get plannerSendToCalendar => 'Invia al calendario';

  @override
  String get plannerSendToCalendarHint => 'Crea un file di calendario (.ics) che ogni app di calendario può aprire. Un nuovo invio aggiorna gli stessi eventi.';

  @override
  String get plannerThisDay => 'Questo giorno';

  @override
  String get plannerChooseDates => 'Scegli le date';

  @override
  String get plannerCalendarSaved => 'File di calendario salvato';

  @override
  String get plannerNoMealsInDates => 'Nessun pasto pianificato in queste date';

  @override
  String get sharedChooseCookbookMessage => 'Scegli il ricettario per ciò che hai condiviso.';

  @override
  String get clipPastePrompt => 'Questa ricetta è lunga, quindi il browser l’ha copiata. Tocca Incolla ricetta per importarla.';

  @override
  String get clipPasteAction => 'Incolla ricetta';

  @override
  String get clipReadPageInstead => 'Leggi invece la pagina';

  @override
  String get clipPasteOther => 'Gli appunti ora contengono altro. Salva di nuovo la ricetta dal browser oppure leggi la pagina.';

  @override
  String get translateSentToGoogle => 'Il testo della ricetta viene inviato a Google per tradurlo.';

  @override
  String get translateIncludeNotes => 'Includi le mie note';

  @override
  String get savedTranslationNote => 'Questo testo è una traduzione salvata.';

  @override
  String get backToOriginal => 'Torna all’originale';

  @override
  String get backToOriginalMessage => 'La ricetta riprende il testo che aveva prima della traduzione. Le modifiche al testo fatte da allora vanno perse.';

  @override
  String get backToOriginalDone => 'Il testo originale è tornato';

  @override
  String get bringRecipesTitle => 'Porta le mie ricette da un’altra app';

  @override
  String get bringRecipesQuestion => 'Dove sono ora le tue ricette?';

  @override
  String get bringRecipesHaveFile => 'Ho già il file';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook su un altro dispositivo';

  @override
  String get bringRecipesChooseFile => 'Scegli il file';

  @override
  String get guideCopyLinkTitle => 'Copia il link';

  @override
  String get guideCopyLinkDesc => 'Apri la ricetta nel browser e copia l’indirizzo della pagina.';

  @override
  String get guidePasteLinkTitle => 'Incollalo qui';

  @override
  String get guidePasteLinkDesc => 'In Recipe Spellbook, fai clic su + e poi su Incolla.';

  @override
  String get guidesFastestBodyDesktop => 'Copia l’indirizzo della pagina della ricetta, fai clic su + e poi su Incolla.';

  @override
  String get allergyNothingFound => 'Nessuno dei tuoi allergeni trovato. Controlla sempre le etichette.';

  @override
  String get allergyNotChecked => 'Non è stato possibile controllare le allergie per questa ricetta. Leggi tu gli ingredienti e le etichette.';

  @override
  String get allergyPartlyChecked => 'Alcuni ingredienti non sono stati controllati.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Contiene $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'Può contenere tracce di $allergens';
  }

  @override
  String get barcodeAllergyNone => 'Nessuno dei tuoi allergeni è indicato. Controlla l\'etichetta per sicurezza.';

  @override
  String get barcodeAllergyUnknown => 'Nessuna informazione sugli allergeni di questo prodotto. Controlla l\'etichetta.';

  @override
  String get shoppingFavoriteAdd => 'Aggiungi ai preferiti';

  @override
  String get shoppingFavoriteRemove => 'Rimuovi dai preferiti';

  @override
  String get shoppingFavoritesEmpty => 'Segna un articolo della lista con una stella: lo troverai qui, da aggiungere con un tocco.';

  @override
  String get shoppingRepeat => 'Ripeti';

  @override
  String get shoppingRepeatNever => 'Mai';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ogni $count giorni',
      one: 'Ogni giorno',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli ricorrenti aggiunti',
      one: '1 articolo ricorrente aggiunto',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Nota';

  @override
  String get sessionEndedMessage => 'Accedi di nuovo per continuare a sincronizzare.';

  @override
  String get signOutEverywhere => 'Esci da tutti i dispositivi';

  @override
  String get signOutEverywhereBody => 'Verrà chiuso l\'accesso su tutti gli altri telefoni, tablet e computer che usano il tuo account. Questo dispositivo resta connesso.';

  @override
  String get signOutEverywhereDone => 'Tutti gli altri tuoi dispositivi sono stati disconnessi.';

  @override
  String get signOutEverywhereFailed => 'Non ha funzionato. Controlla la connessione e riprova.';

  @override
  String get accountSwitchTitle => 'Di chi sono queste ricette?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Su questo dispositivo ci sono $count ricette di un altro account.',
      one: 'Su questo dispositivo c\'è 1 ricetta di un altro account.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Aggiungi queste ricette a questo account';

  @override
  String get accountSwitchAddDetail => 'Entrano a far parte delle tue ricette e si sincronizzano con gli altri tuoi dispositivi.';

  @override
  String get accountSwitchSeparate => 'Tienile separate';

  @override
  String get accountSwitchSeparateDetail => 'Avrai qui una raccolta tutta tua. Non viene eliminato nulla: le altre ricette tornano quando il loro account accede di nuovo.';

  @override
  String get syncStatusTitle => 'Stato della sincronizzazione';

  @override
  String get syncStatusDetail => 'Guarda cosa è salvato nel cloud e cosa no';

  @override
  String get syncStatusLast => 'Ultima sincronizzazione';

  @override
  String get syncStatusNever => 'Non ancora';

  @override
  String get syncStatusAllGood => 'Tutto è salvato nel cloud.';

  @override
  String get syncStatusOff => 'Cloud Sync è disattivato. Le tue ricette sono solo su questo dispositivo.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count foto non sono ancora nel cloud',
      one: '1 foto non è ancora nel cloud',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'Non sincronizzate';

  @override
  String get syncRefusedIntro => 'Per ora sono solo su questo dispositivo. Tutto il resto continua a sincronizzarsi.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Troppo lungo: $field. Accorcialo e verrà sincronizzato.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Qualcosa non va qui: $field. Controlla e salva di nuovo la ricetta.';
  }

  @override
  String get syncRefusedTooLarge => 'Questa ricetta è troppo grande per essere sincronizzata. Accorciala o dividila in due.';

  @override
  String get syncRefusedOther => 'Il server non ha accettato questa ricetta. Aprila, controllala e salvala di nuovo.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count altri elementi, come articoli della spesa o pasti pianificati, non sono stati accettati',
      one: '1 altro elemento, come un articolo della spesa o un pasto pianificato, non è stato accettato',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Backup automatici';

  @override
  String get autoBackupDetail => 'Una copia completa di ricette e foto, salvata da sola';

  @override
  String get autoBackupHowOften => 'Ogni quanto';

  @override
  String get autoBackupDaily => 'Ogni giorno';

  @override
  String get autoBackupWeekly => 'Ogni settimana';

  @override
  String get autoBackupKeep => 'Backup da conservare';

  @override
  String get autoBackupFolder => 'Cartella';

  @override
  String get autoBackupInApp => 'Nell\'app';

  @override
  String get autoBackupInAppHint => 'I backup nell\'app si perdono se la disinstalli. Ogni tanto condividine uno per conservarlo altrove.';

  @override
  String get autoBackupChooseFolder => 'Scegli una cartella';

  @override
  String get autoBackupUseApp => 'Conservali nell\'app';

  @override
  String get autoBackupLast => 'Ultimo backup';

  @override
  String get autoBackupNow => 'Esegui backup ora';

  @override
  String get autoBackupRunning => 'Backup in corso...';

  @override
  String get autoBackupDone => 'Backup salvato.';

  @override
  String get autoBackupFailed => 'Non è stato possibile salvare il backup. Quelli precedenti ci sono ancora.';

  @override
  String get autoBackupNoSpace => 'Non c\'è spazio sufficiente per un backup. Liberane un po\' e riprova.';

  @override
  String get autoBackupNoFolder => 'L\'app non può salvare in questa cartella. Scegline un\'altra.';

  @override
  String get autoBackupList => 'Backup salvati';

  @override
  String get autoBackupRestoreTitle => 'Ripristinare questo backup?';

  @override
  String get autoBackupRestoreBody => 'Le ricette che mancano qui vengono aggiunte. Quelle più recenti qui restano come sono. Non viene eliminato nulla.';

  @override
  String get safetyCopiesTitle => 'Copie di sicurezza';

  @override
  String get safetyCopiesDetail => 'Torna a com\'era prima di un aggiornamento, un ripristino o un azzeramento';

  @override
  String get safetyCopiesEmpty => 'Ancora nessuna copia. L\'app ne crea una da sola prima di un aggiornamento, un ripristino o un azzeramento, e conserva le ultime tre.';

  @override
  String get safetyCopyUpgrade => 'Prima di un aggiornamento';

  @override
  String get safetyCopyRestore => 'Prima di un ripristino';

  @override
  String get safetyCopyReset => 'Prima di eliminare i dati locali';

  @override
  String get safetyCopyGoBack => 'Prima di tornare a una copia';

  @override
  String get safetyCopyUse => 'Torna indietro';

  @override
  String get safetyCopyUseTitle => 'Tornare a questa copia?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Le tue ricette tornano a com\'erano il $date. Viene conservata anche una copia di come sono ora, quindi puoi annullare.';
  }

  @override
  String get safetyCopyUsed => 'Fatto. Le tue ricette sono tornate.';

  @override
  String get safetyCopyFailed => 'Non è stato possibile usare questa copia. Non è cambiato nulla.';

  @override
  String get trashRecipesHeading => 'Ricette';

  @override
  String trashCookbookDelete(String name) {
    return 'Eliminare per sempre \"$name\" e tutte le ricette che contiene? Non si può annullare.';
  }

  @override
  String get resetSaving => 'Prima salvo tutto nel cloud...';

  @override
  String get resetNotSaved => 'Non è stato possibile salvare tutto nel cloud. Ciò che è solo su questo dispositivo andrebbe perso.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Non è stato possibile ripristinare $count foto.',
      one: 'Non è stato possibile ripristinare 1 foto.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'Non c\'è spazio sufficiente su questo dispositivo, quindi non è stato importato nulla. Liberane un po\' e riprova.';

  @override
  String get restoreAlreadyHere => 'Tutto il contenuto di questo backup è già presente.';

  @override
  String get errorTryAgainHint => 'Riprova.';

  @override
  String get errorDeviceFull => 'Non c\'è abbastanza spazio su questo dispositivo. Libera spazio e riprova.';

  @override
  String get communityPublishTooLarge => 'Questo ricettario ha troppe foto per essere pubblicato. Togline alcune e riprova.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette di questo file non sono leggibili e non sono nell\'elenco.',
      one: '1 ricetta di questo file non è leggibile e non è nell\'elenco.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Togli la spunta a quelle che non vuoi importare.';

  @override
  String aiKeepCount(int count, int total) {
    return 'Ne verranno importate $count su $total.';
  }

  @override
  String get aiNothingSelected => 'Nessuna selezione';

  @override
  String get aiHidePrompt => 'Nascondi prompt';

  @override
  String get aiViewPrompt => 'Mostra prompt';

  @override
  String aiIncludeRecipe(String title) {
    return 'Importa $title';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return 'Escludi $title';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'Predefinito: $system';
  }

  @override
  String get unitsDefaultOriginal => 'Predefinito: sempre come scritto';

  @override
  String get unitsChangeDefault => 'Cambia il valore predefinito nelle impostazioni';

  @override
  String exampleValue(String example) {
    return 'es. $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette spostate in \"$name\"',
      one: 'Ricetta spostata in \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ricette copiate in \"$name\"',
      one: 'Ricetta copiata in \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'Priorità';

  @override
  String get listGenPickAll => 'Scegli una ricetta per ogni ingrediente';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Vengono usate solo le prime $count ricette. Alcune ricette collegate potrebbero mancare.';
  }

  @override
  String get listGenLinksTooDeep => 'Queste ricette sono collegate su molti livelli. Alcune potrebbero mancare.';

  @override
  String get storeListTitle => 'Lista della spesa di Recipe Spellbook';

  @override
  String storeCreatingList(String store) {
    return 'Creazione della lista su $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'Le fibre ($grams g) sembrano molto alte. La maggior parte delle ricette ne ha da 5 a 30 g in totale.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'Gli zuccheri ($sugar g) superano i carboidrati totali ($carbs g). Controlla gli ingredienti abbinati.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Le proteine ($grams g) sono insolitamente alte. Controlla gli ingredienti abbinati.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'Le calorie non corrispondono a proteine, carboidrati e grassi. Valore atteso: circa $calories kcal.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'I grassi ($grams g) sembrano alti. Controlla le quantità di burro e olio.';
  }

  @override
  String importedFromSource(String source) {
    return 'Importato da $source';
  }

  @override
  String get importedFromWeb => 'Importato dal web';

  @override
  String get platformWeb => 'web';

  @override
  String get backupCollecting => 'Raccolta dei dati...';

  @override
  String backupDownloadingPhotos(int count) {
    return 'Download di $count foto...';
  }

  @override
  String get backupWriting => 'Scrittura dei dati...';

  @override
  String get backupCompressing => 'Compressione...';

  @override
  String backupWritingPhotos(int count) {
    return 'Scrittura del backup con $count foto...';
  }

  @override
  String get exportSaveRecipes => 'Salva ricette';

  @override
  String get exportSaveBackup => 'Salva backup completo';

  @override
  String get exportSubject => 'Esportazione di Recipe Spellbook';

  @override
  String get backupSubject => 'Backup completo di Recipe Spellbook';

  @override
  String get importedCookbookName => 'Ricettario importato';

  @override
  String nameImported(String name) {
    return '$name (importato)';
  }

  @override
  String nameCopy(String name) {
    return '$name (copia)';
  }

  @override
  String get communityAnonymousChef => 'Chef anonimo';

  @override
  String get untitled => 'Senza titolo';

  @override
  String recipeRestingNote(String time) {
    return 'Riposo o raffreddamento: $time';
  }

  @override
  String get shareSomeone => 'Qualcuno';

  @override
  String get cookbookMember => 'Membro';

  @override
  String guidePictureLabel(String title) {
    return 'Schermata: $title';
  }
}
