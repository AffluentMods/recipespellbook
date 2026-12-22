// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get plannerPrevWeek => 'Poprzedni tydzień';

  @override
  String get convertToSection => 'Zmień w sekcję';

  @override
  String get convertToStep => 'Zmień w krok';

  @override
  String get addSection => 'Dodaj sekcję';

  @override
  String get sectionLabel => 'Sekcja';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps kroku',
      many: '$steps kroków',
      few: '$steps kroki',
      one: '1 krok',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections sekcji',
      many: '$sections sekcji',
      few: '$sections sekcje',
      one: '1 sekcja',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'Strona główna';

  @override
  String get navCookbooks => 'Książki kucharskie';

  @override
  String get navPlanner => 'Planer';

  @override
  String get navShopping => 'Zakupy';

  @override
  String get navSettings => 'Ustawienia';

  @override
  String get homeGreeting => 'Witaj z powrotem!';

  @override
  String get homeQuickAccess => 'Szybki dostęp';

  @override
  String get homeMealPlan => 'Dzisiejsze posiłki';

  @override
  String get homePinnedRecipes => 'Przypięte przepisy';

  @override
  String get homeRecentRecipes => 'Ostatnio oglądane';

  @override
  String get homeNoMealsPlanned => 'Brak zaplanowanych posiłków na dziś';

  @override
  String get homeNoPinnedRecipes => 'Brak przypiętych przepisów';

  @override
  String get homeNoRecentRecipes => 'Brak ostatnich przepisów';

  @override
  String get recipesTitle => 'Przepisy';

  @override
  String get recipesEmpty => 'Brak przepisów';

  @override
  String get recipesEmptySubtitle => 'Dodaj swój pierwszy przepis, aby zacząć';

  @override
  String get recipeAdd => 'Dodaj przepis';

  @override
  String get recipeEdit => 'Edytuj przepis';

  @override
  String get recipeDelete => 'Usuń przepis';

  @override
  String get recipeDeleteConfirm => 'Czy na pewno chcesz usunąć ten przepis?';

  @override
  String get recipeFavorite => 'Dodaj do ulubionych';

  @override
  String get recipeUnfavorite => 'Usuń z ulubionych';

  @override
  String get recipePin => 'Przypnij przepis';

  @override
  String get recipeUnpin => 'Odepnij przepis';

  @override
  String get recipeShare => 'Udostępnij przepis';

  @override
  String get recipePrint => 'Drukuj przepis';

  @override
  String get recipeDuplicate => 'Duplikuj przepis';

  @override
  String get recipeAddToMealPlan => 'Dodaj do planu posiłków';

  @override
  String get recipeAddToShoppingList => 'Dodaj do listy zakupów';

  @override
  String get recipeStartCooking => 'Zacznij gotować';

  @override
  String get recipeFieldTitle => 'Tytuł';

  @override
  String get recipeFieldDescription => 'Opis';

  @override
  String get recipeFieldIngredients => 'Składniki';

  @override
  String get recipeFieldInstructions => 'Instrukcje';

  @override
  String get recipeFieldNotes => 'Notatki';

  @override
  String get notesTitle => 'Notatki';

  @override
  String get recipeFieldServings => 'Porcje';

  @override
  String get recipeFieldPrepTime => 'Czas przygotowania';

  @override
  String get recipeFieldCookTime => 'Czas gotowania';

  @override
  String get recipeFieldTotalTime => 'Całkowity czas';

  @override
  String get recipeFieldSource => 'Źródło';

  @override
  String get recipeFieldCourse => 'Danie';

  @override
  String get recipeFieldCategory => 'Kategoria';

  @override
  String get recipeFieldTags => 'Tagi';

  @override
  String get recipeFieldRating => 'Ocena';

  @override
  String get ratingCommon => 'Zwykły';

  @override
  String get ratingUncommon => 'Niecodzienny';

  @override
  String get ratingRare => 'Rzadki';

  @override
  String get ratingEpic => 'Epicki';

  @override
  String get ratingLegendary => 'Legendarny';

  @override
  String get ratingUnrated => 'Bez oceny';

  @override
  String get minutesAbbrev => 'min';

  @override
  String get hoursAbbrev => 'godz';

  @override
  String get servingsUnit => 'porcji';

  @override
  String get ingredientsTitle => 'Składniki';

  @override
  String get ingredientsEmpty => 'Brak dodanych składników';

  @override
  String get ingredientAdd => 'Dodaj składnik';

  @override
  String get ingredientPlaceholder => 'np. 2 szklanki mąki';

  @override
  String get instructionsTitle => 'Instrukcje';

  @override
  String get instructionsEmpty => 'Brak dodanych instrukcji';

  @override
  String get instructionAdd => 'Dodaj krok';

  @override
  String get instructionPlaceholder => 'Opisz ten krok...';

  @override
  String stepNumber(int number) {
    return 'Krok $number';
  }

  @override
  String get cookbooksTitle => 'Książki kucharskie';

  @override
  String get cookbooksEmpty => 'Brak książek kucharskich';

  @override
  String get cookbookAdd => 'Nowa książka';

  @override
  String get isbnScreenTitle => 'Dodaj książkę kucharską po kodzie kreskowym';

  @override
  String get isbnAddFromBarcode => 'Zeskanuj kod kreskowy książki kucharskiej';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Dodaj drukowaną książkę kucharską na podstawie numeru ISBN';

  @override
  String get isbnCreateBlank => 'Utwórz nową książkę kucharską';

  @override
  String get isbnCreateBlankSubtitle => 'Zacznij od pustej kolekcji';

  @override
  String get isbnPointCamera => 'Skieruj aparat na kod kreskowy na tylnej okładce';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'Albo wpisz numer ISBN wydrukowany nad kodem kreskowym';

  @override
  String get isbnLookUp => 'Wyszukaj';

  @override
  String get isbnInvalid => 'To nie wygląda na prawidłowy numer ISBN. Sprawdź 10 lub 13 cyfr i spróbuj ponownie.';

  @override
  String get isbnLookingUp => 'Szukamy książki…';

  @override
  String get isbnNotFound => 'Nie znaleźliśmy tej książki w katalogach. Uzupełnij dane, a i tak ją dodamy.';

  @override
  String get isbnTitleLabel => 'Tytuł';

  @override
  String get isbnAuthorLabel => 'Autor';

  @override
  String get isbnAddToLibrary => 'Dodaj do moich książek kucharskich';

  @override
  String get isbnScanAnother => 'Zeskanuj kolejną książkę';

  @override
  String get isbnAlreadyAdded => 'Ta książka jest już w Twoich książkach kucharskich.';

  @override
  String get isbnOpenCookbook => 'Otwórz książkę kucharską';

  @override
  String get isbnAddedTitle => 'Dodano do Twoich książek kucharskich';

  @override
  String get isbnAddedBody => 'Teraz dodaj przepisy z tej książki, które gotujesz.';

  @override
  String get isbnAddRecipes => 'Dodaj przepisy z tej książki';

  @override
  String isbnPages(int count) {
    return '$count str.';
  }

  @override
  String get isbnScanBookDetected => 'To kod kreskowy książki. Otwieram skaner książek kucharskich.';

  @override
  String get isbnCameraUnavailable => 'Aparat jest niedostępny. Nadal możesz wpisać numer ISBN poniżej.';

  @override
  String get bookScanAction => 'Skanuj strony';

  @override
  String get bookScanFromBook => 'Skanuj strony z tej książki';

  @override
  String get bookScanIntroTitle => 'Skanuj strony z tej książki';

  @override
  String bookScanIntroBody(String book) {
    return 'Fotografuj strony z przepisami jedną po drugiej. Są odczytywane na tym urządzeniu, a każdy przepis trafia do \"$book\".';
  }

  @override
  String get bookScanTipLightTitle => 'Płaska strona, dobre światło';

  @override
  String get bookScanTipLightBody => 'Cienie i zawinięte strony trudniej odczytać.';

  @override
  String get bookScanTipOrderTitle => 'Strona po stronie';

  @override
  String get bookScanTipOrderBody => 'Przepis, który przechodzi na następną stronę, zostanie automatycznie połączony.';

  @override
  String get bookScanTipPagesTitle => 'Numery stron są zachowywane';

  @override
  String get bookScanTipPagesBody => 'Każdy przepis jest zapisywany z numerem strony, z której pochodzi.';

  @override
  String get bookScanStart => 'Zacznij skanować';

  @override
  String get bookScanChoosePhotos => 'Albo wybierz zdjęcia';

  @override
  String get bookScanChoosePhotosShort => 'Wybierz zdjęcia';

  @override
  String get bookScanTile => 'Strony książki';

  @override
  String get bookScanMoreSubtitle => 'Zamień strony drukowanych książek kucharskich w przepisy';

  @override
  String get bookScanPrivacy => 'Strony są odczytywane na tym urządzeniu. Nic nie jest wysyłane.';

  @override
  String get bookScanPrivacySynced => 'Strony są odczytywane na tym urządzeniu. Dodane przepisy są synchronizowane razem ze zdjęciami.';

  @override
  String get bookScanCameraDenied => 'Recipe Spellbook nie ma dostępu do aparatu. Włącz go w Ustawieniach albo wybierz zdjęcia, które już masz.';

  @override
  String get bookScanScannerFailed => 'Nie udało się otworzyć skanera. Nadal możesz wybrać zdjęcia, które już masz.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Poprzednie skanowanie zostało przerwane. Jego $count strony nadal są na tym urządzeniu.',
      many: 'Poprzednie skanowanie zostało przerwane. Jego $count stron nadal jest na tym urządzeniu.',
      few: 'Poprzednie skanowanie zostało przerwane. Jego $count strony nadal są na tym urządzeniu.',
      one: 'Poprzednie skanowanie zostało przerwane. Jego strona nadal jest na tym urządzeniu.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odczytaj $count strony',
      many: 'Odczytaj $count stron',
      few: 'Odczytaj $count strony',
      one: 'Odczytaj 1 stronę',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'Możesz tylko przeglądać tę książkę kucharską, więc nie można do niej dodawać przepisów.';

  @override
  String get bookScanReadingTitle => 'Odczytywanie stron';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Strona $current z $total';
  }

  @override
  String get bookScanFindingRecipes => 'Szukanie przepisów';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count przepisu',
      many: 'Znaleziono $count przepisów',
      few: 'Znaleziono $count przepisy',
      one: 'Znaleziono 1 przepis',
      zero: 'Nie znaleziono przepisów',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strony',
      many: '$count stron',
      few: '$count strony',
      one: '1 strona',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return 's. $page';
  }

  @override
  String bookScanPages(String pages) {
    return 's. $pages';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book, s. $page';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book, s. $pages';
  }

  @override
  String get bookScanNoPageNumbers => 'Nie znaleziono numerów stron';

  @override
  String get bookScanSetPageNumbers => 'Ustaw numery stron';

  @override
  String get bookScanChangePageNumbers => 'Numery stron';

  @override
  String get bookScanPageNumbersTitle => 'Numery stron';

  @override
  String get bookScanFirstPageLabel => 'Pierwsza strona';

  @override
  String get bookScanFirstPageHelp => 'Numer wydrukowany na pierwszej zeskanowanej stronie. Kolejne strony będą numerowane po kolei.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count składnika',
      many: '$count składników',
      few: '$count składniki',
      one: '1 składnik',
      zero: 'Brak składników',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroku',
      many: '$count kroków',
      few: '$count kroki',
      one: '1 krok',
      zero: 'Brak kroków',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Brak tytułu';

  @override
  String get bookScanIssueIngredients => 'Nie znaleziono składników';

  @override
  String get bookScanIssueSteps => 'Nie znaleziono kroków';

  @override
  String get bookScanDuplicate => 'Już jest w tej książce';

  @override
  String get bookScanUntitled => 'Przepis bez tytułu';

  @override
  String get bookScanMergeNext => 'Połącz z następnym';

  @override
  String get bookScanSplit => 'Podziel na dwa';

  @override
  String get bookScanDiscarded => 'Przepis odrzucony';

  @override
  String get bookScanMerged => 'Przepisy połączone';

  @override
  String get bookScanSplitHelp => 'Dotknij wiersza, od którego zaczyna się drugi przepis.';

  @override
  String get bookScanSplitEditedNote => 'Obie części zostaną ponownie odczytane ze strony, więc Twoje zmiany w tym przepisie zostaną zastąpione.';

  @override
  String get bookScanSplitFailed => 'Od tego wiersza nie może zaczynać się drugi przepis.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count przepisu',
      many: 'Dodaj $count przepisów',
      few: 'Dodaj $count przepisy',
      one: 'Dodaj 1 przepis',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return 'Dodawanie $current z $total';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count przepisu do \"$book\"',
      many: 'Dodano $count przepisów do \"$book\"',
      few: 'Dodano $count przepisy do \"$book\"',
      one: 'Dodano 1 przepis do \"$book\"',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się dodać $count przepisu',
      many: 'Nie udało się dodać $count przepisów',
      few: 'Nie udało się dodać $count przepisów',
      one: 'Nie udało się dodać 1 przepisu',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Wybierz książkę kucharską';

  @override
  String get bookScanChooseCookbook => 'Wybierz książkę kucharską, do której mają trafić zeskanowane przepisy.';

  @override
  String get bookScanNoCookbook => 'Nie ma książki kucharskiej, do której można dodać przepisy.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return 'Książki \"$book\" nie ma już na tym urządzeniu. Wybierz książkę kucharską, do której mają trafić te przepisy.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return 'Książki \"$book\" nie ma już na tym urządzeniu i nie ma innej książki kucharskiej, do której można dodać te przepisy.';
  }

  @override
  String get bookScanMore => 'Skanuj więcej stron';

  @override
  String get bookScanEmptyTitle => 'Nie znaleziono przepisów';

  @override
  String get bookScanEmptyBody => 'Strony zostały odczytane, ale żadna nie wyglądała na przepis. Spróbuj ponownie, z całą stroną na zdjęciu.';

  @override
  String get bookScanNothingReadTitle => 'Nie udało się nic odczytać';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać żadnej z $count stron. Spróbuj ponownie przy dobrym świetle, z całą stroną na zdjęciu.',
      many: 'Nie udało się odczytać żadnej z $count stron. Spróbuj ponownie przy dobrym świetle, z całą stroną na zdjęciu.',
      few: 'Nie udało się odczytać żadnej z $count stron. Spróbuj ponownie przy dobrym świetle, z całą stroną na zdjęciu.',
      one: 'Nie udało się odczytać strony. Spróbuj ponownie przy dobrym świetle, z całą stroną na zdjęciu.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'Nie ma już nic do dodania';

  @override
  String get bookScanNothingLeftBody => 'Każdy znaleziony przepis został dodany lub odrzucony. Zeskanuj więcej stron albo wróć.';

  @override
  String get bookScanTryAgain => 'Skanuj ponownie';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count strony. Zeskanuj je ponownie, aby dodać to, czego brakuje.',
      many: 'Nie udało się odczytać $count stron. Zeskanuj je ponownie, aby dodać to, czego brakuje.',
      few: 'Nie udało się odczytać $count stron. Zeskanuj je ponownie, aby dodać to, czego brakuje.',
      one: 'Nie udało się odczytać 1 strony. Zeskanuj ją ponownie, aby dodać to, czego brakuje.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać zdjęć $photos. Zeskanuj te strony ponownie, aby dodać to, czego brakuje.',
      many: 'Nie udało się odczytać zdjęć $photos. Zeskanuj te strony ponownie, aby dodać to, czego brakuje.',
      few: 'Nie udało się odczytać zdjęć $photos. Zeskanuj te strony ponownie, aby dodać to, czego brakuje.',
      one: 'Nie udało się odczytać zdjęcia $photos. Zeskanuj tę stronę ponownie, aby dodać to, czego brakuje.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'Odrzucić ten skan?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znalezione przepisy ($count) nie zostaną dodane.',
      many: '$count znalezionych przepisów nie zostanie dodanych.',
      few: '$count znalezione przepisy nie zostaną dodane.',
      one: 'Znaleziony przepis nie zostanie dodany.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Przeglądaj dalej';

  @override
  String get bookScanEditTitle => 'Edytuj przepis';

  @override
  String get bookScanFieldPage => 'Strona';

  @override
  String get bookScanFieldSteps => 'Kroki';

  @override
  String get bookScanIngredientsHelp => 'Jeden na wiersz. Zakończ wiersz dwukropkiem, aby zrobić z niego nagłówek.';

  @override
  String get bookScanStepsHelp => 'Jeden krok na wiersz.';

  @override
  String get bookScanViewPage => 'Pokaż stronę';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Strona $current z $total';
  }

  @override
  String get bookScanOptions => 'Więcej opcji';

  @override
  String get recipeSourceOpen => 'Otwórz źródło';

  @override
  String get cookbookEdit => 'Edytuj książkę';

  @override
  String get cookbookDelete => 'Usuń książkę';

  @override
  String get cookbookDeleteConfirm => 'Usunąć tę książkę i wszystkie przepisy?';

  @override
  String cookbookRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu',
      many: '$count przepisów',
      few: '$count przepisy',
      one: '1 przepis',
      zero: 'Brak przepisów',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Delikatesy';

  @override
  String get shoppingCannedGoods => 'Konserwy i zupy';

  @override
  String get shoppingCondiments => 'Sosy i przyprawy';

  @override
  String get shoppingGrainsAndPasta => 'Zboża, makaron i ryż';

  @override
  String get shoppingCookingAndBaking => 'Gotowanie i pieczenie';

  @override
  String get shoppingBreakfastCereal => 'Śniadanie i płatki';

  @override
  String get shoppingBeerWineSpirits => 'Piwo, wino i alkohole';

  @override
  String get shoppingBaby => 'Niemowlę';

  @override
  String get shoppingPet => 'Zwierzęta';

  @override
  String get shoppingHousehold => 'Dom';

  @override
  String get shoppingPersonalCare => 'Pielęgnacja';

  @override
  String get plannerTitle => 'Planer posiłków';

  @override
  String get plannerEmpty => 'Brak zaplanowanych posiłków';

  @override
  String get plannerEmptySubtitle => 'Naciśnij + aby dodać posiłek';

  @override
  String get plannerAddMeal => 'Dodaj posiłek';

  @override
  String get plannerToday => 'Dziś';

  @override
  String get plannerThisWeek => 'W tym tygodniu';

  @override
  String get plannerBreakfast => 'Śniadanie';

  @override
  String get plannerLunch => 'Obiad';

  @override
  String get plannerDinner => 'Kolacja';

  @override
  String get plannerSnack => 'Przekąska';

  @override
  String get shoppingTitle => 'Lista zakupów';

  @override
  String get addFirstItem => 'Dodaj pierwszy element';

  @override
  String get addAMeal => 'Dodaj posiłek';

  @override
  String get clearFilters => 'Wyczyść filtry';

  @override
  String get shoppingEmpty => 'Twoja lista jest pusta';

  @override
  String get shoppingEmptySubtitle => 'Dodaj produkty lub importuj z przepisów';

  @override
  String get shoppingAddItem => 'Dodaj produkt...';

  @override
  String get shoppingCheckedItems => 'Zaznaczone produkty';

  @override
  String get shoppingClearChecked => 'Usuń zaznaczone';

  @override
  String get shoppingClearAll => 'Usuń wszystko';

  @override
  String get shoppingCategories => 'Kategorie zakupów';

  @override
  String get shoppingUncategorized => 'Bez kategorii';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produktu',
      many: '$count produktów',
      few: '$count produkty',
      one: '1 produkt',
      zero: 'Brak produktów',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Udostępniona';

  @override
  String get settingsTitle => 'Ustawienia';

  @override
  String get settingsAppearance => 'Wygląd';

  @override
  String get settingsTheme => 'Motyw';

  @override
  String get settingsThemeMode => 'Tryb motywu';

  @override
  String get settingsThemeModeSystem => 'Systemowy';

  @override
  String get settingsThemeModeLight => 'Jasny';

  @override
  String get settingsThemeModeDark => 'Ciemny';

  @override
  String get settingsLanguage => 'Język';

  @override
  String get settingsMeasurements => 'Miary';

  @override
  String get settingsMeasurementsUS => 'US (szklanki, oz)';

  @override
  String get settingsMeasurementsMetric => 'Metryczne (ml, g)';

  @override
  String get settingsKitchenBuddy => 'Kitchen Buddy';

  @override
  String get settingsKitchenBuddySubtitle => 'Uroczy mały kucharz, którego przebierasz za monety';

  @override
  String get settingsRecipes => 'Przepisy';

  @override
  String get settingsManageCourses => 'Zarządzaj daniami';

  @override
  String get settingsManageCategories => 'Zarządzaj kategoriami';

  @override
  String get settingsManageTags => 'Zarządzaj tagami';

  @override
  String get settingsData => 'Dane';

  @override
  String get settingsExport => 'Eksportuj dane';

  @override
  String get settingsExportSubtitle => 'Kopia zapasowa przepisów';

  @override
  String get settingsImport => 'Importuj dane';

  @override
  String get settingsImportSubtitle => 'Przywróć z kopii zapasowej';

  @override
  String get settingsImportFromApps => 'Importuj z innych aplikacji';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela i inne';

  @override
  String get settingsAbout => 'O aplikacji';

  @override
  String settingsVersion(String version) {
    return 'Wersja $version';
  }

  @override
  String get settingsPrivacy => 'Polityka prywatności';

  @override
  String get settingsTerms => 'Warunki usługi';

  @override
  String get settingsFeedback => 'Wyślij opinię';

  @override
  String get importTitle => 'Importuj';

  @override
  String get importCreate => 'Utwórz';

  @override
  String get importCreateSubtitle => 'Napisz własny przepis';

  @override
  String get importSubtitle => 'Z URL, obrazu lub pliku';

  @override
  String get importChooseMethod => 'Jak chcesz dodać przepis?';

  @override
  String get importProgress => 'Importowanie przepisu...';

  @override
  String get importFromURL => 'Z URL';

  @override
  String get importFromImage => 'Z obrazu';

  @override
  String get importFromFile => 'Z pliku';

  @override
  String get importFromText => 'Importuj z tekstu';

  @override
  String get importProcessing => 'Przetwarzanie...';

  @override
  String get importSuccess => 'Przepis zaimportowany pomyślnie';

  @override
  String get importError => 'Nie udało się zaimportować';

  @override
  String get importBulkTitle => 'Importuj przepisy';

  @override
  String importBulkFound(int count) {
    return 'Znaleziono $count przepisów';
  }

  @override
  String get importBulkImportAll => 'Importuj wszystko';

  @override
  String get importBulkImportFirst => 'Importuj pierwszy';

  @override
  String get searchTitle => 'Szukaj';

  @override
  String get searchHint => 'Szukaj przepisów...';

  @override
  String get searchNoResults => 'Nie znaleziono przepisów';

  @override
  String get searchFilters => 'Filtry';

  @override
  String get actionSave => 'Zapisz';

  @override
  String get actionCancel => 'Anuluj';

  @override
  String get actionDelete => 'Usuń';

  @override
  String get actionEdit => 'Edytuj';

  @override
  String get actionAdd => 'Dodaj';

  @override
  String get actionDone => 'Gotowe';

  @override
  String get actionClose => 'Zamknij';

  @override
  String get actionConfirm => 'Potwierdź';

  @override
  String get actionUndo => 'Cofnij';

  @override
  String get actionRetry => 'Spróbuj ponownie';

  @override
  String get actionCopy => 'Kopiuj';

  @override
  String get actionPaste => 'Wklej';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => 'Udostępnij';

  @override
  String get actionClear => 'Wyczyść';

  @override
  String get errorGeneric => 'Coś poszło nie tak';

  @override
  String get errorNetwork => 'Błąd sieci. Sprawdź połączenie.';

  @override
  String get errorNotFound => 'Nie znaleziono';

  @override
  String get errorInvalidURL => 'Nieprawidłowy URL';

  @override
  String get successSaved => 'Zapisano pomyślnie';

  @override
  String get successDeleted => 'Usunięto pomyślnie';

  @override
  String get successCopied => 'Skopiowano do schowka';

  @override
  String get confirmDeleteTitle => 'Potwierdź usunięcie';

  @override
  String get confirmDeleteMessage => 'Tej akcji nie można cofnąć.';

  @override
  String get emptyStateTitle => 'Tu jeszcze nic nie ma';

  @override
  String get emptyStateSubtitle => 'Zacznij dodając swój pierwszy element';

  @override
  String get dateToday => 'Dziś';

  @override
  String get dateYesterday => 'Wczoraj';

  @override
  String get dateTomorrow => 'Jutro';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minuty',
      many: 'minut',
      few: 'minuty',
      one: 'minuta',
    );
    return '$count $_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'godziny',
      many: 'godzin',
      few: 'godziny',
      one: 'godzina',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Kosz';

  @override
  String get trashEmpty => 'Kosz jest pusty';

  @override
  String get trashEmptySubtitle => 'Usunięte przepisy pojawiają się tu przez 30 dni';

  @override
  String get trashRestore => 'Przywróć';

  @override
  String get trashRestored => 'przywrócono';

  @override
  String get trashDeletePermanently => 'Usuń trwale';

  @override
  String get trashEmptyTrash => 'Opróżnij kosz';

  @override
  String get trashEmptyConfirm => 'Spowoduje to trwałe usunięcie wszystkich przepisów w koszu. Tej akcji nie można cofnąć.';

  @override
  String get trashEmptied => 'Kosz opróżniony';

  @override
  String get trashDeleted => 'Usunięto';

  @override
  String get trashDeletedToday => 'Usunięto dziś';

  @override
  String get trashDeletedYesterday => 'Usunięto wczoraj';

  @override
  String trashDeletedDaysAgo(int days) {
    return 'Usunięto $days dni temu';
  }

  @override
  String get trashExpiresToday => 'Wygasa dziś';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Pozostało',
      many: 'Pozostało',
      few: 'Pozostały',
      one: 'Pozostał',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'dnia',
      many: 'dni',
      few: 'dni',
      one: 'dzień',
    );
    return '$_temp0 $days $_temp1';
  }

  @override
  String get cookingModeTitle => 'Tryb gotowania';

  @override
  String get cookingSetTimer => 'Ustaw timer';

  @override
  String get cookingTimerDone => 'Timer gotowy!';

  @override
  String get cookingTimerFinished => 'Twój timer się skończył.';

  @override
  String get cookingExitTitle => 'Wyjść z trybu gotowania?';

  @override
  String get cookingExitMessage => 'Twój postęp zostanie utracony.';

  @override
  String get cookingExit => 'Wyjdź';

  @override
  String get cookingFinish => 'Zakończ';

  @override
  String get taxonomyAddCourse => 'Dodaj danie';

  @override
  String get taxonomyEditCourse => 'Edytuj danie';

  @override
  String get taxonomyDeleteCourse => 'Usunąć danie?';

  @override
  String get taxonomyAddCategory => 'Dodaj kategorię';

  @override
  String get taxonomyEditCategory => 'Edytuj kategorię';

  @override
  String get taxonomyDeleteCategory => 'Usunąć kategorię?';

  @override
  String get taxonomyBuiltIn => 'Wbudowane';

  @override
  String get taxonomyCustom => 'Niestandardowe';

  @override
  String get taxonomyRestoreDefaults => 'Przywróć domyślne';

  @override
  String get taxonomyDefaultsRestored => 'Niestandardowe elementy usunięte, domyślne przywrócone';

  @override
  String get taxonomyCourseName => 'Nazwa dania';

  @override
  String get taxonomyCourseNameHint => 'np. Brunch, Przystawka';

  @override
  String get taxonomyCategoryName => 'Nazwa kategorii';

  @override
  String get taxonomyCategoryNameHint => 'np. Bezglutenowe, Niskowęglowodanowe';

  @override
  String get taxonomyEmojiHint => 'Dotknij pole emoji, aby edytować';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return 'Usunąć \"$name\"? Przepisy z tym daniem staną się bez kategorii.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return 'Usunąć \"$name\"? Przepisy z tą kategorią staną się bez kategorii.';
  }

  @override
  String get settingsQuickAccess => 'Szybki dostęp';

  @override
  String get settingsPlaceholders => 'Obrazy zastępcze';

  @override
  String get actionView => 'Wyświetl';

  @override
  String get browseViewAll => 'Wyświetl wszystkie przepisy';

  @override
  String browseRecipesTotal(int count) {
    return '$count przepisów łącznie';
  }

  @override
  String get browseCourses => 'Dania';

  @override
  String get browseCategories => 'Kategorie';

  @override
  String get browseNoCourse => 'Bez dania';

  @override
  String get browseUncategorized => 'Bez kategorii';

  @override
  String get favoritesTitle => 'Ulubione';

  @override
  String get favoritesEmpty => 'Brak ulubionych przepisów';

  @override
  String get favoritesEmptySubtitle => 'Dotknij gwiazdkę przy przepisie, aby go tu dodać';

  @override
  String get favoritesRemoved => 'Usunięto z ulubionych';

  @override
  String get recentTitle => 'Ostatnio oglądane';

  @override
  String get recentEmpty => 'Brak ostatnich przepisów';

  @override
  String get recentEmptySubtitle => 'Oglądane przepisy pojawią się tutaj';

  @override
  String get recentJustNow => 'Przed chwilą';

  @override
  String recentMinutesAgo(int count) {
    return '$count min temu';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count godz temu';
  }

  @override
  String get recentYesterday => 'Wczoraj';

  @override
  String recentDaysAgo(int count) {
    return '$count dni temu';
  }

  @override
  String get importFromUrl => 'Importuj z URL';

  @override
  String get importUrlHint => 'URL przepisu';

  @override
  String get importUrlPlaceholder => 'https://przyklad.pl/przepis';

  @override
  String get importFetch => 'Pobierz przepis';

  @override
  String get importFetching => 'Pobieranie...';

  @override
  String get importPreview => 'Podgląd';

  @override
  String get importRecipeFound => 'Znaleziono przepis!';

  @override
  String get importReviewSave => 'Przejrzyj i zapisz';

  @override
  String get importEditBeforeSave => 'Możesz edytować przepis przed zapisaniem';

  @override
  String get importSupportedSites => 'Obsługiwane strony';

  @override
  String get importSupportedSitesInfo => 'Działa z większością stron z przepisami!';

  @override
  String get importFromScan => 'Skanuj przepis';

  @override
  String get importFromPdf => 'Importuj z PDF';

  @override
  String get cookbookNew => 'Nowa książka';

  @override
  String get cookbookNameLabel => 'Nazwa książki';

  @override
  String get cookbookNameHint => 'np. Przepisy rodzinne';

  @override
  String get cookbookDescLabel => 'Opis';

  @override
  String get cookbookDescHint => 'Kolekcja przepisów...';

  @override
  String get cookbookAddCover => 'Dodaj okładkę';

  @override
  String get cookbookTapToAdd => 'Dotknij, aby dodać obraz okładki';

  @override
  String get cookbookDeleteTitle => 'Usunąć książkę?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zostaną przeniesione',
      many: 'Zostaną przeniesione',
      few: 'Zostaną przeniesione',
      one: 'Zostanie przeniesiony',
    );
    return 'Ta książka zawiera $count $_temp0. $_temp1 do kosza.';
  }

  @override
  String get cookbookCannotDelete => 'Nie możesz usunąć swojej jedynej książki';

  @override
  String get fontSizeTitle => 'Rozmiar tekstu';

  @override
  String get fontSizeReset => 'Przywróć domyślny';

  @override
  String get fontSizeSmaller => 'Mniejszy tekst';

  @override
  String get fontSizeLarger => 'Większy tekst';

  @override
  String get defaultCookbookName => 'Moje przepisy';

  @override
  String get defaultCookbookDescription => 'Twoja osobista kolekcja przepisów';

  @override
  String get defaultShoppingListName => 'Lista zakupów';

  @override
  String get courseBreakfast => 'Śniadanie';

  @override
  String get courseLunch => 'Obiad';

  @override
  String get courseDinner => 'Kolacja';

  @override
  String get courseAppetizer => 'Przystawka';

  @override
  String get courseSoup => 'Zupa';

  @override
  String get courseSalad => 'Sałatka';

  @override
  String get courseMain => 'Danie główne';

  @override
  String get courseSide => 'Dodatek';

  @override
  String get courseDessert => 'Deser';

  @override
  String get courseSnack => 'Przekąska';

  @override
  String get courseBeverage => 'Napój';

  @override
  String get categoryQuick => 'Szybkie i łatwe';

  @override
  String get categoryHealthy => 'Zdrowe';

  @override
  String get categoryComfort => 'Pocieszające';

  @override
  String get categoryVegetarian => 'Wegetariańskie';

  @override
  String get categoryVegan => 'Wegańskie';

  @override
  String get categoryGlutenFree => 'Bezglutenowe';

  @override
  String get categoryDairyFree => 'Bez nabiału';

  @override
  String get categoryLowCarb => 'Niskowęglowodanowe';

  @override
  String get categorySpicy => 'Ostre';

  @override
  String get categoryFamilyFriendly => 'Dla rodziny';

  @override
  String get categoryParty => 'Impreza';

  @override
  String get categoryHoliday => 'Święta';

  @override
  String get categoryBbq => 'Grill i BBQ';

  @override
  String get categoryBaking => 'Pieczenie';

  @override
  String get shoppingProduce => 'Owoce i warzywa';

  @override
  String get shoppingDairy => 'Nabiał i jajka';

  @override
  String get shoppingMeat => 'Mięso i drób';

  @override
  String get shoppingSeafood => 'Owoce morza';

  @override
  String get shoppingBakery => 'Piekarnia';

  @override
  String get shoppingFrozen => 'Mrożonki';

  @override
  String get shoppingPantry => 'Spiżarnia';

  @override
  String get shoppingSpices => 'Przyprawy';

  @override
  String get shoppingBeverages => 'Napoje';

  @override
  String get shoppingSnacks => 'Przekąski';

  @override
  String get shoppingInternational => 'Międzynarodowe';

  @override
  String get shoppingOther => 'Inne';

  @override
  String get unitCup => 'szklanka';

  @override
  String get unitCups => 'szklanki';

  @override
  String get unitTablespoon => 'łyżka stołowa';

  @override
  String get unitTablespoonAbbrev => 'łyżka';

  @override
  String get unitTeaspoon => 'łyżeczka';

  @override
  String get unitTeaspoonAbbrev => 'łyżeczka';

  @override
  String get unitFluidOunce => 'uncja płynu';

  @override
  String get unitFluidOunceAbbrev => 'fl oz';

  @override
  String get unitPint => 'pinta';

  @override
  String get unitQuart => 'kwarta';

  @override
  String get unitGallon => 'galon';

  @override
  String get unitMilliliter => 'mililitr';

  @override
  String get unitMilliliterAbbrev => 'ml';

  @override
  String get unitLiter => 'litr';

  @override
  String get unitLiterAbbrev => 'L';

  @override
  String get unitOunce => 'uncja';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'funt';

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
  String get unitPinch => 'szczypta';

  @override
  String get unitDash => 'odrobina';

  @override
  String get unitClove => 'ząbek';

  @override
  String get unitCloves => 'ząbki';

  @override
  String get unitHead => 'główka';

  @override
  String get unitBunch => 'pęczek';

  @override
  String get unitCan => 'puszka';

  @override
  String get unitPackage => 'opakowanie';

  @override
  String get unitSlice => 'plasterek';

  @override
  String get unitSlices => 'plasterki';

  @override
  String get unitPiece => 'kawałek';

  @override
  String get unitPieces => 'kawałki';

  @override
  String get unitWhole => 'cały';

  @override
  String get unitLarge => 'duży';

  @override
  String get unitMedium => 'średni';

  @override
  String get unitSmall => 'mały';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'cal';

  @override
  String get unitInches => 'cale';

  @override
  String get unitInchAbbrev => 'in';

  @override
  String get unitCentimeter => 'centymetr';

  @override
  String get unitCentimeterAbbrev => 'cm';

  @override
  String get unitMillimeter => 'milimetr';

  @override
  String get unitMillimeterAbbrev => 'mm';

  @override
  String get convertUnitsTitle => 'Przelicz jednostki';

  @override
  String get convertMetricToImperial => 'Metryczne → Imperialne';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'Imperialne → Metryczne';

  @override
  String get convertImperialToMetricDesc => 'szklanki → ml, oz → g, łyżeczki → ml';

  @override
  String get convertResetToOriginal => 'Przywróć oryginał';

  @override
  String get settingsRecipeLayout => 'Układ przepisu';

  @override
  String get settingsRecipeLayoutDescription => 'Wybierz jak wyświetlane są składniki i instrukcje';

  @override
  String get settingsRecipeDisplay => 'Wyświetlanie przepisów';

  @override
  String get layoutStacked => 'Stosowany';

  @override
  String get layoutStackedDescription => 'Cała zawartość na przewijalnej liście';

  @override
  String get layoutTabbed => 'Zakładki';

  @override
  String get layoutTabbedDescription => 'Przesuń między składnikami a instrukcjami';

  @override
  String get recipeSwipeHint => 'Przesuń, aby zmienić sekcję';

  @override
  String get recipeIngredients => 'Składniki';

  @override
  String get recipeInstructions => 'Instrukcje';

  @override
  String get dateNextWeek => 'W przyszłym tygodniu';

  @override
  String get timeJustNow => 'Przed chwilą';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty temu',
      many: '$count minut temu',
      few: '$count minuty temu',
      one: '1 minutę temu',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny temu',
      many: '$count godzin temu',
      few: '$count godziny temu',
      one: '1 godzinę temu',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count dnia temu',
      many: '$count dni temu',
      few: '$count dni temu',
      one: '1 dzień temu',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodnia temu',
      many: '$count tygodni temu',
      few: '$count tygodnie temu',
      one: '1 tydzień temu',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count miesiąca temu',
      many: '$count miesięcy temu',
      few: '$count miesiące temu',
      one: '1 miesiąc temu',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count roku temu',
      many: '$count lat temu',
      few: '$count lata temu',
      one: '1 rok temu',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minuty',
      many: '$count minut',
      few: '$count minuty',
      one: '1 minutę',
    );
    return 'za $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count godziny',
      many: '$count godzin',
      few: '$count godziny',
      one: '1 godzinę',
    );
    return 'za $_temp0';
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
      other: '$count godz',
      many: '$count godz',
      few: '$count godz',
      one: '1 godz',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours godz $minutes min';
  }

  @override
  String countRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu',
      many: '$count przepisów',
      few: '$count przepisy',
      one: '1 przepis',
      zero: 'Brak przepisów',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count składnika',
      many: '$count składników',
      few: '$count składniki',
      one: '1 składnik',
      zero: 'Brak składników',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroku',
      many: '$count kroków',
      few: '$count kroki',
      one: '1 krok',
      zero: 'Brak kroków',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produktu',
      many: '$count produktów',
      few: '$count produkty',
      one: '1 produkt',
      zero: 'Brak produktów',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    return '$count zaznaczono';
  }

  @override
  String get errorGenericTitle => 'Błąd';

  @override
  String get errorGenericMessage => 'Coś poszło nie tak. Spróbuj ponownie.';

  @override
  String get errorNetworkTitle => 'Błąd połączenia';

  @override
  String get errorNetworkMessage => 'Sprawdź połączenie internetowe i spróbuj ponownie.';

  @override
  String get errorNotFoundTitle => 'Nie znaleziono';

  @override
  String get errorNotFoundMessage => 'Żądana zawartość nie została znaleziona.';

  @override
  String get errorInvalidUrlTitle => 'Nieprawidłowy URL';

  @override
  String get errorInvalidUrlMessage => 'Wprowadź prawidłowy URL zaczynający się od http:// lub https://';

  @override
  String get errorPermissionDenied => 'Odmowa dostępu';

  @override
  String get errorStorageFull => 'Pamięć pełna';

  @override
  String get errorFileNotFound => 'Plik nie znaleziony';

  @override
  String get errorUnsupportedFormat => 'Nieobsługiwany format pliku';

  @override
  String get errorParsingFailed => 'Nie udało się przetworzyć zawartości';

  @override
  String get errorSaveFailed => 'Nie udało się zapisać';

  @override
  String get errorLoadFailed => 'Nie udało się załadować';

  @override
  String get errorDeleteFailed => 'Nie udało się usunąć';

  @override
  String get errorImportFailed => 'Nie udało się zaimportować';

  @override
  String get errorExportFailed => 'Nie udało się wyeksportować';

  @override
  String get errorCameraAccess => 'Nie można uzyskać dostępu do kamery';

  @override
  String get errorGalleryAccess => 'Nie można uzyskać dostępu do galerii';

  @override
  String get errorTimeout => 'Przekroczono czas';

  @override
  String get errorServerError => 'Błąd serwera. Spróbuj ponownie później.';

  @override
  String get errorNoRecipeFound => 'Nie znaleziono przepisu na tej stronie';

  @override
  String get errorInvalidRecipe => 'Nieprawidłowe dane przepisu';

  @override
  String get errorDuplicateRecipe => 'Ten przepis już istnieje';

  @override
  String get validationRequired => 'To pole jest wymagane';

  @override
  String validationTooShort(int min) {
    return 'Musi zawierać co najmniej $min znaków';
  }

  @override
  String validationTooLong(int max) {
    return 'Musi zawierać mniej niż $max znaków';
  }

  @override
  String get validationInvalidEmail => 'Wprowadź prawidłowy adres e-mail';

  @override
  String get validationInvalidUrl => 'Wprowadź prawidłowy URL';

  @override
  String get validationInvalidNumber => 'Wprowadź prawidłową liczbę';

  @override
  String validationMinValue(int min) {
    return 'Musi wynosić co najmniej $min';
  }

  @override
  String validationMaxValue(int max) {
    return 'Musi wynosić co najwyżej $max';
  }

  @override
  String get photoTakePhoto => 'Zrób zdjęcie';

  @override
  String get photoChooseFromGallery => 'Wybierz z galerii';

  @override
  String get photoRemoveImage => 'Usuń obraz';

  @override
  String get shareAsText => 'Tekst';

  @override
  String get shareAsImage => 'Obraz';

  @override
  String get shareAsFile => 'Udostępnij jako plik';

  @override
  String get shareQrCode => 'Kod QR przepisu';

  @override
  String get languageSystem => 'Domyślny systemu';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Oryginał';

  @override
  String get scalingHalf => 'Połowa';

  @override
  String get scalingDouble => 'Podwójny';

  @override
  String get scalingTriple => 'Potrójny';

  @override
  String get scalingCustom => 'Niestandardowy';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porcji',
      many: '$count porcji',
      few: '$count porcje',
      one: '1 porcja',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Importuj przepis';

  @override
  String get importFile => 'Plik';

  @override
  String get importImage => 'Obraz';

  @override
  String get importPaste => 'Wklej';

  @override
  String get importPasteUrl => 'Wklej URL przepisu';

  @override
  String get importOr => 'OR';

  @override
  String get importSupportsFormats => 'Obsługuje eksporty z Paprika i Mela oraz pliki JSON i ZIP';

  @override
  String get importFromSocialMedia => 'Importuj przepisy z dowolnej platformy społecznościowej lub strony internetowej.';

  @override
  String get tagsTitle => 'Tagi';

  @override
  String get tagsSelect => 'Wybierz tagi';

  @override
  String get tagsNoTags => 'Brak tagów';

  @override
  String get tagsCreate => 'Utwórz tag';

  @override
  String get tagsCreateNew => 'Utwórz nowy tag';

  @override
  String get tagsEnterName => 'Nazwa tagu';

  @override
  String get tagsSearch => 'Szukaj tagów...';

  @override
  String get tagsSuggested => 'Sugerowane tagi';

  @override
  String get tagsRecent => 'Ostatnio używane';

  @override
  String get tagsAll => 'Wszystkie tagi';

  @override
  String get tagVegetarian => 'Wegetariańskie';

  @override
  String get tagVegan => 'Wegańskie';

  @override
  String get tagGlutenFree => 'Bezglutenowe';

  @override
  String get tagDairyFree => 'Bez nabiału';

  @override
  String get tagNutFree => 'Bez orzechów';

  @override
  String get tagLowCarb => 'Niskowęglowodanowe';

  @override
  String get tagKeto => 'Keto';

  @override
  String get tagPaleo => 'Paleo';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Szybkie';

  @override
  String get tagEasy => 'Łatwe';

  @override
  String get tagHealthy => 'Zdrowe';

  @override
  String get tagComfortFood => 'Pocieszające';

  @override
  String get tagFamilyFriendly => 'Dla rodziny';

  @override
  String get tagKidFriendly => 'Dla dzieci';

  @override
  String get tagMealPrep => 'Przygotowanie';

  @override
  String get tagOnePot => 'Jeden garnek';

  @override
  String get tagInstantPot => 'Instant Pot';

  @override
  String get tagSlowCooker => 'Wolnowar';

  @override
  String get tagAirFryer => 'Frytkownica beztłuszczowa';

  @override
  String get tagGrill => 'Grill';

  @override
  String get tagBBQ => 'BBQ';

  @override
  String get tagHoliday => 'Święta';

  @override
  String get tagParty => 'Impreza';

  @override
  String get tagBudget => 'Oszczędne';

  @override
  String get tagSpicy => 'Ostre';

  @override
  String get tagSweet => 'Słodkie';

  @override
  String get tagSavory => 'Wytrawne';

  @override
  String get tagLight => 'Lekkie';

  @override
  String get tagHearty => 'Sycące';

  @override
  String get tagSummer => 'Lato';

  @override
  String get tagWinter => 'Zima';

  @override
  String get tagFall => 'Jesień';

  @override
  String get tagSpring => 'Wiosna';

  @override
  String get settingsImagePlaceholders => 'Obrazy zastępcze';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Wybierz co wyświetla się gdy brakuje obrazów';

  @override
  String get settingsQuickAccessSubtitle => 'Skonfiguruj szybki dostęp';

  @override
  String get settingsManageCoursesSubtitle => 'Dodawaj, edytuj lub usuwaj dania';

  @override
  String get settingsManageCategoriesSubtitle => 'Dodawaj, edytuj lub usuwaj kategorie';

  @override
  String get settingsShoppingCategories => 'Kategorie zakupów';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Organizuj produkty według alejek';

  @override
  String get shoppingIngredientMappings => 'Mapowania składników';

  @override
  String shoppingPriority(int priority) {
    return 'Priorytet: $priority';
  }

  @override
  String get shoppingAddCategory => 'Dodaj kategorię';

  @override
  String get shoppingEditCategory => 'Edytuj kategorię';

  @override
  String get shoppingDeleteCategory => 'Usunąć kategorię?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return 'Usunąć \"$name\"? Produkty staną się bez kategorii.';
  }

  @override
  String get shoppingCategoryName => 'Nazwa';

  @override
  String get shoppingSearchIngredients => 'Szukaj składników...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przypisania',
      many: 'przypisań',
      few: 'przypisania',
      one: 'przypisanie',
    );
    return 'Dotknij kategorię, aby zmienić lokalizację. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Kategoria dla \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" przeniesiono do $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" przywrócono domyślnie';
  }

  @override
  String get actionReset => 'Resetuj';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" przeniesiono do $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" przywrócono domyślnie';
  }

  @override
  String get addPhoto => 'Dodaj zdjęcie';

  @override
  String get addPhotoSubtitle => 'Dotknij, aby wybrać z galerii lub aparatu';

  @override
  String get viewAllRecipes => 'Wyświetl wszystkie przepisy';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return '$count $_temp0 łącznie';
  }

  @override
  String get coursesTitle => 'Dania';

  @override
  String get categoriesTitle => 'Kategorie';

  @override
  String get courseBrunch => 'Brunch';

  @override
  String get courseMainDish => 'Danie główne';

  @override
  String get courseSideDish => 'Dodatek';

  @override
  String get courseSauce => 'Sos';

  @override
  String get courseBread => 'Chleb';

  @override
  String get categoryBean => 'Rośliny strączkowe';

  @override
  String get categoryBread => 'Chleb';

  @override
  String get categoryBurritoTaco => 'Burrito/Taco';

  @override
  String get categoryCasserole => 'Zapiekanka';

  @override
  String get categoryChickenSteakMeat => 'Kurczak/Stek/Mięso';

  @override
  String get categoryDessert => 'Deser';

  @override
  String get categoryFish => 'Ryba';

  @override
  String get categoryFruit => 'Owoce';

  @override
  String get categoryPasta => 'Makaron';

  @override
  String get categoryPizza => 'Pizza';

  @override
  String get categoryPork => 'Wieprzowina';

  @override
  String get categoryRice => 'Ryż';

  @override
  String get categorySandwich => 'Kanapka';

  @override
  String get categorySeafood => 'Owoce morza';

  @override
  String get categorySoup => 'Zupa';

  @override
  String get categoryVegetable => 'Warzywa';

  @override
  String get or => 'lub';

  @override
  String get and => 'i';

  @override
  String get wordOf => 'z';

  @override
  String get items => 'produkty';

  @override
  String get more => 'więcej';

  @override
  String get moreLabel => 'Więcej';

  @override
  String get less => 'mniej';

  @override
  String get all => 'Wszystko';

  @override
  String get none => 'Żaden';

  @override
  String get other => 'Inne';

  @override
  String get custom => 'Niestandardowy';

  @override
  String get defaultValue => 'Domyślny';

  @override
  String get required => 'Wymagany';

  @override
  String get optional => 'Opcjonalny';

  @override
  String get photoChooseGallery => 'Wybierz z galerii';

  @override
  String get importFirstRecipe => 'Importuj pierwszy';

  @override
  String get importAllRecipes => 'Importuj wszystkie';

  @override
  String get parseRecipe => 'Rozpoznaj przepis';

  @override
  String get shareRecipe => 'Udostępnij przepis';

  @override
  String get shareExport => 'Eksportuj';

  @override
  String shareServings(int count) {
    return 'Porcje: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Przygotowanie: $minutes min';
  }

  @override
  String shareCook(int minutes) {
    return 'Gotowanie: $minutes min';
  }

  @override
  String get shareFromApp => 'Udostępniono z Recipe Spellbook ✨';

  @override
  String get shareCreatingCard => 'Tworzenie karty przepisu...';

  @override
  String shareCheckRecipe(String title) {
    return 'Sprawdź ten przepis: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Błąd podczas tworzenia obrazu: $error';
  }

  @override
  String get editItem => 'Edytuj produkt';

  @override
  String get selectAll => 'Zaznacz wszystko';

  @override
  String get selectNone => 'Odznacz wszystko';

  @override
  String get viewPlanner => 'Otwórz planer';

  @override
  String get planNow => 'Zaplanuj teraz';

  @override
  String get loadingText => 'Ładowanie...';

  @override
  String get errorText => 'Błąd';

  @override
  String get errorLoadingMeals => 'Błąd ładowania posiłków';

  @override
  String get readingImage => 'Czytanie obrazu...';

  @override
  String get parsingRecipe => 'Przetwarzanie przepisu...';

  @override
  String get noTextInImage => 'Nie znaleziono tekstu na obrazie';

  @override
  String failedProcessImage(String error) {
    return 'Przetwarzanie obrazu nie powiodło się: $error';
  }

  @override
  String get cookingModeExit => 'Wyjdź z trybu gotowania';

  @override
  String cookingModeStep(int current, int total) {
    return 'Krok $current z $total';
  }

  @override
  String get cookingModePrevious => 'Poprzedni';

  @override
  String get cookingModeNext => 'Następny';

  @override
  String get cookingModeFinish => 'Zakończ';

  @override
  String get cookingModeCompleted => 'Przepis gotowy!';

  @override
  String get cookingModeGreatJob => 'Świetna robota! Smacznego.';

  @override
  String get mealPlanBreakfast => 'Śniadanie';

  @override
  String get mealPlanLunch => 'Obiad';

  @override
  String get mealPlanDinner => 'Kolacja';

  @override
  String get mealPlanSnack => 'Przekąska';

  @override
  String get mealPlanAddMeal => 'Dodaj posiłek';

  @override
  String get mealPlanRemove => 'Usuń z planu';

  @override
  String get mealPlanNoMeals => 'Brak zaplanowanych posiłków';

  @override
  String get mealPlanTapToAdd => 'Naciśnij + aby dodać posiłek';

  @override
  String get thisWeek => 'W tym tygodniu';

  @override
  String get itemName => 'Nazwa produktu';

  @override
  String get addToShoppingList => 'Dodaj do listy zakupów';

  @override
  String get addToList => 'Dodaj do listy';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return 'Dodano $count $_temp0 do listy';
  }

  @override
  String get scanToImport => 'Skanuj, aby zaimportować przepis';

  @override
  String xOfY(int current, int total) {
    return '$current z $total';
  }

  @override
  String addItems(int count) {
    return 'Dodaj $count produktów';
  }

  @override
  String failedToParse(String error) {
    return 'Przetwarzanie nie powiodło się: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Import nie powiódł się: $error';
  }

  @override
  String get groupBy => 'Grupuj według';

  @override
  String get cookbookHint => 'Dotknij, aby wybrać • Przytrzymaj, aby edytować';

  @override
  String get rename => 'Zmień nazwę';

  @override
  String get renameCookbook => 'Zmień nazwę książki';

  @override
  String get seeAll => 'Zobacz wszystko';

  @override
  String get imagePlaceholders => 'Obrazy zastępcze';

  @override
  String get imagePlaceholdersSubtitle => 'Wybierz, co pokazywać, gdy brakuje obrazów';

  @override
  String get homeScreenSection => 'Ekran główny';

  @override
  String get quickAccessSubtitle => 'Skonfiguruj, co pojawia się w Szybkim dostępie';

  @override
  String get manageCoursesSubtitle => 'Dodawaj, edytuj i usuwaj dania';

  @override
  String get manageCategoriesSubtitle => 'Dodawaj, edytuj i usuwaj kategorie';

  @override
  String get shoppingCategoriesSubtitle => 'Porządkuj produkty według działów sklepu';

  @override
  String get syncSection => 'Synchronizacja';

  @override
  String get cloudSync => 'Synchronizacja z chmurą';

  @override
  String get comingSoon => 'Wkrótce';

  @override
  String get resetApp => 'Resetuj aplikację';

  @override
  String get resetAppSubtitle => 'Usuń wszystkie dane trwale';

  @override
  String get trashSubtitle => 'Usunięte przepisy (30 dni przechowywania)';

  @override
  String get importRecipeTitle => 'Importuj przepis';

  @override
  String get importSocialMedia => 'Importuj przepisy z mediów społecznościowych lub dowolnej strony.';

  @override
  String get pasteRecipeUrl => 'Wklej URL przepisu';

  @override
  String get orDivider => 'LUB';

  @override
  String get fileOption => 'Plik';

  @override
  String get imageOption => 'Obraz';

  @override
  String get pasteOption => 'Wklej';

  @override
  String get supportedFormats => 'Obsługuje Paprika, Mela, JSON, ZIP';

  @override
  String get pasteRecipeTitle => 'Wklej przepis';

  @override
  String get pasteRecipeHint => 'Wklej tutaj swój przepis...';

  @override
  String get quickAccessHelpIntro => 'Te odznaki pokazują dlaczego przepisy tu są:';

  @override
  String get quickAccessHelpMealPlan => 'Zaplanowane na dziś';

  @override
  String get quickAccessHelpPinned => 'Przypiąłeś ten przepis';

  @override
  String get quickAccessHelpRecent => 'Ostatnio oglądane';

  @override
  String get openCalendar => 'Otwórz kalendarz';

  @override
  String get editNotes => 'Edytuj notatki';

  @override
  String get addNotesHint => 'Dodaj notatki...';

  @override
  String get moveToAnotherDay => 'Przenieś na inny dzień';

  @override
  String get addToPlan => 'Dodaj do planu';

  @override
  String importBulkQuestion(int count) {
    return 'Czy chcesz zaimportować wszystkie $count przepisy, czy wybierać indywidualnie?';
  }

  @override
  String get importingRecipes => 'Importowanie przepisów...';

  @override
  String importedRecipesCount(int count) {
    return 'Zaimportowano $count przepisów';
  }

  @override
  String get extractingArchive => 'Rozpakowywanie archiwum...';

  @override
  String get themeSpellbook => 'Księga zaklęć';

  @override
  String get themeForest => 'Las';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeSunset => 'Zachód słońca';

  @override
  String get themeMidnight => 'Północ';

  @override
  String get themeRose => 'Różowy';

  @override
  String get colorTheme => 'Motyw kolorów';

  @override
  String get colorThemeSubtitle => 'Wybierz paletę kolorów';

  @override
  String get preview => 'Podgląd';

  @override
  String get previewPrimary => 'Podstawowy';

  @override
  String get previewSecondary => 'Wtórny';

  @override
  String get previewTertiary => 'Trzeciorzędny';

  @override
  String get previewError => 'Błąd';

  @override
  String get placeholderDescription => 'Wybierz co wyświetla się gdy przepisy lub książki nie mają obrazów.';

  @override
  String get recipePlaceholders => 'Obrazy przepisów';

  @override
  String get cookbookPlaceholders => 'Obrazy książek';

  @override
  String get defaultImages => 'Domyślne obrazy';

  @override
  String get defaultImagesDescription => 'Domyślne grafiki aplikacji dla przepisów i książek kucharskich';

  @override
  String get themeBased => 'Na podstawie motywu';

  @override
  String get themeBasedDescription => 'Gradient z logo według Twojego motywu';

  @override
  String get groupBySection => 'Według alejki';

  @override
  String get groupByRecipe => 'Według przepisu';

  @override
  String get groupByUngrouped => 'Bez grupowania';

  @override
  String get copyAsText => 'Kopiuj jako tekst';

  @override
  String get printList => 'Drukuj listę';

  @override
  String get manageLists => 'Zarządzaj listami';

  @override
  String get newList => 'Nowy';

  @override
  String get newShoppingList => 'Nowa lista zakupów';

  @override
  String get listNameHint => 'Nazwa listy';

  @override
  String get recipeLayoutSetting => 'Układ';

  @override
  String get recipeLayoutSettingSubtitle => 'Wybierz jak wyświetlane są przepisy';

  @override
  String get layoutTabbedOption => 'Widok zakładkowy';

  @override
  String get layoutStackedOption => 'Widok stosowany';

  @override
  String get nutrientsTitle => 'Wartości odżywcze';

  @override
  String get nutrientsSubtitle => 'Informacje odżywcze na porcję';

  @override
  String get addNutrients => 'Dodaj informacje odżywcze';

  @override
  String get calculateNutrients => 'Oblicz ze składników';

  @override
  String get nutrientsDisclaimer => 'Wartości odżywcze są szacunkowe.';

  @override
  String get calories => 'Kalorie';

  @override
  String get protein => 'Białko';

  @override
  String get carbohydrates => 'Węglowodany';

  @override
  String get fat => 'Tłuszcz';

  @override
  String get fiber => 'Błonnik';

  @override
  String get sugar => 'Cukier';

  @override
  String get sodium => 'Sód';

  @override
  String get cholesterol => 'Cholesterol';

  @override
  String get saturatedFat => 'Tłuszcze nasycone';

  @override
  String get transFat => 'Tłuszcze trans';

  @override
  String get servingSize => 'Wielkość porcji';

  @override
  String get perServing => 'Na porcję';

  @override
  String get calculatingNutrients => 'Obliczanie wartości odżywczych...';

  @override
  String get nutrientsCalculated => 'Wartości odżywcze obliczone';

  @override
  String nutrientsFailed(String error) {
    return 'Nie można obliczyć wartości odżywczych: $error';
  }

  @override
  String get premiumFeature => 'Funkcja Premium';

  @override
  String get exportCurrentCookbook => 'Eksportuj bieżącą książkę';

  @override
  String get exporting => 'Eksportowanie...';

  @override
  String get exportAllCookbooks => 'Eksportuj wszystkie książki';

  @override
  String get importing => 'Importowanie...';

  @override
  String get importFromJson => 'Importuj z JSON';

  @override
  String get importFromJsonSubtitle => 'Wybierz plik kopii zapasowej';

  @override
  String get aboutDescription => 'Twój magiczny towarzysz do organizowania, planowania i gotowania pysznych posiłków.';

  @override
  String get madeWithLove => 'Stworzone z ❤️ dla kucharzy na całym świecie';

  @override
  String get resetAppWarning => 'Spowoduje to trwałe usunięcie wszystkich przepisów, planów posiłków, list zakupów i ustawień.';

  @override
  String get actionContinue => 'Kontynuuj';

  @override
  String get finalConfirmation => 'Ostateczne potwierdzenie';

  @override
  String get typeDeleteToConfirm => 'Wpisz USUŃ, aby potwierdzić';

  @override
  String get typeDeleteHint => 'USUŃ';

  @override
  String get resetScopeLocal => 'danych lokalnych';

  @override
  String get resetScopeCloud => 'danych w chmurze';

  @override
  String get resetScopeAll => 'wszystkich danych, synchronizacji w chmurze i Twojego konta';

  @override
  String get resetEverything => 'Zresetuj wszystko';

  @override
  String get resettingApp => 'Resetowanie...';

  @override
  String get appResetSuccess => 'Aplikacja zresetowana';

  @override
  String get resetFailed => 'Resetowanie nie powiodło się';

  @override
  String get successAdded => 'Dodano pomyślnie';

  @override
  String get selectToday => 'Wybierz dziś';

  @override
  String get selectTomorrow => 'Wybierz jutro';

  @override
  String get addedManually => 'Dodano ręcznie';

  @override
  String get unknownRecipe => 'Nieznany przepis';

  @override
  String get shoppingListEmpty => 'Twoja lista zakupów jest pusta';

  @override
  String get shoppingListEmptyHint => 'Dodaj produkty lub importuj z przepisów';

  @override
  String get settingsKitchenBuddyActive => 'Twój Kitchen Buddy jest gotowy do gotowania!';

  @override
  String get shoppingCheckAll => 'Zaznacz wszystko';

  @override
  String get shoppingUncheckAll => 'Odznacz wszystko';

  @override
  String get shoppingManageLists => 'Zarządzaj listami';

  @override
  String get shoppingNewList => 'Nowa lista zakupów';

  @override
  String get shoppingListName => 'Nazwa listy';

  @override
  String get shoppingLists => 'Listy zakupów';

  @override
  String get shoppingRenameList => 'Zmień nazwę listy';

  @override
  String get shoppingDeleteList => 'Usunąć listę?';

  @override
  String get categoryProduce => 'Owoce i warzywa';

  @override
  String get categoryDairy => 'Nabiał';

  @override
  String get categoryMeat => 'Mięso';

  @override
  String get categoryBakery => 'Piekarnia';

  @override
  String get categoryFrozen => 'Mrożonki';

  @override
  String get categoryBeverages => 'Napoje';

  @override
  String get categoryPantry => 'Spiżarnia';

  @override
  String get categorySpices => 'Przyprawy';

  @override
  String get categoryInternational => 'Międzynarodowe';

  @override
  String get categorySnacks => 'Przekąski';

  @override
  String get categoryOther => 'Inne';

  @override
  String get from => 'z';

  @override
  String get deleted => 'usunięto';

  @override
  String get currently => 'Aktualnie w';

  @override
  String get autoDetect => 'Automatyczne wykrywanie';

  @override
  String get category => 'Kategoria';

  @override
  String get actionNew => 'Nowy';

  @override
  String get actionCreate => 'Utwórz';

  @override
  String get tagsAdd => 'Dodaj tag';

  @override
  String get tagsSearchOrCreate => 'Szukaj lub utwórz tag...';

  @override
  String get tagsNoResults => 'Nie znaleziono tagów';

  @override
  String get color => 'Kolor';

  @override
  String get icon => 'Ikona';

  @override
  String get nutritionTitle => 'Wartości odżywcze';

  @override
  String get nutritionEmpty => 'Brak danych odżywczych';

  @override
  String get nutritionEmptyHint => 'Edytuj ten przepis i oblicz wartości odżywcze ze składników';

  @override
  String get scaled => 'przeskalowano';

  @override
  String get nutritionCalculate => 'Oblicz wartości odżywcze';

  @override
  String get nutritionCalculating => 'Obliczanie...';

  @override
  String get nutritionMatchingIngredients => 'Dopasowywanie składników do bazy USDA';

  @override
  String get nutritionCalculationFailed => 'Nie można obliczyć wartości odżywczych';

  @override
  String get nutritionDisclaimer => 'Wartości odżywcze są szacunkowe na podstawie danych USDA.';

  @override
  String get nutritionPerServing => 'Na porcję';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porcji',
      many: 'porcji',
      few: 'porcje',
      one: 'porcja',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Rozkład na składniki';

  @override
  String get nutritionIngredientsMatched => 'Dopasowane składniki';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched z $total dopasowanych';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count do sprawdzenia';
  }

  @override
  String get nutritionUncertain => 'sprawdź dopasowanie';

  @override
  String get nutritionNotFound => 'Brak dopasowania. Dotknij, aby wyszukać';

  @override
  String get nutritionRecalculate => 'Przelicz ponownie';

  @override
  String get nutritionOverwriteTitle => 'Nadpisać dane odżywcze?';

  @override
  String get nutritionOverwriteMessage => 'Ten przepis ma już dane odżywcze. Czy chcesz je przeliczyć?';

  @override
  String get nutritionCalculated => 'Wartości odżywcze obliczone pomyślnie';

  @override
  String get nutritionSave => 'Zapisz wartości odżywcze';

  @override
  String get nutritionSelectFood => 'Wybierz produkt USDA';

  @override
  String get nutritionSearchFood => 'Szukaj produktów...';

  @override
  String get nutritionNoResults => 'Brak wyników';

  @override
  String get nutritionCalories => 'Kalorie';

  @override
  String get nutritionProtein => 'Białko';

  @override
  String get nutritionCarbs => 'Węglowodany';

  @override
  String get nutritionFat => 'Tłuszcz całkowity';

  @override
  String get nutritionSaturatedFat => 'Tłuszcze nasycone';

  @override
  String get nutritionTransFat => 'Tłuszcze trans';

  @override
  String get nutritionFiber => 'Błonnik pokarmowy';

  @override
  String get nutritionSugar => 'Cukry';

  @override
  String get nutritionCholesterol => 'Cholesterol';

  @override
  String get nutritionSodium => 'Sód';

  @override
  String get nutritionPotassium => 'Potas';

  @override
  String get nutritionCalcium => 'Wapń';

  @override
  String get nutritionIron => 'Żelazo';

  @override
  String get nutritionVitaminA => 'Witamina A';

  @override
  String get nutritionVitaminC => 'Witamina C';

  @override
  String get nutritionVitaminD => 'Witamina D';

  @override
  String get layoutInfoText => 'Dane odżywcze pojawiają się w obu układach.';

  @override
  String get settingsManageTagsSubtitle => 'Twórz i organizuj tagi';

  @override
  String get nutritionTotal => 'Łącznie';

  @override
  String get nutritionAutoCalculate => 'Automatyczne obliczanie';

  @override
  String get nutritionManualEntry => 'Ręczne wprowadzanie';

  @override
  String get nutritionManualEntryTitle => 'Wprowadź znane wartości';

  @override
  String get nutritionManualEntryDescription => 'Jeśli znasz dokładne wartości, wprowadź je tutaj.';

  @override
  String get nutritionMainNutrients => 'Główne składniki odżywcze';

  @override
  String get nutritionOtherNutrients => 'Inne składniki odżywcze';

  @override
  String get nutritionEnterAtLeastOne => 'Wprowadź co najmniej kalorie lub jeden makroskładnik';

  @override
  String get nutritionHowToFix => 'Jak naprawić';

  @override
  String get nutritionHowToImproveAccuracy => 'Jak poprawić dokładność';

  @override
  String get nutritionEditIngredient => 'Edytuj składnik';

  @override
  String get nutritionSearchUsda => 'Szukaj USDA';

  @override
  String get nutritionEnterManually => 'Wprowadź ręcznie';

  @override
  String get nutritionManualIngredientHint => 'Wprowadź wartości odżywcze dla tego składnika.';

  @override
  String get nutritionApplyManual => 'Zastosuj ręczne wartości';

  @override
  String get nutritionTotalRecipe => 'Łączne wartości odżywcze przepisu';

  @override
  String get nutritionMatchRate => 'Wskaźnik dopasowania';

  @override
  String get allergySettingsTitle => 'Ustawienia alergii';

  @override
  String get allergyInfoText => 'Wybierz swoje alergeny. Recipe Spellbook będzie Cię ostrzegać, gdy przepisy je zawierają.';

  @override
  String allergySelectedCount(int count) {
    return '$count alergenów wybranych';
  }

  @override
  String get allergySelectAll => 'Zaznacz wszystko';

  @override
  String get allergyClearAll => 'Wyczyść wszystko';

  @override
  String get allergyMajorTitle => 'Główne alergeny';

  @override
  String get allergyMajorSubtitle => 'Alergeny pokarmowe uznane przez FDA';

  @override
  String get allergyAdditionalTitle => 'Dodatkowe alergeny';

  @override
  String get allergyAdditionalSubtitle => 'Inne powszechne nietolerancje pokarmowe';

  @override
  String get allergyWillWarn => 'Będziesz ostrzegany o tym alergenie';

  @override
  String get allergyWarningTitle => '⚠️ Ostrzeżenie o alergii';

  @override
  String get allergyWarningTitlePossible => '⚠️ Możliwe alergeny';

  @override
  String get allergyContains => 'Zawiera:';

  @override
  String get allergyMayContain => 'Może zawierać:';

  @override
  String get allergyContainsAllergens => 'Zawiera alergeny';

  @override
  String get allergyManageSettings => 'Zarządzaj ustawieniami alergii';

  @override
  String get allergyDetailsTitle => 'Szczegóły alergenów';

  @override
  String get settingsAllergies => 'Alergie';

  @override
  String get settingsAllergiesSubtitle => 'Skonfiguruj ostrzeżenia o alergenach';

  @override
  String get allergenMilk => 'Mleko/Nabiał';

  @override
  String get allergenEggs => 'Jajka';

  @override
  String get allergenFish => 'Ryby';

  @override
  String get allergenShellfish => 'Skorupiaki';

  @override
  String get allergenTreeNuts => 'Orzechy';

  @override
  String get allergenPeanuts => 'Orzeszki ziemne';

  @override
  String get allergenWheat => 'Pszenica/Gluten';

  @override
  String get allergenSoy => 'Soja';

  @override
  String get allergenSesame => 'Sezam';

  @override
  String get allergenMustard => 'Gorczyca';

  @override
  String get allergenCelery => 'Seler';

  @override
  String get allergenLupin => 'Łubin';

  @override
  String get allergenMollusks => 'Mięczaki';

  @override
  String get allergenSulfites => 'Siarczyny';

  @override
  String get allergenCorn => 'Kukurydza';

  @override
  String get allergenNightshades => 'Psiankowate';

  @override
  String get nutritionCopyFromAuto => 'Kopiuj z automatycznego obliczenia';

  @override
  String get nutritionEstimatedDisclaimer => 'Wartości szacowane na podstawie danych USDA';

  @override
  String get actionDiscard => 'Odrzuć';

  @override
  String get unsavedChangesTitle => 'Niezapisane zmiany';

  @override
  String get unsavedChangesMessage => 'Masz niezapisane zmiany. Czy chcesz je zapisać?';

  @override
  String get tagsEmptyTitle => 'Brak tagów';

  @override
  String get tagsEmptySubtitle => 'Utwórz tagi, aby organizować przepisy.';

  @override
  String get tagsLoadDefaults => 'Załaduj domyślne tagi';

  @override
  String get tagsAddNew => 'Dodaj tag';

  @override
  String get tagsEdit => 'Edytuj tag';

  @override
  String get tagsDelete => 'Usuń tag';

  @override
  String tagsDeleteConfirm(String name) {
    return 'Czy na pewno chcesz usunąć \"$name\"?';
  }

  @override
  String get tagsNameLabel => 'Nazwa tagu';

  @override
  String get tagsIconLabel => 'Ikona (emoji)';

  @override
  String get tagsColorLabel => 'Kolor';

  @override
  String get settingsKitchenBuddyEnabled => 'Zdobywaj monety i przebieraj swojego kucharzyka!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Dostosuj wyświetlanie przepisów';

  @override
  String get shareLink => 'Link';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => 'Drukuj';

  @override
  String get shareLinkDescription => 'Udostępnij link, aby inni mogli zobaczyć ten przepis.';

  @override
  String get shareLinkNote => 'Odbiorcy potrzebują Recipe Spellbook lub mogą zobaczyć w sieci.';

  @override
  String get shareCreatingDocument => 'Tworzenie dokumentu...';

  @override
  String get editLayoutTitle => 'Układ edycji';

  @override
  String get editLayoutStacked => 'Stosowany';

  @override
  String get editLayoutTabbed => 'Zakładki';

  @override
  String get editLayoutStackedDesc => 'Wszystkie sekcje w przewijalnym widoku';

  @override
  String get editLayoutTabbedDesc => 'Oddzielne zakładki dla szczegółów, składników, instrukcji';

  @override
  String get tabDetails => 'Szczegóły';

  @override
  String get tabIngredients => 'Składniki';

  @override
  String get tabInstructions => 'Instrukcje';

  @override
  String get stepImageAdd => 'Dodaj obraz';

  @override
  String get stepImageChange => 'Zmień obraz';

  @override
  String get stepImageRemove => 'Usuń obraz';

  @override
  String get stepTimer => 'Minutnik';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recipeAddToCookbook => 'Dodaj do książki';

  @override
  String get recipeMoveToTrash => 'Przenieś do kosza';

  @override
  String get tagsEmpty => 'Brak tagów';

  @override
  String get nutritionPerServingLabel => 'Na porcję';

  @override
  String get nutritionTotalLabel => 'Cały przepis';

  @override
  String get trendingRecipes => 'Popularne przepisy';

  @override
  String get addShortcut => 'Dodaj skrót Recipe Spellbook';

  @override
  String get addShortcutSubtitle => 'Importuj przepisy jednym gestem';

  @override
  String get importGuides => 'Czytaj nasze przewodniki importu';

  @override
  String get useOnDesktop => 'Używaj Recipe Spellbook na komputerze';

  @override
  String get inviteFriends => 'Zaproś znajomych';

  @override
  String get inviteFriendsTitle => 'Udostępnij Recipe Spellbook';

  @override
  String get inviteFriendsSubtitle => 'Zaproś znajomych i rodzinę do wspólnego gotowania!';

  @override
  String get shareApp => 'Udostępnij aplikację';

  @override
  String get maybeLater => 'Może później';

  @override
  String get createAccount => 'Utwórz konto';

  @override
  String get upgradeToPremium => 'Przejdź na Premium';

  @override
  String get premiumSubtitle => 'Odblokuj synchronizację, nieograniczone przepisy i więcej';

  @override
  String get leaderboards => 'Rankingi';

  @override
  String get achievements => 'Osiągnięcia';

  @override
  String get cookingStats => 'Statystyki gotowania';

  @override
  String get stepByStepGuides => 'Przewodniki krok po kroku';

  @override
  String get importGuidesSubtitle => 'Naucz się importować z ulubionych aplikacji i stron';

  @override
  String get importFromOtherApps => 'Importuj z innych aplikacji';

  @override
  String get orderOnline => 'Zamów online';

  @override
  String get helpTitle => 'Pomoc';

  @override
  String get navMenu => 'Menu';

  @override
  String get mealPlanTitle => 'Mój plan posiłków';

  @override
  String get noRecipesYet => 'Brak przepisów';

  @override
  String get breakfast => 'Śniadanie';

  @override
  String get lunch => 'Obiad';

  @override
  String get dinner => 'Kolacja';

  @override
  String get snack => 'Przekąska';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenChocolate => 'Czekolada i kakao';

  @override
  String get allergenCaffeine => 'Kofeina';

  @override
  String get allergenAlcohol => 'Alkohol';

  @override
  String get allergenCitrus => 'Cytrusy';

  @override
  String get allergenStoneFruits => 'Owoce pestkowe';

  @override
  String get allergenCoconut => 'Kokos';

  @override
  String get allergenGarlic => 'Czosnek';

  @override
  String get allergenOnion => 'Cebula';

  @override
  String get allergenMushrooms => 'Grzyby';

  @override
  String get allergenAvocado => 'Awokado';

  @override
  String get allergenBanana => 'Banan';

  @override
  String get allergenKiwi => 'Kiwi';

  @override
  String get allergenLatexFoods => 'Reaktywność krzyżowa lateksu';

  @override
  String get allergenFodmap => 'Wysoki FODMAP';

  @override
  String get allergenHistamine => 'Wysoka histamina';

  @override
  String get allergenSalicylates => 'Salicylany';

  @override
  String get allergenMsg => 'Glutaminian sodu';

  @override
  String get allergenRedMeat => 'Czerwone mięso (Alpha-gal)';

  @override
  String get allergenGelatin => 'Żelatyna';

  @override
  String get allergyWarningContains => 'Zawiera';

  @override
  String get allergyDismissForRecipe => 'Ignoruj dla tego przepisu';

  @override
  String get allergyDismissUndo => 'Cofnij';

  @override
  String get allergyWarningDismissed => 'Ostrzeżenie zignorowane dla tego przepisu';

  @override
  String get scaleCustom => 'Niestandardowy';

  @override
  String get scaleCustomTitle => 'Niestandardowa skala';

  @override
  String get scaleCustomHint => 'Wprowadź liczbę (np. 0,75 dla ¾, 2,5 dla 2½)';

  @override
  String get scaleApply => 'Zastosuj';

  @override
  String get addStep => 'Dodaj krok';

  @override
  String get noInstructionsYet => 'Brak instrukcji';

  @override
  String get addFirstStep => 'Dodaj pierwszy krok';

  @override
  String get enterInstruction => 'Wprowadź instrukcję...';

  @override
  String get addStepImage => 'Dodaj obraz do kroku';

  @override
  String get removeStep => 'Usuń krok';

  @override
  String get plannerNoMeals => 'Brak zaplanowanych posiłków';

  @override
  String get plannerAddMealHint => 'Naciśnij + aby dodać posiłek';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe dodano do $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Udostępnij plan posiłków';

  @override
  String get plannerAddWeekToShopping => 'Dodaj tydzień do listy zakupów';

  @override
  String get plannerClearWeek => 'Wyczyść ten tydzień';

  @override
  String get plannerClearWeekConfirm => 'Spowoduje to usunięcie wszystkich zaplanowanych posiłków w tym tygodniu.';

  @override
  String get plannerWeekCleared => 'Tydzień wyczyszczony';

  @override
  String get plannerGoToToday => 'Przejdź do dziś';

  @override
  String get plannerAddAnother => 'Dodaj kolejny posiłek';

  @override
  String get plannerSearchRecipes => 'Szukaj przepisów...';

  @override
  String get mealTypeBreakfast => 'Śniadanie';

  @override
  String get mealTypeLunch => 'Obiad';

  @override
  String get mealTypeDinner => 'Kolacja';

  @override
  String get mealTypeSnack => 'Przekąska';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingBySection => 'Według alejki';

  @override
  String get shoppingByRecipe => 'Według przepisu';

  @override
  String get shoppingUngrouped => 'Bez grupowania';

  @override
  String get shoppingOrderOnline => 'Zamów online';

  @override
  String get shoppingEditItem => 'Edytuj produkt';

  @override
  String get shoppingItemName => 'Nazwa produktu';

  @override
  String get shoppingSelectCategory => 'Wybierz kategorię';

  @override
  String get shoppingAddedManually => 'Dodano ręcznie';

  @override
  String get shoppingEmptyList => 'Twoja lista jest pusta';

  @override
  String get shoppingEmptyHint => 'Naciśnij + aby dodać produkty';

  @override
  String get shoppingAddHint => 'Naciśnij Enter, aby dodać, potem wpisz następny';

  @override
  String get categoryDeli => 'Garmażerka';

  @override
  String get categoryBreakfast => 'Śniadanie i płatki';

  @override
  String get categoryCanned => 'Konserwy i zupy';

  @override
  String get categoryCondiments => 'Sosy, dodatki i przyprawy';

  @override
  String get categoryAlcohol => 'Piwo, wino i alkohole';

  @override
  String get categoryBaby => 'Dla dzieci';

  @override
  String get categoryBeauty => 'Kosmetyki i higiena';

  @override
  String get categoryHousehold => 'Artykuły domowe';

  @override
  String get categoryPet => 'Dla zwierząt';

  @override
  String importFromPlatform(String platform) {
    return 'Importuj z $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Importuj z $app';
  }

  @override
  String get helpAddingRecipes => 'Dodawanie przepisów';

  @override
  String get helpAddingRecipesDesc => 'Dotknij + w dowolnej książce, aby dodać przepis.';

  @override
  String get helpImporting => 'Importowanie z aplikacji';

  @override
  String get helpImportingDesc => 'Udostępnij przepis z Instagrama, TikToka lub dowolnej strony.';

  @override
  String get helpMealPlanning => 'Planowanie posiłków';

  @override
  String get helpMealPlanningDesc => 'Dotknij zakładkę Planer, aby zaplanować posiłki na tydzień.';

  @override
  String get helpShopping => 'Listy zakupów';

  @override
  String get helpShoppingDesc => 'Dodaj składniki do listy. Produkty są organizowane według alejek.';

  @override
  String get helpSyncing => 'Synchronizacja';

  @override
  String get helpSyncingDesc => 'Z Premium Twoje przepisy, książki kucharskie i zdjęcia synchronizują się automatycznie na wszystkich Twoich urządzeniach.';

  @override
  String get helpContactUs => 'Skontaktuj się';

  @override
  String get helpContactUsDesc => 'Pytania? Napisz do nas na support@recipespellbook.app';

  @override
  String get navCommunity => 'Społeczność';

  @override
  String get navMore => 'Więcej';

  @override
  String get navComingSoon => 'Wkrótce';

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
  String get keySpace => 'Spacja';

  @override
  String get sidebarLibrary => 'Biblioteka';

  @override
  String get sidebarPlan => 'Planowanie';

  @override
  String get sidebarDiscover => 'Odkrywaj';

  @override
  String get sidebarAllRecipes => 'Wszystkie przepisy';

  @override
  String get sidebarCollapse => 'Zwiń pasek boczny';

  @override
  String get sidebarExpand => 'Rozwiń pasek boczny';

  @override
  String get sidebarSwitchCookbook => 'Zmień książkę kucharską';

  @override
  String get sidebarManageCookbooks => 'Zarządzaj książkami kucharskimi';

  @override
  String get sidebarSignInToSync => 'Zaloguj się, aby synchronizować';

  @override
  String get syncStatusJustNow => 'Zsynchronizowano przed chwilą';

  @override
  String syncStatusMinutes(int minutes) {
    return 'Zsynchronizowano $minutes min temu';
  }

  @override
  String syncStatusHours(int hours) {
    return 'Zsynchronizowano $hours godz. temu';
  }

  @override
  String get syncStatusLocal => 'Zapisano na tym urządzeniu';

  @override
  String get paletteHint => 'Szukaj przepisów i poleceń…';

  @override
  String get paletteSectionRecent => 'Ostatnie';

  @override
  String get paletteSectionGoTo => 'Przejdź do';

  @override
  String get paletteSectionActions => 'Akcje';

  @override
  String get paletteSectionRecipes => 'Przepisy';

  @override
  String get paletteImportSubtitle => 'Z linku, zdjęcia lub pliku';

  @override
  String get paletteAdvancedSearch => 'Szukaj z filtrami';

  @override
  String get paletteToggleTheme => 'Przełącz jasny / ciemny';

  @override
  String get paletteAppearance => 'Wygląd';

  @override
  String paletteSearchAll(String query) {
    return 'Szukaj „$query” we wszystkich przepisach';
  }

  @override
  String get paletteNoMatches => 'Brak wyników';

  @override
  String get paletteNavigateHint => 'Nawiguj';

  @override
  String get paletteOpenHint => 'Otwórz';

  @override
  String get shortcutsTitle => 'Skróty klawiszowe';

  @override
  String get shortcutsGeneral => 'Ogólne';

  @override
  String get shortcutsNavigation => 'Nawigacja';

  @override
  String get shortcutsRecipes => 'Przepisy';

  @override
  String get shortcutsShopping => 'Zakupy';

  @override
  String get shortcutsEditor => 'Edytor';

  @override
  String get shortcutCommandPalette => 'Paleta poleceń';

  @override
  String get shortcutNewRecipe => 'Nowy przepis';

  @override
  String get shortcutToggleSidebar => 'Pokaż lub ukryj pasek boczny';

  @override
  String get shortcutGoBack => 'Wstecz';

  @override
  String get shortcutDismiss => 'Zamknij';

  @override
  String get shortcutMoveSelection => 'Przesuń zaznaczenie';

  @override
  String get shortcutOpenRecipe => 'Otwórz przepis';

  @override
  String get shortcutAddToSelection => 'Dodaj do zaznaczenia';

  @override
  String get shortcutRangeSelect => 'Zaznacz zakres';

  @override
  String get shortcutClick => 'Kliknięcie';

  @override
  String get shortcutTrash => 'Przenieś do kosza';

  @override
  String get shortcutAddItem => 'Dodaj produkt';

  @override
  String get shortcutToggleItem => 'Zaznacz produkt';

  @override
  String get shortcutSaveRecipe => 'Zapisz przepis';

  @override
  String get windowMinimize => 'Minimalizuj';

  @override
  String get windowMaximize => 'Maksymalizuj';

  @override
  String get windowRestore => 'Przywróć';

  @override
  String get windowClose => 'Zamknij';

  @override
  String selectionCount(int count) {
    return 'Zaznaczono: $count';
  }

  @override
  String get selectionClear => 'Wyczyść zaznaczenie';

  @override
  String get selectAction => 'Zaznacz';

  @override
  String get homeGreetingMorning => 'Dzień dobry';

  @override
  String get homeGreetingAfternoon => 'Dzień dobry';

  @override
  String get homeGreetingEvening => 'Dobry wieczór';

  @override
  String get homeNextSevenDays => 'Najbliższe 7 dni';

  @override
  String get homeOpenList => 'Otwórz listę';

  @override
  String get homeAllCaughtUp => 'Wszystko załatwione';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produktu do kupienia',
      many: '$count produktów do kupienia',
      few: '$count produkty do kupienia',
      one: '1 produkt do kupienia',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return '+$count więcej';
  }

  @override
  String get homeNothingPlanned => 'Nic nie zaplanowano';

  @override
  String get homePlanAMeal => 'Zaplanuj posiłek';

  @override
  String get homeJumpBackIn => 'Ostatnio oglądane';

  @override
  String shoppingAddNamed(String name) {
    return 'Dodaj „$name”';
  }

  @override
  String get shoppingUncheck => 'Przywróć na listę';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count książki kucharskiej',
      many: '$count książek kucharskich',
      few: '$count książki kucharskie',
      one: '1 książka kucharska',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Wybierz przepis';

  @override
  String get detailChooseRecipeHint => 'Wybierz przepis z listy, aby przeczytać go tutaj.';

  @override
  String get mealPlanButton => 'Plan posiłków';

  @override
  String get groceriesButton => 'Zakupy';

  @override
  String get shareButton => 'Udostępnij';

  @override
  String get scaleRecipeButton => 'Skaluj';

  @override
  String get convertUnitsButton => 'Przelicz';

  @override
  String get allergyDismissTooltip => 'Ignoruj ostrzeżenie';

  @override
  String get allergyDisablePrompt => 'Trwale wyłączyć to ostrzeżenie dla tego przepisu?';

  @override
  String get allergyDisabledForRecipe => 'Ostrzeżenie wyłączone dla tego przepisu';

  @override
  String get allergyRestoreWarnings => 'Przywróć ostrzeżenia';

  @override
  String get recipeDuplicated => 'Przepis zduplikowany';

  @override
  String get recipeDeleted => 'Przepis przeniesiony do kosza';

  @override
  String get deleteRecipeTitle => 'Usuń przepis';

  @override
  String get deleteRecipeConfirm => 'Czy na pewno chcesz usunąć ten przepis? Zostanie przeniesiony do kosza.';

  @override
  String get addToShoppingListTitle => 'Dodaj do listy zakupów';

  @override
  String get viewList => 'Zobacz listę';

  @override
  String get selectItems => 'Wybierz produkty';

  @override
  String addToListCount(int count) {
    return 'Dodaj $count produktów';
  }

  @override
  String get yes => 'Tak';

  @override
  String get no => 'Nie';

  @override
  String get cancel => 'Anuluj';

  @override
  String get delete => 'Usuń';

  @override
  String get save => 'Zapisz';

  @override
  String get restore => 'Przywróć';

  @override
  String get unselectAll => 'Odznacz wszystko';

  @override
  String get deleteStep => 'Usuń krok';

  @override
  String get deleteSteps => 'Usuń kroki';

  @override
  String get deleteStepConfirm => 'Usunąć ten krok?';

  @override
  String deleteStepsConfirm(int count) {
    return 'Usunąć $count kroków?';
  }

  @override
  String stepSelected(int count) {
    return '$count zaznaczono';
  }

  @override
  String get selectAllSteps => 'Zaznacz wszystko';

  @override
  String get gradientBased => 'Na podstawie gradientu';

  @override
  String get gradientBasedDescription => 'Gradient kolorów z Twojego motywu';

  @override
  String get startCooking => 'Zacznij gotować';

  @override
  String get fontSizeLabel => 'Rozmiar tekstu';

  @override
  String get krogerLoginDenied => 'Logowanie do Kroger odmówione.';

  @override
  String get krogerNoAuthCode => 'Nie otrzymano kodu autoryzacyjnego od Kroger.';

  @override
  String get krogerConnected => 'Kroger połączony! Możesz wysyłać produkty bezpośrednio do koszyka.';

  @override
  String get krogerConnectFailed => 'Połączenie z Kroger nie powiodło się.';

  @override
  String get krogerConnecting => 'Łączenie z Kroger…';

  @override
  String get krogerExchanging => 'Wymiana autoryzacji...';

  @override
  String get krogerConnectedTitle => 'Połączono!';

  @override
  String get krogerConnectionFailed => 'Połączenie nie powiodło się';

  @override
  String get goToShoppingList => 'Przejdź do listy zakupów';

  @override
  String get tryAgain => 'Spróbuj ponownie';

  @override
  String get scannerCameraError => 'Nie udało się uruchomić aparatu ani czytnika kodów kreskowych.';

  @override
  String get scannerCameraDenied => 'Aby skanować, zezwól aplikacji Recipe Spellbook na dostęp do aparatu w ustawieniach telefonu.';

  @override
  String get skipForNow => 'Pomiń na razie';

  @override
  String get skipDuplicates => 'Pomiń duplikaty';

  @override
  String get deselectAll => 'Odznacz wszystko';

  @override
  String get duplicate => 'Duplikuj';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu zaimportowanego',
      many: 'przepisów zaimportowanych',
      few: 'przepisy zaimportowane',
      one: 'przepis zaimportowany',
    );
    return '$count $_temp0';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Importuj $count $_temp0';
  }

  @override
  String get importSelectRecipes => 'Wybierz przepisy do zaimportowania';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu',
      many: '$count przepisów',
      few: '$count przepisy',
      one: '$count przepis',
    );
    return 'Znaleziono $_temp0';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duplikatu',
      many: '$count duplikatów',
      few: '$count duplikaty',
      one: '$count duplikat',
    );
    return '$_temp0';
  }

  @override
  String get importCheckingDuplicates => 'sprawdzanie duplikatów...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroku',
      many: '$count kroków',
      few: '$count kroki',
      one: '$count krok',
    );
    return '+$_temp0';
  }

  @override
  String get importRenameRecipe => 'Zmień nazwę przepisu';

  @override
  String get importNeedsReview => 'Część treści mogła zostać odczytana niepoprawnie. Po imporcie sprawdź składniki i kroki.';

  @override
  String importingCount(int current, int total) {
    return 'Importowanie $current z $total...';
  }

  @override
  String get importStopping => 'Zatrzymywanie...';

  @override
  String importStoppedCount(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Zaimportowano $imported z $total $_temp0';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return 'Zaimportowano: $imported, błędy: $failed';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count obrazu',
      many: '$count obrazów',
      few: '$count obrazów',
      one: '$count obrazu',
    );
    return 'nie udało się zapisać $_temp0';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pozycji',
      many: '$count pozycji',
      few: '$count pozycje',
      one: '$count pozycję',
    );
    return 'Pominięto $_temp0 bez składników i kroków';
  }

  @override
  String get importNothingToImport => 'Nie znaleziono przepisu. Brak składników i kroków do zaimportowania.';

  @override
  String get importNoRecipeAtLink => 'Pod tym linkiem nie znaleziono przepisu.';

  @override
  String get importNoRecipeInText => 'W tym tekście nie znaleziono przepisu. Potrzebne są składniki lub kroki.';

  @override
  String get importNoRecipeInFile => 'W tym pliku nie znaleziono przepisu.';

  @override
  String get importFileUnreadable => 'Nie udało się odczytać tego pliku.';

  @override
  String get importPdfMobileOnly => 'Pliki PDF można odczytać tylko w aplikacji mobilnej. Na tym urządzeniu skopiuj tekst przepisu i wklej go jako tekst.';

  @override
  String get importPdfScanMobileOnly => 'Ten PDF to skan (obrazy stron), który odczyta tylko aplikacja mobilna. Na tym urządzeniu skopiuj tekst przepisu i użyj opcji Wklej tekst.';

  @override
  String get importPhotoMobileOnly => 'Zdjęcia można odczytać tylko w aplikacji mobilnej.';

  @override
  String get scanProductNoRecipe => 'Ten produkt nie ma składników ani wartości odżywczych, które można zapisać jako przepis.';

  @override
  String get productNotFound => 'Produkt nie znaleziony';

  @override
  String barcodeNotFound(String barcode) {
    return 'Nie znaleziono produktu dla kodu:\n$barcode';
  }

  @override
  String get manualEntryHint => 'Możesz ręcznie wprowadzić nazwę produktu.';

  @override
  String get productLookupFailed => 'Nie udało się wyszukać produktu';

  @override
  String get productLookupFailedHint => 'Baza produktów nie odpowiedziała. Sprawdź połączenie i spróbuj ponownie albo wpisz nazwę produktu samodzielnie.';

  @override
  String get scanAgain => 'Skanuj ponownie';

  @override
  String get enterManually => 'Wprowadź ręcznie';

  @override
  String get enterProductName => 'Wprowadź nazwę produktu';

  @override
  String get productName => 'Nazwa produktu';

  @override
  String get scanBarcode => 'Skanuj kod kreskowy';

  @override
  String get lookingUpProduct => 'Wyszukiwanie produktu...';

  @override
  String get pointCameraBarcode => 'Skieruj aparat na kod kreskowy';

  @override
  String get unknownProduct => 'Nieznany produkt';

  @override
  String get nutritionPer100g => 'Wartości odżywcze (na 100g)';

  @override
  String get findRecipesWithThis => 'Znajdź przepisy z tym';

  @override
  String get scanAnother => 'Skanuj kolejny';

  @override
  String get exportFormat => 'Format eksportu';

  @override
  String get gotIt => 'Rozumiem';

  @override
  String get calendar => 'Kalendarz';

  @override
  String get today => 'Dziś';

  @override
  String get shareMealPlan => 'Udostępnij plan posiłków';

  @override
  String get addWeekToShoppingList => 'Dodaj tydzień do listy';

  @override
  String get clearThisWeek => 'Wyczyścić ten tydzień?';

  @override
  String get clearWeekWarning => 'Spowoduje to usunięcie wszystkich zaplanowanych posiłków w tym tygodniu.';

  @override
  String get goToToday => 'Przejdź do dziś';

  @override
  String get addAnotherMeal => 'Dodaj kolejny posiłek';

  @override
  String get meal => 'Posiłek';

  @override
  String get noMealsPlanned => 'Brak zaplanowanych posiłków';

  @override
  String get tapToAddMeal => 'Naciśnij + aby dodać';

  @override
  String get addMeal => 'Dodaj posiłek';

  @override
  String addToDay(String dayName) {
    return 'Dodaj do $dayName';
  }

  @override
  String get searchRecipes => 'Szukaj przepisów...';

  @override
  String get noRecipesFound => 'Nie znaleziono przepisów';

  @override
  String get exitShoppingListGenerator => 'Wyjść z generatora listy?';

  @override
  String get actionExit => 'Wyjdź';

  @override
  String get shoppingListGenerator => 'Generator listy zakupów';

  @override
  String reviewAndAdd(int count) {
    return 'Przejrzyj i dodaj ($count produktów)';
  }

  @override
  String addItemsToList(int count) {
    return 'Dodaj $count produktów do listy';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '$count produktów dodano do listy zakupów';
  }

  @override
  String get createNewList => 'Utwórz nową listę';

  @override
  String get listName => 'Nazwa listy';

  @override
  String get manage => 'Zarządzaj';

  @override
  String get myPantry => 'Moja spiżarnia';

  @override
  String get itemsAlwaysOnHand => 'Produkty zawsze dostępne';

  @override
  String get whatToDelete => 'Co chcesz usunąć?';

  @override
  String get localData => 'Dane lokalne';

  @override
  String get localDataDesc => 'Usuwa przepisy, książki kucharskie, plany posiłków i listy zakupów tylko na tym urządzeniu. Dane w chmurze pozostaną nienaruszone i zsynchronizują się ponownie.';

  @override
  String get allData => 'Wszystkie dane';

  @override
  String get allDataDesc => 'Trwale usuwa WSZYSTKO: dane lokalne, dane w chmurze i Twoje konto. Zaczynasz od zera.';

  @override
  String get allDataWarningTitle => 'To usunie wszystko';

  @override
  String get allDataWarningCloudData => 'Wszystkie przepisy, książki kucharskie i plany posiłków zsynchronizowane z chmurą';

  @override
  String get allDataWarningLocalData => 'Wszystkie dane lokalne na tym urządzeniu';

  @override
  String get allDataWarningAccount => 'Twoje konto (subskrypcja zostanie automatycznie przywrócona po zalogowaniu)';

  @override
  String get allDataWarningSettings => 'Wszystkie ustawienia i preferencje aplikacji';

  @override
  String get allDataIUnderstand => 'Rozumiem, że wszystkie moje dane zostaną trwale usunięte';

  @override
  String get allDataNoUndo => 'Rozumiem, że tej operacji nie można cofnąć';

  @override
  String get localNoCloudWarning => 'Nie masz Cloud Sync, więc nie ma kopii zapasowej do odzyskania';

  @override
  String permanentDeleteWarning(String scope) {
    return 'Spowoduje to trwałe usunięcie $scope. Tej akcji nie można cofnąć.';
  }

  @override
  String get dataResetComplete => 'Dane zresetowane';

  @override
  String get noThanks => 'Nie, dziękuję';

  @override
  String importFailed(String error) {
    return 'Import nie powiódł się: $error';
  }

  @override
  String get yesAddThem => 'Tak, dodaj je';

  @override
  String get nutritionDisplay => 'Wyświetlanie wartości odżywczych';

  @override
  String get nutritionDisplaySubtitle => 'Styl wykresu, widoczne składniki odżywcze';

  @override
  String get storeIntegrations => 'Integracje sklepów';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Połączono';

  @override
  String get setCustomApiKey => 'Ustaw niestandardowy klucz API';

  @override
  String get useOwnInstacartKey => 'Użyj własnego klucza Instacart Connect';

  @override
  String get instacartApiKey => 'Klucz API Instacart';

  @override
  String get resetToDefaultKey => 'Przywróć domyślny klucz';

  @override
  String get removeCustomKey => 'Usuń niestandardowy klucz';

  @override
  String get signInToKroger => 'Zaloguj się do Kroger';

  @override
  String get connectToAddItems => 'Połącz się, aby dodawać produkty do koszyka';

  @override
  String get setPreferredStore => 'Ustaw preferowany sklep';

  @override
  String get searchByZipCode => 'Szukaj według kodu pocztowego';

  @override
  String get disconnect => 'Rozłącz';

  @override
  String get apiKeySaved => 'Klucz API zapisany';

  @override
  String get findYourKrogerStore => 'Znajdź sklep Kroger';

  @override
  String get enterZipCode => 'Wprowadź kod pocztowy';

  @override
  String storeSet(String name) {
    return 'Sklep ustawiony: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, strony...';

  @override
  String get menuSyncToMobile => 'Synchronizuj na telefon';

  @override
  String get menuSyncToDesktop => 'Synchronizuj na komputer';

  @override
  String get menuTransferToPhone => 'Przenieś dane na telefon';

  @override
  String get menuTransferToDevice => 'Przenieś dane na inne urządzenie';

  @override
  String get menuProfile => 'Profil';

  @override
  String get menuProfileSubtitle => 'Zobacz swoje statystyki i postępy';

  @override
  String get menuAchievementsSubtitle => 'Odblokuj nagrody';

  @override
  String get menuCosmetics => 'Kosmetyki';

  @override
  String get menuCosmeticsSubtitle => 'Dostosuj swój wygląd';

  @override
  String get menuLeaderboardsSubtitle => 'Rywalizuj z innymi';

  @override
  String get menuBossBattles => 'Walki z bossami';

  @override
  String get menuBossBattlesSubtitle => 'Epickie wyzwania kulinarne';

  @override
  String get menuImportRecipes => 'Importuj przepisy';

  @override
  String get menuHelpSupport => 'Pomoc i wsparcie';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Udostępnij Recipe Spellbook';

  @override
  String get menuShareSubtitle => 'Zaproś znajomych i rodzinę do wspólnego gotowania!';

  @override
  String get menuShareMessage => 'Sprawdź Recipe Spellbook, najlepszą aplikację z przepisami! https://recipespellbook.app/get';

  @override
  String get signIn => 'Zaloguj się';

  @override
  String get helpFromWebsite => 'Ze strony internetowej';

  @override
  String get helpFromWebsiteDesc => 'Dotknij + w dowolnej książce, potem wklej URL przepisu.';

  @override
  String get helpFromSocial => 'Z Instagrama lub TikToka';

  @override
  String get helpFromSocialDesc => 'Skopiuj link posta z przepisem, dotknij + i wklej.';

  @override
  String get helpFromPhoto => 'Ze zdjęcia';

  @override
  String get helpFromPhotoDesc => 'Zrób zdjęcie przepisu z książki. Dotknij + i wybierz Obraz.';

  @override
  String get helpFromPdf => 'Z PDF';

  @override
  String get helpFromPdfDesc => 'Dotknij + i wybierz Plik, aby zaimportować PDF.';

  @override
  String get helpFromText => 'Z tekstu';

  @override
  String get helpFromTextDesc => 'Skopiuj tekst przepisu, dotknij +, potem Wklej.';

  @override
  String get helpFromPaprika => 'Z Paprika';

  @override
  String get helpFromPaprikaDesc => 'W Paprika przejdź do Eksport i wybierz format HTML.';

  @override
  String get helpFromOtherApps => 'Z innych aplikacji';

  @override
  String get helpFromOtherAppsDesc => 'Większość aplikacji z przepisami może eksportować w HTML lub tekście.';

  @override
  String get helpCloudSync => 'Synchronizacja z chmurą';

  @override
  String get accountTitle => 'Konto';

  @override
  String get accountCloudSync => 'Synchronizacja w chmurze';

  @override
  String get accountSyncNow => 'Synchronizuj teraz';

  @override
  String get accountIntegrations => 'Integracje';

  @override
  String get accountDangerZone => 'Strefa zagrożenia';

  @override
  String get purchasesRestored => 'Zakupy przywrócone pomyślnie!';

  @override
  String get noPurchasesFound => 'Nie znaleziono poprzednich zakupów.';

  @override
  String get restoreFailed => 'Przywracanie nie powiodło się. Spróbuj ponownie.';

  @override
  String get restorePurchasesLong => 'Przywróć zakupy';

  @override
  String get cancelled => 'Anulowana';

  @override
  String get accessUntil => 'dostęp do';

  @override
  String get renews => 'Odnowienie';

  @override
  String get plan => 'Plan';

  @override
  String get upgradeDescription => 'Odblokuj synchronizację w chmurze, inteligentny import i więcej.';

  @override
  String get syncDescription => 'Synchronizuj przepisy między urządzeniami.';

  @override
  String get sync => 'Synchronizuj';

  @override
  String get signInToSync => 'Zaloguj się, aby synchronizować';

  @override
  String get signInSyncDesc => 'Zrób kopię zapasową przepisów, synchronizuj na wielu urządzeniach i odblokuj funkcje premium.';

  @override
  String get continueWithGoogle => 'Kontynuuj z Google';

  @override
  String get continueWithApple => 'Kontynuuj z Apple';

  @override
  String get signOut => 'Wyloguj się';

  @override
  String get signOutQuestion => 'Wylogować się?';

  @override
  String get signOutDesc => 'Twoje przepisy pozostają na tym urządzeniu.';

  @override
  String get deleteAccount => 'Usuń konto';

  @override
  String get deleteAccountQuestion => 'Usunąć konto?';

  @override
  String get deleteAccountDesc => 'Spowoduje to trwałe usunięcie konta i wszystkich zsynchronizowanych danych.\n\nLokalne przepisy NIE zostaną usunięte.';

  @override
  String get deletePermanently => 'Usuń trwale';

  @override
  String get deleteAccountFailed => 'Usunięcie konta nie powiodło się.';

  @override
  String get signInToApp => 'Zaloguj się do Recipe Spellbook';

  @override
  String get signInSyncLong => 'Synchronizuj przepisy, odblokuj kopię zapasową w chmurze i uzyskaj dostęp do funkcji Pro.';

  @override
  String get recipesStayOnDevice => 'Twoje przepisy pozostają na tym urządzeniu nawet bez konta.';

  @override
  String get upgradeToPro => 'Przejdź na Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Anulowano: dostęp do $date';
  }

  @override
  String get lifetimeNeverExpires => 'Dożywotni: nigdy nie wygasa';

  @override
  String renewsDate(String date) {
    return 'Odnawia się $date';
  }

  @override
  String get manageSubscription => 'Zarządzaj subskrypcją';

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Standardowy';

  @override
  String get tierBasic => 'Podstawowy';

  @override
  String get tierFree => 'Bezpłatny';

  @override
  String tierPlan(String tier) {
    return 'Plan $tier';
  }

  @override
  String get upgradeArrow => 'Ulepsz →';

  @override
  String get syncNow => 'Synchronizuj teraz';

  @override
  String get syncing => 'Synchronizowanie...';

  @override
  String lastSynced(String time) {
    return 'Ostatnia sync $time';
  }

  @override
  String get notYetSynced => 'Jeszcze nie zsynchronizowano';

  @override
  String get cloudSyncSection => 'CLOUD SYNC';

  @override
  String get noRecipesPlannedThisWeek => 'Brak przepisów zaplanowanych w tym tygodniu';

  @override
  String get todayBadge => 'DZIŚ';

  @override
  String get noCourseAssigned => 'Bez dania';

  @override
  String get uncategorized => 'Bez kategorii';

  @override
  String get allRecipesHaveCourse => 'Wszystkie przepisy mają przypisane danie!';

  @override
  String get allRecipesCategorized => 'Wszystkie przepisy są skategoryzowane!';

  @override
  String get greatJobOrganizing => 'Świetna organizacja!';

  @override
  String countOfTotal(int count, int total) {
    return '$count z $total';
  }

  @override
  String get tapToAssignCourse => 'Dotknij, aby przypisać danie';

  @override
  String get tapToAssignCategory => 'Dotknij, aby przypisać kategorię';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Usunąć $count $_temp0?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu przeniesionego',
      many: 'przepisów przeniesionych',
      few: 'przepisy przeniesione',
      one: 'przepis przeniesiony',
    );
    return '$count $_temp0 do kosza';
  }

  @override
  String get setCourse => 'Ustaw danie';

  @override
  String get setCategory => 'Ustaw kategorię';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisów',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Danie ustawione dla $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisów',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Kategoria ustawiona dla $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return '$count $_temp0 dodano do ulubionych';
  }

  @override
  String get bulkCourse => 'Danie';

  @override
  String get bulkCategory => 'Kategoria';

  @override
  String get bulkFavorite => 'Ulubione';

  @override
  String get aiImportTitle => 'Importuj przez AI';

  @override
  String get aiCopyPrompt => 'Kopiuj prompt';

  @override
  String get aiCopyPromptSubtitle => 'Wklej to w ChatGPT, Claude, Gemini lub dowolne AI ze swoim przepisem.';

  @override
  String get aiCopied => 'Skopiowano!';

  @override
  String get aiCopyToClipboard => 'Kopiuj prompt';

  @override
  String get aiPreviewPrompt => 'Podgląd promptu';

  @override
  String get aiPasteOutput => 'Wklej wynik AI';

  @override
  String get aiPasteSubtitle => 'Wklej JSON z AI lub zaimportuj plik .json.';

  @override
  String get aiPasteFirst => 'Najpierw wklej lub załaduj JSON.';

  @override
  String aiFailedReadFile(String error) {
    return 'Nie udało się odczytać pliku: $error';
  }

  @override
  String get aiUntitledRecipe => 'Przepis bez tytułu';

  @override
  String get aiImporting => 'Importowanie...';

  @override
  String get aiImportToCookbook => 'Importuj do książki';

  @override
  String get aiImportSuccess => 'Przepis zaimportowany pomyślnie!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count przepisu do \"$cookbook\".',
      many: 'Zaimportowano $count przepisów do \"$cookbook\".',
      few: 'Zaimportowano $count przepisy do \"$cookbook\".',
      one: 'Zaimportowano przepis do \"$cookbook\".',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'Nie ma książki kucharskiej, do której można importować. Najpierw dodaj książkę kucharską.';

  @override
  String get aiPreviewImport => 'Podgląd i import';

  @override
  String get aiPromptCopied => 'Prompt skopiowany! Wklej go w dowolne AI ze swoim przepisem.';

  @override
  String get aiLoadJsonFile => 'Załaduj plik .json';

  @override
  String get aiPaste => 'Wklej';

  @override
  String get aiTipsTitle => 'Wskazówki';

  @override
  String get aiTip1 => 'Działa z ChatGPT, Claude, Gemini, Copilot lub dowolnym AI';

  @override
  String get aiTip2 => 'Możesz też zrobić zdjęcie przepisu i wkleić je z promptem';

  @override
  String get aiTip3 => 'AI przekonwertuje przepisy ręcznie pisane, drukowane lub ze stron';

  @override
  String get aiTip4 => 'Jeśli JSON ma błędy, poproś AI o poprawienie';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porcji',
      many: 'porcji',
      few: 'porcje',
      one: 'porcja',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '$minutes min przygotowania';
  }

  @override
  String aiCookLabel(String minutes) {
    return '${minutes}min gotowania';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Składniki ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Kroki ($count)';
  }

  @override
  String get restoreAllWarnings => 'Przywróć wszystkie ostrzeżenia';

  @override
  String get warningsRestoredForRecipe => 'Ostrzeżenia przywrócone dla tego przepisu';

  @override
  String get restoreAllWarningsQuestion => 'Przywrócić wszystkie ostrzeżenia?';

  @override
  String get restoreAll => 'Przywróć wszystko';

  @override
  String get allWarningsRestored => 'Wszystkie ostrzeżenia przywrócone';

  @override
  String dismissedWarnings(int count) {
    return '$count zignorowanych';
  }

  @override
  String get restoringPurchases => 'Przywracanie zakupów...';

  @override
  String get restorePurchases => 'Przywróć';

  @override
  String get compareAllPlans => 'Porównaj wszystkie plany';

  @override
  String get oneTimeTab => 'Jednorazowy';

  @override
  String get payOnceKeepForever => 'Zapłać raz, zachowaj na zawsze';

  @override
  String get cloudSyncFreeTrial => 'Wypróbuj za darmo przez tydzień';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync+';

  @override
  String get unableToLoadProducts => 'Nie można załadować produktów.';

  @override
  String get noOfferingsAvailable => 'Brak dostępnych ofert.';

  @override
  String purchaseFailed(String error) {
    return 'Zakup nie powiódł się: $error';
  }

  @override
  String get hintProductExample => 'np. Ekologiczny sos pomidorowy';

  @override
  String get previewPhoto => 'Podgląd zdjęcia';

  @override
  String get retake => 'Zrób ponownie';

  @override
  String get usePhoto => 'Użyj zdjęcia';

  @override
  String get takePhoto => 'Zrób zdjęcie';

  @override
  String get chooseFromGallery => 'Wybierz z galerii';

  @override
  String get removeImage => 'Usuń obraz';

  @override
  String get tipsPlaceholder => 'Wskazówki, warianty, instrukcje przechowywania...';

  @override
  String get totalCalories => 'Kcal łącznie';

  @override
  String get caloriesPerServing => 'Kcal/porcja';

  @override
  String get totalNutrition => 'Łącznie';

  @override
  String get linkRecipe => 'Połącz przepis';

  @override
  String get addIngredient => 'Dodaj składnik';

  @override
  String get searchRecipesToLink => 'Szukaj przepisów do połączenia...';

  @override
  String linkToIngredient(String name) {
    return 'Połącz z \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Błąd przy zapisywaniu: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return 'Usuń $count';
  }

  @override
  String get takeAPhoto => 'Zrób zdjęcie';

  @override
  String get defaultLabel => 'Domyślny';

  @override
  String get scaleRecipe => 'Skaluj przepis';

  @override
  String get scaleHint => 'np. 2,5';

  @override
  String get badgePinned => 'Przypięte';

  @override
  String get badgeRecentlyViewed => 'Ostatnio oglądane';

  @override
  String get displayOptions => 'Opcje wyświetlania';

  @override
  String get showMealPlan => 'Pokaż plan posiłków';

  @override
  String get showMealPlanSubtitle => 'Pokaż zaplanowane przepisy na dziś';

  @override
  String get showPinnedRecipes => 'Pokaż przypięte przepisy';

  @override
  String get showPinnedSubtitle => 'Pokaż przypięte przepisy';

  @override
  String get showRecentHistory => 'Pokaż historię przeglądania';

  @override
  String get showRecentSubtitle => 'Pokaż ostatnio oglądane przepisy';

  @override
  String versionLabel(String version) {
    return 'Wersja $version';
  }

  @override
  String get measurementsUS => 'szklanki, łyżki, uncje, °F';

  @override
  String get measurementsMetric => 'mililitry, gramy, °C';

  @override
  String defaultRecipesImported(int count) {
    return 'Zaimportowano $count domyślnych przepisów!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Generator listy zakupów';

  @override
  String get exitShoppingListGeneratorQuestion => 'Wyjść z generatora?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return 'Przejrzyj i dodaj ($count $_temp0)';
  }

  @override
  String addedTotalItemsToList(int count) {
    return '$count produktów dodano do listy';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Składniki';

  @override
  String get printInstructions => 'Instrukcje';

  @override
  String get printNotes => 'Notatki';

  @override
  String printPrep(int minutes) {
    return 'Przygotowanie: $minutes min';
  }

  @override
  String printCook(int minutes) {
    return 'Gotowanie: $minutes min';
  }

  @override
  String get printFooter => 'Wydrukowano z Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Strona $current z $total';
  }

  @override
  String get menuNavigation => 'NAWIGACJA';

  @override
  String get menuImport => 'IMPORTUJ';

  @override
  String get menuKitchenBuddyMode => 'KITCHEN BUDDY';

  @override
  String get menuSocial => 'SPOŁECZNOŚĆ';

  @override
  String get menuApp => 'APLIKACJA';

  @override
  String get historyCount => 'Liczba historii';

  @override
  String get historyCountSubtitle => 'Maksymalna liczba ostatnich przepisów do wyświetlenia';

  @override
  String get restoreAllWarningsDesc => 'Spowoduje to ponowne aktywowanie ostrzeżeń o alergiach dla wszystkich przepisów.';

  @override
  String get signInToContinue => 'Zaloguj się, aby kontynuować';

  @override
  String get signInForPurchaseDesc => 'Konto jest wymagane przed zakupem.';

  @override
  String get menuAchievements => 'Osiągnięcia';

  @override
  String get menuLeaderboards => 'Rankingi';

  @override
  String get requiresPremium => 'Wymaga Premium';

  @override
  String deleteCount(int count) {
    return 'Usuń $count';
  }

  @override
  String get tapToSelectPhoto => 'Dotknij, aby wybrać z galerii lub aparatu';

  @override
  String get rating => 'Ocena';

  @override
  String get usUnits => 'szklanki, łyżki, uncje, °F';

  @override
  String get metricUnits => 'mililitry, gramy, °C';

  @override
  String selectedCount(int count) {
    return '$count zaznaczono';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Usunąć $count $_temp0?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Danie ustawione dla $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => 'Przepis zaimportowany pomyślnie!';

  @override
  String get promptCopied => 'Prompt skopiowany! Wklej go w dowolne AI ze swoim przepisem.';

  @override
  String get importFromAI => 'Importuj przez AI';

  @override
  String get paste => 'Wklej';

  @override
  String get previewAndImport => 'Podgląd i import';

  @override
  String get signInDescription => 'Zapisz przepisy, synchronizuj na wielu urządzeniach.';

  @override
  String get signOutConfirmTitle => 'Wylogować się?';

  @override
  String get signOutConfirmMessage => 'Twoje przepisy pozostają na tym urządzeniu.';

  @override
  String get deleteAccountConfirmTitle => 'Usunąć konto?';

  @override
  String get deleteAccountConfirmMessage => 'Spowoduje to trwałe usunięcie konta.\n\nLokalne przepisy NIE zostaną usunięte.';

  @override
  String planLabel(String label) {
    return 'Plan $label';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'Spowoduje to trwałe usunięcie $scope. Tej akcji nie można cofnąć.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count przepis(ów) przeniesiono do kosza';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Dodano $count $_temp0 do ulubionych';
  }

  @override
  String get upgradeRecipeSpellbook => 'Ulepsz Recipe Spellbook';

  @override
  String get choosePlanSubtitle => 'Wybierz odpowiedni plan dla swojej kuchni';

  @override
  String get bestValue => 'NAJLEPSZA WARTOŚĆ';

  @override
  String get save16Badge => 'OSZCZĘDŹ 16%';

  @override
  String get monthly => 'Miesięcznie';

  @override
  String get signInRequiredBeforePurchase => 'Wymagane logowanie przed zakupem';

  @override
  String get terms => 'Warunki';

  @override
  String get privacy => 'Prywatność';

  @override
  String get comparePlans => 'Porównaj plany';

  @override
  String get featureCloudSyncPersonal => 'Cloud Sync (osobisty)';

  @override
  String get featurePhotosOnSteps => 'Zdjęcia przy krokach';

  @override
  String get featureCloudStorageLimited => 'Miejsce w chmurze: ograniczone';

  @override
  String get featureFamilySharing5 => 'Udostępnianie rodzinne (30 członków)';

  @override
  String get featureCloudStorage => 'Miejsce w chmurze';

  @override
  String get featureSharedLists => 'Współdzielone listy zakupów';

  @override
  String get featureSharedCookbooks => 'Współdzielone książki kucharskie';

  @override
  String get featureSharedMealPlan => 'Współdzielony plan posiłków';

  @override
  String get featureAutoBackups => 'Automatyczne kopie zapasowe';

  @override
  String get featureFamilySharing10 => 'Udostępnianie rodzinne (10 członków)';

  @override
  String get featurePrioritySync => 'Synchronizacja priorytetowa';

  @override
  String get featureFutureAdvanced => 'Przyszłe zaawansowane funkcje w zestawie';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Cena';

  @override
  String get compareDeviceTransfer => 'Transfer urządzenia';

  @override
  String get qrCode => 'Kod QR';

  @override
  String get cloud => 'Chmura';

  @override
  String get comparePhotoStorage => 'Przechowywanie zdjęć';

  @override
  String get compareStepPhotos => 'Zdjęcia kroków';

  @override
  String get compareFamilySharing => 'Udostępnianie rodzinne';

  @override
  String get compareSharedLists => 'Współdzielone listy';

  @override
  String get compareSharedCookbooks => 'Współdzielone książki';

  @override
  String get compareSharedMealPlan => 'Współdzielony plan';

  @override
  String get compareBackups => 'Kopie zapasowe';

  @override
  String get compareCloudStorage => 'Chmura';

  @override
  String get compareCloudStorageBasic => 'Podstawowy';

  @override
  String get compareCloudStorageStandard => 'Standardowy';

  @override
  String get compareCloudStorageExtended => 'Rozszerzony';

  @override
  String get printOf => 'z';

  @override
  String get printRecipe => 'Drukuj';

  @override
  String get stackedLayout => 'Układ stosowany';

  @override
  String get tabbedLayout => 'Układ zakładkowy';

  @override
  String get printLabelIngredients => 'Składniki';

  @override
  String get printLabelInstructions => 'Instrukcje';

  @override
  String get printLabelNotes => 'Notatki';

  @override
  String get printLabelPrep => 'Przygotowanie';

  @override
  String get printLabelCook => 'Gotowanie';

  @override
  String get printLabelFooter => 'Wydrukowano z Recipe Spellbook';

  @override
  String get printLabelPage => 'Strona';

  @override
  String get printLabelOf => 'z';

  @override
  String get smallerText => 'Mniejszy tekst';

  @override
  String get largerText => 'Większy tekst';

  @override
  String get textSize => 'Rozmiar tekstu';

  @override
  String get ingredientPreview => 'Podgląd składników';

  @override
  String get resetToDefault => 'Przywróć domyślne';

  @override
  String get learnMore => 'Dowiedz się więcej';

  @override
  String get retry => 'Spróbuj ponownie';

  @override
  String get upgrade => 'Ulepsz';

  @override
  String get cookingMode => 'Tryb gotowania';

  @override
  String get mealTypeDessert => 'Deser';

  @override
  String get noContentToSave => 'Brak treści do zapisania';

  @override
  String get recipeSaved => 'Przepis zapisany!';

  @override
  String get qrScanningMobileOnly => 'Skanowanie QR dostępne tylko na telefonie.';

  @override
  String get communityComingSoon => 'Funkcje społecznościowe wkrótce!';

  @override
  String somethingWentWrong(String error) {
    return 'Coś poszło nie tak: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu startowego',
      many: 'przepisów startowych',
      few: 'przepisy startowe',
      one: 'przepis startowy',
    );
    return 'Dodano $count $_temp0! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Wprowadź co najmniej kalorie lub jeden makroskładnik';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Dodano do $mealType na $date';
  }

  @override
  String get noItemsFoundInText => 'Nie znaleziono produktów w tekście';

  @override
  String get noTextFoundInImage => 'Nie znaleziono tekstu na obrazie';

  @override
  String get addDayToShoppingList => 'Dodaj dzień do listy';

  @override
  String get sendDayToShoppingList => 'Wyślij dzień do listy';

  @override
  String get sectionSchedule => 'Harmonogram';

  @override
  String get sectionMeal => 'Posiłek';

  @override
  String get changeTime => 'Zmień godzinę';

  @override
  String get replaceMeal => 'Zamień posiłek';

  @override
  String get cardColor => 'Kolor karty';

  @override
  String get mealColorAuto => 'Automatyczny';

  @override
  String get removeMeal => 'Usuń posiłek';

  @override
  String removeMealConfirm(String recipeName) {
    return 'Usunąć $recipeName z tego dnia?';
  }

  @override
  String get actionRemove => 'Usuń';

  @override
  String get plannerMealRemoved => 'Posiłek usunięty';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count posiłku',
      many: 'Usunięto $count posiłków',
      few: 'Usunięto $count posiłki',
      one: 'Usunięto 1 posiłek',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Przeniesiono na $date';
  }

  @override
  String get plannerChangeMealType => 'Zmień rodzaj posiłku';

  @override
  String get plannerMoveToDate => 'Przenieś na inny dzień';

  @override
  String get weekStartsOn => 'Tydzień zaczyna się';

  @override
  String get monday => 'Poniedziałek';

  @override
  String get saturday => 'Sobota';

  @override
  String get sunday => 'Niedziela';

  @override
  String get ingredientHeader => 'Nagłówek';

  @override
  String get ingredientHeaderHint => 'np. Do sosu';

  @override
  String get settingsWeekStartDay => 'Tydzień zaczyna się';

  @override
  String get settingsSurpriseMe => 'Pokaż kartę \'Zaskocz mnie\'';

  @override
  String get settingsSurpriseMeSubtitle => 'Pokaż kartę z sugestią przepisu na ekranie głównym';

  @override
  String get settingsNotifications => 'Powiadomienia';

  @override
  String get settingsNotifCooking => 'Przypomnienia o gotowaniu';

  @override
  String get settingsNotifCookingSubtitle => 'Alerty dotyczące planowania posiłków i przypomnienia o gotowaniu';

  @override
  String get settingsNotifCommunity => 'Aktualizacje społeczności';

  @override
  String get settingsNotifCommunitySubtitle => 'Pobrania, oceny i komentarze dotyczące twoich przepisów';

  @override
  String get settingsNotifAchievements => 'Osiągnięcia';

  @override
  String get settingsNotifAchievementsSubtitle => 'Odblokowane osiągnięcia i alerty kamieni milowych';

  @override
  String get settingsNotifBuddy => 'Przypomnienia o zadaniach';

  @override
  String get settingsNotifBuddySubtitle => 'Codzienne resety zadań i przypomnienia o XP';

  @override
  String get settingsNotifManagePreferences => 'Zarządzaj ustawieniami powiadomień';

  @override
  String get settingsNotifNewDownloads => 'Nowe pobrania';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'Gdy ktoś pobierze twój opublikowany przepis';

  @override
  String get settingsNotifRatingUpdates => 'Aktualizacje ocen';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'Gdy twój opublikowany przepis otrzyma nową ocenę';

  @override
  String get settingsNotifComments => 'Komentarze';

  @override
  String get settingsNotifCommentsSubtitle => 'Gdy ktoś skomentuje twój przepis';

  @override
  String get settingsNotifSyncNote => 'Ustawienia powiadomień są synchronizowane z twoim kontem.';

  @override
  String get tuesday => 'Wtorek';

  @override
  String get wednesday => 'Środa';

  @override
  String get thursday => 'Czwartek';

  @override
  String get friday => 'Piątek';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu dodanego',
      many: 'produktów dodanych',
      few: 'produkty dodane',
      one: 'produkt dodany',
    );
    return '$count $_temp0 do \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return '$added $_temp0 dodano do \"$listName\", $combined połączono';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return '$count $_temp0 zaktualizowano w \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Błąd: $message';
  }

  @override
  String get editCookbook => 'Edytuj książkę';

  @override
  String get newCookbook => 'Nowa książka';

  @override
  String get tapToAddCoverImage => 'Dotknij, aby dodać obraz okładki';

  @override
  String get cookbookDescriptionLabel => 'Opis';

  @override
  String get cookbookDescriptionHint => 'Kolekcja przepisów...';

  @override
  String get cookbookNameRequired => 'Wprowadź nazwę';

  @override
  String get addCover => 'Dodaj okładkę';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return '$count $_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zostaną przeniesione',
      many: 'Zostaną przeniesione',
      few: 'Zostaną przeniesione',
      one: 'Zostanie przeniesiony',
    );
    return 'Ta książka zawiera $count $_temp0. $_temp1 do kosza.\n\nCzy na pewno chcesz usunąć \"$name\"?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return 'Czy na pewno chcesz usunąć \"$name\"?';
  }

  @override
  String get cookbookLeave => 'Opuść książkę';

  @override
  String cookbookLeaveConfirm(String name) {
    return 'Opuścić \"$name\"? Zniknie z tego urządzenia, a właściciel zachowa wszystkie przepisy. Aby ją odzyskać, poproś o nowe zaproszenie.';
  }

  @override
  String get cookbookLeaveFailed => 'Nie udało się opuścić książki. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get shareCookbook => 'Udostępnij książkę';

  @override
  String get cookbookEmpty => 'Ta książka nie ma przepisów do udostępnienia';

  @override
  String get recipes => 'przepisy';

  @override
  String get sendSuggestion => 'Wyślij sugestię';

  @override
  String get sendSuggestionSubtitle => 'Pomóż nam ulepszyć Recipe Spellbook';

  @override
  String get reportBug => 'Zgłoś błąd';

  @override
  String get reportBugSubtitle => 'Coś nie działa?';

  @override
  String get joinDiscord => 'Dołącz do naszego Discorda';

  @override
  String get joinDiscordSubtitle => 'Uzyskaj pomoc i udostępniaj przepisy';

  @override
  String get mealTypeAppetizer => 'Przystawka';

  @override
  String get allergenContains => 'Zawiera';

  @override
  String get settingsIngredientLayout => 'Układ składników';

  @override
  String get ingredientLayoutInline => 'W jednym wierszu: 1 łyżeczka masła';

  @override
  String get ingredientLayoutColumnar => 'Kolumny: wyrównane ilości';

  @override
  String get settingsIngredientLayoutDescription => 'Wybierz jak wyświetlane są ilości i nazwy składników.';

  @override
  String get ingredientLayoutInlineDescription => 'Ilość, jednostka i nazwa w naturalnym przepływie';

  @override
  String get ingredientLayoutColumnarDescription => 'Ilości wyrównane w stałej kolumnie';

  @override
  String get ingredientLayoutInfoText => 'To ustawienie dotyczy widoku przepisu, generatora listy i drukowanych przepisów.';

  @override
  String get searchCookbooks => 'Szukaj książek...';

  @override
  String get aboutWebsite => 'Strona';

  @override
  String get aboutPrivacyPolicy => 'Polityka prywatności';

  @override
  String get aboutPrivacyPolicySub => 'Jak przetwarzamy Twoje dane';

  @override
  String get aboutTermsOfService => 'Warunki usługi';

  @override
  String get aboutTermsOfServiceSub => 'Warunki korzystania';

  @override
  String get aboutCommunity => 'Społeczność';

  @override
  String get aboutCommunitySub => 'Dołącz do naszego serwera Discord';

  @override
  String get aboutReportBug => 'Zgłoś błąd';

  @override
  String get aboutReportBugSub => 'Pomóż nam ulepszyć aplikację';

  @override
  String get aboutRateApp => 'Oceń aplikację';

  @override
  String get aboutRateAppSub => 'Zostaw recenzję w sklepie';

  @override
  String get aboutLicenses => 'Licencje open source';

  @override
  String get aboutLicensesSub => 'Używane oprogramowanie stron trzecich';

  @override
  String get sortOrder => 'Kolejność sortowania';

  @override
  String get ingredientAddHeader => 'Dodaj nagłówek';

  @override
  String get saveAsRecipe => 'Zapisz jako przepis';

  @override
  String get exportFullBackup => 'Pełna kopia zapasowa';

  @override
  String get exportCookbooksRecipes => 'Książki kucharskie i przepisy';

  @override
  String get exportShoppingLists => 'Listy zakupów';

  @override
  String get exportMealPlans => 'Plany posiłków';

  @override
  String get exportTags => 'Tagi';

  @override
  String get exportCategories => 'Niestandardowe kategorie';

  @override
  String get exportCourses => 'Niestandardowe dania';

  @override
  String get createRecipeManually => 'Lub utwórz przepis ręcznie';

  @override
  String get transferYourRecipes => 'Przenieś swoje przepisy';

  @override
  String get transferUpgradeBanner => 'Chcesz automatyczną synchronizację? Przejdź na Premium, aby synchronizować przez chmurę na wszystkich urządzeniach.';

  @override
  String get transferCodeLength => 'Kod musi mieć 6 znaków';

  @override
  String get transferItemRecipes => 'Wszystkie przepisy';

  @override
  String get transferItemCookbooks => 'Książki kucharskie i kategorie';

  @override
  String get transferItemMealPlans => 'Plany posiłków';

  @override
  String get transferItemShoppingLists => 'Listy zakupów';

  @override
  String get transferItemSettings => 'Ustawienia aplikacji';

  @override
  String get transferItemAccount => 'Logowanie do konta (jeśli nadawca jest zalogowany)';

  @override
  String get codeCopied => 'Kod skopiowany!';

  @override
  String get transferTitle => 'Transfer danych';

  @override
  String get transferReceiveSubtitle => 'Wprowadź kod lub zeskanuj QR z urządzenia wysyłającego';

  @override
  String get transferPreparing => 'Przygotowywanie danych...';

  @override
  String get transferFailed => 'Transfer nie powiódł się';

  @override
  String get transferScanDesc => 'Zeskanuj ten QR na drugim urządzeniu lub wprowadź poniższy kod.';

  @override
  String get transferReady => 'Gotowy do transferu';

  @override
  String get transferCodeExpires => 'Ten kod działa przez 15 minut';

  @override
  String transferCodeExpiresAt(String time) {
    return 'Ten kod wygasa o $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia nie zmieściło się w transferze i zostaje na tym urządzeniu.',
      many: '$count zdjęć nie zmieściło się w transferze i zostaje na tym urządzeniu.',
      few: '$count zdjęcia nie zmieściły się w transferze i zostają na tym urządzeniu.',
      one: '1 zdjęcie nie zmieściło się w transferze i zostaje na tym urządzeniu.',
    );
    return '$_temp0 Aby przenieść wszystko ze wszystkimi zdjęciami, nie używaj tego kodu. Zamiast tego użyj opcji Eksportuj dane w Ustawieniach na tym urządzeniu i Importuj dane na drugim.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'Nie wszystkie zdjęcia się mieszczą';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia nie mieści się w transferze i zostałoby na tym urządzeniu.',
      many: '$count zdjęć nie mieści się w transferze i zostałoby na tym urządzeniu.',
      few: '$count zdjęcia nie mieszczą się w transferze i zostałyby na tym urządzeniu.',
      one: '1 zdjęcie nie mieści się w transferze i zostałoby na tym urządzeniu.',
    );
    return '$_temp0 Plik kopii zapasowej zawiera wszystkie zdjęcia: anuluj, a potem użyj opcji Eksportuj dane w Ustawieniach na tym urządzeniu i Importuj dane na drugim. Wybierz jedno albo drugie. Kopia zapasowa zaimportowana po transferze doda każdy przepis drugi raz.';
  }

  @override
  String get transferSendWithoutPhotos => 'Wyślij bez nich';

  @override
  String get transferSignInToSend => 'Zaloguj się, aby wysłać przepisy na inne urządzenie. Urządzenie, które je odbiera, nie potrzebuje konta.';

  @override
  String get transferComplete => 'Transfer zakończony!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu było już na tym urządzeniu i pozostało bez zmian.',
      many: '$count przepisów było już na tym urządzeniu i pozostało bez zmian.',
      few: '$count przepisy były już na tym urządzeniu i pozostały bez zmian.',
      one: '1 przepis był już na tym urządzeniu i pozostał bez zmian.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Konto zalogowane od nadawcy';

  @override
  String get transferScanQr => 'Skanuj kod QR';

  @override
  String get transferScanQrDesc => 'Skieruj aparat na kod QR na drugim urządzeniu';

  @override
  String get transferEnterCode => 'Wprowadź kod transferu';

  @override
  String get transferWhatMoves => 'Co zostanie przeniesione:';

  @override
  String get transferMergeNote => 'Istniejące dane na tym urządzeniu zostaną połączone. Duplikaty zostaną pominięte.';

  @override
  String get transferErrorTooLarge => 'Twoja biblioteka jest za duża, aby wysłać ją w jednym transferze. Użyj opcji Eksportuj dane w Ustawieniach, aby utworzyć plik kopii zapasowej, a na drugim urządzeniu opcji Importuj dane.';

  @override
  String get transferErrorOffline => 'Nie udało się połączyć z serwerem. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get transferErrorServer => 'Serwer nie mógł dokończyć transferu. Spróbuj ponownie za chwilę.';

  @override
  String get transferErrorCodeNotFound => 'Nie znaleziono kodu transferu. Sprawdź kod i spróbuj ponownie.';

  @override
  String get transferErrorCodeExpired => 'Ten kod transferu wygasł. Utwórz nowy na urządzeniu wysyłającym.';

  @override
  String get transferErrorCodeUsed => 'Ten kod transferu został już użyty. Jeśli transfer się nie zakończył, utwórz nowy kod na urządzeniu wysyłającym. Nic nie zostanie zaimportowane dwa razy.';

  @override
  String get transferErrorSyncRunning => 'Trwa synchronizacja. Spróbuj ponownie za chwilę.';

  @override
  String get transferErrorUnreadable => 'Nie udało się odczytać tego transferu. Utwórz nowy kod na urządzeniu wysyłającym.';

  @override
  String get transferErrorNotSaved => 'Transfer dotarł, ale nie udało się go zapisać. Na tym urządzeniu nic nie zostało zmienione. Spróbuj ponownie z tym samym kodem.';

  @override
  String get transferPointCamera => 'Skieruj na kod QR na urządzeniu wysyłającym';

  @override
  String get labelPrepMin => 'Przygotowanie (min)';

  @override
  String get labelCookMin => 'Gotowanie (min)';

  @override
  String get labelTotalCal => 'Kcal łącznie';

  @override
  String get labelCalPerServing => 'Kcal/porcja';

  @override
  String get tooltipViewSize => 'Rozmiar widoku';

  @override
  String get pantryClearTitle => 'Wyczyścić spiżarnię?';

  @override
  String get pantryAddHint => 'Dodaj produkt do spiżarni...';

  @override
  String get pantryAddStaples => 'Dodaj wszystkie podstawowe produkty';

  @override
  String get pantrySearchHint => 'Szukaj w spiżarni...';

  @override
  String get settingsRecipesShopping => 'Przepisy i zakupy';

  @override
  String get settingsAdvanced => 'Zaawansowane ustawienia';

  @override
  String get settingsAdvancedSubtitle => 'Tagi, dania, kategorie i więcej';

  @override
  String get settingsRestoreDefaults => 'Przywróć domyślne przepisy';

  @override
  String get settingsRestoreDefaultsSubtitle => 'Dodaj ponownie 10 przepisów startowych';

  @override
  String get settingsRestoreDefaultsConfirm => 'Dodać 10 przepisów startowych do Twojej książki kucharskiej? Istniejące przepisy pozostaną bez zmian.';

  @override
  String get settingsDeleteData => 'Usuń dane';

  @override
  String get settingsDeleteDataSubtitle => 'Wymaż dane aplikacji lub chmury';

  @override
  String get settingsUpgradeSubtitle => 'Synchronizacja, zdjęcia i więcej';

  @override
  String get settingsTextSizeSubtitle => 'Dostosuj rozmiar tekstu w całej aplikacji';

  @override
  String get settingsGoogleOrApple => 'Google lub Apple';

  @override
  String get alwaysVisible => 'Zawsze widoczne';

  @override
  String get chartNumbers => 'Liczby';

  @override
  String get chartDonut => 'Pączek';

  @override
  String get chartBars => 'Słupki';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Niestandardowa skala';

  @override
  String get nutritionScaleLabel => 'Mnożnik skali';

  @override
  String get nutritionScaleHint => 'np. 0,5, 1,5, 3,0';

  @override
  String get nutritionSet => 'Ustaw';

  @override
  String get nutritionApplyRecalculate => 'Zastosuj i przelicz';

  @override
  String get calAbbrev => 'Kcal';

  @override
  String get nutritionServingSizeHint => 'np. 1 szklanka, 100g';

  @override
  String get shoppingExportList => 'Eksportuj listę';

  @override
  String get shoppingExportListSubtitle => 'Udostępnij jako plik tekstowy lub kopia zapasowa';

  @override
  String get shoppingImportList => 'Importuj listę';

  @override
  String get shoppingImportListSubtitle => 'Dodaj produkty z pliku, zdjęcia lub tekstu';

  @override
  String get shoppingScanBarcodeSubtitle => 'Wyszukaj produkt do dodania';

  @override
  String get exportBackupFile => 'Plik kopii zapasowej';

  @override
  String get exportBackupFileSubtitle => 'Do przeniesienia na inne urządzenie lub aplikację';

  @override
  String get exportFormattedList => 'Sformatowana lista';

  @override
  String get exportFormattedListSubtitle => 'Z polami wyboru, idealna do aplikacji z notatkami';

  @override
  String get exportPlainText => 'Zwykły tekst';

  @override
  String get exportPlainTextSubtitle => 'Prosta lista, wklej gdziekolwiek';

  @override
  String get importFromBackupFile => 'Z pliku kopii zapasowej';

  @override
  String get importFromBackupSubtitle => 'Importuj kopię zapasową Recipe Spellbook';

  @override
  String get importFromTextShoppingSubtitle => 'Wklej lub wpisz listę produktów';

  @override
  String get importFromPhotoOcrSubtitle => 'Skanuj OCR ręcznie pisaną lub drukowaną listę';

  @override
  String get importFromPhotoGallerySubtitle => 'Zrób zdjęcie lub wybierz z galerii';

  @override
  String get shoppingSendToStore => 'Wyślij do sklepu';

  @override
  String get shoppingSendToCart => 'Wyślij do koszyka';

  @override
  String get shoppingCopyToClipboard => 'Kopiuj listę do schowka';

  @override
  String get shoppingGoToCart => 'Przejdź do koszyka';

  @override
  String get shoppingAddItems => 'Dodaj produkty';

  @override
  String get shoppingAddItemHintLong => 'np. 2 szklanki mąki, pierś z kurczaka...';

  @override
  String get importReviewItems => 'Przejrzyj produkty';

  @override
  String get importNoItemsDetected => 'Nie wykryto produktów';

  @override
  String get mealPlanDate => 'Data';

  @override
  String get mealPlanThisWeekend => 'W ten weekend';

  @override
  String get menuKitchenBuddy => 'Kitchen Buddy';

  @override
  String get menuTools => 'Narzędzia';

  @override
  String get menuSupport => 'Wsparcie';

  @override
  String get menuHowCanWeHelp => 'Jak możemy pomóc?';

  @override
  String get menuGetInTouch => 'Skontaktuj się lub przeglądaj nasze przewodniki.';

  @override
  String get menuVisitWebsite => 'Odwiedź naszą stronę';

  @override
  String get feedbackTitleLabel => 'Tytuł';

  @override
  String get feedbackDetailsLabel => 'Szczegóły';

  @override
  String get feedbackDescriptionLabel => 'Opis';

  @override
  String get menuSigningIn => 'Logowanie…';

  @override
  String get menuSignInSync => 'Zaloguj się, aby synchronizować i tworzyć kopie zapasowe';

  @override
  String get tagsSave => 'Zapisz tagi';

  @override
  String get recipeFieldCategories => 'Kategorie';

  @override
  String get selectCategories => 'Wybierz kategorie';

  @override
  String get searchOrCreateNew => 'Szukaj lub utwórz nowy...';

  @override
  String get noMatchesFound => 'Nie znaleziono dopasowań';

  @override
  String get taxonomyAddCategoryNew => 'Dodaj jako nową kategorię';

  @override
  String get ingredientSubstitutionsTitle => 'Zamienniki składników';

  @override
  String get ingredientSubstitutionsSearch => 'Szukaj składnika...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Szukaj wszystkich zamienników';

  @override
  String get ingredientName => 'Nazwa składnika';

  @override
  String get ingredientNameHint => 'np. kurkuma, tahini, miso';

  @override
  String get ingredientBulkHint => 'Wprowadź jeden składnik na linię:\n\n2 szklanki mąki\n1 łyżeczka soli\n3 jajka';

  @override
  String get viewPlans => 'Zobacz plany';

  @override
  String get renewsLabel => 'Odnawia się';

  @override
  String get upgradeToProUnlock => 'Przejdź na Pro, aby odblokować';

  @override
  String get kitchenBuddyTitle => 'Kitchen Buddy';

  @override
  String get kitchenBuddyCloset => 'Szafa';

  @override
  String get kitchenBuddyShop => 'Sklep';

  @override
  String get kitchenBuddyAchievements => 'Osiągnięcia';

  @override
  String kitchenBuddyStreakDays(int count) {
    return 'Dni z rzędu: $count';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'Nie masz jeszcze żadnych rzeczy! Zajrzyj do Sklepu, aby zacząć.';

  @override
  String get kitchenBuddyShopOwnEverything => 'Masz już wszystko!';

  @override
  String get kitchenBuddyShopCheckBack => 'Zajrzyj tu, gdy pojawią się nowe rzeczy.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return 'Kupić $itemName?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'Koszt: 🪙 $price Spice Coins.';
  }

  @override
  String get kitchenBuddyBuy => 'Kup';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return 'Kupiono: $itemName!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'Za mało monet';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Wymaga: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Nazwij swojego kucharzyka';

  @override
  String get kitchenBuddyIntroTitle => 'Poznaj swojego Kitchen Buddy!';

  @override
  String get kitchenBuddyIntroDescription => 'Ten mały kucharz będzie Twoim kuchennym towarzyszem.\nGotuj przepisy i zdobywaj monety, aby go przebierać!';

  @override
  String get kitchenBuddyNameLabel => 'Imię kucharzyka';

  @override
  String get kitchenBuddyNameHint => 'Wpisz imię...';

  @override
  String get kitchenBuddyCreate => 'Utwórz kucharzyka';

  @override
  String get settingsNoMatchingSettings => 'Brak pasujących ustawień';

  @override
  String get settingsSearchHint => 'Szukaj ustawień...';

  @override
  String get textSizeSmall => 'Mały';

  @override
  String get textSizeDefault => 'Domyślny';

  @override
  String get textSizeMedium => 'Średni';

  @override
  String get textSizeLarge => 'Duży';

  @override
  String get textSizeExtraLarge => 'Bardzo duży';

  @override
  String get resetDataClearedDesc => 'Wszystkie dane zostały pomyślnie wyczyszczone.\n\nCzy chcesz zaimportować 10 domyślnych przepisów startowych?';

  @override
  String get yesImport => 'Tak, importuj';

  @override
  String get importingDefaultRecipes => 'Importowanie domyślnych przepisów...';

  @override
  String get checking => 'Sprawdzanie...';

  @override
  String get connectedTapToManage => 'Połączono • Dotknij, aby zarządzać';

  @override
  String get notConnected => 'Nie połączono';

  @override
  String get tapToSignIn => 'Dotknij, aby się zalogować';

  @override
  String get noneSelected => 'Nic nie wybrano';

  @override
  String get partialBackup => 'Częściowa kopia zapasowa';

  @override
  String get settingsShopping => 'Zakupy i planowanie';

  @override
  String get settingsManage => 'Zarządzaj';

  @override
  String get manageTags => 'Zarządzaj tagami';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tagu',
      many: 'tagów',
      few: 'tagi',
      one: 'tag',
    );
    return 'Zastosowano $count $_temp0';
  }

  @override
  String tagsEditTitle(String name) {
    return 'Edytuj \"$name\"';
  }

  @override
  String get tagsEditComingSoon => 'Edytowanie tagów wkrótce!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'Moje publikacje';

  @override
  String get communitySearchCookbooks => 'Szukaj książek kucharskich...';

  @override
  String get communitySortRecent => 'Najnowsze';

  @override
  String get communitySortPopular => 'Popularne';

  @override
  String get communitySortMostDownloaded => 'Najczęściej pobierane';

  @override
  String communityNoResultsFor(String query) {
    return 'Brak wyników dla \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'Brak książek kucharskich';

  @override
  String get communityClearSearch => 'Wyczyść wyszukiwanie';

  @override
  String get communityPublish => 'Opublikuj';

  @override
  String communityByPublisher(String name) {
    return 'przez $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count przepisów';
  }

  @override
  String get communityPublishCookbook => 'Opublikuj książkę kucharską';

  @override
  String get communitySignInToPublish => 'Zaloguj się, aby opublikować';

  @override
  String get communitySignInToPublishMessage => 'Potrzebujesz konta, aby udostępniać książki kucharskie społeczności.';

  @override
  String get communityGoToSettings => 'Przejdź do ustawień';

  @override
  String get communityNoCookbooksToPublish => 'Brak książek do opublikowania';

  @override
  String get communityPublishInfo => 'Książki kucharskie wymagają co najmniej 5 przepisów do opublikowania. Twoje przepisy zostaną udostępnione jako migawka, aktualizacje nie będą synchronizowane.';

  @override
  String get communitySelectCookbook => 'Wybierz książkę do opublikowania';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Potrzeba co najmniej 5 przepisów do publikacji (ma $count)';
  }

  @override
  String get communityPublishConfirmTitle => 'Opublikować w społeczności?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return 'To udostępni \"$name\" ($count przepisów) publicznie. Każdy może ją przeglądać i pobierać.\n\nMożesz ją wycofać w dowolnym momencie.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '\"$name\" opublikowano w społeczności!';
  }

  @override
  String get communityPublishFailed => 'Publikacja nie powiodła się';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count przepisów (potrzeba 5+)';
  }

  @override
  String get communityNoPublicationsYet => 'Brak publikacji';

  @override
  String get communityNoPublicationsMessage => 'Opublikuj książkę kucharską, aby podzielić się nią ze społecznością.';

  @override
  String get communityUnpublish => 'Wycofaj';

  @override
  String get communityUnpublishConfirmTitle => 'Wycofać?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return 'Usunąć \"$title\" ze społeczności? Osoby, które już ją pobrały, zachowają swoją kopię.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" wycofano';
  }

  @override
  String get communityUnpublishFailed => 'Nie udało się wycofać';

  @override
  String get communityRemovedByModeration => 'Usunięte przez moderację';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount przepisów, $downloadCount pobrań, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Publikacja nie znaleziona';

  @override
  String get communityReport => 'Zgłoś';

  @override
  String get communityReportTitle => 'Zgłoś tę książkę kucharską';

  @override
  String get communityReportSpam => 'Spam lub niska jakość';

  @override
  String get communityReportInappropriate => 'Nieodpowiednia treść';

  @override
  String get communityReportStolen => 'Skradzione / skopiowane przepisy';

  @override
  String get communityReportOther => 'Inne';

  @override
  String get communityReportSuccess => 'Zgłoszenie wysłane. Dziękujemy!';

  @override
  String get communitySignInToReport => 'Zaloguj się, aby zgłosić treść';

  @override
  String get communityDownloadFailed => 'Pobieranie nie powiodło się';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Pobrano \"$title\", dodano $count $_temp0!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Pobieranie nie powiodło się: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count pobrań';
  }

  @override
  String get communityDownloading => 'Pobieranie...';

  @override
  String get communityDownloadToMyCookbooks => 'Pobierz do moich książek kucharskich';

  @override
  String communityPrepTime(int minutes) {
    return '$minutes min przygotowania';
  }

  @override
  String communityCookTime(int minutes) {
    return '${minutes}m gotowania';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'porcji',
      many: 'porcji',
      few: 'porcje',
      one: 'porcja',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'składnika',
      many: 'składników',
      few: 'składniki',
      one: 'składnik',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Przepisy zostaną przeniesione do kosza. Możesz je później przywrócić.';

  @override
  String get hintTitleExample => 'np. Szarlotka babci';

  @override
  String get hintDescription => 'Krótki opis przepisu';

  @override
  String get hintServingsExample => 'np. 4';

  @override
  String get prepMin => 'Przygotowanie (min)';

  @override
  String get cookMin => 'Gotowanie (min)';

  @override
  String get hintNotes => 'Wskazówki, warianty, instrukcje przechowywania...';

  @override
  String get pinchToZoomCropped => 'Ściśnij, aby powiększyć. Przycięty obszar zostanie zapisany';

  @override
  String get pinchToZoomOrUseAsIs => 'Ściśnij, aby powiększyć i przyciąć. Lub użyj bez zmian';

  @override
  String get savingLabel => 'Zapisywanie...';

  @override
  String get emptyHeader => '(pusty nagłówek)';

  @override
  String get emptyIngredient => '(pusty składnik)';

  @override
  String get recipeUpdated => 'Przepis zaktualizowany!';

  @override
  String get nutritionLessInfo => 'Mniej informacji';

  @override
  String get nutritionMoreInfo => 'Więcej informacji';

  @override
  String scaleOriginal(String servings) {
    return 'Oryginał: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Dostosuj ilości składników';

  @override
  String get scaleOriginalLabel => '1x (Oryginał)';

  @override
  String get stepWillBeRemoved => 'Ten krok zostanie trwale usunięty.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Te $count kroku zostanie trwale usunięte',
      many: 'Te $count kroków zostanie trwale usuniętych',
      few: 'Te $count kroki zostaną trwale usunięte',
      one: 'Ten krok zostanie trwale usunięty',
    );
    return '$_temp0.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count kroku',
      many: '$count kroków',
      few: '$count kroki',
      one: '1 krok',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'Brak instrukcji';

  @override
  String get instructionsAddStepsGuide => 'Dodaj kroki, aby poprowadzić przez przepis';

  @override
  String get pinchToZoomPreview => 'Ściśnij, aby powiększyć. Tak będzie wyglądało Twoje zdjęcie';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count składnika',
      many: '$count składników',
      few: '$count składniki',
      one: '1 składnik',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Wprowadź jeden składnik na linię:\n\n2 szklanki mąki\n1 łyżeczka soli\n3 jajka';

  @override
  String get ingredientTip => 'Wskazówka: Wprowadź jeden składnik na linię. Naciśnij Enter po każdym składniku.';

  @override
  String get cookbookEditSubtitle => 'Zmień nazwę, zdjęcie okładki';

  @override
  String get shareCookbookSubtitle => 'Link, rodzina lub społeczność';

  @override
  String shareNamedCookbook(String name) {
    return 'Udostępnij \"$name\"';
  }

  @override
  String shareNamedList(String name) {
    return 'Udostępnij \"$name\"';
  }

  @override
  String get shareAsTextDescription => 'Wyślij elementy listy jako tekst';

  @override
  String get oneTimeLink => 'Jednorazowy link';

  @override
  String get oneTimeLinkDescription => 'Bezpłatny • Wygasa po 24h • Każdy może pobrać';

  @override
  String get familyShare => 'Udostępnianie rodzinne';

  @override
  String get familyShareDescription => 'Synchronizacja w czasie rzeczywistym z członkami rodziny';

  @override
  String get postToCommunity => 'Opublikuj w społeczności';

  @override
  String get postToCommunityDescription => 'Opublikuj, aby każdy mógł odkryć i pobrać';

  @override
  String get signInToShare => 'Zaloguj się, aby tworzyć linki udostępniania';

  @override
  String get generatingLink => 'Generowanie linku...';

  @override
  String get failedToCreateLink => 'Nie udało się utworzyć linku';

  @override
  String get linkCreated => 'Link utworzony!';

  @override
  String get expiresIn24Hours => 'Wygasa za 24 godziny';

  @override
  String get linkCopied => 'Link skopiowany!';

  @override
  String unlockFeature(String feature) {
    return 'Odblokuj $feature';
  }

  @override
  String get notNow => 'Nie teraz';

  @override
  String get upgradeButton => 'Ulepsz';

  @override
  String publishMinRecipes(int count) {
    return 'Potrzeba co najmniej 10 przepisów do publikacji (ma $count)';
  }

  @override
  String get publishConfirmTitle => 'Opublikować w społeczności?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count przepisów) będzie publicznie widoczna. Każdy może ją przeglądać i pobierać.\n\nMożesz ją usunąć w każdej chwili z Społeczność → Moje publikacje.';
  }

  @override
  String get publishButton => 'Opublikuj';

  @override
  String get selectCourse => 'Wybierz danie';

  @override
  String get selectCategory => 'Wybierz kategorię';

  @override
  String get taxonomyNone => 'Brak';

  @override
  String createTaxonomy(String name) {
    return 'Utwórz \"$name\"';
  }

  @override
  String get addAsNewCourse => 'Dodaj jako nowe danie';

  @override
  String get addAsNewCategory => 'Dodaj jako nową kategorię';

  @override
  String doneWithCount(int count) {
    return 'Gotowe ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'Brak przepisów w szybkim dostępie';

  @override
  String get quickAccessEmptyMealPlan => 'Brak zaplanowanych posiłków';

  @override
  String get quickAccessEmptyPinned => 'Brak przypiętych przepisów';

  @override
  String get quickAccessEmptyRecent => 'Brak ostatnich przepisów';

  @override
  String get importingRecipe => 'Importowanie przepisu…';

  @override
  String errorWithMessage(String message) {
    return 'Błąd: $message';
  }

  @override
  String get minutesPrepSuffix => ' min przygotowania';

  @override
  String get minutesCookSuffix => 'm gotowania';

  @override
  String couldNotOpenUrl(String url) {
    return 'Nie można otworzyć $url';
  }

  @override
  String get familyCodeCopied => 'Kod zaproszenia skopiowany!';

  @override
  String get familyCopyLink => 'Kopiuj link';

  @override
  String get familyCreate => 'Utwórz rodzinę';

  @override
  String get familyCreateFailed => 'Nie udało się utworzyć rodziny';

  @override
  String get familyCreateTitle => 'Utwórz rodzinę';

  @override
  String get familyCreated => 'Rodzina utworzona!';

  @override
  String get familyDelete => 'Usuń rodzinę';

  @override
  String get familyDeleteConfirm => 'Czy na pewno chcesz usunąć tę rodzinę? Wszyscy członkowie zostaną usunięci.';

  @override
  String get familyDeleted => 'Rodzina usunięta';

  @override
  String get familyEnterInviteCode => 'Wprowadź kod zaproszenia';

  @override
  String get familyInvite => 'Zaproś członków';

  @override
  String get familyJoinAction => 'Dołącz';

  @override
  String get familyJoinFailed => 'Nie udało się dołączyć do rodziny';

  @override
  String get familyJoinTitle => 'Dołącz do rodziny';

  @override
  String get familyJoinWithCode => 'Dołącz kodem';

  @override
  String familyJoined(String familyName) {
    return 'Dołączono do $familyName!';
  }

  @override
  String get familyLeave => 'Opuść rodzinę';

  @override
  String get familyLeaveAction => 'Opuść';

  @override
  String get familyLeaveConfirm => 'Czy na pewno chcesz opuścić tę rodzinę?';

  @override
  String get familyLeft => 'Opuszczono rodzinę';

  @override
  String get familyLinkCopied => 'Link zaproszenia skopiowany!';

  @override
  String get familyManage => 'Zarządzaj swoją rodziną';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName usunięto';
  }

  @override
  String get familyMembers => 'Członkowie';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'członka',
      many: 'członków',
      few: 'członków',
      one: 'członka',
    );
    return '$current z $max $_temp0';
  }

  @override
  String get familyNameHint => 'Nazwa rodziny';

  @override
  String get familyNewCodeGenerated => 'Nowy kod zaproszenia wygenerowany';

  @override
  String get familyOwner => 'WŁAŚCICIEL';

  @override
  String get familyRegenerateCode => 'Wygeneruj nowy kod';

  @override
  String get familyRemoveMember => 'Usuń członka';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return 'Usunąć $displayName z rodziny?';
  }

  @override
  String get familyRename => 'Zmień nazwę rodziny';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Dołącz do mojej rodziny w Recipe Spellbook! Kod: $inviteCode lub użyj tego linku: $shareLink';
  }

  @override
  String get familyShareSubject => 'Dołącz do mojej rodziny w Recipe Spellbook';

  @override
  String get familyShareUpgradeMessage => 'Przejdź na wyższy plan, aby udostępniać książki kucharskie rodzinie w czasie rzeczywistym.';

  @override
  String get familySharing => 'Udostępnianie rodzinne';

  @override
  String get familySharingDescription => 'Udostępniaj książki kucharskie, listy zakupów i plany posiłków swojej rodzinie.';

  @override
  String get familySharingSubtitle => 'Udostępniaj książki, listy i plany posiłków';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Zamienniki dla $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'Nie znaleziono zamienników';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'Nie znaleziono zamienników dla $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Spróbuj innego składnika';

  @override
  String get integrationsChecking => 'Sprawdzanie...';

  @override
  String get integrationsConnectedManage => 'Połączono. Dotknij, aby zarządzać';

  @override
  String get integrationsNotConnected => 'Nie połączono';

  @override
  String get integrationsTapToSignIn => 'Dotknij, aby się zalogować';

  @override
  String get nutritionCalculateFromEdit => 'Oblicz z ekranu edycji';

  @override
  String get nutritionCaloriesAlwaysShow => 'Zawsze pokazuj kalorie';

  @override
  String get nutritionChartStyle => 'Styl wykresu';

  @override
  String get nutritionResetDefaults => 'Przywróć domyślne';

  @override
  String get nutritionSettingsLink => 'Ustawienia wartości odżywczych';

  @override
  String get nutritionTapToCalculate => 'Dotknij, aby obliczyć wartości odżywcze';

  @override
  String get nutritionVisibleNutrients => 'Widoczne składniki odżywcze';

  @override
  String pantryAddedStaples(int count) {
    return 'Dodano $count podstawowych produktów do spiżarni';
  }

  @override
  String get pantryClearAll => 'Wyczyść wszystko';

  @override
  String get pantryClearMessage => 'Usunąć wszystkie produkty ze spiżarni?';

  @override
  String get pantryCommonStaples => 'Podstawowe produkty';

  @override
  String get pantryEmpty => 'Twoja spiżarnia jest pusta';

  @override
  String get pantryEmptySubtitle => 'Dodaj produkty, które zawsze masz pod ręką';

  @override
  String get pantryInfoMessage => 'Produkty w spiżarni zostaną wykluczone z list zakupów przy dodawaniu składników przepisu.';

  @override
  String pantryItemCount(int count) {
    return '$count produktów';
  }

  @override
  String get mealPlanAddTitle => 'Dodaj do planu posiłków';

  @override
  String get mealPlanMealLabel => 'Posiłek';

  @override
  String get mealPlanAdding => 'Dodawanie...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday, $day $month';
  }

  @override
  String get splashRecipe => 'Przepis';

  @override
  String get splashSpellbook => 'Księga Zaklęć';

  @override
  String get splashTagline => 'Twoja kulinarna przygoda czeka';

  @override
  String get servingSizeHint => 'np. 1 szklanka, 100g';

  @override
  String get mainNutrients => 'Główne składniki odżywcze';

  @override
  String get additionalNutrients => 'Dodatkowe składniki odżywcze';

  @override
  String get onboardingWelcomeTo => 'Witaj w';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 starannie wybranych przepisów z całego świata na dobry początek.';

  @override
  String get onboardingDeleteLater => 'Zawsze możesz je później usunąć.';

  @override
  String get onboardingAdding => 'Dodawanie...';

  @override
  String get onboardingAddStarter => 'Dodaj przepisy na start';

  @override
  String get onboardingBlankCookbook => 'Zacznij z pustą książką kucharską';

  @override
  String get onboardingBlankConfirmTitle => 'Zacząć od zera?';

  @override
  String get onboardingBlankConfirmBody => 'Przepisy startowe możesz zawsze dodać później w Ustawieniach.';

  @override
  String get onboardingBlankConfirmYes => 'Tak, zacznij od pustej';

  @override
  String get onboardingSpellbookAwaits => 'Twoja księga czarów czeka';

  @override
  String get onboardingYourSpellbookAwaits => 'Twoja księga czarów czeka...';

  @override
  String get onboardingSummoning => 'Przywoływanie...';

  @override
  String get onboardingBlankSpellbook => 'Zacznij z pustą księgą czarów';

  @override
  String get onboardingSkip => 'Pomiń';

  @override
  String get communitySearchHint => 'Szukaj przepisów i książek';

  @override
  String get badgeNewThisWeek => 'Nowość w tym tygodniu';

  @override
  String bylineByAuthor(String author) {
    return 'autor: $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porcji',
      many: '$count porcji',
      few: '$count porcje',
      one: '1 porcja',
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
      other: '$countString zapisu',
      many: '$countString zapisów',
      few: '$countString zapisy',
      one: '1 zapis',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęcia',
      many: '$count zdjęć',
      few: '$count zdjęcia',
      one: '1 zdjęcie',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration przygotowania';
  }

  @override
  String durationCook(String duration) {
    return '$duration gotowania';
  }

  @override
  String get filterHasPhotosOnly => 'Tylko ze zdjęciami';

  @override
  String get filterHasPhotosOnlySub => 'Ukryj przepisy bez zdjęcia';

  @override
  String filterApply(int count) {
    return 'Pokaż wyniki: $count';
  }

  @override
  String get filterNoMatches => 'Brak wyników';

  @override
  String get previewSavedRecipe => 'Zapisano';

  @override
  String cookbookDownloadAll(int count) {
    return 'Pobierz wszystkie przepisy: $count';
  }

  @override
  String get cookbookChooseRecipes => 'Wybierz przepisy';

  @override
  String get cookbookInside => 'W TEJ KSIĄŻCE';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => 'Opublikowane';

  @override
  String get publicationStatePending => 'W recenzji';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Zaktualizowano $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Opublikuj aktualizację';

  @override
  String get publicationChanged => 'Zmieniono';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count książki zmienione od publikacji',
      many: '$count książek zmienionych od publikacji',
      few: '$count książki zmienione od publikacji',
      one: '1 książka zmieniona od publikacji',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Zaktualizuj wszystkie zmienione';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaktualizować $count książki?',
      many: 'Zaktualizować $count książek?',
      few: 'Zaktualizować $count książki?',
      one: 'Zaktualizować 1 książkę?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Aktualizowanie opublikowanych książek';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Szukanie zmian ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Książka $current z $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Zatrzymaj';

  @override
  String get publicationsUpdateAllStopping => 'Zatrzymywanie...';

  @override
  String get publicationsUpdateAllDone => 'Aktualizacja zakończona';

  @override
  String get publicationsUpdateAllStopped => 'Aktualizacja zatrzymana';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaktualizowano $count',
      many: 'Zaktualizowano $count',
      few: 'Zaktualizowano $count',
      one: 'Zaktualizowano 1',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count były już aktualne',
      many: '$count było już aktualnych',
      few: '$count były już aktualne',
      one: '1 była już aktualna',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nie są połączone z książkami na tym urządzeniu. Zaktualizuj je po kolei przyciskiem Opublikuj aktualizację.',
      many: '$count nie jest połączonych z książkami na tym urządzeniu. Zaktualizuj je po kolei przyciskiem Opublikuj aktualizację.',
      few: '$count nie są połączone z książkami na tym urządzeniu. Zaktualizuj je po kolei przyciskiem Opublikuj aktualizację.',
      one: '1 nie jest połączona z książką na tym urządzeniu. Zaktualizuj ją osobno przyciskiem Opublikuj aktualizację.',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się zaktualizować $count:',
      many: 'Nie udało się zaktualizować $count:',
      few: 'Nie udało się zaktualizować $count:',
      one: 'Nie udało się zaktualizować 1:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Jeszcze $count nie zostały zaktualizowane. Użyj ponownie Zaktualizuj wszystkie zmienione, aby dokończyć.',
      many: 'Jeszcze $count nie zostało zaktualizowanych. Użyj ponownie Zaktualizuj wszystkie zmienione, aby dokończyć.',
      few: 'Jeszcze $count nie zostały zaktualizowane. Użyj ponownie Zaktualizuj wszystkie zmienione, aby dokończyć.',
      one: 'Jeszcze 1 nie została zaktualizowana. Użyj ponownie Zaktualizuj wszystkie zmienione, aby dokończyć.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'Społeczność ogranicza teraz przesyłanie. Spróbuj resztę później.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'Przepisy zostały zaktualizowane, ale nowa nazwa nie została zapisana.';

  @override
  String get publicationsUpdateAllNothing => 'Nic nie wymagało aktualizacji.';

  @override
  String get publicationNotRated => 'Brak ocen';

  @override
  String get publicationStatRecipes => 'przepisy';

  @override
  String get publicationStatSaves => 'zapisy';

  @override
  String get publicationStatRating => 'ocena';

  @override
  String unpublishConfirmTitle(String name) {
    return 'Wycofać $name?';
  }

  @override
  String get unpublishCancel => 'Zostaw opublikowane';

  @override
  String get communityKindRecipe => 'Przepis';

  @override
  String get communityKindCookbook => 'Książka';

  @override
  String get preparationTitle => 'Przygotowanie';

  @override
  String get settingsBrowseCommunity => 'Przeglądaj społeczność';

  @override
  String get settingsBrowseCommunitySubtitle => 'Odkrywaj publiczne książki kucharskie';

  @override
  String get settingsCommunity => 'Społeczność';

  @override
  String get settingsFamily => 'Rodzina';

  @override
  String get settingsIntegrations => 'Integracje';

  @override
  String get settingsMyPublications => 'Moje publikacje';

  @override
  String get settingsMyPublicationsSubtitle => 'Zarządzaj opublikowanymi książkami';

  @override
  String get settingsShoppingPlanning => 'Zakupy i planowanie';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return 'Dodaj $count $_temp0';
  }

  @override
  String get shoppingAddIngredient => 'Dodaj składnik';

  @override
  String shoppingAddedItemName(String name) {
    return 'Dodano \"$name\"';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added dodano, $failed nie znaleziono';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Dodawanie do $provider…';
  }

  @override
  String get shoppingCamera => 'aparat';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Zaznaczone produkty ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'Nie można uzyskać dostępu do $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count dodano';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Tworzenie listy na $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produktów',
      one: 'produktu',
    );
    return '$current z $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return 'Czy na pewno chcesz usunąć \"$name\"?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Błąd odczytu obrazu: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Eksport nie powiódł się: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return 'Eksportuj \"$name\"';
  }

  @override
  String get shoppingFamilyShare => 'Udostępnianie rodzinne';

  @override
  String get shoppingFamilyShareSubtitle => 'Udostępnij listę rodzinie lub jednorazowym linkiem';

  @override
  String get shoppingFromPhoto => 'Ze zdjęcia';

  @override
  String get shoppingFromText => 'Z tekstu';

  @override
  String get shoppingGallery => 'galeria';

  @override
  String get shoppingImportItems => 'Importuj produkty';

  @override
  String get shoppingImportShoppingList => 'Importuj listę zakupów';

  @override
  String get shoppingImportTextHint => '2 szklanki mąki\npierś z kurczaka\n1 funt mielonej wołowiny\nmleko\n...';

  @override
  String get shoppingImportedList => 'Zaimportowana lista';

  @override
  String get shoppingIngredientHint => 'np. pierś z kurczaka, oliwa z oliwek';

  @override
  String get shoppingIngredientName => 'Nazwa składnika';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'składnika dostępnego',
      many: 'składników dostępnych',
      few: 'składniki dostępne',
      one: 'składnik dostępny',
    );
    return '$count $_temp0';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return 'Dodano $count $_temp0';
  }

  @override
  String get shoppingItemsAddedSuccess => 'Produkty dodane!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return 'Skopiowano $count $_temp0 do schowka';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return '$count $_temp0 w koszyku $provider';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'produktu',
      many: 'produktów',
      few: 'produkty',
      one: 'produkt',
    );
    return '$count $_temp0 na liście Instacart';
  }

  @override
  String get shoppingJustAdded => 'Właśnie dodano';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'Lista skopiowana! Otwieranie $name...';
  }

  @override
  String get shoppingListReady => 'Lista zakupów gotowa!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'Nie znaleziono: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'Jeden produkt na linię';

  @override
  String get shoppingPartiallyAdded => 'Częściowo dodano';

  @override
  String get shoppingProviderConnected => 'Połączono';

  @override
  String get shoppingRemoveFromList => 'Usuń z listy';

  @override
  String get shoppingStartTyping => 'Zacznij pisać, aby zobaczyć sugestie';

  @override
  String get shoppingTapToAddToCart => 'Dotknij, aby dodać produkty bezpośrednio do koszyka';

  @override
  String get shoppingTapToCreateShoppableList => 'Dotknij, aby utworzyć listę zakupową';

  @override
  String get swipeToSwitch => 'Przesuń, aby zmienić sekcję';

  @override
  String get syncFailed => 'Synchronizacja nie powiodła się';

  @override
  String get syncPhotosStuck => 'Zdjęcia się nie przesyłają';

  @override
  String get syncPhotosStuckDetail => 'Przepisy są zsynchronizowane, ale niektórych zdjęć nie można teraz przesłać. Aplikacja spróbuje ponownie automatycznie.';

  @override
  String get syncHealthSharedPush => 'Twoje zmiany w udostępnionych książkach nie zostały jeszcze wysłane. Następna synchronizacja je wyśle.';

  @override
  String get syncHealthSharedPull => 'Nie udało się zaktualizować udostępnionych książek i list. Następna synchronizacja spróbuje ponownie.';

  @override
  String get syncHealthPantry => 'Spiżarnia nie została zsynchronizowana. Następna synchronizacja spróbuje ponownie.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Zsynchronizowano: $pushed wysłanych, $pulled pobranych';
  }

  @override
  String get textSizePreview => 'Podgląd';

  @override
  String get transferDeviceDesktop => 'komputer';

  @override
  String get transferDeviceMobileApp => 'aplikacja mobilna';

  @override
  String get transferDeviceThisDevice => 'to urządzenie';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Przenieś wszystkie przepisy, książki kucharskie i plany posiłków z $currentDevice na $targetDevice. To jednorazowe kopiowanie, nie synchronizacja.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count elementu.',
      many: 'Zaimportowano $count elementów.',
      few: 'Zaimportowano $count elementy.',
      one: 'Zaimportowano $count element.',
      zero: 'Nie zaimportowano niczego nowego.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'LUB';

  @override
  String transferReceiveOn(String device) {
    return 'Odbierz na $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Wyślij z $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Wygeneruj kod, aby $device mógł odebrać';
  }

  @override
  String get importGuidesTitle => 'Przewodniki importu';

  @override
  String get importGuidesOpenInBrowser => 'Otwórz przewodniki w przeglądarce';

  @override
  String get importGuideHeroTitle => 'Przenieś swoje przepisy z dowolnego miejsca';

  @override
  String get importGuideHeroSubtitle => 'Dotknij dowolny przewodnik poniżej, aby zobaczyć instrukcje krok po kroku ze zrzutami ekranu.';

  @override
  String get importGuideQuickTipLabel => 'Szybka wskazówka';

  @override
  String get importGuideQuickTipText => 'Najszybszy sposób? Skopiuj dowolny link do przepisu i udostępnij go do Recipe Spellbook. Działa z prawie każdej aplikacji.';

  @override
  String get importGuideWebButton => 'Web';

  @override
  String get importGuideFollowInBrowser => 'Śledź w przeglądarce';

  @override
  String get importGuideTagPopular => 'Popularne';

  @override
  String get importGuideTagEasiest => 'Najłatwiejsze';

  @override
  String get importGuideDifficultyEasy => 'Łatwy';

  @override
  String get importGuideDifficultyMedium => 'Średni';

  @override
  String get importGuideTime15Sec => '15 sek';

  @override
  String get importGuideTime30Sec => '30 sek';

  @override
  String get importGuideTime1Min => '1 min';

  @override
  String get importGuideTime2To5Min => '2-5 min';

  @override
  String importGuideStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kroku',
      many: 'kroków',
      few: 'kroki',
      one: 'krok',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Media społecznościowe';

  @override
  String get importGuideCategoryWebsites => 'Strony internetowe';

  @override
  String get importGuideCategoryPhotos => 'Zdjęcia i pliki';

  @override
  String get importGuideCategoryOtherApps => 'Inne aplikacje z przepisami';

  @override
  String get importGuideCategoryAi => 'Import AI';

  @override
  String get importGuideTagNew => 'Nowość';

  @override
  String get importGuideScreenshotNeeded => 'Potrzebny zrzut ekranu';

  @override
  String get importGuideGifNeeded => 'Potrzebny GIF';

  @override
  String get importGuideVideoNeeded => 'Potrzebne wideo';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Importuj z Reels, postów i stories';

  @override
  String get importGuideInstagramStep1Title => 'Znajdź post lub Reel z przepisem';

  @override
  String get importGuideInstagramStep1Desc => 'Otwórz Instagram i znajdź przepis, który chcesz zapisać. Działa z postami, Reels i karuzelami.';

  @override
  String get importGuideInstagramStep2Title => 'Dotknij przycisku udostępniania';

  @override
  String get importGuideInstagramStep2Desc => 'Dotknij ikony samolotu (udostępnij) pod postem.';

  @override
  String get importGuideInstagramStep3Title => 'Udostępnij do Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Przewiń rząd aplikacji i dotknij Recipe Spellbook. Jeśli jej nie widzisz, dotknij \"Więcej\" i znajdź ją na liście.';

  @override
  String get importGuideInstagramStep3Tip => 'Możesz też skopiować link, dotknąć + w aplikacji i go wkleić.';

  @override
  String get importGuideInstagramStep4Title => 'Przejrzyj wyodrębniony przepis';

  @override
  String get importGuideInstagramStep4Desc => 'Nasze AI czyta opis, hashtagi i tekst na obrazie, aby utworzyć przepis. Sprawdź składniki i kroki, a potem zapisz.';

  @override
  String get importGuideInstagramStep5Title => 'Wybierz książkę kucharską i zapisz';

  @override
  String get importGuideInstagramStep5Desc => 'Wybierz do której książki zapisać, dodaj tagi i dotknij Zapisz. Gotowe!';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Zapisuj przepisy z filmów kulinarnych';

  @override
  String get importGuideTiktokStep1Title => 'Znajdź TikToka z przepisem';

  @override
  String get importGuideTiktokStep1Desc => 'Otwórz TikTok i znajdź film kulinarny, który chcesz zapisać.';

  @override
  String get importGuideTiktokStep2Title => 'Dotknij strzałki udostępniania';

  @override
  String get importGuideTiktokStep2Desc => 'Dotknij ikony strzałki po prawej stronie filmu.';

  @override
  String get importGuideTiktokStep3Title => 'Wybierz \"Kopiuj link\" lub udostępnij bezpośrednio';

  @override
  String get importGuideTiktokStep3Desc => 'Dotknij \"Kopiuj link\" i wklej w Recipe Spellbook lub znajdź Recipe Spellbook w opcjach udostępniania.';

  @override
  String get importGuideTiktokStep3Tip => '\"Kopiuj link\" jest często najskuteczniejszą metodą dla TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Wklej link w Recipe Spellbook';

  @override
  String get importGuideTiktokStep4Desc => 'Otwórz Recipe Spellbook, dotknij +, wybierz \"Ze strony/linku\" i wklej URL TikToka.';

  @override
  String get importGuideTiktokStep5Title => 'Przejrzyj i zapisz';

  @override
  String get importGuideTiktokStep5Desc => 'AI wyodrębnia przepis z opisu filmu i komentarzy. Przejrzyj i zapisz do książki kucharskiej.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Importuj z kanałów kulinarnych i Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Znajdź film z przepisem';

  @override
  String get importGuideYoutubeStep1Desc => 'Otwórz YouTube i znajdź film kulinarny. Działa ze zwykłymi filmami, Shorts i powtórkami transmisji na żywo.';

  @override
  String get importGuideYoutubeStep2Title => 'Dotknij Udostępnij';

  @override
  String get importGuideYoutubeStep2Desc => 'Dotknij przycisku Udostępnij pod tytułem filmu.';

  @override
  String get importGuideYoutubeStep3Title => 'Kopiuj link lub udostępnij do aplikacji';

  @override
  String get importGuideYoutubeStep3Desc => 'Dotknij \"Kopiuj link\" lub znajdź Recipe Spellbook w arkuszu udostępniania.';

  @override
  String get importGuideYoutubeStep3Tip => 'Wielu twórców na YouTube umieszcza pełny przepis w opisie filmu, dzięki czemu wyodrębnianie jest dokładniejsze.';

  @override
  String get importGuideYoutubeStep4Title => 'Wklej i importuj';

  @override
  String get importGuideYoutubeStep4Desc => 'W Recipe Spellbook dotknij + > \"Ze strony/linku\" i wklej. AI czyta opis filmu w poszukiwaniu składników i kroków.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Zapisz przypięte przepisy do książki kucharskiej';

  @override
  String get importGuidePinterestStep1Title => 'Otwórz pin z przepisem';

  @override
  String get importGuidePinterestStep1Desc => 'Dotknij pin z przepisem, aby go otworzyć. Większość pinów prowadzi do oryginalnej strony z przepisem.';

  @override
  String get importGuidePinterestStep2Title => 'Dotknij linku źródłowego';

  @override
  String get importGuidePinterestStep2Desc => 'Dotknij linku u góry lub na dole pina, aby odwiedzić oryginalną stronę z przepisem.';

  @override
  String get importGuidePinterestStep2Tip => 'Jeśli pin nie ma linku źródłowego, spróbuj poniższej metody udostępniania.';

  @override
  String get importGuidePinterestStep3Title => 'Skopiuj URL strony';

  @override
  String get importGuidePinterestStep3Desc => 'Gdy strona z przepisem otworzy się w przeglądarce, skopiuj URL z paska adresu.';

  @override
  String get importGuidePinterestStep4Title => 'Importuj w Recipe Spellbook';

  @override
  String get importGuidePinterestStep4Desc => 'Dotknij + > \"Ze strony/linku\", wklej URL, a przepis zostanie automatycznie wyodrębniony.';

  @override
  String get importGuideWebsiteTitle => 'Dowolna strona z przepisami';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, blogi i więcej';

  @override
  String get importGuideWebsiteStep1Title => 'Otwórz stronę z przepisem';

  @override
  String get importGuideWebsiteStep1Desc => 'Przejdź do dowolnego przepisu na stronach takich jak AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking lub dowolny blog kulinarny.';

  @override
  String get importGuideWebsiteStep2Title => 'Skopiuj URL';

  @override
  String get importGuideWebsiteStep2Desc => 'Dotknij paska adresu i skopiuj pełny URL do przepisu.';

  @override
  String get importGuideWebsiteStep3Title => 'Dotknij + w Recipe Spellbook';

  @override
  String get importGuideWebsiteStep3Desc => 'Otwórz aplikację i dotknij przycisku +, aby rozpocząć dodawanie nowego przepisu.';

  @override
  String get importGuideWebsiteStep4Title => 'Wybierz \"Ze strony/linku\"';

  @override
  String get importGuideWebsiteStep4Desc => 'Wybierz opcję importu ze strony i wklej skopiowany URL.';

  @override
  String get importGuideWebsiteStep5Title => 'Przejrzyj i zapisz';

  @override
  String get importGuideWebsiteStep5Desc => 'Przejrzyj wyodrębniony przepis i dotknij Importuj, aby zapisać go w swojej książce kucharskiej.';

  @override
  String get importGuideWebsiteStep5Tip => 'Działa z ponad 10 000 stron z przepisami. Jeśli wyodrębnianie się nie uda, spróbuj metody \"Z tekstu\".';

  @override
  String get importGuidePhotoTitle => 'Zdjęcie / Aparat';

  @override
  String get importGuidePhotoSubtitle => 'Skanuj przepisy z książek, czasopism lub ręcznie pisanych kart';

  @override
  String get importGuidePhotoStep1Title => 'Sfotografuj przepis';

  @override
  String get importGuidePhotoStep1Desc => 'Zrób wyraźne, dobrze oświetlone zdjęcie przepisu z książki kucharskiej, strony czasopisma lub ręcznie napisanej kartki. Upewnij się, że cały tekst jest czytelny.';

  @override
  String get importGuidePhotoStep1Tip => 'Dla najlepszych wyników: dobre oświetlenie, stabilna ręka i cały przepis w kadrze. Unikaj cieni.';

  @override
  String get importGuidePhotoStep2Title => 'Dotknij +, potem „Zeskanuj stronę lub zdjęcie”';

  @override
  String get importGuidePhotoStep2Desc => 'Otwórz Recipe Spellbook, dotknij + i wybierz „Zeskanuj stronę lub zdjęcie”.';

  @override
  String get importGuidePhotoStep3Title => 'AI skanuje tekst';

  @override
  String get importGuidePhotoStep3Desc => 'Technologia OCR odczytuje tekst ze zdjęcia, a AI inteligentnie oddziela tytuł, składniki i instrukcje.';

  @override
  String get importGuidePhotoStep4Title => 'Przejrzyj i popraw błędy';

  @override
  String get importGuidePhotoStep4Desc => 'Sprawdź wyodrębniony przepis. OCR czasami błędnie odczytuje znaki: \"1/2\" może stać się \"1l2\". Popraw błędy i zapisz.';

  @override
  String get importGuidePhotoStep4Tip => 'Ręcznie pisane przepisy też działają, ale drukowany tekst daje najlepsze wyniki.';

  @override
  String get importGuidePdfTitle => 'Dokument PDF';

  @override
  String get importGuidePdfSubtitle => 'Importuj z książek kucharskich PDF lub pobranych plików';

  @override
  String get importGuidePdfStep1Title => 'Przygotuj plik PDF z przepisem';

  @override
  String get importGuidePdfStep1Desc => 'Działa z pobranymi PDF-ami z przepisami, e-bookami kucharskimi, skanowanymi dokumentami lub PDF-ami udostępnionymi e-mailem.';

  @override
  String get importGuidePdfStep2Title => 'Dotknij +, potem „Importuj plik”';

  @override
  String get importGuidePdfStep2Desc => 'Otwórz Recipe Spellbook, dotknij + i wybierz „Importuj plik”.';

  @override
  String get importGuidePdfStep3Title => 'Wybierz przepisy';

  @override
  String get importGuidePdfStep3Desc => 'Na liście są wszystkie przepisy znalezione w pliku PDF. Odznacz te, których nie chcesz.';

  @override
  String get importGuidePdfStep4Title => 'Przejrzyj i zapisz';

  @override
  String get importGuidePdfStep4Desc => 'Przepis jest wyodrębniany z PDF. Przejrzyj składniki i kroki, a następnie zapisz do książki kucharskiej.';

  @override
  String get importGuideTextTitle => 'Tekst / Wklej';

  @override
  String get importGuideTextSubtitle => 'Wklej przepis z wiadomości, e-maila lub notatek';

  @override
  String get importGuideTextStep1Title => 'Skopiuj tekst przepisu';

  @override
  String get importGuideTextStep1Desc => 'Skopiuj tekst przepisu z wiadomości tekstowej, e-maila, aplikacji notatek, WhatsApp lub dowolnego innego miejsca.';

  @override
  String get importGuideTextStep2Title => 'Dotknij +, potem „Wklej tekst przepisu”';

  @override
  String get importGuideTextStep2Desc => 'Otwórz Recipe Spellbook, dotknij + i wybierz „Wklej tekst przepisu”.';

  @override
  String get importGuideTextStep3Title => 'Wklej swój przepis';

  @override
  String get importGuideTextStep3Desc => 'Wklej skopiowany tekst w pole tekstowe. Aplikacja podzieli go na tytuł, składniki i kroki.';

  @override
  String get importGuideTextStep3Tip => 'Działa też bez formatowania. Nagłówki takie jak Składniki i Przygotowanie zwiększają dokładność.';

  @override
  String get importGuideTextStep4Title => 'Przejrzyj i zapisz';

  @override
  String get importGuideTextStep4Desc => 'Sprawdź przetworzony przepis, wprowadź poprawki i zapisz.';

  @override
  String get importGuideAiTitle => 'AI (ChatGPT, Claude itp.)';

  @override
  String get importGuideAiSubtitle => 'Generuj przepisy za pomocą AI i importuj je natychmiast';

  @override
  String get importGuideAiStep1Title => 'Otwórz import AI';

  @override
  String get importGuideAiStep1Desc => 'Dotknij +, aby dodać przepis, a potem wybierz „AI (ChatGPT, Claude itp.)”.';

  @override
  String get importGuideAiStep2Title => 'Skopiuj prompt';

  @override
  String get importGuideAiStep2Desc => 'Naciśnij przycisk kopiowania promptu. Następnie otwórz ulubione AI, ChatGPT, Claude, Gemini lub inne, i wklej prompt.';

  @override
  String get importGuideAiStep3Title => 'Skopiuj odpowiedź AI';

  @override
  String get importGuideAiStep3Desc => 'AI wygeneruje przepis w formacie JSON. Skopiuj całą odpowiedź.';

  @override
  String get importGuideAiStep4Title => 'Wklej do Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Wróć do Recipe Spellbook, naciśnij przycisk wklejania, a następnie Podgląd, aby zobaczyć przetworzony przepis.';

  @override
  String get importGuideAiStep5Title => 'Podgląd i import';

  @override
  String get importGuideAiStep5Desc => 'Sprawdź, czy wszystko wygląda poprawnie, a następnie naciśnij Importuj, aby zapisać przepis.';

  @override
  String get importGuideOtherAppsTitle => 'Inne aplikacje z przepisami';

  @override
  String get importGuideOtherAppsSubtitle => 'Każda aplikacja, która potrafi eksportować przepisy';

  @override
  String get importGuideOtherAppsStep1Title => 'Eksportuj z obecnej aplikacji';

  @override
  String get importGuideOtherAppsStep1Desc => 'Większość aplikacji z przepisami obsługuje eksport do JSON, HTML lub tekstu. Sprawdź sekcję Ustawienia > Eksport lub Kopia zapasowa.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON zachowuje najwięcej. HTML, PDF, Word i zwykły tekst też działają. Jeśli aplikacja nie ma eksportu, skopiuj tekst przepisu i użyj „Wklej tekst przepisu”.';

  @override
  String get importGuideOtherAppsStep2Title => 'Prześlij plik na urządzenie';

  @override
  String get importGuideOtherAppsStep2Desc => 'Zapisz lub prześlij wyeksportowany plik na telefon przez e-mail, chmurę lub inną metodę przesyłania.';

  @override
  String get importGuideOtherAppsStep3Title => 'Importuj przez Ustawienia';

  @override
  String get importGuideOtherAppsStep3Desc => 'W Recipe Spellbook dotknij +, wybierz „Importuj plik” i wskaż wyeksportowany plik.';

  @override
  String get importGuideOtherAppsStep4Title => 'Sprawdź swoje przepisy';

  @override
  String get importGuideOtherAppsStep4Desc => 'Przepisy trafią do otwartej książki kucharskiej. Później możesz je przenieść do innych.';

  @override
  String get importGuideDeviceTransferTitle => 'Transfer między urządzeniami';

  @override
  String get importGuideDeviceTransferSubtitle => 'Skopiuj przepisy na nowe urządzenie za pomocą kodu';

  @override
  String get importGuideDeviceTransferStep1Title => 'Otwórz Transfer na STARYM urządzeniu';

  @override
  String get importGuideDeviceTransferStep1Desc => 'Na starym urządzeniu zaloguj się, otwórz Ustawienia, Transfer danych, i wybierz „Moje przepisy są na tym urządzeniu”.';

  @override
  String get importGuideDeviceTransferStep2Title => 'Pobierz kod transferu';

  @override
  String get importGuideDeviceTransferStep2Desc => 'Pojawi się 6-znakowy kod. Działa przez 15 minut.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Wprowadź kod na NOWYM urządzeniu';

  @override
  String get importGuideDeviceTransferStep3Desc => 'Na nowym urządzeniu otwórz Ustawienia, Transfer danych, wybierz „To jest nowe urządzenie” i wpisz kod. Konto nie jest tam potrzebne.';

  @override
  String get importGuideDeviceTransferStep4Title => 'Przepisy przeniesione!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'Wszystkie przepisy, książki kucharskie, listy zakupów i plany posiłków zostają przeniesione na nowe urządzenie.';

  @override
  String get importGuideDeviceTransferStep4Tip => 'Masz płatne konto? Po prostu zaloguj się na nowym urządzeniu, a wszystko zsynchronizuje się automatycznie.';

  @override
  String get faqTitle => 'FAQ';

  @override
  String get faqHeroTitle => 'Najczęściej zadawane pytania';

  @override
  String get faqHeroSubtitle => 'Znajdź odpowiedzi i przewodniki krok po kroku dla popularnych funkcji.';

  @override
  String get faqHowToGuides => 'Przewodniki';

  @override
  String get faqCommonQuestions => 'Najczęstsze pytania';

  @override
  String get faqSeeHowTo => 'Zobacz przewodnik';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kroku',
      many: 'kroków',
      few: 'kroki',
      one: 'krok',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'Jak dodać nagłówki';

  @override
  String get faqAddHeadersSubtitle => 'Uporządkuj składniki i kroki przepisu w sekcje';

  @override
  String get faqAddHeadersStep1Title => 'Otwórz edytor przepisu';

  @override
  String get faqAddHeadersStep1Desc => 'Otwórz przepis i naciśnij ikonę edycji.';

  @override
  String get faqAddHeadersStep2Title => 'Dodaj nagłówek';

  @override
  String get faqAddHeadersStep2Desc => 'Naciśnij przycisk „Dodaj nagłówek”, aby wstawić nagłówek sekcji.';

  @override
  String get faqAddHeadersStep3Title => 'Otwórz menu nagłówka';

  @override
  String get faqAddHeadersStep3Desc => 'Naciśnij trzy kropki (⋮) obok nagłówka, aby zobaczyć więcej opcji.';

  @override
  String get faqAddHeadersStep4Title => 'Zmień kolejność nagłówków';

  @override
  String get faqAddHeadersStep4Desc => 'Naciśnij Kolejność, aby zmienić układ. Przeciągnij uchwyt ≡, aby przesunąć nagłówki.';

  @override
  String get faqAddHeadersStep4Tip => 'Możesz przeciągać nagłówki, trzymając uchwyt ≡ (dwie linie) po lewej stronie.';

  @override
  String get faqAddHeadersStep5Title => 'Zapisz zmiany';

  @override
  String get faqAddHeadersStep5Desc => 'Naciśnij przycisk zapisu, aby zachować nowe nagłówki.';

  @override
  String get faqAddHeadersStep6Title => 'Gotowe!';

  @override
  String get faqAddHeadersStep6Desc => 'Twój przepis ma teraz uporządkowane sekcje z nagłówkami.';

  @override
  String get faqAddSublinkedTitle => 'Jak dodać połączone przepisy';

  @override
  String get faqAddSublinkedSubtitle => 'Połącz powiązane przepisy dla szybkiego dostępu';

  @override
  String get faqAddSublinkedStep1Title => 'Otwórz edytor przepisu';

  @override
  String get faqAddSublinkedStep1Desc => 'Otwórz przepis i naciśnij ikonę edycji.';

  @override
  String get faqAddSublinkedStep2Title => 'Otwórz menu';

  @override
  String get faqAddSublinkedStep2Desc => 'Naciśnij trzy kropki (⋮) na ekranie edycji.';

  @override
  String get faqAddSublinkedStep3Title => 'Naciśnij Połącz przepis';

  @override
  String get faqAddSublinkedStep3Desc => 'Wybierz „Połącz przepis” z menu.';

  @override
  String get faqAddSublinkedStep4Title => 'Wybierz przepis do połączenia';

  @override
  String get faqAddSublinkedStep4Desc => 'Naciśnij ikonę łącza obok przepisu, który chcesz połączyć (np. Ciasto na pizzę).';

  @override
  String get faqAddSublinkedStep5Title => 'Zapisz zmiany';

  @override
  String get faqAddSublinkedStep5Desc => 'Naciśnij ikonę zapisu, aby zachować połączony przepis.';

  @override
  String get faqAddSublinkedStep6Title => 'Gotowe!';

  @override
  String get faqAddSublinkedStep6Desc => 'Połączony przepis pojawia się teraz w twoim przepisie, gotowy do wyświetlenia.';

  @override
  String get faqWhatAreHeadersTitle => 'Czym są nagłówki?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Uporządkuj przepisy w sekcje';

  @override
  String get faqWhatAreHeadersAnswer => 'Nagłówki pozwalają podzielić składniki i kroki przepisu na sekcje. Na przykład możesz mieć osobne sekcje „Sos”, „Ciasto” i „Dodatki” w przepisie na pizzę. Ułatwiają korzystanie z długich przepisów.';

  @override
  String get faqWhatAreSublinkedTitle => 'Czym są połączone przepisy?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Połącz powiązane przepisy razem';

  @override
  String get faqWhatAreSublinkedAnswer => 'Połączone przepisy pozwalają łączyć powiązane przepisy razem. Na przykład przepis na Margheritę może linkować do przepisu na Ciasto na pizzę. Podczas przeglądania głównego przepisu możesz nacisnąć połączony przepis, aby od razu do niego przejść.';

  @override
  String get faqMacroCalcTitle => 'Jak korzystać z Kalkulatora Makro';

  @override
  String get faqMacroCalcSubtitle => 'Automatycznie oblicz kalorie i makro dla każdego przepisu';

  @override
  String get faqMacroCalcStep1Title => 'Otwórz przepis';

  @override
  String get faqMacroCalcStep1Desc => 'Otwórz dowolny przepis i przewiń do sekcji Wartości odżywcze.';

  @override
  String get faqMacroCalcStep2Title => 'Dotknij, aby obliczyć';

  @override
  String get faqMacroCalcStep2Desc => 'Dotknij pustej sekcji wartości odżywczych, aby otworzyć kalkulator. Wyświetla się „Dotknij, aby obliczyć”.';

  @override
  String get faqMacroCalcStep3Title => 'Automatyczna analiza';

  @override
  String get faqMacroCalcStep3Desc => 'Kalkulator automatycznie dopasowuje składniki do bazy danych żywności USDA i oblicza kalorie, białko, węglowodany, tłuszcz i więcej.';

  @override
  String get faqMacroCalcStep4Title => 'Wprowadź ręcznie';

  @override
  String get faqMacroCalcStep4Desc => 'Dotknij \'Wprowadź ręcznie\', aby samodzielnie edytować wartości odżywcze.';

  @override
  String get faqMacroCalcStep5Title => 'Sprawdź dopasowania składników';

  @override
  String get faqMacroCalcStep5Desc => 'Przewiń w dół, aby zobaczyć, jak każdy składnik został dopasowany do produktu USDA. Połączone przepisy używają własnych danych odżywczych.';

  @override
  String get faqMacroCalcStep5Tip => 'Nie wiesz, czym są połączone przepisy? Sprawdź sekcję \'Czym są połączone przepisy?\' w FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'Przeszukaj bazę USDA';

  @override
  String get faqMacroCalcStep6Desc => 'Dotknij składnika, aby wyszukać lepsze dopasowanie w bazie danych USDA.';

  @override
  String get faqMacroCalcStep7Title => 'Odżywczość powiązanych przepisów';

  @override
  String get faqMacroCalcStep7Desc => 'Składniki połączone z innym przepisem wyświetlają dane odżywcze tego przepisu. Możesz dostosować proporcje.';

  @override
  String get faqMacroCalcStep8Title => 'Zapisz wyniki';

  @override
  String get faqMacroCalcStep8Desc => 'Dotknij Zapisz, aby zachować dane odżywcze. Makro pojawią się w przepisie z wykresami i szczegółami na porcję.';

  @override
  String get faqMacroCalcStep9Title => 'Dostosuj wyświetlanie';

  @override
  String get faqMacroCalcStep9Desc => 'W Ustawienia > Wyświetlanie odżywcze możesz wybrać, które składniki odżywcze wyświetlać i jak mają wyglądać wykresy.';

  @override
  String get faqWhatIsMacroCalcTitle => 'Czym jest Kalkulator Makro?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Automatyczne szacowanie wartości odżywczych przepisów';

  @override
  String get faqWhatIsMacroCalcAnswer => 'Kalkulator Makro automatycznie szacuje wartość odżywczą Twoich przepisów, dopasowując każdy składnik do bazy danych żywności USDA. Oblicza kalorie, białko, węglowodany, tłuszcz, błonnik, cukier, sód i więcej, wszystko na porcję. Znajdziesz go w sekcji Wartości odżywcze każdego przepisu.';

  @override
  String get faqImportFailedTitle => 'Dlaczego import się nie powiódł?';

  @override
  String get faqImportFailedSubtitle => 'Najczęstsze przyczyny i rozwiązania';

  @override
  String get faqImportFailedAnswer => 'Import może się nie udać z kilku powodów:\n\n• Strona może blokować automatyczny dostęp. Spróbuj skopiować tekst przepisu i użyć importu tekstowego.\n• Link mógł wygasnąć lub być prywatny. Upewnij się, że jest publiczny.\n• Niektóre strony używają formatów trudniejszych do odczytania. Spróbuj importu AI.\n• Sprawdź połączenie internetowe i spróbuj ponownie.';

  @override
  String get faqDeviceTransferTitle => 'Czy mogę importować z innych urządzeń?';

  @override
  String get faqDeviceTransferSubtitle => 'Przenieś przepisy między telefonami i tabletami';

  @override
  String get faqDeviceTransferAnswer => 'Tak! Użyj funkcji Transfer między urządzeniami w Ustawienia > Dane > Transfer. Wygeneruj kod na starym urządzeniu i wprowadź go na nowym. Wszystkie przepisy, książki kucharskie i zdjęcia zostaną przeniesione.';

  @override
  String get themeFrost => 'Mróz';

  @override
  String get themeEmber => 'Żar';

  @override
  String get themeSpring => 'Wiosna';

  @override
  String get themeAlchemist => 'Alchemik';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeCustom => 'Niestandardowy';

  @override
  String get communitySortTopRated => 'Najwyżej oceniane';

  @override
  String get communityHasImages => 'Ze zdjęciami';

  @override
  String get communityListView => 'Widok listy';

  @override
  String get communityGridView => 'Widok siatki';

  @override
  String get communityDownloadOptions => 'Opcje pobierania';

  @override
  String communityDownloadWithImages(String size) {
    return 'Ze zdjęciami ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zdjęcia',
      many: 'zdjęć',
      few: 'zdjęcia',
      one: 'zdjęcie',
    );
    return 'Dołączono $count $_temp0';
  }

  @override
  String get communityDownloadTextOnly => 'Tylko tekst';

  @override
  String get communityDownloadTextOnlySubtitle => 'Szybsze pobieranie, bez zdjęć';

  @override
  String get communityTapToPreview => 'Stuknij przepis, aby zobaczyć podgląd';

  @override
  String communityImageCountLabel(int count) {
    return '$count zdjęć';
  }

  @override
  String get communityYourRating => 'Twoja ocena:';

  @override
  String get communityRateThis => 'Oceń tę książkę kucharską:';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Pobieranie zdjęć... $current/$total';
  }

  @override
  String get communityViewFullRecipe => 'Zobacz pełny przepis';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count więcej';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'kroku',
      many: 'kroków',
      few: 'kroki',
      one: 'krok',
    );
    return '$count $_temp0';
  }

  @override
  String get communityNotes => 'Notatki';

  @override
  String get communityStatPrep => 'Przygotowanie';

  @override
  String get communityStatCook => 'Gotowanie';

  @override
  String get communityStatTotal => 'Łącznie';

  @override
  String get communityStatServings => 'Porcje';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get communityEditPublication => 'Edytuj publikację';

  @override
  String get communityEditDescription => 'Opis';

  @override
  String get communityEditDescriptionHint => 'Opowiedz o tej książce kucharskiej...';

  @override
  String get communityEditTags => 'Tagi';

  @override
  String get communityEditSuccess => 'Publikacja zaktualizowana!';

  @override
  String get communityEditFailed => 'Nie udało się zaktualizować publikacji';

  @override
  String get communityNoRatingsYet => 'Brak ocen';

  @override
  String get communityStatusPublished => 'Opublikowane';

  @override
  String get communityStatusUnderReview => 'W trakcie przeglądu';

  @override
  String get communityStatusRemoved => 'Usunięte';

  @override
  String get communityUnderReview => 'Ta książka kucharska jest sprawdzana przez nasz zespół moderacji.';

  @override
  String get communityPublishPreparing => 'Przygotowywanie książki kucharskiej...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Przesyłanie zdjęć ($current/$total)';
  }

  @override
  String get communityPublishPublishing => 'Publikowanie w społeczności...';

  @override
  String get communityPublishBackground => 'Możesz przeglądać aplikację, gdy trwa publikowanie.\nNie zamykaj aplikacji, bo przełączenie na inną może przerwać przesyłanie.';

  @override
  String get communityPublishDone => 'Opublikowano!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count zdjęć zostało pominiętych (odrzucone przez moderację)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'zdjęcia',
      many: 'zdjęć',
      few: 'zdjęć',
      one: 'zdjęcia',
    );
    return 'Nie udało się przesłać $count $_temp0';
  }

  @override
  String get communityConfigurePublication => 'Skonfiguruj publikację';

  @override
  String get communityPublishTitle => 'Tytuł';

  @override
  String get communityPublishTitleHint => 'Tytuł książki kucharskiej';

  @override
  String get communityPublishDescription => 'Opis';

  @override
  String get communityPublishDescriptionHint => 'Opowiedz o tej książce kucharskiej...';

  @override
  String get communityPublishTags => 'Tagi';

  @override
  String get communityPublishIncludeImages => 'Dołącz zdjęcia';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Prześlij zdjęcia przepisów z tą książką. Zdjęcia są sprawdzane pod kątem bezpieczeństwa.';

  @override
  String get communityPublishSummary => 'Podsumowanie';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count przepisów';
  }

  @override
  String get communityPublishImagesWillUpload => 'Zdjęcia zostaną przesłane';

  @override
  String get communityPublishTextOnlyNoImages => 'Tylko tekst (bez zdjęć)';

  @override
  String get communityPublishTryAgain => 'Spróbuj ponownie';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Publikowanie w toku... ($current/$total zdjęć)';
  }

  @override
  String get surpriseMeTitle => 'Zaskocz mnie!';

  @override
  String get surpriseMeSubtitle => 'Co dziś ugotować?';

  @override
  String get hintNutritionCalculator => 'Czy wiesz? Dotknij ikony odżywiania, aby automatycznie obliczyć wartości odżywcze dowolnego przepisu.';

  @override
  String get hintCookingScreen => 'Wypróbuj tryb gotowania! Dotknij \'Gotuj\' przy dowolnym przepisie, aby otrzymać instrukcje krok po kroku bez użycia rąk.';

  @override
  String get hintIngredientHeaders => 'Wskazówka: Wpisz linię kończącą się \':\' w składnikach, aby utworzyć nagłówek sekcji.';

  @override
  String get hintImportMethods => 'Importuj przepisy z adresów URL, zdjęć, plików PDF, a nawet z Instagrama i TikToka!';

  @override
  String get hintMealPlanAutoFill => 'Przeciągnij przepisy do planera posiłków lub dotknij dnia, aby wybrać z kolekcji.';

  @override
  String get hintRecipeScaling => 'Dotknij liczby porcji przy dowolnym przepisie, aby dostosować składniki.';

  @override
  String get hintShoppingListGen => 'Dodaj składniki przepisu do listy zakupów jednym dotknięciem.';

  @override
  String get hintRecipeNotes => 'Dodawaj osobiste notatki do przepisów: wskazówki, modyfikacje lub wspomnienia.';

  @override
  String get hintCookbookOrganization => 'Twórz wiele książek kucharskich, aby organizować przepisy według tematu lub okazji.';

  @override
  String get hintTagSystem => 'Taguj przepisy dla łatwego filtrowania: twórz własne tagi jak \'Szybki\', \'Ulubiony\' itp.';

  @override
  String get allergyMyAllergies => 'Moje Alergie';

  @override
  String get allergyDisabledTab => 'Wyłączone';

  @override
  String get allergyNoDisabledTitle => 'Brak wyłączonych ostrzeżeń';

  @override
  String get allergyNoDisabledSubtitle => 'Gdy wyłączysz ostrzeżenia o alergiach w przepisach, pojawią się tutaj, abyś mógł je przywrócić.';

  @override
  String get allergyDisabledInfo => 'Te przepisy mają wyłączone ostrzeżenia o alergiach. Dotknij, aby przywrócić.';

  @override
  String trashRestoredMessage(String title) {
    return 'Przywrócono \"$title\"';
  }

  @override
  String get nutrientCalories => 'Kalorie';

  @override
  String get nutrientTotalFat => 'Tłuszcz całkowity';

  @override
  String get nutrientSaturatedFat => 'Tłuszcz nasycony';

  @override
  String get nutrientTransFat => 'Tłuszcze trans';

  @override
  String get nutrientMonounsaturatedFat => 'Tłuszcz jednonienasycony';

  @override
  String get nutrientPolyunsaturatedFat => 'Tłuszcz wielonienasycony';

  @override
  String get nutrientCarbohydrates => 'Węglowodany';

  @override
  String get nutrientFiber => 'Błonnik';

  @override
  String get nutrientSugars => 'Cukry';

  @override
  String get nutrientProtein => 'Białko';

  @override
  String get nutrientCholesterol => 'Cholesterol';

  @override
  String get nutrientSodium => 'Sód';

  @override
  String get nutrientPotassium => 'Potas';

  @override
  String get nutrientCalcium => 'Wapń';

  @override
  String get nutrientIron => 'Żelazo';

  @override
  String get nutrientMagnesium => 'Magnez';

  @override
  String get nutrientPhosphorus => 'Fosfor';

  @override
  String get nutrientZinc => 'Cynk';

  @override
  String get nutrientCopper => 'Miedź';

  @override
  String get nutrientManganese => 'Mangan';

  @override
  String get nutrientSelenium => 'Selen';

  @override
  String get nutrientVitaminA => 'Witamina A';

  @override
  String get nutrientVitaminC => 'Witamina C';

  @override
  String get nutrientVitaminD => 'Witamina D';

  @override
  String get nutrientVitaminE => 'Witamina E';

  @override
  String get nutrientVitaminK => 'Witamina K';

  @override
  String get nutrientThiaminB1 => 'Tiamina (B1)';

  @override
  String get nutrientRiboflavinB2 => 'Ryboflawina (B2)';

  @override
  String get nutrientNiacinB3 => 'Niacyna (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'Kwas pantotenowy (B5)';

  @override
  String get nutrientVitaminB6 => 'Witamina B6';

  @override
  String get nutrientVitaminB12 => 'Witamina B12';

  @override
  String get nutrientFolate => 'Kwas foliowy';

  @override
  String get nutrientCholine => 'Cholina';

  @override
  String get nutrientCategoryMacronutrients => 'Makroskładniki';

  @override
  String get nutrientCategoryMinerals => 'Minerały';

  @override
  String get nutrientCategoryVitamins => 'Witaminy';

  @override
  String get nutrientCarbs => 'Węglowodany';

  @override
  String get nutrientFat => 'Tłuszcz';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal/porcję';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal łącznie';
  }

  @override
  String get shareShoppingList => 'Udostępnij listę zakupów';

  @override
  String get shareOneTimeLink => 'Jednorazowy link';

  @override
  String get shareOneTimeLinkSubtitle => 'Bezpłatnie • Ważny 24 godz. • Tylko podgląd/pobieranie';

  @override
  String get shareGenerateLink => 'Wygeneruj link';

  @override
  String get shareFamilyShare => 'Udostępnianie rodzinne';

  @override
  String get shareFamilySyncSubtitle => 'Synchronizacja w czasie rzeczywistym, Uprawnienia na członka';

  @override
  String get shareFamilyCreateJoin => 'Utwórz lub dołącz do rodziny, aby udostępniać';

  @override
  String get shareFamilyUpgradeMessage => 'Przejdź na Cloud Sync, aby udostępniać książki kucharskie i listy rodzinie w czasie rzeczywistym.';

  @override
  String get shareFamilySignIn => 'Zaloguj się, aby korzystać z udostępniania rodzinnego';

  @override
  String get shareFamilySetupInSettings => 'Utwórz lub dołącz do rodziny w Ustawienia → Udostępnianie rodzinne';

  @override
  String get shareSharedWith => 'Udostępniono';

  @override
  String get shareRevoked => 'Udostępnianie cofnięte';

  @override
  String get shareSignInRequired => 'Zaloguj się, aby tworzyć linki udostępniania';

  @override
  String get shareCreateFailed => 'Nie udało się utworzyć linku';

  @override
  String get shareNoFamilyMembers => 'Brak innych członków rodziny do udostępniania';

  @override
  String get shareAddFamilyMembers => 'Dodaj członków rodziny';

  @override
  String get shareWith => 'Udostępnij';

  @override
  String shareSharedWithMember(String name) {
    return 'Udostępniono $name';
  }

  @override
  String get shareShareFailed => 'Udostępnianie nie powiodło się';

  @override
  String get shareLinkCopied => 'Link skopiowany!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Wygasa za $hours godz.';
  }

  @override
  String get shareRevoke => 'Cofnij';

  @override
  String get shareUpgrade => 'Uaktualnij';

  @override
  String get sharePermReadOnly => 'Tylko odczyt';

  @override
  String get sharePermAddOnly => 'Tylko dodawanie';

  @override
  String get sharePermFullEdit => 'Pełna edycja';

  @override
  String get sharePermFullAccess => 'Pełny dostęp';

  @override
  String get sharePermViewRecipes => 'Może przeglądać przepisy';

  @override
  String get sharePermAddRecipes => 'Może dodawać nowe przepisy';

  @override
  String get sharePermEditRecipes => 'Może edytować dowolny przepis';

  @override
  String get sharePermViewItems => 'Może przeglądać elementy';

  @override
  String get sharePermAddItems => 'Może dodawać elementy, edytować własne';

  @override
  String get sharePermEditItems => 'Może edytować i usuwać elementy';

  @override
  String get shareUnknownMember => 'Nieznany';

  @override
  String get subscriptionTitle => 'Subskrypcja';

  @override
  String get subscriptionUpgradeToPro => 'Przejdź na Pro';

  @override
  String get subscriptionUnlockFeatures => 'Odblokuj synchronizację w chmurze, inteligentny import i więcej.';

  @override
  String get subscriptionViewPlans => 'Zobacz plany';

  @override
  String get subscriptionRestored => 'Zakupy przywrócone pomyślnie!';

  @override
  String get subscriptionNoPurchases => 'Nie znaleziono wcześniejszych zakupów.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Przywracanie nie powiodło się: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Przywróć zakupy';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Anulowano: dostęp do $date';
  }

  @override
  String get subscriptionRenews => 'Odnawia się';

  @override
  String get subscriptionPlan => 'Plan';

  @override
  String get subscriptionLifetime => 'Dożywotnio: nigdy nie wygasa';

  @override
  String get subscriptionManage => 'Zarządzaj subskrypcją';

  @override
  String get subscriptionUnknownDate => 'Nieznana';

  @override
  String get subscriptionUpgradeToUnlock => 'Przejdź na Pro, aby odblokować';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Niestandardowy motyw';

  @override
  String get customThemeColors => 'Kolory';

  @override
  String get customThemeBackground => 'Tło';

  @override
  String get customThemeBackgroundDesc => 'Tło aplikacji, scaffold';

  @override
  String get customThemePrimary => 'Główny';

  @override
  String get customThemePrimaryDesc => 'Przyciski, wyróżnienia, pasek aplikacji';

  @override
  String get customThemeAccent => 'Akcent';

  @override
  String get customThemeAccentDesc => 'FAB, przełączniki, drugorzędne wyróżnienia';

  @override
  String get customThemeStartFromPreset => 'Zacznij od presetu';

  @override
  String get customThemeLightMode => 'Jasny';

  @override
  String get customThemeDarkMode => 'Ciemny';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'Kolory są automatycznie generowane z motywu $mode';
  }

  @override
  String get customThemeUnlockButton => 'Dostosuj kolory';

  @override
  String customThemeLinkButton(String mode) {
    return 'Połącz z $mode';
  }

  @override
  String get customThemeLivePreview => 'Podgląd na żywo';

  @override
  String get settingsUserFallback => 'Użytkownik';

  @override
  String get settingsManageSection => 'Zarządzaj';

  @override
  String get settingsExportNone => 'Nic nie wybrano';

  @override
  String get settingsExportPartial => 'Częściowa kopia';

  @override
  String get settingsSystemLanguage => 'Systemowy';

  @override
  String get tierFamily => 'RODZINA';

  @override
  String get tierCreator => 'CREATOR';

  @override
  String get tierFreeName => 'Bezpłatny';

  @override
  String get tierPremiumName => 'Premium';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Rodzina';

  @override
  String get tierCreatorName => 'Creator';

  @override
  String get nutritionEstimated => 'Wartości szacunkowe';

  @override
  String get nutritionTipMatch => 'Dotknij składnika, aby zmienić dopasowanie USDA';

  @override
  String get nutritionTipManual => 'Wprowadź dokładne wartości odżywcze, jeśli je znasz';

  @override
  String get nutritionTipSpecific => 'Wybierz konkretne rodzaje (np. „mąka pszenna” zamiast samego „mąka”)';

  @override
  String get nutritionTipSaved => 'Twoje poprawki są zapisywane dla przyszłych przepisów';

  @override
  String get nutritionGotIt => 'Rozumiem';

  @override
  String get nutritionScaleMultiplier => 'Mnożnik skali';

  @override
  String get nutritionScaleHelper => '1,0 = cały przepis';

  @override
  String nutritionOpenRecipe(String title) {
    return 'Otwórz $title';
  }

  @override
  String get nutrientCal => 'kcal';

  @override
  String get nutrientSugar => 'Cukier';

  @override
  String get appearanceCustomThemeRequiresPremium => 'Niestandardowy motyw wymaga Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'Wszystkie';

  @override
  String substitutionsCount(int count, String category) {
    return '$count zamienników • $category';
  }

  @override
  String get colorPickerTitle => 'Wybierz kolor';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Wybierz';

  @override
  String get scanSelectPages => 'Wybierz wiele stron';

  @override
  String get scanNoTextPdf => 'Nie znaleziono tekstu w PDF. Spróbuj wyraźniejszego skanu lub opcji wklejania tekstu.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'znaku',
      many: 'znaków',
      few: 'znaki',
      one: 'znak',
    );
    return 'Wykryto bardzo mało tekstu w PDF ($count $_temp0). Skan może być zbyt rozmazany. Spróbuj PDF lepszej jakości lub użyj opcji wklejania tekstu.';
  }

  @override
  String get scanNoRecipePdf => 'W pliku PDF nie znaleziono przepisu. Sprawdź, czy strony pokazują składniki lub kroki, albo wklej zamiast tego tekst.';

  @override
  String get scanNoTextImage => 'Nie znaleziono tekstu na zdjęciu. Spróbuj zrobić zdjęcie przy lepszym oświetleniu lub użyj opcji wklejania tekstu.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'znaku',
      many: 'znaków',
      few: 'znaki',
      one: 'znak',
    );
    return 'Wykryto bardzo mało tekstu ($count $_temp0). Spróbuj wyraźniejszego zdjęcia z lepszym oświetleniem lub użyj opcji wklejania tekstu.';
  }

  @override
  String get scanNoRecipeImage => 'Na obrazie nie znaleziono przepisu. Sprawdź, czy zdjęcie pokazuje składniki lub kroki, albo wklej zamiast tego tekst.';

  @override
  String scanProgress(int current, int total) {
    return 'Skanowanie strony $current z $total...';
  }

  @override
  String get communityTagHint => 'Dodaj niestandardowy tag...';

  @override
  String get tagPickerOrganize => 'Tagi pomagają organizować przepisy';

  @override
  String get tagPickerLoadDefaults => 'Załaduj domyślne tagi';

  @override
  String get tagPickerExampleHint => 'np. Randka';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Sklep';

  @override
  String get communityUnpublishDialogTitle => 'Cofnąć publikację tej książki kucharskiej?';

  @override
  String get communityUnpublishDialogMessage => 'Zostanie usunięta ze społeczności. Twoje przepisy nie zostaną naruszone.';

  @override
  String get communityPublishAnotherCookbook => '+ Opublikuj kolejną książkę kucharską';

  @override
  String get communityShareMoreWithCommunity => 'Podziel się więcej ze społecznością';

  @override
  String get communityUploading => 'Przesyłanie...';

  @override
  String get communityStatRecipes => 'przepisy';

  @override
  String get communityStatDownloads => 'pobrania';

  @override
  String get communityStatRating => 'ocena';

  @override
  String get communityRemovedByModerator => 'Ta książka kucharska została usunięta przez moderatora.';

  @override
  String get communityBrowseRecipes => 'Przepisy';

  @override
  String get communityBrowseCookbooks => 'Książki kucharskie';

  @override
  String get communityNoRecipesYet => 'Brak przepisów społeczności';

  @override
  String get communityTryDifferentSearch => 'Spróbuj innego wyszukiwania lub wyczyść filtry';

  @override
  String get communityBeFirstToShare => 'Bądź pierwszą osobą, która podzieli się książką kucharską ze społecznością!';

  @override
  String get communityPublishToShare => 'Opublikuj książkę kucharską, aby podzielić się przepisami ze wszystkimi!';

  @override
  String communityFromCookbook(String name) {
    return 'z $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count składników';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return 'Zapisz \"$title\" do...';
  }

  @override
  String get communityNewCookbook => 'Nowa książka kucharska';

  @override
  String get communityExistingCookbook => 'Istniejąca książka kucharska';

  @override
  String get communityAddToExistingCookbook => 'Dodaj do jednej ze swoich książek kucharskich';

  @override
  String get communityChooseCookbook => 'Wybierz książkę kucharską';

  @override
  String get communityNoCookbooksYetSaveNew => 'Brak książek kucharskich. Przepisy zostaną zapisane w nowej książce kucharskiej.';

  @override
  String get communityCreateCookbookFirstToSave => 'Najpierw utwórz książkę kucharską, aby zapisać przepisy';

  @override
  String get communitySaveTo => 'Zapisz do:';

  @override
  String communitySaveRecipeCount(int count) {
    return 'Zapisz $count przepisów';
  }

  @override
  String get communityFailedToSaveRating => 'Nie udało się zapisać oceny. Spróbuj ponownie.';

  @override
  String get communityDownloadingCookbook => 'Pobieranie książki kucharskiej...';

  @override
  String get communitySavingRecipes => 'Zapisywanie przepisów...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Zapisano $count $_temp0 z \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'Nie możesz zgłosić własnej publikacji';

  @override
  String get communityEditCookbook => 'Edytuj książkę kucharską';

  @override
  String get communityEditTitle => 'Tytuł';

  @override
  String get communityEditDescriptionLabel => 'Opis';

  @override
  String get communityEditTagsLabel => 'Tagi';

  @override
  String get communityCookbookUpdated => 'Książka kucharska zaktualizowana';

  @override
  String get communityFailedToUpdate => 'Nie udało się zaktualizować';

  @override
  String get communitySaveChanges => 'Zapisz zmiany';

  @override
  String get communityEditTooltip => 'Edytuj';

  @override
  String get communitySelectAllRecipes => 'Zaznacz wszystko';

  @override
  String get communityDeselectAllRecipes => 'Odznacz wszystko';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected z $total zaznaczonych';
  }

  @override
  String communityDownloadRecipes(int count) {
    return 'Pobierz $count przepisów';
  }

  @override
  String get communityNotCurrentlyRated => 'Jeszcze nieoceniony';

  @override
  String get communityCannotRateOwnCookbook => 'Nie możesz oceniać własnej książki kucharskiej';

  @override
  String get communitySelectIndividualRecipes => 'Wybierz poszczególne przepisy';

  @override
  String communityWithImages(String size) {
    return '$size ze zdjęciami';
  }

  @override
  String get communitySaveRecipe => 'Zapisz przepis';

  @override
  String get communityNoCookbooksYetCreate => 'Brak książek kucharskich';

  @override
  String get communityCreateCookbookFirst => 'Najpierw utwórz książkę kucharską';

  @override
  String get communitySavingRecipe => 'Zapisywanie przepisu...';

  @override
  String communityRecipeSaved(String title) {
    return '\"$title\" zapisany!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Nie udało się zapisać: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Zapisz w moich książkach kucharskich';

  @override
  String get communityViewCookbook => 'Zobacz książkę kucharską';

  @override
  String get communityPublishInProgress => 'Publikowanie w toku, najpierw anuluj przesyłanie';

  @override
  String get communityUnknownError => 'Nieznany błąd';

  @override
  String get communityUploadCancelled => 'Przesyłanie anulowane';

  @override
  String get communityCancelUpload => 'Anuluj przesyłanie';

  @override
  String get communityCancelling => 'Anulowanie...';

  @override
  String get communityPublishingFailed => 'Publikowanie nie powiodło się';

  @override
  String communityTagsSummary(int count) {
    return '$count tagów';
  }

  @override
  String get creatorNotFound => 'Nie znaleziono twórcy';

  @override
  String creatorMemberSince(String date) {
    return 'Członek od $date';
  }

  @override
  String get creatorStatRecipes => 'Przepisy';

  @override
  String get creatorStatCookbooks => 'Książki kucharskie';

  @override
  String get creatorStatDownloads => 'Pobrania';

  @override
  String get creatorStatAvgRating => 'Śr. ocena';

  @override
  String get creatorPublishedCookbooks => 'Opublikowane książki kucharskie';

  @override
  String get creatorNoCookbooksYet => 'Brak opublikowanych książek kucharskich';

  @override
  String creatorRecipesCount(int count) {
    return '$count przepisów';
  }

  @override
  String get follow => 'Obserwuj';

  @override
  String get following => 'Obserwowani';

  @override
  String get unfollow => 'Przestań obserwować';

  @override
  String get followers => 'Obserwujący';

  @override
  String get followingLabel => 'Obserwowani';

  @override
  String get cannotFollowSelf => 'Nie możesz obserwować siebie';

  @override
  String get paywallUpgradeTitle => 'Ulepsz Recipe Spellbook';

  @override
  String get paywallSubtitle => 'Twoje przepisy na każdym urządzeniu.\nNa zawsze.';

  @override
  String get paywallPremiumTitle => 'Premium';

  @override
  String get paywallFamilyTitle => 'Rodzina';

  @override
  String get paywallPremiumFeature1 => 'Synchronizacja z chmurą na wszystkich urządzeniach';

  @override
  String get paywallPremiumFeature2 => 'Zdjęcia krok po kroku';

  @override
  String get paywallPremiumFeature3 => 'Automatyczne kopie zapasowe';

  @override
  String get paywallFamilyFeature1 => 'Wszystko w Premium';

  @override
  String get paywallFamilyFeature2 => 'Do 30 członków rodziny synchronizuje się razem';

  @override
  String get paywallFamilyFeature3 => 'Współdzielone książki kucharskie i listy zakupów';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return 'Wybierz $planName: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Przywróć zakupy';

  @override
  String get paywallCompleteYourPurchase => 'Dokończ zakup';

  @override
  String get paywallCompleteMessage => 'Po dokonaniu zakupu dotknij poniżej \"Odśwież\", aby aktywować.';

  @override
  String get paywallRefresh => 'Odśwież';

  @override
  String get paywallYoureAllSet => 'Wszystko gotowe!';

  @override
  String get paywallPurchaseNotDetected => 'Zakup nie został jeszcze wykryty. Spróbuj odświeżyć ponownie.';

  @override
  String get paywallWebComingSoon => 'Zakupy przez stronę wkrótce';

  @override
  String get paywallWebMessage => 'W międzyczasie uaktualnij na Androidzie lub iOS, a zsynchronizuje się wszędzie.';

  @override
  String get paywallFreeLabel => 'Bezpłatny';

  @override
  String get paywallPremiumLabel => 'Premium';

  @override
  String get paywallFamilyLabel => 'Rodzina';

  @override
  String get paywallUnlimitedRecipes => 'Nieograniczona liczba przepisów';

  @override
  String get paywallCloudSync => 'Synchronizacja z chmurą';

  @override
  String get paywallFamilySharing => 'Udostępnianie rodzinne';

  @override
  String get adminModerationPanel => 'Panel moderacji';

  @override
  String get adminPendingReview => 'Oczekuje na przejrzenie';

  @override
  String get adminPendingFlags => 'Oczekujące flagi';

  @override
  String get adminPendingReports => 'Oczekujące zgłoszenia';

  @override
  String get adminUserReports => 'Zgłoszenia użytkowników';

  @override
  String get adminAllClear => 'Wszystko czyste!';

  @override
  String get adminNoPendingItems => 'Brak elementów do przejrzenia.';

  @override
  String get adminFailedToApprove => 'Nie udało się zatwierdzić';

  @override
  String get adminFailedToRemove => 'Nie udało się usunąć';

  @override
  String get adminFlagApproved => 'Flaga zatwierdzona (publikacja usunięta)';

  @override
  String get adminFailedToApproveFlag => 'Nie udało się zatwierdzić flagi';

  @override
  String get adminFlagRejected => 'Flaga odrzucona (publikacja zachowana)';

  @override
  String get adminFailedToRejectFlag => 'Nie udało się odrzucić flagi';

  @override
  String get adminContentRemovedResolved => 'Treść usunięta i zgłoszenie rozwiązane';

  @override
  String get adminReportDismissed => 'Zgłoszenie odrzucone';

  @override
  String get adminFailedToResolveReport => 'Nie udało się rozwiązać zgłoszenia';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Autor: $name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Zatwierdź';

  @override
  String get adminRemove => 'Usuń';

  @override
  String adminReportedBy(String name) {
    return 'Zgłoszone przez: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Powód: $reason';
  }

  @override
  String get adminRemoveContent => 'Usuń treść';

  @override
  String get adminDismissReport => 'Odrzuć zgłoszenie';

  @override
  String get adminDismissFlag => 'Odrzuć flagę';

  @override
  String get accountProfileUpdated => 'Profil zaktualizowany';

  @override
  String get accountProfileUpdateFailed => 'Nie udało się zaktualizować profilu';

  @override
  String get accountProfilePictureUpdated => 'Zdjęcie profilowe zaktualizowane';

  @override
  String get accountProfilePictureUpdateFailed => 'Nie udało się zaktualizować zdjęcia profilowego';

  @override
  String get accountFailedToUploadImage => 'Nie udało się przesłać zdjęcia';

  @override
  String get accountDisplayNameHint => 'Nazwa wyświetlana';

  @override
  String get menuDrawerYourStuff => 'Twoje rzeczy';

  @override
  String get menuDrawerOrganize => 'Organizuj swoje kolekcje przepisów';

  @override
  String get menuDrawerImportSubtitle => 'Z dowolnego URL, zdjęcia lub pliku';

  @override
  String get menuDrawerTransferSubtitle => 'Przenoś przepisy między urządzeniami';

  @override
  String get menuDrawerApp => 'Aplikacja';

  @override
  String get menuDrawerSettingsSubtitle => 'Motyw, język i preferencje';

  @override
  String get moreAddRecipes => 'Dodaj przepisy';

  @override
  String get moreSharing => 'Udostępnianie i rodzina';

  @override
  String get moreScanProduct => 'Zeskanuj kod kreskowy produktu';

  @override
  String get moreScanProductSubtitle => 'Wyszukaj produkt w opakowaniu';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'Nie można otworzyć $url';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'Nie można otworzyć linku: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'Nie można otworzyć klienta e-mail';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'Nie można otworzyć e-maila: $error';
  }

  @override
  String get menuDrawerGuest => 'Gość';

  @override
  String get menuDrawerCommunity => 'SPOŁECZNOŚĆ';

  @override
  String get menuDrawerPublishToBuildStats => 'Opublikuj książkę kucharską, aby zacząć budować statystyki';

  @override
  String get menuDrawerRecipesUploaded => 'przesłane\nprzepisy';

  @override
  String get menuDrawerDownloads => 'pobrania';

  @override
  String get menuDrawerRating => 'ocena';

  @override
  String get recipeListCopyToCookbook => 'Kopiuj do książki kucharskiej';

  @override
  String get recipeListMoveToCookbook => 'Przenieś do książki kucharskiej';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Kopiowanie $count $_temp0...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Przenoszenie $count $_temp0...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Najpierw utwórz inną książkę kucharską';

  @override
  String get recipeListSortNewest => 'Najnowsze';

  @override
  String get recipeListSortOldest => 'Najstarsze';

  @override
  String get recipeListSortRating => 'Ocena';

  @override
  String get recipeListSortQuickest => 'Najszybsze';

  @override
  String get recipeListSizeSmall => 'Mały';

  @override
  String get recipeListSizeMedium => 'Średni';

  @override
  String get recipeListSizeLarge => 'Duży';

  @override
  String get recipeListPinned => 'Przypięty';

  @override
  String get recipeListDeselectAll => 'Odznacz wszystko';

  @override
  String get recipeListSelectAll => 'Zaznacz wszystko';

  @override
  String get plannerPreviousWeek => 'Poprzedni tydzień';

  @override
  String get plannerNextWeek => 'Następny tydzień';

  @override
  String get plannerMoreOptions => 'Więcej opcji';

  @override
  String get homeScreenSwitchCookbook => 'Zmień książkę kucharską';

  @override
  String get homeScreenNewCookbook => 'Nowa książka kucharska';

  @override
  String get shareViewerSharedRecipe => 'Udostępniony przepis';

  @override
  String get shareViewerGoHome => 'Strona główna';

  @override
  String shareViewerSharedBy(String name) {
    return 'Udostępnione przez $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Wygasa: $date';
  }

  @override
  String get importIssues => 'Problemy z importem';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    return 'Trwale usunąć $count przepisów? Tej operacji nie można cofnąć.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return 'Usuwanie $count przepisów...';
  }

  @override
  String get trashDeletingAllRecipes => 'Usuwanie przepisów...';

  @override
  String cookbooksError(String error) {
    return 'Błąd: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Udostępnione z Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Publikowanie nie powiodło się';

  @override
  String get displayName => 'Nazwa wyświetlana';

  @override
  String get editDisplayName => 'Edytuj nazwę wyświetlaną';

  @override
  String get displayNameHelper => 'Używana na Twoim profilu i w społeczności.';

  @override
  String get saveName => 'Zapisz nazwę';

  @override
  String get nameContainsUnsupported => 'Nazwa zawiera nieobsługiwane znaki';

  @override
  String get nameTooShort => 'Nazwa musi mieć co najmniej 2 znaki';

  @override
  String get communitySection => 'Społeczność';

  @override
  String get subscriptionSection => 'Subskrypcja';

  @override
  String get integrationsSection => 'INTEGRACJE';

  @override
  String get dangerZoneSection => 'STREFA ZAGROŻENIA';

  @override
  String get unlockPremium => 'Odblokuj Premium';

  @override
  String get oneTimePurchaseDesc => 'Jednorazowy zakup, Twój na zawsze, bez subskrypcji';

  @override
  String get viewPlansPrice => 'Pokaż plany: \$6.99';

  @override
  String get premiumActive => 'Premium: aktywny';

  @override
  String get familyActive => 'Plan Rodzina: aktywny';

  @override
  String get cloudSyncEnabled => 'Synchronizacja z chmurą włączona';

  @override
  String get sharedWithMembers => 'Udostępniony do 30 członków';

  @override
  String get yourForever => 'Twój na zawsze';

  @override
  String get publishCookbookToStart => 'Opublikuj książkę kucharską, aby zacząć budować statystyki';

  @override
  String get removePhoto => 'Usuń zdjęcie';

  @override
  String get chooseFromLibrary => 'Wybierz z biblioteki';

  @override
  String get deleteAccountTitle => 'Trwale usunąć konto?';

  @override
  String get deleteAccountWarning => 'To usunie:\n· Wszystkie zapisane przepisy\n· Wszystkie książki kucharskie\n· Twoje publikacje społecznościowe\n· Wszystkie dane konta\n\nTej operacji nie można cofnąć.';

  @override
  String get typeDeleteToConfirmAccount => 'Wpisz USUŃ, aby potwierdzić:';

  @override
  String get deleteForever => 'Usuń na zawsze';

  @override
  String nameCooldownMessage(String date) {
    return 'Możesz ponownie zmienić nazwę $date';
  }

  @override
  String get reportAccount => 'Zgłoś to konto';

  @override
  String get reportAccountTitle => 'Dlaczego zgłaszasz to konto?';

  @override
  String get reportSpam => 'Spam lub fałszywe konto';

  @override
  String get reportInappropriate => 'Nieodpowiednia treść';

  @override
  String get reportStolen => 'Skradzione przepisy / prawa autorskie';

  @override
  String get reportHarassment => 'Nękanie';

  @override
  String get reportOther => 'Inne';

  @override
  String get submitReport => 'Wyślij zgłoszenie';

  @override
  String get reportSubmitted => 'Dziękujemy za zgłoszenie. Wkrótce je sprawdzimy.';

  @override
  String get alreadyReportedRecently => 'Już niedawno zgłosiłeś to konto';

  @override
  String get cannotReportSelf => 'Nie możesz zgłosić siebie';

  @override
  String get pendingAccountReports => 'Zgłoszenia kont';

  @override
  String get accountReportsResolved => 'Zgłoszenie konta rozwiązane';

  @override
  String get accountReportDismissed => 'Zgłoszenie konta odrzucone';

  @override
  String get communityTrending => 'POPULARNE';

  @override
  String get communitySearchTags => 'Szukaj tagów...';

  @override
  String communityNoTagsFound(String query) {
    return 'Nie znaleziono tagów dla \"$query\"';
  }

  @override
  String get communityConfirm => 'Potwierdź';

  @override
  String get cravingCardTitle => 'Na co masz ochotę?';

  @override
  String get cravingCardSubtitle => 'Znajdź przepisy pasujące do Twojego nastroju';

  @override
  String get cravingStep1Title => 'Na co masz ochotę?';

  @override
  String get cravingStep2Title => 'Coś bardziej konkretnego?';

  @override
  String get cravingStep3Title => 'Gdzie szukać?';

  @override
  String get cravingResultsTitle => 'Oto co znaleźliśmy';

  @override
  String get cravingPickOneOrMore => 'Wybierz jedną lub więcej';

  @override
  String get cravingMoodHint => 'Znajdziemy coś, co polubisz';

  @override
  String cravingCountSelected(int count) {
    return '$count wybranych';
  }

  @override
  String get cravingCategoryHint => 'Opcjonalnie. Pomiń, jeśli wszystko Ci pasuje';

  @override
  String get cravingCategoryNarrowHint => 'Zawęź wybór lub pomiń';

  @override
  String get cravingMoodSweet => 'Słodki';

  @override
  String get cravingMoodSavory => 'Wytrawny';

  @override
  String get cravingMoodLight => 'Lekki';

  @override
  String get cravingMoodFilling => 'Sycący';

  @override
  String get cravingMoodQuick => 'Szybki';

  @override
  String get cravingMoodSpecial => 'Coś wyjątkowego';

  @override
  String get cravingCatDessert => 'Deser';

  @override
  String get cravingCatPastry => 'Ciasto';

  @override
  String get cravingCatBakedGoods => 'Wypieki';

  @override
  String get cravingCatBreakfast => 'Śniadanie';

  @override
  String get cravingCatDinner => 'Kolacja';

  @override
  String get cravingCatLunch => 'Obiad';

  @override
  String get cravingCatAppetizer => 'Przekąska';

  @override
  String get cravingCatSoup => 'Zupa';

  @override
  String get cravingCatSauce => 'Sos';

  @override
  String get cravingCatSalad => 'Sałatka';

  @override
  String get cravingCatSnack => 'Przekąska';

  @override
  String get cravingCatMainDish => 'Danie główne';

  @override
  String get cravingCatPasta => 'Makaron';

  @override
  String get cravingCatRice => 'Dania ryżowe';

  @override
  String get cravingCatCasserole => 'Zapiekanka';

  @override
  String get cravingCatUnder20 => 'Poniżej 20 min';

  @override
  String get cravingCatUnder30 => 'Poniżej 30 min';

  @override
  String get cravingCat5Ings => '5 składników lub mniej';

  @override
  String get cravingCatImpressive => 'Robi wrażenie';

  @override
  String get cravingCatCrowdPleaser => 'Ulubieniec tłumów';

  @override
  String get cravingCatFavorites => 'Ulubione';

  @override
  String get cravingSourceMyRecipesTitle => 'Moje zapisane przepisy';

  @override
  String get cravingSourceMyRecipesSubtitle => 'Z Twojej osobistej biblioteki';

  @override
  String get cravingSourceCommunityTitle => 'Odkryj coś nowego';

  @override
  String get cravingSourceCommunitySubtitle => 'Ze społeczności';

  @override
  String get cravingSourceBothTitle => 'Oba: zaskocz mnie';

  @override
  String get cravingSourceBothSubtitle => 'Mix Twoich i społeczności';

  @override
  String get cravingReshuffle => 'Przetasuj';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu pasującego',
      many: 'przepisów pasujących',
      few: 'przepisy pasujące',
      one: 'przepis pasujący',
    );
    return 'Znaleziono $count $_temp0 do Twojego nastroju';
  }

  @override
  String get cravingNothingFound => 'Nic nie znaleziono dla tych filtrów';

  @override
  String get cravingTryBroader => 'Spróbuj szerszych opcji lub przetasuj';

  @override
  String get cravingAdjustFilters => 'Dostosuj filtry';

  @override
  String get cravingCookThis => 'Ugotuj ten przepis';

  @override
  String get cravingViewRecipe => 'Zobacz przepis';

  @override
  String get cravingNext => 'Dalej';

  @override
  String get cravingBack => 'Wstecz';

  @override
  String get cravingSkipStep => 'Pomiń ten krok →';

  @override
  String get cravingFindRecipes => 'Znajdź przepisy';

  @override
  String get mergeCookbooksMenu => 'Połącz książki kucharskie';

  @override
  String get mergeCookbooksTitle => 'Połącz książki kucharskie';

  @override
  String get mergeCookbooksNameLabel => 'Nazwa nowej książki kucharskiej';

  @override
  String get mergeCookbooksDefaultName => 'Połączona książka kucharska';

  @override
  String get mergeCookbooksNeedTwo => 'Potrzebujesz co najmniej 2 książek kucharskich do połączenia';

  @override
  String get mergeCookbooksNoRecipes => 'Brak przepisów do połączenia';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Łączenie $count $_temp0...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisami',
      few: 'przepisami',
      one: 'przepisem',
    );
    return 'Utworzono \"$name\" z $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Łączenie nie powiodło się: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'książki kucharskiej',
      many: 'książek kucharskich',
      few: 'książki kucharskie',
      one: 'książkę kucharską',
    );
    return 'Połącz $count $_temp0';
  }

  @override
  String get mergeCookbooksCancel => 'Anuluj';

  @override
  String get combinedIngredients => 'Połączone składniki';

  @override
  String get communitySubRecipe => 'Podprzepis';

  @override
  String get copyToCookbook => 'Kopiuj do książki kucharskiej';

  @override
  String get moveToCookbook => 'Przenieś do książki kucharskiej';

  @override
  String get hintCookbookSwitcher => 'Dotknij nazwy książki kucharskiej na górze, aby przełączać między książkami!';

  @override
  String get paywallPlanPremium => 'Premium';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'jednorazowo, Twój na zawsze';

  @override
  String get paywallFeatureCloudSync => 'Synchronizacja z chmurą na wszystkich urządzeniach';

  @override
  String get paywallFeatureStepPhotos => 'Zdjęcia krok po kroku';

  @override
  String get paywallFeatureAutoBackups => 'Automatyczne kopie zapasowe';

  @override
  String get paywallPlanFamily => 'Rodzina';

  @override
  String get paywallSublineFamily => 'jednorazowo, udostępnij 30 osobom';

  @override
  String get paywallFeatureEverythingPremium => 'Wszystko w Premium';

  @override
  String get paywallFeatureFamilySync => 'Do 30 członków rodziny synchronizuje się razem';

  @override
  String get paywallFeatureSharedCookbooks => 'Współdzielone książki kucharskie i listy zakupów';

  @override
  String get paywallPriceAnchor => 'Większość aplikacji z przepisami kosztuje \$5-10/miesiąc. To coś innego.';

  @override
  String get paywallTrustLine => 'Zapłać raz, Twój na zawsze.';

  @override
  String get paywallPrivacyPolicy => 'Polityka prywatności';

  @override
  String get paywallTerms => 'Regulamin';

  @override
  String get paywallPurchaseSuccess => 'Zakup udał się!';

  @override
  String get paywallCheckoutOpened => 'Dokończ zakup w oknie przeglądarki, które właśnie się otworzyło.';

  @override
  String get paywallWebComingSoonDesc => 'Zakupy w aplikacji dla wersji web pojawią się wkrótce. Użyj aplikacji mobilnej, aby subskrybować.';

  @override
  String get paywallCompareFree => 'Bezpłatny';

  @override
  String get paywallCompareUnlimitedRecipes => 'Nieograniczona liczba przepisów';

  @override
  String get paywallCompareCloudSync => 'Synchronizacja z chmurą';

  @override
  String get paywallCompareFamilySharing => 'Udostępnianie rodzinne';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count aktualnie połączonych';
  }

  @override
  String get linkSearchRecipes => 'Szukaj przepisów...';

  @override
  String linkAvailable(int count) {
    return '$count dostępnych';
  }

  @override
  String linkNoMatch(String query) {
    return 'Brak wyników dla \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'Brak dostępnych przepisów';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count znalezionych w innych książkach kucharskich';
  }

  @override
  String get linkCopyToCookbookNote => 'Przepisy z innych książek kucharskich zostaną skopiowane do tej książki po połączeniu.';

  @override
  String get linkWillBeCopied => 'Zostanie skopiowany do tej książki kucharskiej';

  @override
  String get bulkCopyLabel => 'Kopiuj';

  @override
  String get bulkDeleteLabel => 'Usuń';

  @override
  String get bulkMoveLabel => 'Przenieś';

  @override
  String get bulkPinned => 'Przypięty';

  @override
  String get recipeListCreateCookbookFirst => 'Najpierw utwórz inną książkę kucharską';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Skopiowano $count $_temp0';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Przeniesiono $count $_temp0';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$selectedCount z $totalCount zaznaczonych';
  }

  @override
  String get sortAToZ => 'A do Z';

  @override
  String get sortZToA => 'Z do A';

  @override
  String get sortNewest => 'Najnowsze';

  @override
  String get sortOldest => 'Najstarsze';

  @override
  String get sortRating => 'Ocena';

  @override
  String get sortQuickest => 'Najszybsze';

  @override
  String get sortFavorites => 'Ulubione';

  @override
  String get viewSizeSmall => 'Mały';

  @override
  String get viewSizeMedium => 'Średni';

  @override
  String get viewSizeLarge => 'Duży';

  @override
  String trashSelectedCount(int count) {
    return '$count zaznaczonych';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Przywrócono $count $_temp0';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Trwale usunąć $count $_temp0? Tej operacji nie można cofnąć.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Usuwanie $count $_temp0...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return 'Usunięto $count $_temp0';
  }

  @override
  String get shareViewerExpired => 'Ten link udostępniania wygasł';

  @override
  String get shareViewerExpiredLabel => 'Wygasły';

  @override
  String get shareViewerFailed => 'Nie udało się załadować udostępnionych przepisów';

  @override
  String get shareViewerNoConnection => 'Brak połączenia z internetem';

  @override
  String shareViewerHoursRemaining(int hours) {
    return 'Pozostało $hours godz.';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return 'Pozostało $minutes min';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisy',
      one: 'przepis',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Przepis bez tytułu';

  @override
  String get subRecipeSheetCopyTitle => 'Kopiować z pod-przepisami?';

  @override
  String get subRecipeSheetMoveTitle => 'Przenieść z pod-przepisami?';

  @override
  String get subRecipeSheetDeleteTitle => 'Usunąć przepis i pod-przepisy?';

  @override
  String get subRecipeSheetPublishTitle => 'Opublikować z pod-przepisami?';

  @override
  String get subRecipeSheetDownloadTitle => 'Pobrać z pod-przepisami?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ten przepis łączy $count pod-przepisu',
      many: 'Ten przepis łączy $count pod-przepisów',
      few: 'Ten przepis łączy $count pod-przepisy',
      one: 'Ten przepis łączy 1 pod-przepis',
    );
    return '$_temp0. Odznacz te, których nie chcesz uwzględniać.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count innego przepisu',
      many: '$count innych przepisach',
      few: '$count innych przepisach',
      one: '1 innym przepisie',
    );
    return 'Używany w $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'Nieużywany w żadnym innym przepisie';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'automatycznie połączono $count pod-przepisu',
      many: 'automatycznie połączono $count pod-przepisów',
      few: 'automatycznie połączono $count pod-przepisy',
      one: 'automatycznie połączono 1 pod-przepis',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Podobny istnieje';

  @override
  String get importNearDuplicateInternal => 'Podobny w partii';

  @override
  String get backupReminderTitle => 'Synchronizacja w chmurze jest wyłączona';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ostatnia kopia zapasowa $count dnia temu',
      many: 'Ostatnia kopia zapasowa $count dni temu',
      few: 'Ostatnia kopia zapasowa $count dni temu',
      one: 'Ostatnia kopia zapasowa 1 dzień temu',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Zaloguj się, aby synchronizować przepisy, albo utwórz kopię zapasową ręcznie.';

  @override
  String get backupReminderAction => 'Zaloguj się';

  @override
  String get backupReminderSnooze => 'Przypomnij później';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'Uwzględnić połączone pod-przepisy?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Wybrane przepisy odwołują się do $count pod-przepisu. Uwzględnić je, aby łącza nie zostały przerwane?',
      many: 'Wybrane przepisy odwołują się do $count pod-przepisów. Uwzględnić je, aby łącza nie zostały przerwane?',
      few: 'Wybrane przepisy odwołują się do $count pod-przepisów. Uwzględnić je, aby łącza nie zostały przerwane?',
      one: 'Wybrane przepisy odwołują się do 1 pod-przepisu. Uwzględnić go, aby łącze nie zostało przerwane?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Uwzględnij pod-przepisy';

  @override
  String get communityDownloadSkipSubRecipes => 'Pomiń je';

  @override
  String get actionMove => 'Przenieś';

  @override
  String get communityDownload => 'Pobierz';

  @override
  String get exportFullZip => 'Pełna kopia zapasowa (ZIP)';

  @override
  String get exportFullZipSubtitle => 'Wszystkie dane + zdjęcia w przenośnym archiwum';

  @override
  String get importFromFileSubtitle => 'Obsługuje pliki .json i .zip';

  @override
  String get importErrorNoPicker => 'Nie udało się otworzyć wyboru plików. Spróbuj ponownie.';

  @override
  String get importErrorUnreadable => 'Nie udało się odczytać tego pliku kopii zapasowej. Może być uszkodzony lub niekompletny.';

  @override
  String get importErrorNotABackup => 'Ten plik nie jest kopią zapasową Recipe Spellbook.';

  @override
  String get importErrorMissingData => 'Ten plik ZIP nie jest kopią zapasową Recipe Spellbook. Nie zawiera pliku data.json.';

  @override
  String get importErrorRestoreFailed => 'Nie udało się przywrócić tej kopii zapasowej. Nic nie zaimportowano.';

  @override
  String get exportAdvanced => 'Opcje zaawansowane';

  @override
  String get exportCurrentCookbookSubtitle => 'Plik JSON tylko bieżącej książki kucharskiej';

  @override
  String get exportJsonCustom => 'Niestandardowy eksport JSON';

  @override
  String get editAsText => 'Edytuj jako tekst';

  @override
  String get editAsList => 'Edytuj jako listę';

  @override
  String get stepsBulkEditHint => 'Oddziel każdy krok pustym wierszem';

  @override
  String get stepsBulkEditImagesWarning => 'Niektóre zdjęcia kroków mogą zostać utracone po zmianie liczby kroków.';

  @override
  String get publishToCommunity => 'Opublikuj w społeczności';

  @override
  String get publishSingleRecipeTitle => 'Opublikuj przepis';

  @override
  String get publishSingleRecipeBody => 'Udostępnij ten przepis w kanale społeczności. Aktualizacje nie będą synchronizowane, więc opublikuj ponownie, aby przesłać zmiany.';

  @override
  String get publishSingleRecipeAction => 'Opublikuj';

  @override
  String get publishSingleRecipeSuccess => 'Opublikowano!';

  @override
  String get creatorsYouFollow => 'Obserwowani twórcy';

  @override
  String get noCreatorsYouFollow => 'Obserwuj twórców, aby zobaczyć tutaj ich najnowsze publikacje.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Dodaj też do planu posiłków';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count przepisu do planu posiłków',
      many: 'Dodano $count przepisów do planu posiłków',
      few: 'Dodano $count przepisy do planu posiłków',
      one: 'Dodano 1 przepis do planu posiłków',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount przepisu',
      many: '$recipeCount przepisów',
      few: '$recipeCount przepisy',
      one: '1 przepis',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: 'zaznaczono $ingredientCount składnika',
      many: 'zaznaczono $ingredientCount składników',
      few: 'zaznaczono $ingredientCount składniki',
      one: 'zaznaczono 1 składnik',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount produktu',
      many: '$itemCount produktów',
      few: '$itemCount produkty',
      one: '1 produkt',
    );
    String _temp1 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount przepisu',
      many: '$recipeCount przepisów',
      few: '$recipeCount przepisów',
      one: '1 przepisu',
    );
    return '$_temp0 z $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count produktu do listy',
      many: 'Dodaj $count produktów do listy',
      few: 'Dodaj $count produkty do listy',
      one: 'Dodaj 1 produkt do listy',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Dodawanie…';

  @override
  String get shoppingMarkBought => 'Oznacz jako kupione';

  @override
  String get shoppingDeleteChecked => 'Usuń zaznaczone';

  @override
  String get shareLinkEditDesc => 'Każdy, kto ma link, może dołączyć i edytować tę listę';

  @override
  String get shareLinkCheckDesc => 'Każdy, kto ma link, może dołączyć i zaznaczać produkty';

  @override
  String get shareLinkViewDesc => 'Każdy, kto ma link, może zobaczyć tę listę';

  @override
  String get communityICookedThis => 'Ugotowałem to';

  @override
  String get communityICookedThisActive => 'Ugotowane';

  @override
  String get communitySignInToMarkCooked => 'Zaloguj się, aby oznaczać ugotowane przepisy i dodawać je do licznika.';

  @override
  String get communityRepublishRecipes => 'Zaktualizuj opublikowaną wersję';

  @override
  String get communityRepublishRecipesBody => 'Zastępuje opublikowaną treść przepisu Twoją bieżącą wersją. Oceny i pobrania zostają zachowane.';

  @override
  String get communityRepublishRecipesAction => 'Zaktualizuj';

  @override
  String get communityRepublishSuccess => 'Opublikowana wersja zaktualizowana';

  @override
  String get shoppingItemRemoved => 'Pozycja usunięta';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunięto $count pozycji',
      many: 'Usunięto $count pozycji',
      few: 'Usunięto $count pozycje',
      one: 'Usunięto 1 pozycję',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Cofnięto publikację';

  @override
  String get cookModeVoiceTitle => 'Sterowanie głosem';

  @override
  String get cookModeVoiceListening => 'Słucham… powiedz „next”, „back”, „pause” lub „set timer”';

  @override
  String get cookModeVoiceUnavailable => 'Sterowanie głosem niedostępne na tym urządzeniu';

  @override
  String get communityRepublishSourceMissing => 'Nie znaleziono oryginalnego przepisu na tym urządzeniu. Opublikuj go ponownie z poziomu przepisu, aby udostępnić zaktualizowaną wersję.';

  @override
  String get importNothingSaved => 'Import nie powiódł się: nic nie zapisano. Spróbuj ponownie.';

  @override
  String get unsavedChangesBody => 'Masz niezapisane zmiany. Wyjść bez zapisywania?';

  @override
  String get unsavedKeepEditing => 'Kontynuuj edycję';

  @override
  String get unsavedDiscard => 'Odrzuć';

  @override
  String get ingredientMakeHeader => 'Zmień w nagłówek sekcji';

  @override
  String get ingredientMakeIngredient => 'Zmień w składnik';

  @override
  String get shoppingMoveToList => 'Przenieś do listy';

  @override
  String get shoppingNoOtherLists => 'Brak innych list do przeniesienia';

  @override
  String shoppingMovedToList(String name) {
    return 'Przeniesiono do $name';
  }

  @override
  String get exportSaveToDevice => 'Zapisz na urządzeniu';

  @override
  String get exportSaveToDeviceSubtitle => 'Zapisz archiwum ZIP z kopią zapasową w plikach lub Pobranych';

  @override
  String get exportShareZip => 'Udostępnij kopię zapasową';

  @override
  String get exportShareZipSubtitle => 'Wyślij kopię zapasową do innej aplikacji lub urządzenia';

  @override
  String get exportSaved => 'Kopia zapasowa zapisana';

  @override
  String get exportZipIncludeShopping => 'Uwzględnij listy zakupów';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Dodaj listy zakupów do pełnej kopii zapasowej';

  @override
  String get communityPublishCookbookOption => 'Opublikuj książkę kucharską';

  @override
  String get communityPublishCookbookOptionSub => 'Udostępnij całą książkę kucharską (5+ przepisów)';

  @override
  String get communityPublishSingleRecipeOption => 'Opublikuj pojedynczy przepis';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Udostępnij jeden przepis, bez książki kucharskiej';

  @override
  String get communityPickRecipeToPublish => 'Wybierz przepis do opublikowania';

  @override
  String get communitySearchYourRecipes => 'Szukaj w swoich przepisach…';

  @override
  String get chartCompactDonut => 'Kompaktowy';

  @override
  String get nutritionPaletteTitle => 'Paleta kolorów';

  @override
  String get paletteClassic => 'Klasyczna';

  @override
  String get paletteWarm => 'Ciepła';

  @override
  String get paletteCool => 'Chłodna';

  @override
  String get paletteMono => 'Monochromatyczna';

  @override
  String get plannerMonth => 'Miesiąc';

  @override
  String get plannerWeek => 'Tydzień';

  @override
  String get plannerDay => 'Dzień';

  @override
  String get addItem => 'Dodaj pozycję';

  @override
  String get quickAddHint => 'Dodaj pozycję…';

  @override
  String get recentlyAdded => 'Właśnie dodano';

  @override
  String get recipeEditIngredientsSteps => 'Składniki i instrukcje';

  @override
  String get plannerPrevMonth => 'Poprzedni miesiąc';

  @override
  String get plannerNextMonth => 'Następny miesiąc';

  @override
  String get plannerPrevDay => 'Poprzedni dzień';

  @override
  String get plannerNextDay => 'Następny dzień';

  @override
  String get joinLinkMenuLabel => 'Dołącz przez link zaproszenia';

  @override
  String get joinLinkMenuSubtitle => 'Udostępniona lista, książka kucharska lub rodzina';

  @override
  String get joinLinkTitle => 'Dołącz przez link zaproszenia';

  @override
  String get joinLinkTitleList => 'Dołącz do udostępnionej listy';

  @override
  String get joinLinkTitleCookbook => 'Dołącz do udostępnionej książki kucharskiej';

  @override
  String get joinLinkTitleFamily => 'Dołącz do rodziny';

  @override
  String get joinLinkListSubtitle => 'Wklej link zaproszenia, który ktoś Ci wysłał';

  @override
  String get joinLinkBody => 'Wklej link lub kod zaproszenia, który ktoś Ci wysłał. Działa dla udostępnionych list zakupów, książek kucharskich i zaproszeń do rodziny.';

  @override
  String get joinLinkHint => 'Wklej link lub kod zaproszenia';

  @override
  String get joinLinkFromClipboard => 'Wypełniono ze schowka';

  @override
  String get joinLinkInvalid => 'To nie wygląda na link ani kod zaproszenia';

  @override
  String get joinLinkOffline => 'Nie udało się sprawdzić tego kodu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get inviteTryAnother => 'Spróbuj innego linku';

  @override
  String get inviteErrorNetwork => 'Brak połączenia. Sprawdź internet i spróbuj ponownie.';

  @override
  String get inviteErrorSessionExpired => 'Twoja sesja wygasła. Zaloguj się ponownie, aby kontynuować.';

  @override
  String get shareViewerTitleList => 'Udostępniona lista zakupów';

  @override
  String get shareViewerTitleCookbook => 'Udostępniona książka kucharska';

  @override
  String get shareViewerTitleLink => 'Udostępniony link';

  @override
  String get shareViewerLoadFailed => 'Nie udało się wczytać tego linku';

  @override
  String get shareViewerExpiredHint => 'Poproś osobę, która go udostępniła, o nowy link albo wklej inny.';

  @override
  String get shareViewerJoinList => 'Dołącz do tej listy';

  @override
  String get shareViewerAddToLists => 'Dodaj do moich list';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Dołącz do \"$name\"';
  }

  @override
  String get shareViewerSignInToJoinList => 'Zaloguj się, aby dołączyć do tej listy zakupów. Dołączysz od razu po zalogowaniu.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Zaloguj się, aby współtworzyć tę książkę kucharską. Dołączysz od razu po zalogowaniu.';

  @override
  String get shareViewerJoinedList => 'Dołączono! Lista jest w zakładce Zakupy.';

  @override
  String get shareViewerJoinedCookbook => 'Dołączono! Książka jest w Twoich książkach kucharskich.';

  @override
  String get shareViewerOwnItem => 'To należy do Ciebie. Już to masz.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Współpraca nad książkami kucharskimi wymaga subskrypcji.';

  @override
  String get shareViewerOwnerLapsed => 'Subskrypcja właściciela nie jest już aktywna, więc tej książki kucharskiej nie można teraz udostępniać.';

  @override
  String get shareViewerNotCollab => 'Ten link to jednorazowa kopia, a nie zaproszenie do współpracy.';

  @override
  String get shareViewerJoinFailed => 'Nie udało się dołączyć. Spróbuj ponownie.';

  @override
  String get familyJoinWithCodeOrLink => 'Dołącz kodem lub linkiem';

  @override
  String get familySignInToUse => 'Zaloguj się, aby utworzyć rodzinę lub do niej dołączyć.';

  @override
  String get familyInviteMember => 'Zaproś członka rodziny';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Zaproś do rodziny $familyName';
  }

  @override
  String get familyInviteSheetBody => 'Niech ta osoba zeskanuje ten kod aparatem w telefonie albo wyślij jej link. Może też wkleić link lub kod w Rodzina → Dołącz kodem lub linkiem.';

  @override
  String get familyInviteCode => 'Kod zaproszenia';

  @override
  String get familyInviteLink => 'Link zaproszenia';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zostało $count miejsca',
      many: 'Zostało $count miejsc',
      few: 'Zostały $count miejsca',
      one: 'Zostało 1 miejsce',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'W Twojej rodzinie nie ma już miejsc';

  @override
  String familyFullOwnerBody(int max) {
    return 'Wszystkie miejsca ($max) są zajęte. Usuń członka albo przejdź na wyższy plan, aby zaprosić kogoś nowego.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'Wszystkie miejsca ($max) są zajęte. Poproś właściciela rodziny o zwolnienie miejsca.';
  }

  @override
  String get familyAloneHint => 'Nikt jeszcze nie dołączył. Zaproś kogoś, aby zacząć udostępniać.';

  @override
  String get familyYou => 'Ty';

  @override
  String get familyPantrySwitch => 'Udostępnij moją spiżarnię rodzinie';

  @override
  String get familyPantryHint => 'Wszyscy, którzy to włączą, korzystają z jednej spiżarni: co ktoś doda lub zużyje, widzą pozostali.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Spiżarnię udostępniają: $names';
  }

  @override
  String get familyPantryNobody => 'Nikt jeszcze nie udostępnia swojej spiżarni.';

  @override
  String get familyPantryOn => 'Twoja spiżarnia jest teraz spiżarnią rodzinną.';

  @override
  String get familyPantryOff => 'Spiżarnia znów jest tylko twoja, z kopią tego, co było w spiżarni rodzinnej.';

  @override
  String get familyPantryFailed => 'Nie udało się zmienić udostępniania spiżarni. Spróbuj ponownie.';

  @override
  String get pantryFamilyShared => 'To spiżarnia twojej rodziny: zmiany tutaj widzą wszyscy, którzy ją udostępniają.';

  @override
  String get familyErrorSubscription => 'Do utworzenia rodziny potrzebny jest plan Premium.';

  @override
  String get familyErrorFull => 'W tej rodzinie nie ma już wolnych miejsc.';

  @override
  String get familyErrorAlreadyInFamily => 'Należysz już do rodziny. Najpierw ją opuść, aby dołączyć do innej.';

  @override
  String get familyErrorInvalidCode => 'Ten kod zaproszenia jest nieprawidłowy. Sprawdź go albo poproś o nowy link.';

  @override
  String get familyJoinScreenTitle => 'Zaproszenie do rodziny';

  @override
  String familyJoinPrompt(String familyName) {
    return 'Dołączyć do rodziny $familyName?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name zaprasza Cię do wspólnego korzystania z książek kucharskich, list zakupów i planów posiłków.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return 'Dołączyć do rodziny z kodem zaproszenia $code?';
  }

  @override
  String get familyJoinSignIn => 'Zaloguj się, aby dołączyć do tej rodziny. Dołączysz od razu po zalogowaniu.';

  @override
  String get familyJoinConfirm => 'Dołącz do rodziny';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'Należysz już do rodziny $familyName.';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'Należysz już do rodziny $familyName. Najpierw ją opuść, aby dołączyć do tej.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return 'Rodzina $familyName nie ma już miejsc ($max z $max członków). Poproś właściciela o usunięcie kogoś lub przejście na wyższy plan.';
  }

  @override
  String get familyJoinOpenFamily => 'Otwórz rodzinę';

  @override
  String get familyJoinInvalid => 'To zaproszenie do rodziny jest już nieważne';

  @override
  String get familyJoinInvalidHint => 'Kod zaproszenia mógł zostać zmieniony. Poproś o nowy link albo wklej inny.';

  @override
  String get importLinksNotSaved => 'nie udało się zapisać powiązań między przepisami';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'przepisu',
      many: 'przepisów',
      few: 'przepisów',
      one: 'przepisu',
    );
    return 'Zaimportowano $imported z $total $_temp0, błędy: $failed';
  }

  @override
  String get importDuplicateCheckFailed => 'nie udało się sprawdzić duplikatów';

  @override
  String scanProductFrom(String brand) {
    return 'Zeskanowany produkt marki $brand';
  }

  @override
  String get scanProductNoName => 'Ten produkt nie ma nazwy, którą można dodać do listy zakupów.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Użyty w $count przepisach',
      one: 'Użyty w 1 przepisie',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się pobrać $count zdjęć',
      one: 'Nie udało się pobrać 1 zdjęcia',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return 'Wybrano $selected z $total';
  }

  @override
  String get communityPublishUnderReview => 'Twoja publikacja jest sprawdzana. Będzie widoczna po zatwierdzeniu.';

  @override
  String communityTagsSelected(int count, int max) {
    return 'Wybrane tagi: $count/$max';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moderacja nie zaakceptowała zdjęć ($count), pominięto je w:',
      one: 'Moderacja nie zaakceptowała 1 zdjęcia, pominięto je w:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Nie wszystkie zdjęcia zostały przesłane';

  @override
  String get communityPublishPhotosFailedBody => 'Nic nie zostało opublikowane. W tych przepisach są zdjęcia, których nie udało się przesłać:';

  @override
  String get communityRetryFailedPhotos => 'Ponów nieudane zdjęcia';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Osiągnięto limit przesyłania. Wznowienie za $seconds sekund',
      few: 'Osiągnięto limit przesyłania. Wznowienie za $seconds sekundy',
      one: 'Osiągnięto limit przesyłania. Wznowienie za 1 sekundę',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Inne przesyłanie jest jeszcze przetwarzane. Spróbuj ponownie za kilka minut.';

  @override
  String get communityPublishDailyLimit => 'To przekroczyłoby dzisiejszy limit przesyłania zdjęć. Spróbuj jutro albo opublikuj bez zdjęć.';

  @override
  String get communityFeedLoadMoreFailed => 'Nie udało się wczytać więcej';

  @override
  String get notifDownloadsOffer => 'Powiadamiaj o pobraniach';

  @override
  String get notifDownloadsOn => 'Dostaniesz powiadomienie, gdy ktoś to pobierze.';

  @override
  String get notifPermissionDenied => 'Powiadomienia Recipe Spellbook są wyłączone. Włącz je w ustawieniach urządzenia.';

  @override
  String get notifPushUnavailable => 'Nie udało się zarejestrować tego urządzenia do powiadomień. Spróbuj ponownie później.';

  @override
  String get signInFailed => 'Logowanie nie powiodło się. Spróbuj ponownie.';

  @override
  String get signInTransferExpired => 'Logowanie przekazane z drugiego urządzenia wygasło. Zaloguj się ponownie na tym urządzeniu.';

  @override
  String get paywallPurchasePending => 'Twój zakup jest przetwarzany. Premium zostanie odblokowane, gdy tylko sklep go potwierdzi.';

  @override
  String get syncNotInPlan => 'Twój plan nie obejmuje synchronizacji w chmurze';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się zapisać $count elementu na tym urządzeniu.',
      many: 'Nie udało się zapisać $count elementów na tym urządzeniu.',
      few: 'Nie udało się zapisać $count elementów na tym urządzeniu.',
      one: 'Nie udało się zapisać 1 elementu na tym urządzeniu.',
    );
    return '$_temp0 Aby spróbować jeszcze raz, wpisz ten sam kod ponownie w ciągu doby.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Kopia zapasowa zapisana, ale brakuje w niej $count zdjęcia.',
      many: 'Kopia zapasowa zapisana, ale brakuje w niej $count zdjęć.',
      few: 'Kopia zapasowa zapisana, ale brakuje w niej $count zdjęć.',
      one: 'Kopia zapasowa zapisana, ale brakuje w niej 1 zdjęcia.',
    );
    return '$_temp0 Zdjęcia, które są tylko w chmurze, wymagają połączenia z internetem. Połącz się i utwórz kopię ponownie, aby je dołączyć.';
  }

  @override
  String get deleteAllDataAccountFailed => 'Nie udało się usunąć konta, więc nic nie zostało usunięte. Sprawdź połączenie z internetem i spróbuj ponownie.';

  @override
  String get addRecipeSheetTitle => 'Dodaj przepis';

  @override
  String get addRecipeSheetSubtitle => 'Wklej link z Instagrama, TikToka, dowolnej strony, skądkolwiek.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return 'Link z $platform';
  }

  @override
  String get addRecipeSheetLinkHint => 'Wklej link do przepisu…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Wklej link ze schowka';

  @override
  String get addRecipeSheetImportFromLink => 'Importuj przepis z linku';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Importuj z $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Importuj przepis';

  @override
  String get addRecipeSheetOtherWay => 'lub w inny sposób';

  @override
  String get addRecipeSheetPhoto => 'Zdjęcie';

  @override
  String get addRecipeSheetPasteText => 'Wklej tekst';

  @override
  String get addRecipeSheetAi => 'AI';

  @override
  String get addRecipeSheetScan => 'Skanuj';

  @override
  String get addRecipeSheetHowToImport => 'Jak importować';

  @override
  String get addRecipeSheetTypeItIn => 'Wpisz ręcznie';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Pobieranie przepisu z $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'Nie ma nic do wklejenia. Najpierw skopiuj link do przepisu.';

  @override
  String get addRecipePasteLinkFirst => 'Najpierw wklej link do przepisu.';

  @override
  String get addRecipeNotALink => 'To nie wygląda na link do przepisu. Wklej link zaczynający się od https:// albo użyj opcji „Wklej tekst” poniżej.';

  @override
  String get addRecipeNoRecipeInJson => 'Nie udało się odczytać przepisu z tego JSON-a. W przypadku przepisów wygenerowanych przez AI użyj opcji „AI” poniżej.';

  @override
  String get addRecipeInvalidJson => 'To wygląda na dane przepisu, ale nie jest to prawidłowy JSON. Skopiuj całość i spróbuj ponownie.';

  @override
  String get addRecipeNoRecipeInText => 'Nie znaleźliśmy przepisu w tym tekście. W przypadku długich przepisów użyj opcji „Wklej tekst” poniżej.';

  @override
  String get addRecipeLinkUnreachable => 'Nie udało się otworzyć tego linku. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get addRecipeLinkNeedsLogin => 'Ta strona wymaga zalogowania, więc nie możemy jej odczytać. Spróbuj publicznego linku.';

  @override
  String get addRecipeLinkNotFound => 'Nie znaleziono tego linku. Sprawdź dokładnie adres URL.';

  @override
  String get addRecipeLinkUnreadable => 'Nie udało się odczytać przepisu z tego linku. Spróbuj innego linku albo wklej tekst przepisu poniżej.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Dodano do listy zakupów: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'Nie udało się dodać do listy zakupów: $error';
  }

  @override
  String get paywallHeadline => 'Synchronizuj przepisy, książki kucharskie\ni więcej z rodziną';

  @override
  String get recipeEnhanceWithAi => 'Ulepsz z AI';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Wymaga planu $tier lub wyższego';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'Ta funkcja wymaga planu $tier lub wyższego. Przejdź na wyższy plan, aby korzystać z funkcji $feature i innych.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Strona twórcy';

  @override
  String get gatedFeatureCustomDomain => 'Własna domena';

  @override
  String get storageLimitReachedTitle => 'Osiągnięto limit miejsca';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'Wykorzystano $used MB z limitu $limit. Usuń kilka zdjęć albo przejdź na wyższy plan, aby mieć więcej miejsca.';
  }

  @override
  String get familySheetPermCanEdit => 'Może edytować';

  @override
  String get familySheetPermCanEditDesc => 'Dodawanie i edycja przepisów';

  @override
  String get familySheetPermViewOnly => 'Tylko podgląd';

  @override
  String get familySheetPermViewOnlyDesc => 'Nie może wprowadzać zmian';

  @override
  String get familySheetPermEditItems => 'Edycja produktów';

  @override
  String get familySheetPermEditItemsDesc => 'Dodawanie, usuwanie i zaznaczanie';

  @override
  String get familySheetPermCheckItems => 'Zaznaczanie produktów';

  @override
  String get familySheetPermCheckItemsDesc => 'Tylko zaznaczanie produktów';

  @override
  String get familySheetCollaborateLive => 'Współpraca na żywo';

  @override
  String get familySheetInviteViewCookbook => 'Zaproś osoby do przeglądania tej książki kucharskiej';

  @override
  String get familySheetInviteEditCookbook => 'Zaproś osoby do przeglądania lub edytowania tej książki kucharskiej';

  @override
  String get familySheetCookbookNeedsPlan => 'Współpraca na żywo nad książkami kucharskimi wymaga subskrypcji. Udostępnianie list zakupów jest bezpłatne.';

  @override
  String get familySheetPeopleWithAccess => 'Osoby z dostępem';

  @override
  String get familySheetInviteWithLink => 'Zaproś przez link';

  @override
  String get familySheetCreateInviteLink => 'Utwórz link zaproszenia';

  @override
  String get familySheetSendCopy => 'Wyślij kopię';

  @override
  String get familySheetSendCopySubtitle => 'Jednorazowa kopia do zaimportowania (wygasa po 24 godz.)';

  @override
  String get familySheetInviteCopied => 'Link zaproszenia skopiowany. Wyślij go komu chcesz.';

  @override
  String get familySheetAnyoneCanJoin => 'Każdy, kto ma ten link, może dołączyć';

  @override
  String get enhanceCopied => 'Skopiowano! Wklej to do ChatGPT, Claude lub dowolnego AI.';

  @override
  String get enhanceRecipeUpdated => 'Przepis zaktualizowany.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'Nie udało się zaktualizować przepisu: $error';
  }

  @override
  String get enhanceBackToEdit => 'Wróć do edycji';

  @override
  String get enhanceLoadFailed => 'Nie udało się wczytać tego przepisu.';

  @override
  String get enhanceIntroTitle => 'Uporządkuj ten przepis z dowolnym AI';

  @override
  String get enhanceIntroBody => 'AI dodaje nagłówki sekcji, wpisuje dokładne ilości do każdego kroku i porządkuje formatowanie, nie zmieniając składników ani sposobu przygotowania. Twoje zdjęcia, ocena i notatki zostają zachowane.';

  @override
  String get enhanceStep1Title => 'Skopiuj przepis + instrukcje';

  @override
  String get enhanceCopyButton => 'Kopiuj przepis + prompt';

  @override
  String get enhanceStep2Title => 'Wklej go do ChatGPT, Claude lub dowolnego AI';

  @override
  String get enhanceStep2Body => 'AI zwróci zaktualizowany przepis w formacie JSON. Skopiuj ten JSON.';

  @override
  String get enhanceStep3Title => 'Wklej tutaj JSON od AI';

  @override
  String get enhancePreviewChanges => 'Podgląd zmian';

  @override
  String get enhanceAccept => 'Zaakceptuj i zaktualizuj przepis';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count sekcji',
      many: '+$count sekcji',
      few: '+$count sekcje',
      one: '+1 sekcja',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Składniki $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Kroki $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Dodano danie';

  @override
  String get enhanceCategoryAdded => 'Dodano kategorię';

  @override
  String get enhanceFormattingRefined => 'Poprawiono formatowanie';

  @override
  String get enhanceWhatChanged => 'Co się zmieniło';

  @override
  String get enhanceIngredientCountWarning => 'Uwaga: zmieniła się liczba składników. Przed zaakceptowaniem sprawdź, czy niczego nie brakuje.';

  @override
  String get enhanceResult => 'Wynik';

  @override
  String get enhanceCompare => 'Porównaj';

  @override
  String get enhanceAdded => 'Dodano';

  @override
  String get enhanceRemoved => 'Usunięto';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count przepisu',
      many: 'Znaleziono $count przepisów',
      few: 'Znaleziono $count przepisy',
      one: 'Znaleziono 1 przepis',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Skopiuj ten prompt, wklej go do dowolnego AI (ChatGPT, Claude, Gemini) razem z przepisem, a potem wklej odpowiedź poniżej.';

  @override
  String get aiWeirdFormatTip => 'Masz przepisy w nietypowym formacie? Wklej je do dowolnego darmowego AI (ChatGPT, Claude itp.) z tym promptem, a przekonwertuje je za Ciebie. Działa z arkuszami kalkulacyjnymi, e-mailami, zrzutami ekranu i nie tylko!';

  @override
  String get aiPasteResponseTitle => 'Wklej odpowiedź AI';

  @override
  String get aiTipsBody => 'Działa z każdym AI. Możesz też zrobić zdjęcie przepisu i wkleić je razem z promptem. Jeśli JSON ma błędy, poproś AI o ich poprawienie.';

  @override
  String get nutriSheetReviewTitle => 'Przegląd wartości odżywczych';

  @override
  String get nutriSheetReviewHint => 'Dotknij składników poniżej, aby zmienić dopasowanie USDA lub wpisać wartości ręcznie.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return 'Edytowane ręcznie: $count';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count kcal';
  }

  @override
  String get nutritionCalUnit => 'kcal';

  @override
  String get nutriSheetTapIngredientHint => 'Dotknij dowolnego składnika, aby zmienić dopasowanie USDA lub wpisać wartości odżywcze ręcznie.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Znaleziono $count wyniku',
      many: 'Znaleziono $count wyników',
      few: 'Znaleziono $count wyniki',
      one: 'Znaleziono 1 wynik',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count kcal na porcję';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Połączony przepis';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count połączonego przepisu',
      many: '$count połączonych przepisów',
      few: '$count połączone przepisy',
      one: '1 połączony przepis',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '$count kcal łącznie';
  }

  @override
  String get nutriSheetNoData => 'Brak danych o wartościach odżywczych';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Wartości odżywcze z „$recipe”';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Wartości odżywcze z połączonego przepisu';

  @override
  String get nutriSheetNoDataOpenRecipe => 'Brak danych o wartościach odżywczych. Najpierw otwórz przepis, aby je obliczyć.';

  @override
  String get nutriSheetRecipeScale => 'Skala przepisu';

  @override
  String get nutriSheetRecipeScaleHint => 'Jaką część połączonego przepisu wykorzystuje ten składnik?';

  @override
  String get nutritionFactsTitle => 'Wartości odżywcze';

  @override
  String get recipeEditDetailedNutrition => 'Szczegółowe wartości odżywcze';

  @override
  String get listGenExitBody => 'Czy na pewno chcesz wyjść z generatora listy zakupów? Niezapisane zmiany zostaną utracone.';

  @override
  String get listGenChooseLinked => 'Wybierz połączone przepisy';

  @override
  String get listGenChooseLinkedBody => 'Niektóre składniki są połączone z kilkoma przepisami. Wybierz, które uwzględnić.';

  @override
  String get listGenSelectIngredients => 'Wybierz składniki';

  @override
  String get listGenReviewAdd => 'Przejrzyj i dodaj';

  @override
  String listGenInRecipe(String recipe) {
    return 'w przepisie $recipe';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Połączony z $count przepisami. Wybierz, które uwzględnić:',
      many: 'Połączony z $count przepisami. Wybierz, które uwzględnić:',
      few: 'Połączony z $count przepisami. Wybierz, które uwzględnić:',
      one: 'Połączony z 1 przepisem. Wybierz, czy go uwzględnić:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'składnika',
      many: 'składników',
      few: 'składników',
      one: 'składnika',
    );
    return '$selected/$total $_temp0';
  }

  @override
  String get listGenLinkedBadge => 'połączony';

  @override
  String get listGenPantryBadge => 'spiżarnia';

  @override
  String listGenSeeBelow(String title) {
    return 'Zobacz „$title” poniżej';
  }

  @override
  String get shoppingSharingStopped => 'Udostępnianie zatrzymane';

  @override
  String get shoppingStopSharingOnly => 'Tylko przestań udostępniać';

  @override
  String get shoppingShopOnInstacart => 'Kup w Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return 'Usunięto: $name';
  }

  @override
  String get exportLinkedTitle => 'Eksportować połączone przepisy?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ten przepis ma $count połączonego przepisu:',
      many: 'Ten przepis ma $count połączonych przepisów:',
      few: 'Ten przepis ma $count połączone przepisy:',
      one: 'Ten przepis ma 1 połączony przepis:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'Czy chcesz uwzględnić je w eksporcie, aby połączenia zostały zachowane po imporcie?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Tylko $title';
  }

  @override
  String get exportLinkedAll => 'Eksportuj wszystkie';

  @override
  String get pdfLinkedRecipes => 'Połączone przepisy';

  @override
  String taxonomyCourseExists(String name) {
    return 'Danie „$name” już istnieje';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'Kategoria „$name” już istnieje';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Błąd podczas tworzenia: $error';
  }

  @override
  String get shareViewerLiveCollab => 'współpraca na żywo';

  @override
  String get shareViewerAddedToLists => 'Dodano do Twoich list';

  @override
  String get cookbookPeopleTitle => 'Osoby w tej książce kucharskiej';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count kroku więcej',
      many: '+ $count kroków więcej',
      few: '+ $count kroki więcej',
      one: '+ 1 krok więcej',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Zalogowano jako $name';
  }

  @override
  String get authSignedOut => 'Wylogowano';

  @override
  String get accountStatFollowers => 'obserwujących';

  @override
  String get accountStatFollowing => 'obserwowanych';

  @override
  String get settingsSwitchedToImported => 'Przełączono na zaimportowaną książkę kucharską';

  @override
  String get resetFailedNothingDeleted => 'Reset nie powiódł się: nie usunięto żadnych danych.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected z $total';
  }

  @override
  String get platformStripSemantics => 'Działa z Instagramem, TikTokiem, YouTube, Pinterestem i dowolną stroną z przepisami';

  @override
  String get previewRecipeTitle => 'Słynne ciasto czekoladowe babci';

  @override
  String get previewRecipeIngredients => '2 szklanki mąki, 1 szklanka cukru, 3 jajka';

  @override
  String get previewIngredientFlour => '• 2 szklanki mąki pszennej';

  @override
  String get previewIngredientVanilla => '• 1 łyżeczka ekstraktu waniliowego';

  @override
  String get themePreviewRecipe => 'Kurczak w maśle';

  @override
  String get themePreviewPrimary => 'Główny';

  @override
  String get themePreviewSecondary => 'Dodatkowy';

  @override
  String get nutriSheetEditedStatus => 'Edytowano ręcznie';

  @override
  String get nutriSheetZeroWater => 'Woda, bez kalorii';

  @override
  String get nutriSheetZeroBones => 'Kości do wywaru, nie są jedzone';

  @override
  String get nutriSheetZeroNotEaten => 'Nie jest jedzone, bez kalorii';

  @override
  String get nutriSheetZeroToTaste => 'Do smaku, za mało, by liczyć';

  @override
  String get nutriSheetZeroPinch => 'Szczypta, za mało, by liczyć';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: brak danych o wartościach odżywczych';
  }

  @override
  String get productReportMismatch => 'Nie zgadza się z etykietą? Zobacz lub popraw';

  @override
  String get clipScreenTitle => 'Przepis z przeglądarki';

  @override
  String get clipChooseCookbookTitle => 'Do której książki kucharskiej?';

  @override
  String get clipChooseCookbookMessage => 'Wybierz książkę kucharską dla przepisu z przeglądarki.';

  @override
  String get clipNoCookbook => 'Nie ma książki kucharskiej, w której można zapisać przepis. Utwórz ją, a potem zapisz przepis ponownie.';

  @override
  String get webClipperGuideTitle => 'Web Clipper';

  @override
  String get webClipperGuideSubtitle => 'Zapisuj przepisy z Chrome, Edge, Brave lub Firefox jednym kliknięciem';

  @override
  String get webClipperStep1Title => 'Dodaj rozszerzenie';

  @override
  String get webClipperStep1Desc => 'Zainstaluj Recipe Spellbook Web Clipper w Chrome, Edge, Brave lub Firefox na komputerze.';

  @override
  String get webClipperStep2Title => 'Otwórz przepis';

  @override
  String get webClipperStep2Desc => 'Przejdź w tej przeglądarce na dowolną stronę z przepisem.';

  @override
  String get webClipperStep3Title => 'Kliknij Save';

  @override
  String get webClipperStep3Desc => 'Kliknij przycisk Recipe Spellbook na pasku narzędzi, a potem Save. Możesz też kliknąć stronę prawym przyciskiem myszy i wybrać „Save to Recipe Spellbook”.';

  @override
  String get webClipperStep4Title => 'Sprawdź i zapisz';

  @override
  String get webClipperStep4Desc => 'Pozwól przeglądarce otworzyć Recipe Spellbook, wybierz książkę kucharską i zapisz przepis z podglądu.';

  @override
  String get webClipperTip => 'Działa z aplikacją Recipe Spellbook dla Windows i Mac. Rozszerzenie odczytuje stronę tylko po kliknięciu i niczego nie wysyła na żaden serwer.';

  @override
  String get webClipperGetExtension => 'Pobierz rozszerzenie';

  @override
  String get videoImportFromDescription => 'Z opisu filmu';

  @override
  String get videoImportFromCaptions => 'Z napisów';

  @override
  String get videoImportCheckText => 'Odczytano z tekstu filmu. Sprawdź składniki i kroki przed zapisaniem.';

  @override
  String get videoImportNoRecipeTitle => 'Nie znaleziono spisanego przepisu';

  @override
  String get videoImportNoRecipeBody => 'Opis filmu nie zawiera listy składników. Import przez AI może odczytać tekst filmu i zamienić go w przepis.';

  @override
  String get videoImportUseAi => 'Użyj importu przez AI';

  @override
  String get videoImportNoRecipe => 'Nie znaleziono przepisu w opisie ani w napisach tego filmu.';

  @override
  String get videoImportUnavailable => 'Ten film jest prywatny, usunięty lub niedostępny.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform ogranicza teraz liczbę zapytań. Spróbuj ponownie za kilka minut.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'Nie udało się połączyć z $platform. Sprawdź połączenie z internetem i spróbuj ponownie.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform zbyt długo nie odpowiada. Spróbuj ponownie.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform nie pozwolił aplikacji odczytać tego filmu. Skopiuj opis, a potem użyj opcji Wklej tekst.';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram nie udostępnił opisu tego posta. Otwórz post, skopiuj opis, a potem użyj opcji Wklej tekst.';

  @override
  String get videoImportUnreadable => 'Nie udało się odczytać strony tego filmu. Spróbuj później albo skopiuj opis i użyj opcji Wklej tekst.';

  @override
  String get aiVideoTextIncluded => 'Tekst filmu jest kopiowany razem z promptem. Wklej oba do czatu z AI, a potem wklej odpowiedź poniżej.';

  @override
  String get plannedServingsHeading => 'Dla ilu osób';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count osoby',
      many: '$count osób',
      few: '$count osoby',
      one: '$count osoba',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Porcje z przepisu';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'Według przepisu: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'Dla $count';
  }

  @override
  String get plannedServingsSaveUsual => 'Zapisz jako zwykłą liczbę';

  @override
  String get plannedServingsUsual => 'Zwykła liczba';

  @override
  String get plannedServingsFewer => 'Mniej osób';

  @override
  String get plannedServingsMore => 'Więcej osób';

  @override
  String get settingsHouseholdServings => 'Liczba domowników';

  @override
  String get settingsHouseholdServingsUnset => 'Porcje z każdego przepisu';

  @override
  String get settingsHouseholdServingsHint => 'Nowe posiłki w planerze zaczynają się od tej liczby osób, a listy zakupów dopasowują się do niej.';

  @override
  String get cookbookUpdateAvailable => 'Dostępna aktualizacja';

  @override
  String get cookbookUpdateBannerBody => 'Twórca zmienił tę książkę kucharską od czasu jej pobrania.';

  @override
  String get cookbookUpdateReview => 'Przejrzyj';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return 'Zaktualizuj „$name”';
  }

  @override
  String get cookbookUpdateChecking => 'Sprawdzanie zmian…';

  @override
  String get cookbookUpdateLoadFailed => 'Nie udało się wczytać aktualizacji. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get cookbookUpdateUpToDate => 'Ta książka kucharska jest już aktualna.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nowego przepisu',
      many: '$count nowych przepisów',
      few: '$count nowe przepisy',
      one: '1 nowy przepis',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zmienionego przepisu',
      many: '$count zmienionych przepisów',
      few: '$count zmienione przepisy',
      one: '1 zmieniony przepis',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu usuniętego przez twórcę',
      many: '$count przepisów usuniętych przez twórcę',
      few: '$count przepisy usunięte przez twórcę',
      one: '1 przepis usunięty przez twórcę',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'Nowy tytuł lub opis od twórcy';

  @override
  String get cookbookUpdateWillUpdate => 'Zostanie zaktualizowany do nowej wersji';

  @override
  String get cookbookUpdateYoursDiffers => 'Twoja kopia ma własne zmiany';

  @override
  String get cookbookUpdateKeepMine => 'Zachowaj moją';

  @override
  String get cookbookUpdateUseNew => 'Użyj nowej wersji';

  @override
  String get cookbookUpdateRemovedHint => 'Zaznacz te, które mają trafić do kosza. Pozostałe zostaną w Twojej książce kucharskiej.';

  @override
  String get cookbookUpdateApply => 'Zaktualizuj książkę';

  @override
  String get cookbookUpdateSkip => 'Pomiń tę aktualizację';

  @override
  String get cookbookUpdateApplying => 'Aktualizowanie książki kucharskiej…';

  @override
  String cookbookUpdateDone(String name) {
    return 'Książka „$name” jest aktualna';
  }

  @override
  String get cookbookUpdateFailed => 'Nie udało się zapisać aktualizacji. W Twojej książce kucharskiej nic się nie zmieniło.';

  @override
  String get widgetTodaysMealsTitle => 'Dzisiejsze posiłki';

  @override
  String get widgetTodaysMealsEmpty => 'Nic nie zaplanowano na dziś';

  @override
  String get widgetTodaysMealsDescription => 'Posiłki zaplanowane na dziś. Stuknij posiłek, aby otworzyć przepis.';

  @override
  String get widgetShoppingListTitle => 'Lista zakupów';

  @override
  String get widgetShoppingListEmpty => 'Twoja lista jest pusta';

  @override
  String get widgetShoppingListDescription => 'Co jeszcze zostało do kupienia z Twojej listy zakupów.';

  @override
  String get pantryCookTitle => 'Co mogę ugotować?';

  @override
  String get pantryCookHomeEmpty => 'Dodaj to, co masz w spiżarni, i zobacz, które przepisy możesz ugotować';

  @override
  String get pantryCookHomeSetUp => 'Dodaj produkty';

  @override
  String get pantryCookHomeOpen => 'Zobacz przepisy';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gotowego od razu',
      many: '$count gotowych od razu',
      few: '$count gotowe od razu',
      one: '1 gotowy od razu',
      zero: 'Nic jeszcze nie jest gotowe',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W $count brakuje 1 lub 2 rzeczy',
      many: 'W $count brakuje 1 lub 2 rzeczy',
      few: 'W $count brakuje 1 lub 2 rzeczy',
      one: 'W 1 brakuje 1 lub 2 rzeczy',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produktu w spiżarni',
      many: '$count produktów w spiżarni',
      few: '$count produkty w spiżarni',
      one: '1 produkt w spiżarni',
      zero: 'Twoja spiżarnia jest pusta',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa ich $count przepisu',
      many: 'Używa ich $count przepisów',
      few: 'Używają ich $count przepisy',
      one: 'Używa ich 1 przepis',
      zero: 'Żaden przepis ich jeszcze nie używa',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Edytuj spiżarnię';

  @override
  String get pantryCookEmptyTitle => 'Co masz w spiżarni?';

  @override
  String get pantryCookEmptyBody => 'Dodaj to, co masz pod ręką, i zobacz, które przepisy możesz ugotować od razu i czego brakuje do pozostałych.';

  @override
  String get pantryCookFilterAll => 'Wszystkie';

  @override
  String get pantryCookFilterReady => 'Gotowe od razu';

  @override
  String get pantryCookFilterFew => 'Brakuje 1 do 2';

  @override
  String get pantryCookAllCourses => 'Wszystkie dania';

  @override
  String get pantryCookAllCookbooks => 'Wszystkie książki kucharskie';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count z $total';
  }

  @override
  String get pantryCookNoResults => 'Żaden przepis nie korzysta jeszcze ze spiżarni';

  @override
  String get pantryCookNoResultsHint => 'Dodaj jeszcze kilka rzeczy, które masz, aby zobaczyć tu przepisy.';

  @override
  String get pantryCookNoFilterResults => 'Brak przepisów pasujących do tych filtrów';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered z $total w spiżarni';
  }

  @override
  String get pantryCookMissingLabel => 'Brakuje:';

  @override
  String pantryCookHaveIt(String item) {
    return 'Masz $item? Dotknij, aby dodać do spiżarni';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return '+$count więcej';
  }

  @override
  String get pantryCookAddMissing => 'Dodaj brakujące';

  @override
  String get pantryCookAddMissingTooltip => 'Dodaj brakujące do listy zakupów';

  @override
  String pantryCookAddedToPantry(String item) {
    return 'Dodano $item do spiżarni';
  }

  @override
  String get pantryCookRecentlyBought => 'Ostatnio kupione';

  @override
  String get pantryCookAddAll => 'Dodaj wszystko';

  @override
  String get pantryCookAlwaysHave => 'Zawsze w domu';

  @override
  String get pantryCookAlwaysHaveHint => 'Nie liczą się w żadnym przepisie, więc nigdy nie są oznaczane jako brakujące.';

  @override
  String get pantryCookAddBasicHint => 'Dodaj podstawowy produkt';

  @override
  String get pantryCookPaletteSubtitle => 'Przepisy, które ugotujesz z tego, co masz';

  @override
  String get pantryCookSeeRecipes => 'Zobacz, co możesz ugotować';

  @override
  String get dinnerTitle => 'Co na kolację?';

  @override
  String get dinnerShowOthers => 'Pokaż inne';

  @override
  String get dinnerPlannerSuggestions => 'Propozycje';

  @override
  String get dinnerReasonAllInPantry => 'Wszystko jest w spiżarni';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Ulubiony, nierobiony od $weeks tygodnia',
      many: 'Ulubiony, nierobiony od $weeks tygodni',
      few: 'Ulubiony, nierobiony od $weeks tygodni',
      one: 'Ulubiony, nierobiony od 1 tygodnia',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'Jeden z ulubionych';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Do kupienia tylko $count rzeczy',
      many: 'Do kupienia tylko $count rzeczy',
      few: 'Do kupienia tylko $count rzeczy',
      one: 'Do kupienia tylko 1 rzecz',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Szybko: $minutes min';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Ostatnio robiony $weeks tygodnia temu',
      many: 'Ostatnio robiony $weeks tygodni temu',
      few: 'Ostatnio robiony $weeks tygodnie temu',
      one: 'Ostatnio robiony tydzień temu',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Nieotwierany od $weeks tygodnia',
      many: 'Nieotwierany od $weeks tygodni',
      few: 'Nieotwierany od $weeks tygodni',
      one: 'Nieotwierany od tygodnia',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Ocena: $stars gwiazdki',
      many: 'Ocena: $stars gwiazdek',
      few: 'Ocena: $stars gwiazdki',
      one: 'Ocena: 1 gwiazdka',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Jeszcze nie wypróbowany';

  @override
  String get dinnerReasonFromLibrary => 'Z twoich książek kucharskich';

  @override
  String get pantryNowTitle => 'Teraz w domu';

  @override
  String get pantryNowHint => 'To, co masz teraz. Po zakupach wyczyść listę i dodaj to, co kupiłeś.';

  @override
  String get pantryClearNow => 'Wyczyść wszystko';

  @override
  String get pantryClearNowTitle => 'Wyczyścić wszystko, co jest teraz w domu?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Usunie to $count produktu. Lista Zawsze w domu zostaje.',
      many: 'Usunie to $count produktów. Lista Zawsze w domu zostaje.',
      few: 'Usunie to $count produkty. Lista Zawsze w domu zostaje.',
      one: 'Usunie to 1 produkt. Lista Zawsze w domu zostaje.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count dnia temu',
      many: 'Dodano $count dni temu',
      few: 'Dodano $count dni temu',
      one: 'Dodano wczoraj',
      zero: 'Dodano dziś',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count tygodnia temu',
      many: 'Dodano $count tygodni temu',
      few: 'Dodano $count tygodnie temu',
      one: 'Dodano tydzień temu',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zamrożono $count dnia temu',
      many: 'Zamrożono $count dni temu',
      few: 'Zamrożono $count dni temu',
      one: 'Zamrożono wczoraj',
      zero: 'Zamrożono dziś',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zamrożono $count tygodnia temu',
      many: 'Zamrożono $count tygodni temu',
      few: 'Zamrożono $count tygodnie temu',
      one: 'Zamrożono tydzień temu',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'Włóż do zamrażarki';

  @override
  String get pantryTakeOutOfFreezer => 'Wyjmij z zamrażarki';

  @override
  String get pantryMakeAlwaysHave => 'Przenieś do Zawsze w domu';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return 'Przeniesiono $item do Zawsze w domu';
  }

  @override
  String get pantryFreezerSection => 'Zamrażarka';

  @override
  String get pantryStillHaveTitle => 'Nadal to masz?';

  @override
  String get pantryStillHaveHint => 'Te produkty pewnie się skończyły albo zepsuły. Zostaw to, co jeszcze masz.';

  @override
  String get pantryKeep => 'Zostaw';

  @override
  String get pantryRemoveThese => 'Usuń te';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produktu do sprawdzenia',
      many: '$count produktów do sprawdzenia',
      few: '$count produkty do sprawdzenia',
      one: '1 produkt do sprawdzenia',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Dodaj popularne składniki';

  @override
  String get pantryCommonTitle => 'Popularne składniki';

  @override
  String get pantryCommonHint => 'Zaznacz, co masz w kuchni, i dodaj wszystko naraz.';

  @override
  String get pantryCommonAlwaysHint => 'Zawsze w domu: nigdy nie liczy się jako brakujące. Najlepsze dla mąki, przypraw i olejów.';

  @override
  String get pantryCommonNowHint => 'Teraz w domu: liczy się, dopóki się nie skończy. Najlepsze dla świeżych produktów.';

  @override
  String get pantryCommonSelectAll => 'Zaznacz wszystko';

  @override
  String get pantryCommonSelectNone => 'Odznacz wszystko';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodaj $count składnika',
      many: 'Dodaj $count składników',
      few: 'Dodaj $count składniki',
      one: 'Dodaj 1 składnik',
      zero: 'Dodaj',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count składnika',
      many: 'Dodano $count składników',
      few: 'Dodano $count składniki',
      one: 'Dodano 1 składnik',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Mąka i pieczenie';

  @override
  String get pantryPackSpices => 'Przyprawy';

  @override
  String get pantryPackHerbs => 'Suszone zioła';

  @override
  String get pantryPackOils => 'Oleje i octy';

  @override
  String get pantryPackSauces => 'Sosy i dodatki';

  @override
  String get pantryPackGrains => 'Ryż, kasze i makaron';

  @override
  String get pantryPackCanned => 'Puszki i buliony';

  @override
  String get pantryPackFridge => 'Podstawy z lodówki';

  @override
  String get pantryPackFresh => 'Świeże podstawy';

  @override
  String get pantryMoveToNow => 'Przenieś do Teraz w domu';

  @override
  String get moreKitchen => 'Kuchnia';

  @override
  String get moreMyPantrySubtitle => 'To, co masz teraz i zawsze w domu';

  @override
  String get faqPantryTitle => 'Jak korzystać ze spiżarni';

  @override
  String get faqPantrySubtitle => 'Śledź, co masz, i zobacz, co możesz ugotować';

  @override
  String get faqPantryStep1Title => 'Otwórz spiżarnię';

  @override
  String get faqPantryStep1Desc => 'Stuknij Więcej na dole ekranu, a potem Moja spiżarnia. Co mogę ugotować? jest tuż nad nią, a także na ekranie głównym.';

  @override
  String get faqPantryStep2Title => 'Dodaj to, co masz';

  @override
  String get faqPantryStep2Desc => 'Wpisz, co masz, i stuknij ptaszek. Kilka rzeczy naraz dodasz po przecinku, na przykład jajka, mleko, masło.';

  @override
  String get faqPantryStep3Title => 'Dodaj popularne składniki';

  @override
  String get faqPantryStep3Desc => 'Stuknij Dodaj popularne składniki i zaznacz, co masz, albo stuknij Zaznacz wszystko dla całej grupy. Wybierz Zawsze w domu dla tego, co rzadko się kończy, jak mąka i przyprawy, albo Teraz w domu dla świeżych produktów.';

  @override
  String get faqPantryStep4Title => 'Teraz w domu i Zawsze w domu';

  @override
  String get faqPantryStep4Desc => 'Teraz w domu to to, co masz w tym tygodniu, z dniem dodania. Stuknij pinezkę, aby przenieść produkt do Zawsze w domu, albo płatek śniegu, gdy trafia do zamrażarki.';

  @override
  String get faqPantryStep4Tip => 'To, co jest w Zawsze w domu, nigdy nie liczy się jako brakujące, więc przepisy z tym produktem mogą być gotowe.';

  @override
  String get faqPantryStep5Title => 'Po zakupach';

  @override
  String get faqPantryStep5Desc => 'Stuknij Wyczyść wszystko i odpowiedz Tak, a potem dodaj to, co kupiłeś. Lista Zawsze w domu zostaje bez zmian.';

  @override
  String get faqPantryStep6Title => 'Nadal to masz?';

  @override
  String get faqPantryStep6Desc => 'Po pewnym czasie aplikacja pyta o świeże produkty: po około 3 dniach o mięso, po tygodniu o większość warzyw. Stuknij Zostaw, jeśli nadal to masz, albo usuń. Mrożonki wytrzymują około 6 miesięcy.';

  @override
  String get faqPantryStep7Title => 'Zobacz, co możesz ugotować';

  @override
  String get faqPantryStep7Desc => 'Co mogę ugotować? pokazuje Twoje przepisy, najpierw te, które możesz zrobić od razu. Stuknij Dodaj brakujące, aby dopisać je do listy zakupów.';

  @override
  String get faqPantryQTitle => 'Czym różni się Teraz w domu od Zawsze w domu?';

  @override
  String get faqPantryQSubtitle => 'Dwie listy w Twojej spiżarni';

  @override
  String get faqPantryQAnswer => 'Teraz w domu to jedzenie, które się zużywa, jak mleko, jajka i mięso. Aplikacja pyta o nie po pewnym czasie, a po zakupach możesz wszystko wyczyścić. Zawsze w domu to rzeczy, które rzadko się kończą, jak sól, mąka, przyprawy i olej. Nigdy nie liczą się jako brakujące i nigdy nie są czyszczone.';

  @override
  String get pantryHowItWorks => 'Jak to działa';

  @override
  String get shoppingPutAway => 'Odłóż';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Odłożono $count produktu do spiżarni',
      many: 'Odłożono $count produktów do spiżarni',
      few: 'Odłożono $count produkty do spiżarni',
      one: 'Odłożono 1 produkt do spiżarni',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Usuń z listy';

  @override
  String get shoppingPutAwayNothing => 'Nic z zaznaczonych nie trafia do spiżarni';

  @override
  String get guidesTipTitle => 'Pierwszy raz tutaj?';

  @override
  String get guidesTipBody => 'Krótkie poradniki z obrazkami pokazują, jak wszystko działa.';

  @override
  String get guidesTipOpen => 'Zobacz poradniki';

  @override
  String get faqPlanTitle => 'Jak zaplanować tydzień i zrobić zakupy';

  @override
  String get faqPlanSubtitle => 'Planuj posiłki, twórz listę zakupów, odkładaj zakupy';

  @override
  String get faqPlanStep1Title => 'Otwórz Planer';

  @override
  String get faqPlanStep1Desc => 'Stuknij Planer na dole. Wybierz dzień u góry i stuknij Dodaj posiłek.';

  @override
  String get faqPlanStep2Title => 'Wybierz posiłek i liczbę osób';

  @override
  String get faqPlanStep2Desc => 'Wybierz śniadanie, obiad lub kolację i dla ilu osób gotujesz, a potem stuknij przepis. Lista zakupów dopasowuje się do liczby osób.';

  @override
  String get faqPlanStep3Title => 'Twój tydzień w skrócie';

  @override
  String get faqPlanStep3Desc => 'Zaplanowane posiłki widać przy ich dniu z liczbą porcji. Stuknij, aby otworzyć przepis.';

  @override
  String get faqPlanStep4Title => 'Zrób listę zakupów';

  @override
  String get faqPlanStep4Desc => 'Stuknij Zakupy. Widać wszystko, czego potrzebują przepisy, a to, co już masz w spiżarni, jest odznaczone. Stuknij Przejrzyj i dodaj.';

  @override
  String get faqPlanStep4Tip => 'Dbaj o aktualną spiżarnię, a lista zakupów sama się skróci.';

  @override
  String get faqPlanStep5Title => 'Zrób zakupy';

  @override
  String get faqPlanStep5Desc => 'Lista jest posortowana według działów. Stuknij kółko obok produktu, gdy jest w koszyku.';

  @override
  String get faqPlanStep6Title => 'Odłóż';

  @override
  String get faqPlanStep6Desc => 'W domu stuknij Odłóż nad zaznaczonymi produktami. Jedzenie trafia do spiżarni z dzisiejszą datą.';

  @override
  String get faqPlanStep7Title => 'Wyczyść listę';

  @override
  String get faqPlanStep7Desc => 'Stuknij Usuń z listy w komunikacie, aby usunąć zaznaczone produkty, albo zrób to później.';

  @override
  String get faqCommTitle => 'Jak pobierać książki kucharskie od społeczności';

  @override
  String get faqCommSubtitle => 'Pobieraj darmowe książki kucharskie i udostępniaj własne';

  @override
  String get faqCommStep1Title => 'Otwórz Społeczność';

  @override
  String get faqCommStep1Desc => 'Stuknij Społeczność na dole, a potem Książki kucharskie, aby zobaczyć całe książki zamiast pojedynczych przepisów.';

  @override
  String get faqCommStep2Title => 'Pobierz książkę';

  @override
  String get faqCommStep2Desc => 'Otwórz książkę i stuknij Pobierz wszystkie przepisy. Stuknij Wybierz poszczególne przepisy, jeśli chcesz tylko kilka.';

  @override
  String get faqCommStep2Tip => 'Gdy autor ulepszy pobraną przez Ciebie książkę, aplikacja zaproponuje nową wersję i zachowa Twoje zmiany.';

  @override
  String get faqCommStep3Title => 'Wybierz, gdzie trafi';

  @override
  String get faqCommStep3Desc => 'Stuknij strzałkę obok pobierania, aby zapisać ją jako Nową książkę kucharską lub dodać do Istniejącej książki kucharskiej.';

  @override
  String get faqCommStep4Title => 'Obejrzyj przed pobraniem';

  @override
  String get faqCommStep4Desc => 'Stuknij przepis, aby szybko go obejrzeć, albo Zobacz pełny przepis, aby zobaczyć całość.';

  @override
  String get faqCommStep5Title => 'Udostępnij własne';

  @override
  String get faqCommStep5Desc => 'Stuknij Opublikuj, aby udostępnić wszystkim swoją książkę lub przepis. Musisz być zalogowany.';

  @override
  String get bulkNutritionAction => 'Oblicz wartości odżywcze';

  @override
  String get bulkNutritionCookbookSubtitle => 'Uzupełnij wartości odżywcze przepisów w tej książce';

  @override
  String get bulkNutritionAllCookbooks => 'Wszystkie twoje książki kucharskie';

  @override
  String get bulkNutritionLibraryTitle => 'Oblicz wartości odżywcze wszystkich przepisów';

  @override
  String get bulkNutritionLibrarySubtitle => 'Uzupełnij wartości odżywcze we wszystkich książkach kucharskich';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu nie ma jeszcze wartości odżywczych',
      many: '$count przepisów nie ma jeszcze wartości odżywczych',
      few: '$count przepisy nie mają jeszcze wartości odżywczych',
      one: '1 przepis nie ma jeszcze wartości odżywczych',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu ma już wartości odżywcze',
      many: '$count przepisów ma już wartości odżywcze',
      few: '$count przepisy mają już wartości odżywcze',
      one: '1 przepis ma już wartości odżywcze',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W tym $count z wartościami wpisanymi ręcznie lub dołączonymi do przepisu',
      many: 'W tym $count z wartościami wpisanymi ręcznie lub dołączonymi do przepisu',
      few: 'W tym $count z wartościami wpisanymi ręcznie lub dołączonymi do przepisu',
      one: 'W tym 1 z wartościami wpisanymi ręcznie lub dołączonymi do przepisu',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'Brak przepisów do obliczenia.';

  @override
  String get bulkNutritionOnlyMissing => 'Tylko przepisy bez wartości odżywczych';

  @override
  String get bulkNutritionOnlyMissingHint => 'Istniejące wartości pozostają bez zmian.';

  @override
  String get bulkNutritionAll => 'Wszystkie przepisy';

  @override
  String get bulkNutritionAllHint => 'Oblicza każdy przepis od nowa i zastępuje jego wartości odżywcze, także wpisane ręcznie.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Obliczanie przepisu $current z $total';
  }

  @override
  String get bulkNutritionStop => 'Zatrzymaj';

  @override
  String get bulkNutritionStopped => 'Zatrzymano. Przepisy obliczone do tej pory zostały zapisane.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Obliczono $count przepisu',
      many: 'Obliczono $count przepisów',
      few: 'Obliczono $count przepisy',
      one: 'Obliczono 1 przepis',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pominięto $count przepisu',
      many: 'Pominięto $count przepisów',
      few: 'Pominięto $count przepisy',
      one: 'Pominięto 1 przepis',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W tym $count przepisu składowego z innych książek',
      many: 'W tym $count przepisów składowych z innych książek',
      few: 'W tym $count przepisy składowe z innych książek',
      one: 'W tym 1 przepis składowy z innej książki',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'W $count przepisu rozpoznano mniej niż 70% składników',
      many: 'W $count przepisach rozpoznano mniej niż 70% składników',
      few: 'W $count przepisach rozpoznano mniej niż 70% składników',
      one: 'W 1 przepisie rozpoznano mniej niż 70% składników',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się obliczyć $count przepisu',
      many: 'Nie udało się obliczyć $count przepisów',
      few: 'Nie udało się obliczyć $count przepisów',
      one: 'Nie udało się obliczyć 1 przepisu',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'Brak składników';

  @override
  String get bulkNutritionNoMatch => 'Nie rozpoznano żadnego składnika';

  @override
  String get pressBackAgainToExit => 'Naciśnij ponownie Wstecz, aby wyjść';

  @override
  String get mealPlanNextWeekend => 'W przyszły weekend';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Już w planie posiłków: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'Zobacz pełny przepis';

  @override
  String plannerDateRange(String start, String end) {
    return 'Od $start do $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'Spowoduje to usunięcie wszystkich posiłków zaplanowanych od $start do $end. Tej operacji nie można cofnąć.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ta lista jest udostępniona $count osoby. Jej usunięcie zatrzyma synchronizację u wszystkich.',
      many: 'Ta lista jest udostępniona $count osobom. Jej usunięcie zatrzyma synchronizację u wszystkich.',
      few: 'Ta lista jest udostępniona $count osobom. Jej usunięcie zatrzyma synchronizację u wszystkich.',
      one: 'Ta lista jest udostępniona $count osobie. Jej usunięcie zatrzyma synchronizację u wszystkich.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'Z twojej spiżarni: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Zatrzymaj timer';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Uruchom timer na $duration';
  }

  @override
  String durationSeconds(int count) {
    return '$count s';
  }

  @override
  String get notifChannelCookingTimers => 'Minutniki kuchenne';

  @override
  String get notifChannelCookingTimersDesc => 'Gdy skończy się minutnik w trybie gotowania';

  @override
  String get communityFollowFailed => 'Nie udało się zmienić obserwowanych. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get communityPublishPhotosUnsupported => 'Niektóre zdjęcia mają format, którego to urządzenie nie odczyta (np. HEIC), więc pominięto je w:';

  @override
  String get communityPublishIncludeNotes => 'Dołącz moje notatki';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Publikuje notatki dodane do każdego przepisu. Twoje oceny w gwiazdkach nigdy nie są publikowane.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Każda dostaje przepisy ze swojej książki na tym urządzeniu. Zdjęcia trafiają tylko do tych opublikowanych ze zdjęciami, a Twoje notatki tylko tam, gdzie je dołączono. Oceny i pobrania zostają zachowane.';

  @override
  String get communityRepublishDetailsNotSaved => 'Przepisy zostały zaktualizowane, ale nowy tytuł, opis lub tagi nie zostały zapisane. Spróbuj ponownie w sekcji Moje publikacje.';

  @override
  String get communityRepublishDetailsUnavailable => 'Nie udało się wczytać tytułu, opisu i tagów publikacji, więc pozostaną bez zmian. Przepisy zostaną mimo to zaktualizowane.';

  @override
  String get communitySaveRecipeFailed => 'Nie udało się zapisać przepisu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get communityRecipeNoLongerAvailable => 'Ten przepis nie jest już dostępny w Społeczności.';

  @override
  String get communityLoadFailed => 'Nie udało się wczytać. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get cookbookUpdateSourceGone => 'Ta książka kucharska nie jest już dostępna w Społeczności, więc nie ma czego aktualizować. Twoja kopia pozostaje bez zmian.';

  @override
  String get communityDownloadSelectionChanged => 'Twórca właśnie zmienił tę książkę kucharską. Sprawdź wybór i spróbuj ponownie.';

  @override
  String get communityReportFailed => 'Nie udało się wysłać zgłoszenia. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Link nie zawiera zdjęć ($count), których przesyłanie trwało zbyt długo.',
      many: 'Link nie zawiera $count zdjęć, których przesyłanie trwało zbyt długo.',
      few: 'Link nie zawiera $count zdjęć, których przesyłanie trwało zbyt długo.',
      one: 'Link nie zawiera $count zdjęcia, którego przesyłanie trwało zbyt długo.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'Nie udało się utworzyć linku';

  @override
  String get shareLinkFailedBody => 'Sprawdź połączenie i spróbuj ponownie albo udostępnij przepis jako tekst.';

  @override
  String get shareLinkShareAsText => 'Udostępnij jako tekst';

  @override
  String get shareCookbookTooLarge => 'Ta książka kucharska jest za duża na jednorazowy link. Udostępniaj przepisy pojedynczo albo opublikuj książkę w Społeczności.';

  @override
  String get nutriSheetAmountNotWeighed => 'sprawdź ilość';

  @override
  String get nutriSheetLookupFailed => 'Nie udało się wyszukać';

  @override
  String get fileImportEmpty => 'Ten plik jest pusty.';

  @override
  String get fileImportUnsupported => 'Ten typ pliku nie jest obsługiwany.';

  @override
  String get fileImportNotText => 'Ten plik jest uszkodzony lub nie jest plikiem tekstowym.';

  @override
  String get fileImportRichText => 'Ten dokument nie zawiera tekstu. Zapisz przepis jako zwykły tekst i spróbuj ponownie.';

  @override
  String get fileImportUnknownXml => 'Ten plik XML nie jest eksportem przepisów, który aplikacja potrafi odczytać.';

  @override
  String get fileImportDamagedZip => 'Ten plik ZIP jest uszkodzony lub niekompletny. Wyeksportuj go ponownie i spróbuj jeszcze raz.';

  @override
  String get fileImportOwnBackup => 'To kopia zapasowa Recipe Spellbook. Przywróć ją w Ustawieniach, Importuj dane.';

  @override
  String fileImportDamaged(String app) {
    return 'Ten plik $app jest uszkodzony lub niekompletny. Wyeksportuj go ponownie i spróbuj jeszcze raz.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'Ten plik nie zawiera przepisów z $app.';
  }

  @override
  String get fileImportTooLarge => 'Po rozpakowaniu ten plik jest większy, niż aplikacja może odczytać naraz. Wyeksportuj mniej przepisów naraz i spróbuj ponownie.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, przepis $number';
  }

  @override
  String get aiImportPasteFirst => 'Najpierw wklej lub wczytaj odpowiedź AI.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count przepisu.',
      many: 'Zaimportowano $count przepisów.',
      few: 'Zaimportowano $count przepisy.',
      one: 'Zaimportowano $count przepis.',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Przepis $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'Nie znaleziono przepisów. Odpowiedź musi zawierać co najmniej jeden przepis.';

  @override
  String get aiImportErrInvalidJson => 'To nie jest prawidłowy JSON przepisu. Sprawdź, czy skopiowano całą odpowiedź.';

  @override
  String get aiImportErrCutOff => 'Nawias jest otwarty i nigdy niezamknięty. Odpowiedź mogła zostać ucięta.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '„$field” stoi poza nawiasami przepisu. Może brakuje nawiasu lub cudzysłowu albo to uwaga do usunięcia.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'Nie udało się odczytać bloku $block z $count. Może brakuje nawiasu lub cudzysłowu.';
  }

  @override
  String get aiImportErrMissingTitle => 'Brakuje pola „title”.';

  @override
  String get aiImportErrMissingIngredients => 'Brakuje listy „ingredients”.';

  @override
  String get aiImportErrNoIngredients => 'Lista „ingredients” jest pusta. Przepis potrzebuje co najmniej jednego składnika.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'Składnik $number nie jest prawidłowym obiektem.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'Składnik $number nie ma pola „name”.';
  }

  @override
  String get aiImportErrMissingSteps => 'Brakuje listy „steps”.';

  @override
  String get aiImportErrNoSteps => 'Lista „steps” jest pusta. Przepis potrzebuje co najmniej jednego kroku.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'Krok $number nie jest prawidłowym obiektem.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'Krok $number nie ma pola „instruction”.';
  }

  @override
  String get barcodeDataSource => 'Dane z Open Food Facts (tworzone przez społeczność)';

  @override
  String barcodeDataUpdated(String date) {
    return 'zaktualizowano: $date';
  }

  @override
  String get barcodeRecordIncomplete => 'Ten wpis wygląda na niekompletny. Niektórych danych może brakować lub mogą być nieaktualne.';

  @override
  String get importGuidePopularTag => 'POPULARNE';

  @override
  String get importGuideOpenInApp => 'Otwórz w Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Sprawdź i zaimportuj';

  @override
  String get importGuideExportRecipes => 'Wyeksportuj przepisy';

  @override
  String importGuideOpenApp(String app) {
    return 'Otwórz $app';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Wyeksportuj jako $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Przejdź do $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Otwórz Recipe Spellbook, dotknij +, wybierz „Importuj plik” i wskaż plik $file.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Otwórz $app i przejdź do Ustawień.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Zaloguj się na komputerze do swojej instancji $app.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Zaimportuj wszystkie przepisy z Paprika 3 ze zdjęciami';

  @override
  String get importGuidePaprikaStep1 => 'Otwórz Paprika 3 na urządzeniu. Przejdź do Ustawień lub menu Plik.';

  @override
  String get importGuidePaprikaStep2Title => 'Wyeksportuj wszystkie przepisy';

  @override
  String get importGuidePaprikaStep2 => 'Stuknij „Export” i wybierz „Paprika Export Format” (.paprikarecipes). Powstanie plik ze wszystkimi przepisami i zdjęciami.';

  @override
  String get importGuidePaprikaStep2Tip => 'Na iOS/Androidzie: Ustawienia > Export. Na komputerze: Plik > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Przejrzyj przepisy, odznacz te, których nie chcesz, i stuknij Importuj. Zdjęcia zostaną dołączone automatycznie.';

  @override
  String get importGuideMelaSubtitle => 'Zaimportuj przepisy z menedżera przepisów Mela';

  @override
  String get importGuideMelaStep2 => 'Stuknij „Export” i wybierz eksport wszystkich przepisów. Powstanie plik .melarecipes.';

  @override
  String get importGuideMelaStep2Tip => 'Możesz też udostępniać pojedyncze przepisy jako pliki .melarecipe.';

  @override
  String get importGuideMelaStep4 => 'Przejrzyj i zaimportuj przepisy. Kategorie zostaną zamienione na tagi.';

  @override
  String get importGuideCroutonSubtitle => 'Zaimportuj przepisy z aplikacji Crouton';

  @override
  String get importGuideCroutonStep2Title => 'Wyeksportuj dane';

  @override
  String get importGuideCroutonStep2 => 'Stuknij „Export”, aby utworzyć plik .crumb ze wszystkimi przepisami.';

  @override
  String get importGuideCroutonStep4 => 'Przejrzyj przepisy i zaimportuj je. Sekcje składników zostaną zachowane.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Zaimportuj z Recipe Keeper (ZIP lub HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Otwórz Recipe Keeper i przejdź do Ustawienia > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Wybierz „Export as ZIP” lub „Export as HTML”. Format ZIP zawiera zdjęcia.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'Zalecamy eksport ZIP. Zawiera wszystkie zdjęcia przepisów.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Otwórz Recipe Spellbook, dotknij +, wybierz „Importuj plik” i wskaż plik ZIP / HTML.';

  @override
  String get importGuideRecipeKeeperStep4 => 'Wszystkie przepisy zostaną wykryte automatycznie. Przejrzyj je i zaimportuj ze zdjęciami.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Zaimportuj z eksportu HTML CopyMeThat';

  @override
  String get importGuideCopyMeThatStep1 => 'Zaloguj się na komputerze do CopyMeThat.com.';

  @override
  String get importGuideCopyMeThatStep2 => 'Przejdź do Settings > Export i pobierz plik HTML ze wszystkimi przepisami.';

  @override
  String get importGuideCopyMeThatStep4 => 'Wszystkie przepisy z pliku HTML zostaną odczytane i będą gotowe do importu.';

  @override
  String get importGuideMealieSubtitle => 'Zaimportuj z Mealie, samodzielnie hostowanego menedżera przepisów';

  @override
  String get importGuideMealieStep2 => 'Przejdź do Admin > Backups i utwórz nową kopię. Pobierz eksport JSON.';

  @override
  String get importGuideMealieStep2Tip => 'Pojedyncze przepisy możesz też wyeksportować jako JSON ze strony przepisu.';

  @override
  String get importGuideMealieStep4 => 'Dane przepisów z Mealie są dobrze uporządkowane. Wszystkie pola zostaną dokładnie zaimportowane.';

  @override
  String get importGuideTandoorSubtitle => 'Zaimportuj z Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Przejdź do Admin > Export. Zaznacz przepisy i pobierz je jako JSON.';

  @override
  String get importGuideTandoorStep4 => 'Słowa kluczowe i szczegóły składników zostaną zachowane. Przejrzyj i zaimportuj.';

  @override
  String get importGuideCookmateSubtitle => 'Zaimportuj z eksportu .mcb Cookmate';

  @override
  String get importGuideCookmateStep1 => 'Otwórz Cookmate (dawniej „My CookBook”) i przejdź do Ustawień.';

  @override
  String get importGuideCookmateStep2 => 'Stuknij Export i wybierz format .mcb. Zawiera przepisy i zdjęcia.';

  @override
  String get importGuideCookmateStep4 => 'Wszystkie przepisy zostaną zaimportowane z kategoriami i zdjęciami.';

  @override
  String get importGuidePlanToEatSubtitle => 'Zaimportuj z eksportu CSV Plan to Eat';

  @override
  String get importGuidePlanToEatStep1 => 'Zaloguj się na komputerze do konta Plan to Eat.';

  @override
  String get importGuidePlanToEatStep2 => 'Przejdź do Settings > Export Data i pobierz przepisy jako plik CSV.';

  @override
  String get importGuidePlanToEatStep4 => 'Odczytywane są wszystkie kolumny: tytuł, składniki, sposób przygotowania, tagi, czasy i inne.';

  @override
  String get importGuideMasterCookSubtitle => 'Zaimportuj pliki .mxp z MasterCook';

  @override
  String get importGuideMasterCookStep1 => 'Otwórz MasterCook i zaznacz przepisy do eksportu.';

  @override
  String get importGuideMasterCookStep2 => 'Przejdź do Plik > Export i wybierz format .mxp.';

  @override
  String get importGuideMasterCookStep4 => 'Format o stałej szerokości jest odczytywany automatycznie. Przejrzyj i zaimportuj przepisy.';

  @override
  String get importGuideMealMasterSubtitle => 'Zaimportuj pliki .mmf z Meal-Master';

  @override
  String get importGuideMealMasterStep1Title => 'Znajdź swoje pliki';

  @override
  String get importGuideMealMasterStep1 => 'Znajdź na komputerze pliki .mmf lub .mk z Meal-Master.';

  @override
  String get importGuideMealMasterStep2Tip => 'Jeden plik Meal-Master może zawierać setki przepisów.';

  @override
  String get importGuideMealMasterStep3 => 'Wszystkie przepisy z pliku zostaną odczytane. Składniki w dwóch kolumnach są obsługiwane.';

  @override
  String get importGuideCooklangSubtitle => 'Zaimportuj pliki przepisów Cooklang .cook';

  @override
  String get importGuideCooklangStep1Title => 'Znajdź pliki .cook';

  @override
  String get importGuideCooklangStep1 => 'Znajdź pliki przepisów Cooklang. To zwykłe pliki tekstowe z rozszerzeniem .cook.';

  @override
  String get importGuideCooklangStep2Tip => 'Znaczniki Cooklang (@składniki, #naczynia, ~minutniki) są odczytywane automatycznie.';

  @override
  String get importGuideCooklangStep3 => 'Składniki zostaną wyodrębnione ze znaczników, a kroki zapisane jako czytelny tekst.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Zaimportuj pliki .fdx z Living Cookbook';

  @override
  String get importGuideLivingCookbookStep1 => 'Otwórz Living Cookbook i przejdź do Plik > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Wybierz format FDX (Food Data Exchange) i wyeksportuj przepisy.';

  @override
  String get importGuideLivingCookbookStep4 => 'Dane XML zostaną zamienione na uporządkowane przepisy ze składnikami i krokami.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Zaimportuj z eksportu JSON Samsung Food';

  @override
  String get importGuideSamsungFoodStep1Title => 'Poproś o swoje dane';

  @override
  String get importGuideSamsungFoodStep1 => 'Otwórz aplikację lub stronę Samsung Food i przejdź do Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Pobierz eksport';

  @override
  String get importGuideSamsungFoodStep2 => 'Otrzymasz link do pobrania (może to chwilę potrwać). Pobierz plik JSON.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'Jeśli wcześniej korzystałeś z Whisk, format jest taki sam.';

  @override
  String get importGuideSamsungFoodStep4 => 'Dane przepisów z Samsung Food zostaną odczytane i będą gotowe do importu.';

  @override
  String get communityPublishDailyLimitReached => 'Osiągnięto dzisiejszy limit przesyłania zdjęć. Spróbuj jutro.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Serwer nie zachował $count zdjęcia, więc je pominięto. Zostaną wysłane ponownie przy następnej aktualizacji.',
      many: 'Serwer nie zachował $count zdjęć, więc je pominięto. Zostaną wysłane ponownie przy następnej aktualizacji.',
      few: 'Serwer nie zachował $count zdjęć, więc je pominięto. Zostaną wysłane ponownie przy następnej aktualizacji.',
      one: 'Serwer nie zachował $count zdjęcia, więc je pominięto. Zostanie wysłane ponownie przy następnej aktualizacji.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'Nie wybrano pliku.';

  @override
  String get backupRestoreTooLarge => 'Po rozpakowaniu ta kopia zapasowa przekracza możliwości aplikacji, więc nic nie zaimportowano. Może być uszkodzona.';

  @override
  String get backupRestoreNothing => 'Nie ma nic do zaimportowania.';

  @override
  String backupRestoreImported(String items) {
    return 'Zaimportowano: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count książki kucharskiej',
      many: '$count książek kucharskich',
      few: '$count książki kucharskie',
      one: '$count książka kucharska',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count przepisu',
      many: '$count przepisów',
      few: '$count przepisy',
      one: '$count przepis',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count listy zakupów',
      many: '$count list zakupów',
      few: '$count listy zakupów',
      one: '$count lista zakupów',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zaplanowanego posiłku',
      many: '$count zaplanowanych posiłków',
      few: '$count zaplanowane posiłki',
      one: '$count zaplanowany posiłek',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tagu',
      many: '$count tagów',
      few: '$count tagi',
      one: '$count tag',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '(pominięto $count duplikatu)',
      many: '(pominięto $count duplikatów)',
      few: '(pominięto $count duplikaty)',
      one: '(pominięto $count duplikat)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Eksport Recipe Spellbook ($count przepisu)',
      many: 'Eksport Recipe Spellbook ($count przepisów)',
      few: 'Eksport Recipe Spellbook ($count przepisy)',
      one: 'Eksport Recipe Spellbook ($count przepis)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Nieprzetworzone';

  @override
  String get barcodeNovaProcessedIngredients => 'Przetworzone składniki';

  @override
  String get barcodeNovaProcessedFood => 'Żywność przetworzona';

  @override
  String get barcodeNovaUltraProcessed => 'Wysoko przetworzone';

  @override
  String get barcodeScoreUnknown => 'Nieznane';

  @override
  String get barcodeNutriScoreExcellent => 'Doskonały';

  @override
  String get barcodeNutriScoreGood => 'Dobry';

  @override
  String get barcodeNutriScoreAverage => 'Przeciętny';

  @override
  String get barcodeNutriScorePoor => 'Słaby';

  @override
  String get barcodeNutriScoreBad => 'Zły';

  @override
  String get barcodeAdditives => 'Dodatki do żywności';

  @override
  String barcodeAdditivesFound(int count) {
    return 'Znaleziono: $count';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return 'Uwaga: $count';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return 'Umiarkowane: $count';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'Brak w bazie danych';

  @override
  String get shoppingSharedCanTick => 'Lista udostępniona: możesz odhaczać pozycje, ale nie możesz ich dodawać ani usuwać';

  @override
  String get shoppingSharedViewOnly => 'Lista udostępniona: tylko do odczytu';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zaimportowano $count pozycji',
      many: 'Zaimportowano $count pozycji',
      few: 'Zaimportowano $count pozycje',
      one: 'Zaimportowano $count pozycję',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'Ten plik nie jest eksportem listy zakupów z Recipe Spellbook.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts i ponad 1500 innych sklepów';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter i inne';

  @override
  String get webImportBlocked => 'Strona zablokowała nasze żądanie. Zamiast tego skopiuj tekst przepisu i wklej go.';

  @override
  String get webImportRateLimited => 'Strona na razie odrzuca żądania. Spróbuj ponownie za minutę.';

  @override
  String webImportSiteError(int code) {
    return 'Strona ma teraz problemy (HTTP $code). Spróbuj ponownie później.';
  }

  @override
  String webImportHttpError(int code) {
    return 'Nie udało się wczytać strony (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'Nie znaleziono przepisu: ten link to plik PDF, a nie strona internetowa.',
        'image': 'Nie znaleziono przepisu: ten link to obraz, a nie strona internetowa.',
        'video': 'Nie znaleziono przepisu: ten link to film, a nie strona internetowa.',
        'audio': 'Nie znaleziono przepisu: ten link to plik audio, a nie strona internetowa.',
        'zip': 'Nie znaleziono przepisu: ten link to plik ZIP, a nie strona internetowa.',
        'other': 'Nie znaleziono przepisu: ten link to plik, a nie strona internetowa.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'Nie znaleziono przepisu: ta strona jest za duża, by ją odczytać.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'Ta strona używa kodowania tekstu ($charset), którego aplikacja nie potrafi odczytać.';
  }

  @override
  String get webImportNoRecipeInVideo => 'W opisie tego filmu nie znaleziono przepisu.';

  @override
  String get webImportTimedOut => 'Strona odpowiadała zbyt długo. Spróbuj ponownie później.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'Opcjonalnie: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Używa ich $count przepisu z książki $cookbook',
      many: 'Używa ich $count przepisów z książki $cookbook',
      few: 'Używają ich $count przepisy z książki $cookbook',
      one: 'Używa ich $count przepis z książki $cookbook',
      zero: 'Żaden przepis z książki $cookbook ich jeszcze nie używa',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Ekran główny';

  @override
  String get settingsHomeScreenSubtitle => 'Wybierz, co widać na stronie głównej';

  @override
  String get homeSettingsIntro => 'Wyłącz to, czego nie używasz, aby strona główna była uporządkowana. Powitanie, pasek wyszukiwania i przycisk dodawania zostają zawsze.';

  @override
  String get homeSettingsGroupPlanning => 'Planowanie';

  @override
  String get homeSettingsGroupTips => 'Wskazówki i przypomnienia';

  @override
  String get homeSectionLibraryChips => 'Skróty do przepisów';

  @override
  String get homeSectionLibraryChipsDesc => 'Wszystkie przepisy, Ulubione i Książki kucharskie pod paskiem wyszukiwania';

  @override
  String get homeSectionNextSevenDaysDesc => 'Posiłki zaplanowane na najbliższy tydzień';

  @override
  String get homeSectionShoppingList => 'Lista zakupów';

  @override
  String get homeSectionShoppingListDesc => 'Ile jeszcze trzeba kupić';

  @override
  String get homeSectionWhatCanIMakeDesc => 'Ile przepisów pokrywa twoja spiżarnia';

  @override
  String get homeSectionDinnerDesc => 'Kilka pomysłów na kolację, każdy z powodem';

  @override
  String get homeSectionJumpBackInDesc => 'Dzisiejsze posiłki, przypięte i ostatnio oglądane przepisy';

  @override
  String get homeSectionFavoritesDesc => 'Twoje ulubione przepisy w jednym rzędzie';

  @override
  String get homeSectionBrowse => 'Dania i kategorie';

  @override
  String get homeSectionBrowseDesc => 'Przeglądaj książkę według dań i kategorii';

  @override
  String get homeSectionCookbooksDesc => 'Półka z książkami kucharskimi, przełączanie jednym dotknięciem';

  @override
  String get homeSectionCravingDesc => 'Podsuwa przepis na to, na co masz ochotę';

  @override
  String get homeSectionGuides => 'Wskazówka o przewodnikach';

  @override
  String get homeSectionGuidesDesc => 'Pierwszy raz tutaj? Karta z przewodnikami, dopóki jej nie zamkniesz';

  @override
  String get homeSectionBackup => 'Przypomnienie o kopii zapasowej';

  @override
  String get homeSectionBackupDesc => 'Przypomnienie, gdy synchronizacja w chmurze jest wyłączona, a przepisy nie mają kopii zapasowej';

  @override
  String get homeSectionCookbookUpdates => 'Aktualizacje książek';

  @override
  String get homeSectionCookbookUpdatesDesc => 'Powiadomienie, gdy książka ze Społeczności ma aktualizację';

  @override
  String get homeJumpBackInMeals => 'Posiłki zaplanowane na dziś';

  @override
  String get homeJumpBackInPinned => 'Przypięte przepisy';

  @override
  String get homeJumpBackInRecent => 'Ostatnio oglądane przepisy';

  @override
  String get homeJumpBackInRecentCount => 'Ile ostatnio oglądanych pokazać';

  @override
  String get homeEditHomeScreen => 'Edytuj ekran główny';

  @override
  String get homeAllSectionsHidden => 'Wszystkie sekcje strony głównej są wyłączone.';

  @override
  String get cookbookPdfAction => 'Drukuj lub zapisz jako PDF';

  @override
  String get cookbookPdfSubtitle => 'Okładka, spis treści i wszystkie przepisy, gotowe do druku lub udostępnienia';

  @override
  String get cookbookPdfIncludePhotos => 'Dołącz zdjęcia';

  @override
  String get cookbookPdfPhotosHint => 'Bez zdjęć plik jest mniejszy i zużywa mniej tuszu.';

  @override
  String get cookbookPdfPageSize => 'Rozmiar strony';

  @override
  String get cookbookPdfLetter => 'US Letter';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Utwórz PDF';

  @override
  String get cookbookPdfPreparing => 'Przygotowywanie przepisów';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Dodawanie przepisu $current z $total';
  }

  @override
  String get cookbookPdfFinishing => 'Składanie stron';

  @override
  String get cookbookPdfReady => 'PDF jest gotowy';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count strony',
      many: '$count stron',
      few: '$count strony',
      one: '1 strona',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się dodać $count przepisów.',
      one: 'Nie udało się dodać 1 przepisu.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'Nie udało się utworzyć PDF. Spróbuj ponownie.';

  @override
  String get cookbookPdfNoRecipes => 'Ta książka nie ma jeszcze przepisów.';

  @override
  String get cookbookPdfContents => 'Spis treści';

  @override
  String get cookbookPdfOtherRecipes => 'Pozostałe przepisy';

  @override
  String printLabelServes(String servings) {
    return 'Porcje: $servings';
  }

  @override
  String get prepRemindersName => 'Przypomnienia o przygotowaniu';

  @override
  String get prepRemindersDesc => 'Wieczorem przed zaplanowanym posiłkiem: co wyjąć z zamrażarki, namoczyć lub zamarynować';

  @override
  String get prepReminderTitle => 'Przygotuj na jutro';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Wyjmij z zamrażarki: $items ($recipe).';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Namocz: $items ($recipe).';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Zamarynuj: $items ($recipe).';
  }

  @override
  String prepReminderAhead(String recipe) {
    return '$recipe wymaga wcześniejszego przygotowania. Zajrzyj dziś wieczorem do przepisu.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items i $last';
  }

  @override
  String prepReminderMore(int count) {
    return '+$count więcej';
  }

  @override
  String get prepReminderTime => 'Godzina przypomnienia';

  @override
  String get plannerPrepAhead => 'Przygotuj dzień wcześniej';

  @override
  String get translateRecipe => 'Przetłumacz przepis';

  @override
  String translateToLanguage(String language) {
    return 'Przetłumacz na $language';
  }

  @override
  String get translatingRecipe => 'Tłumaczenie...';

  @override
  String translatedToLanguage(String language) {
    return 'Przetłumaczono na $language';
  }

  @override
  String get showOriginal => 'Pokaż oryginał';

  @override
  String get chooseLanguage => 'Wybierz język';

  @override
  String get saveTranslation => 'Zapisz tłumaczenie';

  @override
  String get saveTranslationConfirmTitle => 'Zapisać tłumaczenie?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'Przepis w Twojej bibliotece zmieni się na tłumaczenie ($language). Oryginalny tekst zostanie zachowany i można do niego wrócić.';
  }

  @override
  String get translationSaved => 'Tłumaczenie zapisane w przepisie';

  @override
  String get translationFailed => 'Nie udało się przetłumaczyć przepisu. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String recipeTimePrep(String time) {
    return '$time przygotowania';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time gotowania';
  }

  @override
  String get cookingNextStep => 'Następny krok';

  @override
  String cookingUpNext(String step) {
    return 'Potem: $step';
  }

  @override
  String get homeChangeMeal => 'Zmień posiłek';

  @override
  String get homeStartCooking => 'Gotuj';

  @override
  String get yesterday => 'Wczoraj';

  @override
  String get browseShowEmpty => 'Pokaż puste';

  @override
  String get browseHideEmpty => 'Ukryj puste';

  @override
  String get uncategorizedHint => 'Dotknij sugestii, aby przypisać przepis.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, teraz otwarta';
  }

  @override
  String get searchInPantry => 'W mojej spiżarni';

  @override
  String get addSheetPhoto => 'Zeskanuj stronę lub zdjęcie';

  @override
  String get addSheetPhotoSub => 'Drukowana lub odręczna';

  @override
  String get addSheetText => 'Wklej tekst przepisu';

  @override
  String get addSheetTextSub => 'Z notatek, e-maila lub czatu';

  @override
  String get addSheetFile => 'Importuj plik';

  @override
  String get addSheetFileSub => 'Z innej aplikacji lub kopii zapasowej';

  @override
  String get addSheetWrite => 'Napisz samodzielnie';

  @override
  String get addSheetPaste => 'Wklej';

  @override
  String get editChangePhoto => 'Zmień zdjęcie';

  @override
  String get editChangeCover => 'Zmień okładkę';

  @override
  String get addBarIngredient => 'Składnik';

  @override
  String get addBarStep => 'Krok';

  @override
  String get stepPhoto => 'Zdjęcie';

  @override
  String get editAllAsText => 'Edytuj wszystko jako tekst';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString obserwujących',
      one: '1 obserwujący',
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
      other: 'ocena $rating od $countString osób',
      one: 'ocena $rating od 1 osoby',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Ocena: $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Opublikowano: $countString, łącznie $saves',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Opublikuj najnowsze zmiany';

  @override
  String get communityChooseSome => 'Wybierz niektóre';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisz wszystkie przepisy ($count)',
      one: 'Zapisz ten przepis',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Zapisz w moich przepisach';

  @override
  String communityPublishStep(int current, int total) {
    return 'Krok $current z $total.';
  }

  @override
  String get communityPublishPick => 'Wybierz książkę kucharską do udostępnienia.';

  @override
  String get communityPublishCheck => 'Sprawdź, jak to będzie wyglądać.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, gotowe do publikacji';
  }

  @override
  String get communityNeedsMore => 'Potrzeba więcej przepisów';

  @override
  String communityNeedsMoreHint(int count) {
    return 'Książka kucharska musi mieć co najmniej $count.';
  }

  @override
  String communityAddMore(int count) {
    return 'Dodaj jeszcze $count';
  }

  @override
  String get communityPublishSnapshot => 'Inni dostaną kopię w dzisiejszej postaci. Zmiany możesz opublikować później.';

  @override
  String get settingsGroupLook => 'Wygląd i tekst';

  @override
  String get settingsGroupLookSub => 'Motyw, rozmiar tekstu, język';

  @override
  String get settingsGroupRecipesSub => 'Jednostki, składniki, wartości odżywcze';

  @override
  String get settingsGroupPlanningSub => 'Działy, spiżarnia, przypomnienia';

  @override
  String get settingsGroupLabels => 'Tagi i kategorie';

  @override
  String get settingsGroupLabelsSub => 'Jak porządkowane są przepisy';

  @override
  String get settingsGroupData => 'Kopia zapasowa i dane';

  @override
  String get settingsGroupDataSub => 'Eksport, przenoszenie, kosz';

  @override
  String get settingsAllergiesNone => 'Nie ustawiono';

  @override
  String get convertUnitsSub => 'Gdy przepis używa innego systemu';

  @override
  String get importUpdateTitle => 'Importuj i zaktualizuj istniejące';

  @override
  String get importUpdateSub => 'Aktualizuje pasujące książki i przepisy oraz dodaje nowe';

  @override
  String get getPremium => 'Kup Premium';

  @override
  String get premiumOnceNote => 'Jedna płatność, bez subskrypcji';

  @override
  String get premiumPitch => 'Premium synchronizuje przepisy na wszystkich urządzeniach i udostępnia je rodzinie.';

  @override
  String get trashIntro => 'Po upływie czasu przepisy są usuwane na zawsze.';

  @override
  String get allergyIntro => 'Wybierz, czego unikasz. Przepisy, które to zawierają, pokażą ostrzeżenie.';

  @override
  String get allergyCheckLabel => 'Ostrzeżenia czytają nazwy składników i mogą coś pominąć. Zawsze sprawdzaj etykietę.';

  @override
  String get themeOthers => 'Inne motywy';

  @override
  String get themeMakeOwn => 'Stwórz własny motyw';

  @override
  String get themeMatchDevice => 'Jak w urządzeniu';

  @override
  String get moreBringIn => 'Dodaj przepisy';

  @override
  String get moreSharingHelp => 'Udostępnianie i pomoc';

  @override
  String get substitutionsShort => 'Zamienniki';

  @override
  String get aboutWhatsNew => 'Co nowego';

  @override
  String get autoConvertTitle => 'Przeliczaj jednostki za mnie';

  @override
  String get restoreAPurchase => 'Przywróć zakup';

  @override
  String get accountFollowersRow => 'Obserwujący';

  @override
  String get premiumHeadline => 'Twoje przepisy na każdym urządzeniu';

  @override
  String premiumPayOnce(String price) {
    return 'Płacisz $price tylko raz. Bez subskrypcji.';
  }

  @override
  String get premiumFreeStays => 'Nielimitowane przepisy i tak pozostają bezpłatne.';

  @override
  String get familyHeadline => 'Jedna kuchnia, telefon każdego';

  @override
  String get familyPitch => 'Do 30 osób. Wszystko jest zawsze aktualne.';

  @override
  String get familyPitchCookbooks => 'Wspólne książki kucharskie';

  @override
  String get familyPitchList => 'Jedna lista zakupów';

  @override
  String get familyPitchPlan => 'Ten sam plan posiłków';

  @override
  String get familyHaveCode => 'Mam kod';

  @override
  String get familyStart => 'Utwórz rodzinę';

  @override
  String get familyOwnerWord => 'Właściciel';

  @override
  String get helpSearchHint => 'W czym możemy pomóc?';

  @override
  String get helpGetInTouch => 'Kontakt';

  @override
  String get helpEmailUs => 'Napisz do nas';

  @override
  String get helpReportProblem => 'Zgłoś problem';

  @override
  String get helpSuggest => 'Zaproponuj coś';

  @override
  String get helpSeeAll => 'Zobacz wszystkie pytania';

  @override
  String get helpImportSocial => 'Import z Instagrama lub TikToka';

  @override
  String get helpMoveDevice => 'Przenieś przepisy na nowy telefon';

  @override
  String get transferMoveTitle => 'Przenieś na inne urządzenie';

  @override
  String get transferOnceNote => 'Kopiuje przepisy, książki kucharskie i plany posiłków jeden raz.';

  @override
  String get transferThisHas => 'Moje przepisy są na tym urządzeniu';

  @override
  String get transferThisHasSub => 'Pokazuje kod dla drugiego urządzenia';

  @override
  String get transferThisNew => 'To jest nowe urządzenie';

  @override
  String get transferThisNewSub => 'Wpisz kod lub go zeskanuj';

  @override
  String get transferThisNewSubTyped => 'Wpisz kod z drugiego urządzenia';

  @override
  String get transferStepNote => 'Mają być zawsze takie same? Do tego służy synchronizacja Premium.';

  @override
  String get guidesFastest => 'Najszybszy sposób';

  @override
  String get guidesFastestBody => 'Otwórz przepis gdziekolwiek, dotknij Udostępnij i wybierz Recipe Spellbook.';

  @override
  String get guidesSocial => 'Aplikacje społecznościowe';

  @override
  String get guidesElse => 'Wszystko inne';

  @override
  String get isbnScanBack => 'Zeskanuj tył okładki';

  @override
  String get isbnFitFrame => 'Umieść kod kreskowy w ramce';

  @override
  String get isbnTypeInstead => 'Wpisz numer ręcznie';

  @override
  String get flashLabel => 'Lampa';

  @override
  String get nutritionExample => 'Przykład, na porcję';

  @override
  String get nutritionChartRow => 'Wykres';

  @override
  String get nutritionColorsRow => 'Kolory';

  @override
  String get nutritionShownRow => 'Widoczne składniki odżywcze';

  @override
  String get nutritionFillTitle => 'Uzupełnij brakujące wartości odżywcze';

  @override
  String get nutritionFillSub => 'Dla każdego przepisu';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'jeszcze $count',
      one: 'jeszcze 1',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Brakuje: $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items i jeszcze $count';
  }

  @override
  String get pantryCookHaveThis => 'Mam to';

  @override
  String get pantryCookDetails => 'Zobacz, czego brakuje';

  @override
  String get plannerSetTime => 'Ustaw godzinę';

  @override
  String get settingsLightOrDark => 'Jasny czy ciemny';

  @override
  String get recipeTitleMissing => 'Najpierw nadaj przepisowi tytuł';

  @override
  String get servingsFewer => 'Mniej porcji';

  @override
  String get servingsMore => 'Więcej porcji';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ugotowano $count razy, ostatnio $date',
      many: 'Ugotowano $count razy, ostatnio $date',
      few: 'Ugotowano $count razy, ostatnio $date',
      one: 'Ugotowano raz, $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Dziennik gotowania';

  @override
  String get cookLogNote => 'Notatka (opcjonalnie)';

  @override
  String get cookLogNoteHint => 'Następnym razem mniej soli';

  @override
  String get cookLogFinished => 'Smacznego';

  @override
  String get cookLogFinishedBody => 'Zapisano w dzienniku gotowania. Chcesz coś zapamiętać na następny raz?';

  @override
  String get cookLogAdded => 'Dodano do dziennika gotowania';

  @override
  String get cookLogDeleteConfirm => 'Usunąć ten wpis z dziennika gotowania?';

  @override
  String cookLogDate(String date) {
    return 'Ugotowano $date';
  }

  @override
  String get morePhotosTitle => 'Więcej zdjęć';

  @override
  String morePhotosCount(int count, int max) {
    return '$count z $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Zdjęcie $current z $total';
  }

  @override
  String get videoLinkLabel => 'Link do filmu';

  @override
  String get videoLinkInvalid => 'To nie jest link internetowy';

  @override
  String videoWatch(String site) {
    return 'Obejrzyj film na $site';
  }

  @override
  String get videoOpenFailed => 'Nie udało się otworzyć filmu';

  @override
  String get cookingReturn => 'Wróć do gotowania';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Przejdź do: $recipe';
  }

  @override
  String get exactAlarmTitle => 'Niech timery dzwonią na czas';

  @override
  String get exactAlarmBody => 'Gdy telefon jest uśpiony, Android może opóźnić timer o kilka minut. Na następnym ekranie zezwól aplikacji Recipe Spellbook na alarmy i przypomnienia, aby dostać powiadomienie na czas.';

  @override
  String get exactAlarmAllow => 'Otwórz ustawienia';

  @override
  String get cookModeVoiceHint => 'Słucham. Powiedz dalej, wstecz, stop lub minutnik 5 minut';

  @override
  String get communitySignInToBlock => 'Zaloguj się, aby kogoś zablokować';

  @override
  String get communityBlock => 'Zablokuj';

  @override
  String communityBlockPerson(String name) {
    return 'Zablokuj: $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Zablokować: $name?';
  }

  @override
  String get communityBlockBody => 'Książki kucharskie i przepisy tej osoby znikną z Twojej Społeczności, a wy przestaniecie się obserwować. Zapisane już przepisy zostaną w Twojej bibliotece. Możesz odblokować tę osobę w dowolnej chwili na swoim koncie.';

  @override
  String communityBlocked(String name) {
    return 'Zablokowano: $name';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name: ukryto na tym urządzeniu. Nie udało się jeszcze zapisać tego na Twoim koncie, więc inne urządzenia mogą nadal pokazywać publikacje tej osoby.';
  }

  @override
  String get communityUnblock => 'Odblokuj';

  @override
  String communityUnblocked(String name) {
    return 'Odblokowano: $name';
  }

  @override
  String get communityUnblockFailed => 'Nie udało się odblokować. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String communityYouBlocked(String name) {
    return 'Zablokowano: $name';
  }

  @override
  String get communityYouBlockedBody => 'Odblokuj tę osobę, aby znów widzieć jej publikacje.';

  @override
  String get communityReportRecipeTitle => 'Zgłoś ten przepis';

  @override
  String get communityReportSentTitle => 'Zgłoszenie wysłane';

  @override
  String communityReportSentBody(String name) {
    return 'Dziękujemy. Wkrótce to sprawdzimy. Możesz też zablokować tę osobę ($name), aby nie widzieć jej publikacji.';
  }

  @override
  String get communityReportNote => 'Uwaga (opcjonalnie)';

  @override
  String get communityReportNoteHint => 'Napisz, co jest nie tak, a szybciej to znajdziemy.';

  @override
  String get communityReportSend => 'Wyślij zgłoszenie';

  @override
  String get blockedPeople => 'Zablokowane osoby';

  @override
  String get blockedPeopleIntro => 'Nie widzisz tego, co te osoby udostępniają w Społeczności.';

  @override
  String get blockedPeopleEmpty => 'Nikogo nie zablokowano. Możesz zablokować osobę na jej stronie lub w menu tego, co udostępniła w Społeczności.';

  @override
  String get blockedOnThisDevice => 'Na razie tylko na tym urządzeniu';

  @override
  String get adminOpenAndReview => 'Otwórz i sprawdź';

  @override
  String get adminBan => 'Zbanuj';

  @override
  String get adminWarn => 'Ostrzeż';

  @override
  String adminBanTitle(String name) {
    return 'Zbanować: $name?';
  }

  @override
  String get adminBanBody => 'Ta osoba zostanie wszędzie wylogowana i nie zaloguje się ponownie. Jej publikacje zostaną ukryte w Społeczności. Możesz to cofnąć w sekcji Rozpatrzone zgłoszenia kont.';

  @override
  String adminWarnTitle(String name) {
    return 'Ostrzec: $name?';
  }

  @override
  String get adminWarnBody => 'Zgłoszenie zostanie zamknięte z odnotowanym ostrzeżeniem. Konto i publikacje pozostaną bez zmian.';

  @override
  String adminBanned(String name) {
    return 'Zbanowano: $name';
  }

  @override
  String adminWarned(String name) {
    return 'Odnotowano ostrzeżenie: $name';
  }

  @override
  String get adminUnban => 'Zdejmij bana';

  @override
  String adminUnbanned(String name) {
    return '$name: logowanie znów możliwe';
  }

  @override
  String get adminUnbanFailed => 'Nie udało się zdjąć bana. Serwer może jeszcze tego nie obsługiwać.';

  @override
  String get adminHandledReports => 'Rozpatrzone zgłoszenia kont';

  @override
  String adminRemoveTitle(String title) {
    return 'Usunąć „$title”?';
  }

  @override
  String get adminRemoveBody => 'Zniknie ze Społeczności dla wszystkich. Zapisane już kopie pozostaną.';

  @override
  String adminApprovedItem(String title) {
    return 'Opublikowano „$title”';
  }

  @override
  String adminRemovedItem(String title) {
    return 'Usunięto „$title”';
  }

  @override
  String get adminLoadPartFailed => 'Części nie udało się wczytać. Odśwież, aby spróbować ponownie.';

  @override
  String get adminReasonNone => 'Nie podano powodu';

  @override
  String get adminReasonBadText => 'Słowa, które mogą być niedozwolone';

  @override
  String get adminReasonUserReport => 'Zgłoszone przez użytkownika';

  @override
  String get adminReasonUnscanned => 'Zdjęcia nie zostały sprawdzone automatycznie. Obejrzyj je przed podjęciem decyzji.';

  @override
  String get communityUpdateUnderReview => 'Zapisano. Zmiana czeka na sprawdzenie i pojawi się po zatwierdzeniu.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString w trakcie sprawdzania: $titles',
      one: '1 w trakcie sprawdzania: $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'Kto dołączy, widzi twoje zmiany na bieżąco. Link działa, dopóki go nie wyłączysz.';

  @override
  String get shareCopyExplained => 'Kopia w obecnym stanie. Każdy, kto ma link, może ją otworzyć i zapisać przez 24 godziny. Późniejsze zmiany do niej nie trafią.';

  @override
  String get shareNotesHint => 'Wyłączone: twoje notatki zostają u ciebie. Twoja ocena nigdy nie jest udostępniana.';

  @override
  String get shareTurnOff => 'Wyłącz';

  @override
  String get shareLiveLinkOff => 'Link jest wyłączony. Osoby, które już dołączyły, zostają.';

  @override
  String get shareCopyLinkOff => 'Link już nie działa';

  @override
  String get shareTurnOffFailed => 'Nie udało się wyłączyć linku, nadal działa. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get shareStop => 'Zakończ udostępnianie';

  @override
  String shareStopTitle(String name) {
    return 'Zakończyć udostępnianie „$name”?';
  }

  @override
  String get shareStopBody => 'Link z zaproszeniem przestanie działać, a pozostałe osoby stracą dostęp. Z twoich urządzeń nic nie zniknie.';

  @override
  String get shareStopFailed => 'Nie udało się w pełni zakończyć udostępniania. Ktoś może nadal mieć dostęp. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String shareRemovePersonTitle(String name) {
    return 'Usunąć: $name?';
  }

  @override
  String get shareRemovePersonBody => 'Ta osoba straci dostęp. Link z zaproszeniem też przestanie działać, żeby nie mogła przez niego wrócić. Aby zaprosić innych, utwórz nowy link.';

  @override
  String sharePersonRemoved(String name) {
    return '$name nie ma już dostępu';
  }

  @override
  String get shareRemoveFailed => 'Nie udało się w pełni usunąć tej osoby. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get sharePermissionFailed => 'Nie udało się zmienić uprawnień. Spróbuj ponownie.';

  @override
  String get shareLoadFailed => 'Nie udało się wczytać, kto ma dostęp. Sprawdź połączenie.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Działa jeszcze $countString godzin',
      few: 'Działa jeszcze $countString godziny',
      one: 'Działa jeszcze 1 godzinę',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'Moje udostępnione linki';

  @override
  String get myShareLinksEmpty => 'Teraz nie ma aktywnych linków. Udostępnione linki pojawią się tutaj i możesz je wyłączyć.';

  @override
  String get myShareLinksLive => 'Linki na żywo';

  @override
  String get myShareLinksCopies => 'Linki jednorazowe';

  @override
  String get familyLoadFailed => 'Nie udało się wczytać rodziny. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get familyActionFailed => 'Nie udało się i nic się nie zmieniło. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String familyRemoveEnds(String name) {
    return '$name straci książki kucharskie i listy udostępniane przez rodzinę, a rodzina straci te od tej osoby. Skończy się też wspólna spiżarnia. Kod rodziny się zmieni, więc do powrotu potrzebne będzie nowe zaproszenie.';
  }

  @override
  String get familyLeaveEnds => 'Stracisz książki kucharskie i listy, które udostępnia ci rodzina, a ona straci twoje. Opuścisz też wspólną spiżarnię. Własne przepisy zostaną u ciebie. Aby wrócić, potrzebujesz zaproszenia.';

  @override
  String get familyDeleteEnds => 'Wszyscy zostaną usunięci. Wspólne książki kucharskie, listy i spiżarnia przestaną być udostępniane, a kod rodziny przestanie działać. Każdy zachowa własne przepisy. Tego nie można cofnąć.';

  @override
  String get premiumGet => 'Kup Premium';

  @override
  String get priceBeforePay => 'Cenę zobaczysz przed zapłatą.';

  @override
  String get priceLoadAgain => 'Wczytaj cenę ponownie';

  @override
  String get purchaseNotAllowed => 'Zakupy są wyłączone na tym urządzeniu lub koncie sklepu. Sprawdź ustawienia sklepu.';

  @override
  String get purchaseUnavailable => 'Sklep nie może teraz sprzedać Premium. Spróbuj później.';

  @override
  String get purchaseOtherAccount => 'Ten zakup należy do innego konta Recipe Spellbook. Zaloguj się na nie, aby z niego skorzystać.';

  @override
  String get purchaseBusy => 'Trwa inny zakup. Poczekaj chwilę.';

  @override
  String get purchaseDidNotGoThrough => 'Zakup nie doszedł do skutku. Spróbuj ponownie za chwilę.';

  @override
  String get filterWithIngredients => 'Z tymi składnikami';

  @override
  String get filterWithoutIngredients => 'Bez tych składników';

  @override
  String get filterAddIngredient => 'Dodaj składnik';

  @override
  String get filterMaxTime => 'Gotowe w ciągu';

  @override
  String get filterMinRating => 'Ocena co najmniej';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count gwiazdki lub więcej',
      many: '$count gwiazdek lub więcej',
      few: '$count gwiazdki lub więcej',
      one: '1 gwiazdka lub więcej',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Tylko ulubione';

  @override
  String get filterAllergyFree => 'Bez moich alergenów';

  @override
  String get filterSaved => 'Zapisane filtry';

  @override
  String get filterSave => 'Zapisz ten filtr';

  @override
  String get filterName => 'Nazwa filtra';

  @override
  String filterDeleted(String name) {
    return 'Usunięto „$name”';
  }

  @override
  String get plannerCopyDay => 'Kopiuj ten dzień';

  @override
  String get plannerCopyWeek => 'Kopiuj ten tydzień';

  @override
  String get plannerCopyTo => 'Kopiuj do';

  @override
  String get plannerCopyWeekTo => 'Wybierz dowolny dzień docelowego tygodnia';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count posiłku',
      many: 'Dodano $count posiłków',
      few: 'Dodano $count posiłki',
      one: 'Dodano 1 posiłek',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'Te posiłki są już tam zaplanowane';

  @override
  String get plannerSaveMenu => 'Zapisz ten tydzień jako menu';

  @override
  String get plannerMenus => 'Moje menu';

  @override
  String get plannerMenusEmpty => 'Nie ma jeszcze menu. Zapisz tydzień, który lubisz, i zaplanuj go ponownie, kiedy chcesz.';

  @override
  String get plannerMenuName => 'Nazwa menu';

  @override
  String plannerMenuSaved(String name) {
    return 'Zapisano „$name” w Twoich menu';
  }

  @override
  String plannerMenuDeleted(String name) {
    return 'Usunięto „$name”';
  }

  @override
  String get plannerMenuStart => 'Pierwszy dzień menu';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count posiłku',
      many: '$count posiłków',
      few: '$count posiłki',
      one: '1 posiłek',
      zero: 'Brak posiłków',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Powtarzaj co tydzień';

  @override
  String get plannerRepeatHowLong => 'Przez ile kolejnych tygodni?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tygodnia',
      many: '$count tygodni',
      few: '$count tygodnie',
      one: '1 tydzień',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Wartości odżywcze';

  @override
  String get plannerNutritionPerPerson => 'Dla jednej osoby';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing z $total posiłków nie ma wartości odżywczych i nie jest liczone',
      many: '$missing z $total posiłków nie ma wartości odżywczych i nie jest liczonych',
      few: '$missing z $total posiłków nie mają wartości odżywczych i nie są liczone',
      one: '1 z $total posiłków nie ma wartości odżywczych i nie jest liczony',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'Żaden z zaplanowanych przepisów nie ma jeszcze wartości odżywczych. Możesz je dodać na stronie przepisu.';

  @override
  String get plannerNutritionWeekTotal => 'Cały tydzień';

  @override
  String get plannerSendToCalendar => 'Wyślij do kalendarza';

  @override
  String get plannerSendToCalendarHint => 'Tworzy plik kalendarza (.ics), który otworzy każda aplikacja kalendarza. Ponowne wysłanie aktualizuje te same wydarzenia.';

  @override
  String get plannerThisDay => 'Ten dzień';

  @override
  String get plannerChooseDates => 'Wybierz daty';

  @override
  String get plannerCalendarSaved => 'Zapisano plik kalendarza';

  @override
  String get plannerNoMealsInDates => 'Brak zaplanowanych posiłków w tych dniach';

  @override
  String get sharedChooseCookbookMessage => 'Wybierz książkę kucharską dla tego, co udostępniasz.';

  @override
  String get clipPastePrompt => 'Ten przepis jest długi, więc przeglądarka go skopiowała. Dotknij Wklej przepis, aby go przenieść.';

  @override
  String get clipPasteAction => 'Wklej przepis';

  @override
  String get clipReadPageInstead => 'Zamiast tego odczytaj stronę';

  @override
  String get clipPasteOther => 'W schowku jest teraz coś innego. Zapisz przepis ponownie z przeglądarki albo odczytaj stronę.';

  @override
  String get translateSentToGoogle => 'Tekst przepisu jest wysyłany do Google w celu przetłumaczenia.';

  @override
  String get translateIncludeNotes => 'Uwzględnij moje notatki';

  @override
  String get savedTranslationNote => 'Ten tekst to zapisane tłumaczenie.';

  @override
  String get backToOriginal => 'Wróć do oryginału';

  @override
  String get backToOriginalMessage => 'Przepis odzyska tekst sprzed tłumaczenia. Późniejsze zmiany w tekście przepadną.';

  @override
  String get backToOriginalDone => 'Przywrócono oryginalny tekst';

  @override
  String get bringRecipesTitle => 'Przenieś moje przepisy z innej aplikacji';

  @override
  String get bringRecipesQuestion => 'Gdzie są teraz Twoje przepisy?';

  @override
  String get bringRecipesHaveFile => 'Mam już plik';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook na innym urządzeniu';

  @override
  String get bringRecipesChooseFile => 'Wybierz plik';

  @override
  String get guideCopyLinkTitle => 'Skopiuj link';

  @override
  String get guideCopyLinkDesc => 'Otwórz przepis w przeglądarce i skopiuj adres strony.';

  @override
  String get guidePasteLinkTitle => 'Wklej go tutaj';

  @override
  String get guidePasteLinkDesc => 'W Recipe Spellbook kliknij +, a potem Wklej.';

  @override
  String get guidesFastestBodyDesktop => 'Skopiuj adres strony z przepisem, kliknij +, a potem Wklej.';

  @override
  String get allergyNothingFound => 'Nie znaleziono żadnego z twoich alergenów. Zawsze sprawdzaj etykiety.';

  @override
  String get allergyNotChecked => 'Nie udało się sprawdzić alergenów w tym przepisie. Przeczytaj składniki i etykiety samodzielnie.';

  @override
  String get allergyPartlyChecked => 'Niektórych składników nie udało się sprawdzić.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Zawiera: $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'Może zawierać śladowe ilości: $allergens';
  }

  @override
  String get barcodeAllergyNone => 'Nie podano żadnego z twoich alergenów. Dla pewności sprawdź etykietę.';

  @override
  String get barcodeAllergyUnknown => 'Brak informacji o alergenach tego produktu. Sprawdź etykietę.';

  @override
  String get shoppingFavoriteAdd => 'Dodaj do ulubionych';

  @override
  String get shoppingFavoriteRemove => 'Usuń z ulubionych';

  @override
  String get shoppingFavoritesEmpty => 'Oznacz produkt na liście gwiazdką, a dodasz go stąd jednym dotknięciem.';

  @override
  String get shoppingRepeat => 'Powtarzaj';

  @override
  String get shoppingRepeatNever => 'Nigdy';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Co $count dni',
      one: 'Codziennie',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dodano $count powtarzanego produktu',
      many: 'Dodano $count powtarzanych produktów',
      few: 'Dodano $count powtarzane produkty',
      one: 'Dodano 1 powtarzany produkt',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Notatka';

  @override
  String get sessionEndedMessage => 'Zaloguj się ponownie, aby synchronizacja działała dalej.';

  @override
  String get signOutEverywhere => 'Wyloguj wszędzie';

  @override
  String get signOutEverywhereBody => 'Wszystkie inne telefony, tablety i komputery używające Twojego konta zostaną wylogowane. To urządzenie pozostanie zalogowane.';

  @override
  String get signOutEverywhereDone => 'Wszystkie inne Twoje urządzenia zostały wylogowane.';

  @override
  String get signOutEverywhereFailed => 'Nie udało się. Sprawdź połączenie i spróbuj ponownie.';

  @override
  String get accountSwitchTitle => 'Czyje są te przepisy?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Na tym urządzeniu jest $count przepisów z innego konta.',
      few: 'Na tym urządzeniu są $count przepisy z innego konta.',
      one: 'Na tym urządzeniu jest 1 przepis z innego konta.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Dodaj te przepisy do tego konta';

  @override
  String get accountSwitchAddDetail => 'Staną się częścią Twoich przepisów i zsynchronizują się z innymi urządzeniami.';

  @override
  String get accountSwitchSeparate => 'Zachowaj osobno';

  @override
  String get accountSwitchSeparateDetail => 'Otrzymasz tu własną bibliotekę. Nic nie zostanie usunięte: pozostałe przepisy wrócą, gdy ich konto zaloguje się ponownie.';

  @override
  String get syncStatusTitle => 'Stan synchronizacji';

  @override
  String get syncStatusDetail => 'Zobacz, co jest zapisane w chmurze, a co nie';

  @override
  String get syncStatusLast => 'Ostatnia synchronizacja';

  @override
  String get syncStatusNever => 'Jeszcze nie';

  @override
  String get syncStatusAllGood => 'Wszystko jest zapisane w chmurze.';

  @override
  String get syncStatusOff => 'Cloud Sync jest wyłączony. Twoje przepisy są tylko na tym urządzeniu.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count zdjęć nie jest jeszcze w chmurze',
      few: '$count zdjęcia nie są jeszcze w chmurze',
      one: '1 zdjęcie nie jest jeszcze w chmurze',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'Nie udało się zsynchronizować';

  @override
  String get syncRefusedIntro => 'Na razie są tylko na tym urządzeniu. Wszystko inne nadal się synchronizuje.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Za długie: $field. Skróć to, a synchronizacja się powiedzie.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Coś się tu nie zgadza: $field. Sprawdź to i zapisz przepis ponownie.';
  }

  @override
  String get syncRefusedTooLarge => 'Ten przepis jest za duży, aby go zsynchronizować. Skróć go lub podziel na dwa.';

  @override
  String get syncRefusedOther => 'Serwer nie przyjął tego przepisu. Otwórz go, sprawdź i zapisz ponownie.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie przyjęto $count innych elementów, np. produktów z listy zakupów lub zaplanowanych posiłków',
      one: 'Nie przyjęto 1 innego elementu, np. produktu z listy zakupów lub zaplanowanego posiłku',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Automatyczne kopie zapasowe';

  @override
  String get autoBackupDetail => 'Pełna kopia przepisów i zdjęć, zapisywana samoczynnie';

  @override
  String get autoBackupHowOften => 'Jak często';

  @override
  String get autoBackupDaily => 'Codziennie';

  @override
  String get autoBackupWeekly => 'Co tydzień';

  @override
  String get autoBackupKeep => 'Ile kopii zachować';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupInApp => 'W aplikacji';

  @override
  String get autoBackupInAppHint => 'Kopie w aplikacji znikną po jej odinstalowaniu. Od czasu do czasu udostępnij jedną, aby zachować ją gdzie indziej.';

  @override
  String get autoBackupChooseFolder => 'Wybierz folder';

  @override
  String get autoBackupUseApp => 'Przechowuj w aplikacji';

  @override
  String get autoBackupLast => 'Ostatnia kopia';

  @override
  String get autoBackupNow => 'Utwórz kopię teraz';

  @override
  String get autoBackupRunning => 'Tworzenie kopii...';

  @override
  String get autoBackupDone => 'Kopia zapisana.';

  @override
  String get autoBackupFailed => 'Nie udało się zapisać kopii. Starsze kopie nadal są dostępne.';

  @override
  String get autoBackupNoSpace => 'Za mało miejsca na kopię. Zwolnij trochę i spróbuj ponownie.';

  @override
  String get autoBackupNoFolder => 'Aplikacja nie może zapisywać w tym folderze. Wybierz inny.';

  @override
  String get autoBackupList => 'Zapisane kopie';

  @override
  String get autoBackupRestoreTitle => 'Przywrócić tę kopię?';

  @override
  String get autoBackupRestoreBody => 'Brakujące przepisy zostaną dodane. Przepisy, które są tu nowsze, pozostaną bez zmian. Nic nie zostanie usunięte.';

  @override
  String get safetyCopiesTitle => 'Kopie bezpieczeństwa';

  @override
  String get safetyCopiesDetail => 'Wróć do stanu sprzed aktualizacji, przywracania lub kasowania';

  @override
  String get safetyCopiesEmpty => 'Nie ma jeszcze kopii. Aplikacja sama tworzy ją przed aktualizacją, przywracaniem lub kasowaniem i zachowuje trzy ostatnie.';

  @override
  String get safetyCopyUpgrade => 'Przed aktualizacją aplikacji';

  @override
  String get safetyCopyRestore => 'Przed przywracaniem';

  @override
  String get safetyCopyReset => 'Przed usunięciem danych lokalnych';

  @override
  String get safetyCopyGoBack => 'Przed powrotem do kopii';

  @override
  String get safetyCopyUse => 'Wróć';

  @override
  String get safetyCopyUseTitle => 'Wrócić do tej kopii?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Twoje przepisy wrócą do stanu z $date. Obecny stan też zostanie zachowany jako kopia, więc możesz to cofnąć.';
  }

  @override
  String get safetyCopyUsed => 'Gotowe. Twoje przepisy wróciły.';

  @override
  String get safetyCopyFailed => 'Nie udało się użyć tej kopii. Nic nie zostało zmienione.';

  @override
  String get trashRecipesHeading => 'Przepisy';

  @override
  String trashCookbookDelete(String name) {
    return 'Usunąć na zawsze „$name” i wszystkie zawarte przepisy? Tego nie można cofnąć.';
  }

  @override
  String get resetSaving => 'Najpierw zapisuję wszystko w chmurze...';

  @override
  String get resetNotSaved => 'Nie wszystko udało się zapisać w chmurze. To, co jest tylko na tym urządzeniu, zostałoby utracone.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się przywrócić $count zdjęć.',
      one: 'Nie udało się przywrócić 1 zdjęcia.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'Na tym urządzeniu jest za mało miejsca, więc nic nie zaimportowano. Zwolnij trochę i spróbuj ponownie.';

  @override
  String get restoreAlreadyHere => 'Wszystko z tej kopii zapasowej już tu jest.';

  @override
  String get errorTryAgainHint => 'Spróbuj ponownie.';

  @override
  String get errorDeviceFull => 'Na tym urządzeniu brakuje miejsca. Zwolnij miejsce i spróbuj ponownie.';

  @override
  String get communityPublishTooLarge => 'Ta książka kucharska ma za dużo zdjęć, aby ją opublikować. Pomiń część z nich i spróbuj ponownie.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Nie udało się odczytać $count przepisów z tego pliku i nie ma ich na liście.',
      one: 'Nie udało się odczytać 1 przepisu z tego pliku i nie ma go na liście.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Odznacz te, których nie chcesz importować.';

  @override
  String aiKeepCount(int count, int total) {
    return 'Do zaimportowania: $count z $total.';
  }

  @override
  String get aiNothingSelected => 'Nic nie wybrano';

  @override
  String get aiHidePrompt => 'Ukryj prompt';

  @override
  String get aiViewPrompt => 'Pokaż prompt';

  @override
  String aiIncludeRecipe(String title) {
    return 'Importuj: $title';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return 'Pomiń: $title';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'Domyślnie: $system';
  }

  @override
  String get unitsDefaultOriginal => 'Domyślnie: zawsze jak w przepisie';

  @override
  String get unitsChangeDefault => 'Zmień domyślne w ustawieniach';

  @override
  String exampleValue(String example) {
    return 'np. $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Przeniesiono $count przepisu do \"$name\"',
      many: 'Przeniesiono $count przepisów do \"$name\"',
      few: 'Przeniesiono $count przepisy do \"$name\"',
      one: 'Przeniesiono $count przepis do \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Skopiowano $count przepisu do \"$name\"',
      many: 'Skopiowano $count przepisów do \"$name\"',
      few: 'Skopiowano $count przepisy do \"$name\"',
      one: 'Skopiowano $count przepis do \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'Priorytet';

  @override
  String get listGenPickAll => 'Wybierz przepis dla każdego składnika';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Używane są tylko pierwsze przepisy (limit: $count). Może brakować niektórych powiązanych przepisów.';
  }

  @override
  String get listGenLinksTooDeep => 'Te przepisy są powiązane na wielu poziomach. Niektórych może brakować.';

  @override
  String get storeListTitle => 'Lista zakupów z Recipe Spellbook';

  @override
  String storeCreatingList(String store) {
    return 'Tworzenie listy w $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'Błonnik ($grams g) wydaje się bardzo wysoki. Większość przepisów ma łącznie od 5 do 30 g.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'Cukru ($sugar g) jest więcej niż wszystkich węglowodanów ($carbs g). Sprawdź dopasowanie składników.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Białko ($grams g) jest nietypowo wysokie. Sprawdź dopasowanie składników.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'Kalorie nie zgadzają się z białkiem, węglowodanami i tłuszczem. Oczekiwano około $calories kcal.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'Tłuszcz ($grams g) wydaje się wysoki. Sprawdź ilości masła i oleju.';
  }

  @override
  String importedFromSource(String source) {
    return 'Zaimportowano z: $source';
  }

  @override
  String get importedFromWeb => 'Zaimportowano z internetu';

  @override
  String get platformWeb => 'internet';

  @override
  String get backupCollecting => 'Zbieranie danych...';

  @override
  String backupDownloadingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pobieranie $count zdjęcia...',
      many: 'Pobieranie $count zdjęć...',
      few: 'Pobieranie $count zdjęć...',
      one: 'Pobieranie $count zdjęcia...',
    );
    return '$_temp0';
  }

  @override
  String get backupWriting => 'Zapisywanie danych...';

  @override
  String get backupCompressing => 'Kompresowanie...';

  @override
  String backupWritingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Zapisywanie kopii z $count zdjęcia...',
      many: 'Zapisywanie kopii z $count zdjęciami...',
      few: 'Zapisywanie kopii z $count zdjęciami...',
      one: 'Zapisywanie kopii z $count zdjęciem...',
    );
    return '$_temp0';
  }

  @override
  String get exportSaveRecipes => 'Zapisz przepisy';

  @override
  String get exportSaveBackup => 'Zapisz pełną kopię zapasową';

  @override
  String get exportSubject => 'Eksport z Recipe Spellbook';

  @override
  String get backupSubject => 'Pełna kopia zapasowa Recipe Spellbook';

  @override
  String get importedCookbookName => 'Zaimportowana książka';

  @override
  String nameImported(String name) {
    return '$name (import)';
  }

  @override
  String nameCopy(String name) {
    return '$name (kopia)';
  }

  @override
  String get communityAnonymousChef => 'Anonimowy kucharz';

  @override
  String get untitled => 'Bez tytułu';

  @override
  String recipeRestingNote(String time) {
    return 'Odpoczynek lub chłodzenie: $time';
  }

  @override
  String get shareSomeone => 'Ktoś';

  @override
  String get cookbookMember => 'Członek';

  @override
  String guidePictureLabel(String title) {
    return 'Zrzut ekranu: $title';
  }
}
