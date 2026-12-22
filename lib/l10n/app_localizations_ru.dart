// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get plannerPrevWeek => 'Предыдущая неделя';

  @override
  String get convertToSection => 'Преобразовать в раздел';

  @override
  String get convertToStep => 'Преобразовать в шаг';

  @override
  String get addSection => 'Добавить раздел';

  @override
  String get sectionLabel => 'Раздел';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps шага',
      many: '$steps шагов',
      few: '$steps шага',
      one: '$steps шаг',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections раздела',
      many: '$sections разделов',
      few: '$sections раздела',
      one: '$sections раздел',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'Главная';

  @override
  String get navCookbooks => 'Кулинарные книги';

  @override
  String get navPlanner => 'Планировщик';

  @override
  String get navShopping => 'Покупки';

  @override
  String get navSettings => 'Настройки';

  @override
  String get homeGreeting => 'С возвращением!';

  @override
  String get homeQuickAccess => 'Быстрый доступ';

  @override
  String get homeMealPlan => 'Блюда на сегодня';

  @override
  String get homePinnedRecipes => 'Закреплённые рецепты';

  @override
  String get homeRecentRecipes => 'Недавно просмотренные';

  @override
  String get homeNoMealsPlanned => 'Нет запланированных блюд на сегодня';

  @override
  String get homeNoPinnedRecipes => 'Нет закреплённых рецептов';

  @override
  String get homeNoRecentRecipes => 'Нет недавних рецептов';

  @override
  String get recipesTitle => 'Рецепты';

  @override
  String get recipesEmpty => 'Нет рецептов';

  @override
  String get recipesEmptySubtitle => 'Добавьте первый рецепт для начала';

  @override
  String get recipeAdd => 'Добавить рецепт';

  @override
  String get recipeEdit => 'Редактировать рецепт';

  @override
  String get recipeDelete => 'Удалить рецепт';

  @override
  String get recipeDeleteConfirm => 'Вы уверены, что хотите удалить этот рецепт?';

  @override
  String get recipeFavorite => 'Добавить в избранное';

  @override
  String get recipeUnfavorite => 'Удалить из избранного';

  @override
  String get recipePin => 'Закрепить рецепт';

  @override
  String get recipeUnpin => 'Открепить рецепт';

  @override
  String get recipeShare => 'Поделиться рецептом';

  @override
  String get recipePrint => 'Распечатать рецепт';

  @override
  String get recipeDuplicate => 'Дублировать рецепт';

  @override
  String get recipeAddToMealPlan => 'Добавить в план питания';

  @override
  String get recipeAddToShoppingList => 'Добавить в список покупок';

  @override
  String get recipeStartCooking => 'Начать готовить';

  @override
  String get recipeFieldTitle => 'Название';

  @override
  String get recipeFieldDescription => 'Описание';

  @override
  String get recipeFieldIngredients => 'Ингредиенты';

  @override
  String get recipeFieldInstructions => 'Инструкции';

  @override
  String get recipeFieldNotes => 'Заметки';

  @override
  String get notesTitle => 'Заметки';

  @override
  String get recipeFieldServings => 'Порции';

  @override
  String get recipeFieldPrepTime => 'Время подготовки';

  @override
  String get recipeFieldCookTime => 'Время приготовления';

  @override
  String get recipeFieldTotalTime => 'Общее время';

  @override
  String get recipeFieldSource => 'Источник';

  @override
  String get recipeFieldCourse => 'Блюдо';

  @override
  String get recipeFieldCategory => 'Категория';

  @override
  String get recipeFieldTags => 'Теги';

  @override
  String get recipeFieldRating => 'Рейтинг';

  @override
  String get ratingCommon => 'Обычный';

  @override
  String get ratingUncommon => 'Необычный';

  @override
  String get ratingRare => 'Редкий';

  @override
  String get ratingEpic => 'Эпический';

  @override
  String get ratingLegendary => 'Легендарный';

  @override
  String get ratingUnrated => 'Без оценки';

  @override
  String get minutesAbbrev => 'мин';

  @override
  String get hoursAbbrev => 'ч';

  @override
  String get servingsUnit => 'порций';

  @override
  String get ingredientsTitle => 'Ингредиенты';

  @override
  String get ingredientsEmpty => 'Ингредиенты не добавлены';

  @override
  String get ingredientAdd => 'Добавить ингредиент';

  @override
  String get ingredientPlaceholder => 'напр., 2 стакана муки';

  @override
  String get instructionsTitle => 'Инструкции';

  @override
  String get instructionsEmpty => 'Инструкции не добавлены';

  @override
  String get instructionAdd => 'Добавить шаг';

  @override
  String get instructionPlaceholder => 'Опишите этот шаг...';

  @override
  String stepNumber(int number) {
    return 'Шаг $number';
  }

  @override
  String get cookbooksTitle => 'Кулинарные книги';

  @override
  String get cookbooksEmpty => 'Нет кулинарных книг';

  @override
  String get cookbookAdd => 'Новая книга';

  @override
  String get isbnScreenTitle => 'Добавить книгу по штрихкоду';

  @override
  String get isbnAddFromBarcode => 'Сканировать штрихкод книги';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Добавьте печатную кулинарную книгу по ISBN';

  @override
  String get isbnCreateBlank => 'Создать новую кулинарную книгу';

  @override
  String get isbnCreateBlankSubtitle => 'Начать с пустой коллекции';

  @override
  String get isbnPointCamera => 'Наведите камеру на штрихкод на задней обложке';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'Или введите ISBN, напечатанный над штрихкодом';

  @override
  String get isbnLookUp => 'Найти';

  @override
  String get isbnInvalid => 'Это не похоже на правильный ISBN. Проверьте 10 или 13 цифр и попробуйте ещё раз.';

  @override
  String get isbnLookingUp => 'Ищем книгу…';

  @override
  String get isbnNotFound => 'Мы не нашли эту книгу в каталогах. Заполните данные, и мы всё равно её добавим.';

  @override
  String get isbnTitleLabel => 'Название';

  @override
  String get isbnAuthorLabel => 'Автор';

  @override
  String get isbnAddToLibrary => 'Добавить в мои книги';

  @override
  String get isbnScanAnother => 'Сканировать другую книгу';

  @override
  String get isbnAlreadyAdded => 'Эта книга уже есть в ваших кулинарных книгах.';

  @override
  String get isbnOpenCookbook => 'Открыть книгу';

  @override
  String get isbnAddedTitle => 'Добавлено в ваши кулинарные книги';

  @override
  String get isbnAddedBody => 'Теперь добавьте рецепты, которые вы готовите по этой книге.';

  @override
  String get isbnAddRecipes => 'Добавить рецепты из этой книги';

  @override
  String isbnPages(int count) {
    return 'Страниц: $count';
  }

  @override
  String get isbnScanBookDetected => 'Это штрихкод книги. Открываем сканер кулинарных книг.';

  @override
  String get isbnCameraUnavailable => 'Камера недоступна. Вы можете ввести ISBN ниже.';

  @override
  String get bookScanAction => 'Сканировать страницы';

  @override
  String get bookScanFromBook => 'Сканировать страницы из этой книги';

  @override
  String get bookScanIntroTitle => 'Сканировать страницы из этой книги';

  @override
  String bookScanIntroBody(String book) {
    return 'Сфотографируйте страницы с рецептами одну за другой. Они распознаются на этом устройстве, и каждый рецепт сохраняется в книгу «$book».';
  }

  @override
  String get bookScanTipLightTitle => 'Ровная страница, хороший свет';

  @override
  String get bookScanTipLightBody => 'Тени и загнутые страницы распознаются хуже.';

  @override
  String get bookScanTipOrderTitle => 'Страница за страницей';

  @override
  String get bookScanTipOrderBody => 'Если рецепт продолжается на следующей странице, части будут объединены автоматически.';

  @override
  String get bookScanTipPagesTitle => 'Номера страниц сохраняются';

  @override
  String get bookScanTipPagesBody => 'Каждый рецепт сохраняется с номером страницы, с которой он взят.';

  @override
  String get bookScanStart => 'Начать сканирование';

  @override
  String get bookScanChoosePhotos => 'Выбрать готовые фото';

  @override
  String get bookScanChoosePhotosShort => 'Выбрать фото';

  @override
  String get bookScanTile => 'Страницы книги';

  @override
  String get bookScanMoreSubtitle => 'Превратите страницы печатных кулинарных книг в рецепты';

  @override
  String get bookScanPrivacy => 'Страницы распознаются на этом устройстве. Ничего не загружается.';

  @override
  String get bookScanPrivacySynced => 'Страницы распознаются на этом устройстве. Добавленные рецепты синхронизируются вместе с фото.';

  @override
  String get bookScanCameraDenied => 'Доступ к камере для Recipe Spellbook отключён. Включите его в настройках или выберите уже сделанные фото.';

  @override
  String get bookScanScannerFailed => 'Не удалось открыть сканер. Вы можете выбрать уже сделанные фото.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Предыдущее сканирование было прервано. Его $count страницы всё ещё на этом устройстве.',
      many: 'Предыдущее сканирование было прервано. Его $count страниц всё ещё на этом устройстве.',
      few: 'Предыдущее сканирование было прервано. Его $count страницы всё ещё на этом устройстве.',
      one: 'Предыдущее сканирование было прервано. Его $count страница всё ещё на этом устройстве.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Распознать $count страницы',
      many: 'Распознать $count страниц',
      few: 'Распознать $count страницы',
      one: 'Распознать $count страницу',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'Эту книгу можно только просматривать, поэтому добавить в неё рецепты нельзя.';

  @override
  String get bookScanReadingTitle => 'Распознаём страницы';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Страница $current из $total';
  }

  @override
  String get bookScanFindingRecipes => 'Ищем рецепты';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count рецепта',
      many: 'Найдено $count рецептов',
      few: 'Найдено $count рецепта',
      one: 'Найден $count рецепт',
      zero: 'Рецепты не найдены',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String bookScanPage(String page) {
    return 'с. $page';
  }

  @override
  String bookScanPages(String pages) {
    return 'с. $pages';
  }

  @override
  String bookScanSource(String book, String page) {
    return '$book, с. $page';
  }

  @override
  String bookScanSourcePages(String book, String pages) {
    return '$book, с. $pages';
  }

  @override
  String get bookScanNoPageNumbers => 'Номера страниц не найдены';

  @override
  String get bookScanSetPageNumbers => 'Указать номера страниц';

  @override
  String get bookScanChangePageNumbers => 'Номера страниц';

  @override
  String get bookScanPageNumbersTitle => 'Номера страниц';

  @override
  String get bookScanFirstPageLabel => 'Первая страница';

  @override
  String get bookScanFirstPageHelp => 'Номер, напечатанный на первой отсканированной странице. Остальные идут по порядку.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ингредиента',
      many: '$count ингредиентов',
      few: '$count ингредиента',
      one: '$count ингредиент',
      zero: 'Нет ингредиентов',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шага',
      many: '$count шагов',
      few: '$count шага',
      one: '$count шаг',
      zero: 'Нет шагов',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Нужно название';

  @override
  String get bookScanIssueIngredients => 'Ингредиенты не найдены';

  @override
  String get bookScanIssueSteps => 'Шаги не найдены';

  @override
  String get bookScanDuplicate => 'Уже есть в этой книге';

  @override
  String get bookScanUntitled => 'Рецепт без названия';

  @override
  String get bookScanMergeNext => 'Объединить со следующим';

  @override
  String get bookScanSplit => 'Разделить на два';

  @override
  String get bookScanDiscarded => 'Рецепт убран';

  @override
  String get bookScanMerged => 'Рецепты объединены';

  @override
  String get bookScanSplitHelp => 'Нажмите на строку, с которой начинается второй рецепт.';

  @override
  String get bookScanSplitEditedNote => 'Обе части будут заново распознаны со страницы, поэтому ваши правки в этом рецепте будут заменены.';

  @override
  String get bookScanSplitFailed => 'С этой строки не может начинаться второй рецепт.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count рецепта',
      many: 'Добавить $count рецептов',
      few: 'Добавить $count рецепта',
      one: 'Добавить $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return 'Добавляем $current из $total';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта добавлено в «$book»',
      many: '$count рецептов добавлено в «$book»',
      few: '$count рецепта добавлено в «$book»',
      one: '$count рецепт добавлен в «$book»',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось добавить $count рецепта',
      many: 'Не удалось добавить $count рецептов',
      few: 'Не удалось добавить $count рецепта',
      one: 'Не удалось добавить $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Выберите книгу';

  @override
  String get bookScanChooseCookbook => 'Выберите кулинарную книгу, в которую попадут отсканированные рецепты.';

  @override
  String get bookScanNoCookbook => 'Нет кулинарной книги, в которую можно добавить рецепты.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return 'Книги «$book» больше нет на этом устройстве. Выберите книгу для этих рецептов.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return 'Книги «$book» больше нет на этом устройстве, а другой книги для этих рецептов нет.';
  }

  @override
  String get bookScanMore => 'Сканировать ещё страницы';

  @override
  String get bookScanEmptyTitle => 'Рецепты не найдены';

  @override
  String get bookScanEmptyBody => 'Страницы распознаны, но ни одна из них не похожа на рецепт. Попробуйте ещё раз так, чтобы вся страница была в кадре.';

  @override
  String get bookScanNothingReadTitle => 'Ничего не удалось распознать';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось распознать ни одну из $count страниц. Попробуйте ещё раз при хорошем освещении, чтобы вся страница была в кадре.',
      many: 'Не удалось распознать ни одну из $count страниц. Попробуйте ещё раз при хорошем освещении, чтобы вся страница была в кадре.',
      few: 'Не удалось распознать ни одну из $count страниц. Попробуйте ещё раз при хорошем освещении, чтобы вся страница была в кадре.',
      one: 'Не удалось распознать ни одну из $count страницы. Попробуйте ещё раз при хорошем освещении, чтобы вся страница была в кадре.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'Больше нечего добавить';

  @override
  String get bookScanNothingLeftBody => 'Все найденные рецепты добавлены или убраны. Отсканируйте ещё страницы или вернитесь назад.';

  @override
  String get bookScanTryAgain => 'Сканировать снова';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось распознать $count страницы. Отсканируйте их снова, чтобы добавить недостающее.',
      many: 'Не удалось распознать $count страниц. Отсканируйте их снова, чтобы добавить недостающее.',
      few: 'Не удалось распознать $count страницы. Отсканируйте их снова, чтобы добавить недостающее.',
      one: 'Не удалось распознать $count страницу. Отсканируйте их снова, чтобы добавить недостающее.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось распознать фото $photos. Отсканируйте эти страницы снова, чтобы добавить недостающее.',
      one: 'Не удалось распознать фото $photos. Отсканируйте эту страницу снова, чтобы добавить недостающее.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'Отменить сканирование?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count найденных рецепта не будут добавлены.',
      many: '$count найденных рецептов не будут добавлены.',
      few: '$count найденных рецепта не будут добавлены.',
      one: '$count найденный рецепт не будет добавлен.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Продолжить проверку';

  @override
  String get bookScanEditTitle => 'Редактировать рецепт';

  @override
  String get bookScanFieldPage => 'Страница';

  @override
  String get bookScanFieldSteps => 'Шаги';

  @override
  String get bookScanIngredientsHelp => 'По одному на строку. Поставьте двоеточие в конце строки, чтобы сделать её заголовком.';

  @override
  String get bookScanStepsHelp => 'Один шаг на строку.';

  @override
  String get bookScanViewPage => 'Посмотреть страницу';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Страница $current из $total';
  }

  @override
  String get bookScanOptions => 'Ещё';

  @override
  String get recipeSourceOpen => 'Открыть источник';

  @override
  String get cookbookEdit => 'Редактировать книгу';

  @override
  String get cookbookDelete => 'Удалить книгу';

  @override
  String get cookbookDeleteConfirm => 'Удалить эту книгу и все рецепты?';

  @override
  String cookbookRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
      zero: 'Нет рецептов',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Деликатесы';

  @override
  String get shoppingCannedGoods => 'Консервы и супы';

  @override
  String get shoppingCondiments => 'Соусы и приправы';

  @override
  String get shoppingGrainsAndPasta => 'Крупы, макароны и рис';

  @override
  String get shoppingCookingAndBaking => 'Готовка и выпечка';

  @override
  String get shoppingBreakfastCereal => 'Завтрак и хлопья';

  @override
  String get shoppingBeerWineSpirits => 'Пиво, вино и крепкие напитки';

  @override
  String get shoppingBaby => 'Товары для малышей';

  @override
  String get shoppingPet => 'Товары для животных';

  @override
  String get shoppingHousehold => 'Хозяйственные товары';

  @override
  String get shoppingPersonalCare => 'Уход за собой';

  @override
  String get plannerTitle => 'Планировщик питания';

  @override
  String get plannerEmpty => 'Нет запланированных блюд';

  @override
  String get plannerEmptySubtitle => 'Нажмите + чтобы добавить блюдо';

  @override
  String get plannerAddMeal => 'Добавить блюдо';

  @override
  String get plannerToday => 'Сегодня';

  @override
  String get plannerThisWeek => 'На этой неделе';

  @override
  String get plannerBreakfast => 'Завтрак';

  @override
  String get plannerLunch => 'Обед';

  @override
  String get plannerDinner => 'Ужин';

  @override
  String get plannerSnack => 'Перекус';

  @override
  String get shoppingTitle => 'Список покупок';

  @override
  String get addFirstItem => 'Добавьте первый элемент';

  @override
  String get addAMeal => 'Добавить блюдо';

  @override
  String get clearFilters => 'Сбросить фильтры';

  @override
  String get shoppingEmpty => 'Ваш список пуст';

  @override
  String get shoppingEmptySubtitle => 'Добавьте товары или импортируйте из рецептов';

  @override
  String get shoppingAddItem => 'Добавить товар...';

  @override
  String get shoppingCheckedItems => 'Отмеченные товары';

  @override
  String get shoppingClearChecked => 'Удалить отмеченные';

  @override
  String get shoppingClearAll => 'Удалить всё';

  @override
  String get shoppingCategories => 'Категории покупок';

  @override
  String get shoppingUncategorized => 'Без категории';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товара',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
      zero: 'Нет товаров',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Общий';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get settingsAppearance => 'Внешний вид';

  @override
  String get settingsTheme => 'Тема';

  @override
  String get settingsThemeMode => 'Режим темы';

  @override
  String get settingsThemeModeSystem => 'Системный';

  @override
  String get settingsThemeModeLight => 'Светлый';

  @override
  String get settingsThemeModeDark => 'Тёмный';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsMeasurements => 'Единицы измерения';

  @override
  String get settingsMeasurementsUS => 'США (стаканы, унции)';

  @override
  String get settingsMeasurementsMetric => 'Метрические (мл, г)';

  @override
  String get settingsKitchenBuddy => 'Режим RPG';

  @override
  String get settingsKitchenBuddySubtitle => 'Включить текст и изображения в стиле фэнтези';

  @override
  String get settingsRecipes => 'Рецепты';

  @override
  String get settingsManageCourses => 'Управление блюдами';

  @override
  String get settingsManageCategories => 'Управление категориями';

  @override
  String get settingsManageTags => 'Управление тегами';

  @override
  String get settingsData => 'Данные';

  @override
  String get settingsExport => 'Экспорт данных';

  @override
  String get settingsExportSubtitle => 'Резервная копия рецептов';

  @override
  String get settingsImport => 'Импорт данных';

  @override
  String get settingsImportSubtitle => 'Восстановить из резервной копии';

  @override
  String get settingsImportFromApps => 'Импорт из других приложений';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela и другие';

  @override
  String get settingsAbout => 'О приложении';

  @override
  String settingsVersion(String version) {
    return 'Версия $version';
  }

  @override
  String get settingsPrivacy => 'Политика конфиденциальности';

  @override
  String get settingsTerms => 'Условия использования';

  @override
  String get settingsFeedback => 'Отправить отзыв';

  @override
  String get importTitle => 'Импорт';

  @override
  String get importCreate => 'Создать';

  @override
  String get importCreateSubtitle => 'Напишите собственный рецепт';

  @override
  String get importSubtitle => 'Из URL, изображения или файла';

  @override
  String get importChooseMethod => 'Как вы хотите добавить рецепт?';

  @override
  String get importProgress => 'Импорт рецепта...';

  @override
  String get importFromURL => 'Из URL';

  @override
  String get importFromImage => 'Из изображения';

  @override
  String get importFromFile => 'Из файла';

  @override
  String get importFromText => 'Импорт из текста';

  @override
  String get importProcessing => 'Обработка...';

  @override
  String get importSuccess => 'Рецепт успешно импортирован';

  @override
  String get importError => 'Не удалось импортировать рецепт';

  @override
  String get importBulkTitle => 'Импорт рецептов';

  @override
  String importBulkFound(int count) {
    return 'Найдено $count рецептов';
  }

  @override
  String get importBulkImportAll => 'Импортировать всё';

  @override
  String get importBulkImportFirst => 'Импортировать первый';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Поиск рецептов...';

  @override
  String get searchNoResults => 'Рецепты не найдены';

  @override
  String get searchFilters => 'Фильтры';

  @override
  String get actionSave => 'Сохранить';

  @override
  String get actionCancel => 'Отмена';

  @override
  String get actionDelete => 'Удалить';

  @override
  String get actionEdit => 'Редактировать';

  @override
  String get actionAdd => 'Добавить';

  @override
  String get actionDone => 'Готово';

  @override
  String get actionClose => 'Закрыть';

  @override
  String get actionConfirm => 'Подтвердить';

  @override
  String get actionUndo => 'Отменить';

  @override
  String get actionRetry => 'Повторить';

  @override
  String get actionCopy => 'Копировать';

  @override
  String get actionPaste => 'Вставить';

  @override
  String get actionOk => 'ОК';

  @override
  String get actionShare => 'Поделиться';

  @override
  String get actionClear => 'Очистить';

  @override
  String get errorGeneric => 'Что-то пошло не так';

  @override
  String get errorNetwork => 'Ошибка сети. Проверьте подключение.';

  @override
  String get errorNotFound => 'Не найдено';

  @override
  String get errorInvalidURL => 'Неверный URL';

  @override
  String get successSaved => 'Успешно сохранено';

  @override
  String get successDeleted => 'Успешно удалено';

  @override
  String get successCopied => 'Скопировано в буфер обмена';

  @override
  String get confirmDeleteTitle => 'Подтвердите удаление';

  @override
  String get confirmDeleteMessage => 'Это действие нельзя отменить.';

  @override
  String get emptyStateTitle => 'Здесь пока ничего нет';

  @override
  String get emptyStateSubtitle => 'Начните с добавления первого элемента';

  @override
  String get dateToday => 'Сегодня';

  @override
  String get dateYesterday => 'Вчера';

  @override
  String get dateTomorrow => 'Завтра';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'минуты',
      many: 'минут',
      few: 'минуты',
      one: 'минута',
    );
    return '$count $_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'часа',
      many: 'часов',
      few: 'часа',
      one: 'час',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Корзина';

  @override
  String get trashEmpty => 'Корзина пуста';

  @override
  String get trashEmptySubtitle => 'Удалённые рецепты хранятся здесь 30 дней';

  @override
  String get trashRestore => 'Восстановить';

  @override
  String get trashRestored => 'восстановлено';

  @override
  String get trashDeletePermanently => 'Удалить навсегда';

  @override
  String get trashEmptyTrash => 'Очистить корзину';

  @override
  String get trashEmptyConfirm => 'Это навсегда удалит все рецепты в корзине. Действие нельзя отменить.';

  @override
  String get trashEmptied => 'Корзина очищена';

  @override
  String get trashDeleted => 'Удалено';

  @override
  String get trashDeletedToday => 'Удалено сегодня';

  @override
  String get trashDeletedYesterday => 'Удалено вчера';

  @override
  String trashDeletedDaysAgo(int days) {
    return 'Удалено $days дней назад';
  }

  @override
  String get trashExpiresToday => 'Истекает сегодня';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Осталось',
      many: 'Осталось',
      few: 'Осталось',
      one: 'Остался',
    );
    String _temp1 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'дня',
      many: 'дней',
      few: 'дня',
      one: 'день',
    );
    return '$_temp0 $days $_temp1';
  }

  @override
  String get cookingModeTitle => 'Режим готовки';

  @override
  String get cookingSetTimer => 'Установить таймер';

  @override
  String get cookingTimerDone => 'Таймер готов!';

  @override
  String get cookingTimerFinished => 'Ваш таймер завершился.';

  @override
  String get cookingExitTitle => 'Выйти из режима готовки?';

  @override
  String get cookingExitMessage => 'Ваш прогресс будет потерян.';

  @override
  String get cookingExit => 'Выйти';

  @override
  String get cookingFinish => 'Завершить';

  @override
  String get taxonomyAddCourse => 'Добавить блюдо';

  @override
  String get taxonomyEditCourse => 'Редактировать блюдо';

  @override
  String get taxonomyDeleteCourse => 'Удалить блюдо?';

  @override
  String get taxonomyAddCategory => 'Добавить категорию';

  @override
  String get taxonomyEditCategory => 'Редактировать категорию';

  @override
  String get taxonomyDeleteCategory => 'Удалить категорию?';

  @override
  String get taxonomyBuiltIn => 'Встроенное';

  @override
  String get taxonomyCustom => 'Пользовательское';

  @override
  String get taxonomyRestoreDefaults => 'Восстановить по умолчанию';

  @override
  String get taxonomyDefaultsRestored => 'Пользовательские элементы удалены, настройки по умолчанию восстановлены';

  @override
  String get taxonomyCourseName => 'Название блюда';

  @override
  String get taxonomyCourseNameHint => 'напр., Бранч, Закуска';

  @override
  String get taxonomyCategoryName => 'Название категории';

  @override
  String get taxonomyCategoryNameHint => 'напр., Без глютена, Низкоуглеводное';

  @override
  String get taxonomyEmojiHint => 'Нажмите поле эмодзи для редактирования';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return 'Удалить \"$name\"? Рецепты с этим блюдом станут без категории.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return 'Удалить \"$name\"? Рецепты с этой категорией станут без категории.';
  }

  @override
  String get settingsQuickAccess => 'Быстрый доступ';

  @override
  String get settingsPlaceholders => 'Изображения по умолчанию';

  @override
  String get actionView => 'Просмотр';

  @override
  String get browseViewAll => 'Просмотреть все рецепты';

  @override
  String browseRecipesTotal(int count) {
    return '$count рецептов всего';
  }

  @override
  String get browseCourses => 'Блюда';

  @override
  String get browseCategories => 'Категории';

  @override
  String get browseNoCourse => 'Без блюда';

  @override
  String get browseUncategorized => 'Без категории';

  @override
  String get favoritesTitle => 'Избранное';

  @override
  String get favoritesEmpty => 'Нет избранных рецептов';

  @override
  String get favoritesEmptySubtitle => 'Нажмите на звёздочку рецепта чтобы добавить его сюда';

  @override
  String get favoritesRemoved => 'Удалено из избранного';

  @override
  String get recentTitle => 'Недавно просмотренные';

  @override
  String get recentEmpty => 'Нет недавних рецептов';

  @override
  String get recentEmptySubtitle => 'Здесь появятся рецепты, которые вы просматривали';

  @override
  String get recentJustNow => 'Только что';

  @override
  String recentMinutesAgo(int count) {
    return '$count мин назад';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count ч назад';
  }

  @override
  String get recentYesterday => 'Вчера';

  @override
  String recentDaysAgo(int count) {
    return '$count дней назад';
  }

  @override
  String get importFromUrl => 'Импорт из URL';

  @override
  String get importUrlHint => 'URL рецепта';

  @override
  String get importUrlPlaceholder => 'https://example.com/recipe';

  @override
  String get importFetch => 'Получить рецепт';

  @override
  String get importFetching => 'Загрузка...';

  @override
  String get importPreview => 'Предпросмотр';

  @override
  String get importRecipeFound => 'Рецепт найден!';

  @override
  String get importReviewSave => 'Просмотреть и сохранить';

  @override
  String get importEditBeforeSave => 'Вы можете отредактировать рецепт перед сохранением';

  @override
  String get importSupportedSites => 'Поддерживаемые сайты';

  @override
  String get importSupportedSitesInfo => 'Работает с большинством кулинарных сайтов!';

  @override
  String get importFromScan => 'Сканировать рецепт';

  @override
  String get importFromPdf => 'Импорт из PDF';

  @override
  String get cookbookNew => 'Новая книга';

  @override
  String get cookbookNameLabel => 'Название книги';

  @override
  String get cookbookNameHint => 'напр., Семейные рецепты';

  @override
  String get cookbookDescLabel => 'Описание';

  @override
  String get cookbookDescHint => 'Коллекция рецептов...';

  @override
  String get cookbookAddCover => 'Добавить обложку';

  @override
  String get cookbookTapToAdd => 'Нажмите чтобы добавить изображение обложки';

  @override
  String get cookbookDeleteTitle => 'Удалить книгу?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Эта книга содержит $count $_temp0. Всё будет перемещено в корзину.';
  }

  @override
  String get cookbookCannotDelete => 'Нельзя удалить единственную книгу';

  @override
  String get fontSizeTitle => 'Размер текста';

  @override
  String get fontSizeReset => 'Восстановить по умолчанию';

  @override
  String get fontSizeSmaller => 'Уменьшить текст';

  @override
  String get fontSizeLarger => 'Увеличить текст';

  @override
  String get defaultCookbookName => 'Мои рецепты';

  @override
  String get defaultCookbookDescription => 'Ваша личная коллекция рецептов';

  @override
  String get defaultShoppingListName => 'Список покупок';

  @override
  String get courseBreakfast => 'Завтрак';

  @override
  String get courseLunch => 'Обед';

  @override
  String get courseDinner => 'Ужин';

  @override
  String get courseAppetizer => 'Закуска';

  @override
  String get courseSoup => 'Суп';

  @override
  String get courseSalad => 'Салат';

  @override
  String get courseMain => 'Основное блюдо';

  @override
  String get courseSide => 'Гарнир';

  @override
  String get courseDessert => 'Десерт';

  @override
  String get courseSnack => 'Перекус';

  @override
  String get courseBeverage => 'Напиток';

  @override
  String get categoryQuick => 'Быстро и просто';

  @override
  String get categoryHealthy => 'Полезное';

  @override
  String get categoryComfort => 'Домашняя кухня';

  @override
  String get categoryVegetarian => 'Вегетарианское';

  @override
  String get categoryVegan => 'Веганское';

  @override
  String get categoryGlutenFree => 'Без глютена';

  @override
  String get categoryDairyFree => 'Без молочных продуктов';

  @override
  String get categoryLowCarb => 'Низкоуглеводное';

  @override
  String get categorySpicy => 'Острое';

  @override
  String get categoryFamilyFriendly => 'Для всей семьи';

  @override
  String get categoryParty => 'Вечеринка';

  @override
  String get categoryHoliday => 'Праздники';

  @override
  String get categoryBbq => 'Гриль и барбекю';

  @override
  String get categoryBaking => 'Выпечка';

  @override
  String get shoppingProduce => 'Овощи и фрукты';

  @override
  String get shoppingDairy => 'Молочные продукты и яйца';

  @override
  String get shoppingMeat => 'Мясо и птица';

  @override
  String get shoppingSeafood => 'Морепродукты';

  @override
  String get shoppingBakery => 'Хлебобулочные';

  @override
  String get shoppingFrozen => 'Замороженные';

  @override
  String get shoppingPantry => 'Кладовая';

  @override
  String get shoppingSpices => 'Специи и приправы';

  @override
  String get shoppingBeverages => 'Напитки';

  @override
  String get shoppingSnacks => 'Снеки';

  @override
  String get shoppingInternational => 'Международные';

  @override
  String get shoppingOther => 'Другое';

  @override
  String get unitCup => 'стакан';

  @override
  String get unitCups => 'стаканов';

  @override
  String get unitTablespoon => 'столовая ложка';

  @override
  String get unitTablespoonAbbrev => 'ст. л.';

  @override
  String get unitTeaspoon => 'чайная ложка';

  @override
  String get unitTeaspoonAbbrev => 'ч. л.';

  @override
  String get unitFluidOunce => 'жидкая унция';

  @override
  String get unitFluidOunceAbbrev => 'фл. унц.';

  @override
  String get unitPint => 'пинта';

  @override
  String get unitQuart => 'кварта';

  @override
  String get unitGallon => 'галлон';

  @override
  String get unitMilliliter => 'миллилитр';

  @override
  String get unitMilliliterAbbrev => 'мл';

  @override
  String get unitLiter => 'литр';

  @override
  String get unitLiterAbbrev => 'л';

  @override
  String get unitOunce => 'унция';

  @override
  String get unitOunceAbbrev => 'унц.';

  @override
  String get unitPound => 'фунт';

  @override
  String get unitPoundAbbrev => 'фунт';

  @override
  String get unitGram => 'грамм';

  @override
  String get unitGramAbbrev => 'г';

  @override
  String get unitKilogram => 'килограмм';

  @override
  String get unitKilogramAbbrev => 'кг';

  @override
  String get unitPinch => 'щепотка';

  @override
  String get unitDash => 'капля';

  @override
  String get unitClove => 'зубчик';

  @override
  String get unitCloves => 'зубчиков';

  @override
  String get unitHead => 'головка';

  @override
  String get unitBunch => 'пучок';

  @override
  String get unitCan => 'банка';

  @override
  String get unitPackage => 'упаковка';

  @override
  String get unitSlice => 'ломтик';

  @override
  String get unitSlices => 'ломтиков';

  @override
  String get unitPiece => 'кусок';

  @override
  String get unitPieces => 'кусков';

  @override
  String get unitWhole => 'целый';

  @override
  String get unitLarge => 'большой';

  @override
  String get unitMedium => 'средний';

  @override
  String get unitSmall => 'маленький';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'дюйм';

  @override
  String get unitInches => 'дюймов';

  @override
  String get unitInchAbbrev => 'дюйм';

  @override
  String get unitCentimeter => 'сантиметр';

  @override
  String get unitCentimeterAbbrev => 'см';

  @override
  String get unitMillimeter => 'миллиметр';

  @override
  String get unitMillimeterAbbrev => 'мм';

  @override
  String get convertUnitsTitle => 'Конвертировать единицы';

  @override
  String get convertMetricToImperial => 'Метрические → Имперские';

  @override
  String get convertMetricToImperialDesc => 'мл → фл. унц., г → унц., кг → фунт';

  @override
  String get convertImperialToMetric => 'Имперские → Метрические';

  @override
  String get convertImperialToMetricDesc => 'стаканы → мл, унц. → г, ч. л. → мл';

  @override
  String get convertResetToOriginal => 'Восстановить оригинал';

  @override
  String get settingsRecipeLayout => 'Макет рецепта';

  @override
  String get settingsRecipeLayoutDescription => 'Выберите как отображаются ингредиенты и инструкции';

  @override
  String get settingsRecipeDisplay => 'Отображение рецептов';

  @override
  String get layoutStacked => 'Стопкой';

  @override
  String get layoutStackedDescription => 'Весь контент в прокручиваемом списке';

  @override
  String get layoutTabbed => 'Вкладки';

  @override
  String get layoutTabbedDescription => 'Листайте между ингредиентами и инструкциями';

  @override
  String get recipeSwipeHint => 'Листайте для смены раздела';

  @override
  String get recipeIngredients => 'Ингредиенты';

  @override
  String get recipeInstructions => 'Инструкции';

  @override
  String get dateNextWeek => 'На следующей неделе';

  @override
  String get timeJustNow => 'Только что';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты назад',
      many: '$count минут назад',
      few: '$count минуты назад',
      one: '$count минуту назад',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа назад',
      many: '$count часов назад',
      few: '$count часа назад',
      one: '$count час назад',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дня назад',
      many: '$count дней назад',
      few: '$count дня назад',
      one: '$count день назад',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели назад',
      many: '$count недель назад',
      few: '$count недели назад',
      one: '$count неделю назад',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count месяца назад',
      many: '$count месяцев назад',
      few: '$count месяца назад',
      one: '$count месяц назад',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count года назад',
      many: '$count лет назад',
      few: '$count года назад',
      one: '$count год назад',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count минуты',
      many: '$count минут',
      few: '$count минуты',
      one: '$count минуту',
    );
    return 'через $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count часа',
      many: '$count часов',
      few: '$count часа',
      one: '$count час',
    );
    return 'через $_temp0';
  }

  @override
  String durationMinutes(int count) {
    return '$count мин';
  }

  @override
  String durationHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ч',
      many: '$count ч',
      few: '$count ч',
      one: '$count ч',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours ч $minutes мин';
  }

  @override
  String countRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
      zero: 'Нет рецептов',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ингредиента',
      many: '$count ингредиентов',
      few: '$count ингредиента',
      one: '$count ингредиент',
      zero: 'Нет ингредиентов',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шага',
      many: '$count шагов',
      few: '$count шага',
      one: '$count шаг',
      zero: 'Нет шагов',
    );
    return '$_temp0';
  }

  @override
  String countItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count товара',
      many: '$count товаров',
      few: '$count товара',
      one: '$count товар',
      zero: 'Нет товаров',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    return '$count выбрано';
  }

  @override
  String get errorGenericTitle => 'Ошибка';

  @override
  String get errorGenericMessage => 'Что-то пошло не так. Попробуйте снова.';

  @override
  String get errorNetworkTitle => 'Ошибка подключения';

  @override
  String get errorNetworkMessage => 'Проверьте интернет-соединение и попробуйте снова.';

  @override
  String get errorNotFoundTitle => 'Не найдено';

  @override
  String get errorNotFoundMessage => 'Запрошенный контент не найден.';

  @override
  String get errorInvalidUrlTitle => 'Неверный URL';

  @override
  String get errorInvalidUrlMessage => 'Введите корректный URL, начинающийся с http:// или https://';

  @override
  String get errorPermissionDenied => 'Доступ запрещён';

  @override
  String get errorStorageFull => 'Память заполнена';

  @override
  String get errorFileNotFound => 'Файл не найден';

  @override
  String get errorUnsupportedFormat => 'Неподдерживаемый формат файла';

  @override
  String get errorParsingFailed => 'Не удалось обработать содержимое';

  @override
  String get errorSaveFailed => 'Не удалось сохранить';

  @override
  String get errorLoadFailed => 'Не удалось загрузить';

  @override
  String get errorDeleteFailed => 'Не удалось удалить';

  @override
  String get errorImportFailed => 'Не удалось импортировать';

  @override
  String get errorExportFailed => 'Не удалось экспортировать';

  @override
  String get errorCameraAccess => 'Нет доступа к камере';

  @override
  String get errorGalleryAccess => 'Нет доступа к галерее';

  @override
  String get errorTimeout => 'Время ожидания истекло';

  @override
  String get errorServerError => 'Ошибка сервера. Попробуйте позже.';

  @override
  String get errorNoRecipeFound => 'Рецепт не найден на этой странице';

  @override
  String get errorInvalidRecipe => 'Неверные данные рецепта';

  @override
  String get errorDuplicateRecipe => 'Этот рецепт уже существует';

  @override
  String get validationRequired => 'Это поле обязательно';

  @override
  String validationTooShort(int min) {
    return 'Должно содержать не менее $min символов';
  }

  @override
  String validationTooLong(int max) {
    return 'Должно содержать менее $max символов';
  }

  @override
  String get validationInvalidEmail => 'Введите корректный email';

  @override
  String get validationInvalidUrl => 'Введите корректный URL';

  @override
  String get validationInvalidNumber => 'Введите корректное число';

  @override
  String validationMinValue(int min) {
    return 'Должно быть не менее $min';
  }

  @override
  String validationMaxValue(int max) {
    return 'Должно быть не более $max';
  }

  @override
  String get photoTakePhoto => 'Сделать фото';

  @override
  String get photoChooseFromGallery => 'Выбрать из галереи';

  @override
  String get photoRemoveImage => 'Удалить изображение';

  @override
  String get shareAsText => 'Текст';

  @override
  String get shareAsImage => 'Изображение';

  @override
  String get shareAsFile => 'Поделиться файлом';

  @override
  String get shareQrCode => 'QR-код рецепта';

  @override
  String get languageSystem => 'Системный язык';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Оригинал';

  @override
  String get scalingHalf => 'Половина';

  @override
  String get scalingDouble => 'Двойной';

  @override
  String get scalingTriple => 'Тройной';

  @override
  String get scalingCustom => 'Пользовательский';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порции',
      many: '$count порций',
      few: '$count порции',
      one: '$count порция',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Импорт рецепта';

  @override
  String get importFile => 'Файл';

  @override
  String get importImage => 'Изображение';

  @override
  String get importPaste => 'Вставить';

  @override
  String get importPasteUrl => 'Вставьте URL рецепта';

  @override
  String get importOr => 'OR';

  @override
  String get importSupportsFormats => 'Поддерживается экспорт из Paprika, Mela, а также JSON и ZIP';

  @override
  String get importFromSocialMedia => 'Импортируйте рецепты из любой соцсети или с любого сайта.';

  @override
  String get tagsTitle => 'Теги';

  @override
  String get tagsSelect => 'Выбрать теги';

  @override
  String get tagsNoTags => 'Нет тегов';

  @override
  String get tagsCreate => 'Создать тег';

  @override
  String get tagsCreateNew => 'Создать новый тег';

  @override
  String get tagsEnterName => 'Название тега';

  @override
  String get tagsSearch => 'Поиск тегов...';

  @override
  String get tagsSuggested => 'Предлагаемые теги';

  @override
  String get tagsRecent => 'Недавно использованные';

  @override
  String get tagsAll => 'Все теги';

  @override
  String get tagVegetarian => 'Вегетарианское';

  @override
  String get tagVegan => 'Веганское';

  @override
  String get tagGlutenFree => 'Без глютена';

  @override
  String get tagDairyFree => 'Без молочных';

  @override
  String get tagNutFree => 'Без орехов';

  @override
  String get tagLowCarb => 'Низкоуглеводное';

  @override
  String get tagKeto => 'Кето';

  @override
  String get tagPaleo => 'Палео';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Быстрое';

  @override
  String get tagEasy => 'Простое';

  @override
  String get tagHealthy => 'Полезное';

  @override
  String get tagComfortFood => 'Домашняя еда';

  @override
  String get tagFamilyFriendly => 'Для семьи';

  @override
  String get tagKidFriendly => 'Для детей';

  @override
  String get tagMealPrep => 'Заготовка';

  @override
  String get tagOnePot => 'Одна кастрюля';

  @override
  String get tagInstantPot => 'Мультиварка';

  @override
  String get tagSlowCooker => 'Медленноварка';

  @override
  String get tagAirFryer => 'Аэрофритюрница';

  @override
  String get tagGrill => 'Гриль';

  @override
  String get tagBBQ => 'Барбекю';

  @override
  String get tagHoliday => 'Праздники';

  @override
  String get tagParty => 'Вечеринка';

  @override
  String get tagBudget => 'Экономично';

  @override
  String get tagSpicy => 'Острое';

  @override
  String get tagSweet => 'Сладкое';

  @override
  String get tagSavory => 'Солёное';

  @override
  String get tagLight => 'Лёгкое';

  @override
  String get tagHearty => 'Сытное';

  @override
  String get tagSummer => 'Лето';

  @override
  String get tagWinter => 'Зима';

  @override
  String get tagFall => 'Осень';

  @override
  String get tagSpring => 'Весна';

  @override
  String get settingsImagePlaceholders => 'Изображения по умолчанию';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Выберите что отображается при отсутствии изображений';

  @override
  String get settingsQuickAccessSubtitle => 'Настроить быстрый доступ';

  @override
  String get settingsManageCoursesSubtitle => 'Добавлять, редактировать или удалять блюда';

  @override
  String get settingsManageCategoriesSubtitle => 'Добавлять, редактировать или удалять категории';

  @override
  String get settingsShoppingCategories => 'Категории покупок';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Организовывать товары по отделам';

  @override
  String get shoppingIngredientMappings => 'Привязки ингредиентов';

  @override
  String shoppingPriority(int priority) {
    return 'Приоритет: $priority';
  }

  @override
  String get shoppingAddCategory => 'Добавить категорию';

  @override
  String get shoppingEditCategory => 'Редактировать категорию';

  @override
  String get shoppingDeleteCategory => 'Удалить категорию?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return 'Удалить \"$name\"? Товары останутся без категории.';
  }

  @override
  String get shoppingCategoryName => 'Название';

  @override
  String get shoppingSearchIngredients => 'Поиск ингредиентов...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'привязки',
      many: 'привязок',
      few: 'привязки',
      one: 'привязка',
    );
    return 'Нажмите категорию для изменения расположения. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Категория для \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" перемещён в $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" сброшен на значение по умолчанию';
  }

  @override
  String get actionReset => 'Сбросить';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" перемещён в $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" сброшен на значение по умолчанию';
  }

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get addPhotoSubtitle => 'Нажмите чтобы выбрать из галереи или камеры';

  @override
  String get viewAllRecipes => 'Просмотреть все рецепты';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$count $_temp0 всего';
  }

  @override
  String get coursesTitle => 'Блюда';

  @override
  String get categoriesTitle => 'Категории';

  @override
  String get courseBrunch => 'Бранч';

  @override
  String get courseMainDish => 'Основное блюдо';

  @override
  String get courseSideDish => 'Гарнир';

  @override
  String get courseSauce => 'Соус';

  @override
  String get courseBread => 'Хлеб';

  @override
  String get categoryBean => 'Бобовые';

  @override
  String get categoryBread => 'Хлеб';

  @override
  String get categoryBurritoTaco => 'Буррито/Тако';

  @override
  String get categoryCasserole => 'Запеканка';

  @override
  String get categoryChickenSteakMeat => 'Курица/Стейк/Мясо';

  @override
  String get categoryDessert => 'Десерт';

  @override
  String get categoryFish => 'Рыба';

  @override
  String get categoryFruit => 'Фрукты';

  @override
  String get categoryPasta => 'Паста';

  @override
  String get categoryPizza => 'Пицца';

  @override
  String get categoryPork => 'Свинина';

  @override
  String get categoryRice => 'Рис';

  @override
  String get categorySandwich => 'Сэндвич';

  @override
  String get categorySeafood => 'Морепродукты';

  @override
  String get categorySoup => 'Суп';

  @override
  String get categoryVegetable => 'Овощи';

  @override
  String get or => 'или';

  @override
  String get and => 'и';

  @override
  String get wordOf => 'из';

  @override
  String get items => 'товаров';

  @override
  String get more => 'больше';

  @override
  String get moreLabel => 'Ещё';

  @override
  String get less => 'меньше';

  @override
  String get all => 'Все';

  @override
  String get none => 'Нет';

  @override
  String get other => 'Другое';

  @override
  String get custom => 'Пользовательский';

  @override
  String get defaultValue => 'По умолчанию';

  @override
  String get required => 'Обязательное';

  @override
  String get optional => 'Необязательное';

  @override
  String get photoChooseGallery => 'Выбрать из галереи';

  @override
  String get importFirstRecipe => 'Импортировать первый';

  @override
  String get importAllRecipes => 'Импортировать все';

  @override
  String get parseRecipe => 'Распознать рецепт';

  @override
  String get shareRecipe => 'Поделиться рецептом';

  @override
  String get shareExport => 'Экспорт';

  @override
  String shareServings(int count) {
    return 'Порции: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Подготовка: $minutes мин';
  }

  @override
  String shareCook(int minutes) {
    return 'Готовка: $minutes мин';
  }

  @override
  String get shareFromApp => 'Поделился из Recipe Spellbook ✨';

  @override
  String get shareCreatingCard => 'Создаю карточку рецепта...';

  @override
  String shareCheckRecipe(String title) {
    return 'Посмотрите этот рецепт: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Ошибка создания изображения: $error';
  }

  @override
  String get editItem => 'Редактировать товар';

  @override
  String get selectAll => 'Выбрать всё';

  @override
  String get selectNone => 'Снять выбор';

  @override
  String get viewPlanner => 'Открыть планировщик';

  @override
  String get planNow => 'Запланировать';

  @override
  String get loadingText => 'Загрузка...';

  @override
  String get errorText => 'Ошибка';

  @override
  String get errorLoadingMeals => 'Ошибка загрузки блюд';

  @override
  String get readingImage => 'Чтение изображения...';

  @override
  String get parsingRecipe => 'Обработка рецепта...';

  @override
  String get noTextInImage => 'Текст не найден на изображении';

  @override
  String failedProcessImage(String error) {
    return 'Не удалось обработать изображение: $error';
  }

  @override
  String get cookingModeExit => 'Выйти из режима готовки';

  @override
  String cookingModeStep(int current, int total) {
    return 'Шаг $current из $total';
  }

  @override
  String get cookingModePrevious => 'Назад';

  @override
  String get cookingModeNext => 'Далее';

  @override
  String get cookingModeFinish => 'Завершить';

  @override
  String get cookingModeCompleted => 'Рецепт готов!';

  @override
  String get cookingModeGreatJob => 'Отличная работа! Приятного аппетита.';

  @override
  String get mealPlanBreakfast => 'Завтрак';

  @override
  String get mealPlanLunch => 'Обед';

  @override
  String get mealPlanDinner => 'Ужин';

  @override
  String get mealPlanSnack => 'Перекус';

  @override
  String get mealPlanAddMeal => 'Добавить блюдо';

  @override
  String get mealPlanRemove => 'Удалить из плана';

  @override
  String get mealPlanNoMeals => 'Нет запланированных блюд';

  @override
  String get mealPlanTapToAdd => 'Нажмите + чтобы добавить блюдо';

  @override
  String get thisWeek => 'На этой неделе';

  @override
  String get itemName => 'Название товара';

  @override
  String get addToShoppingList => 'Добавить в список покупок';

  @override
  String get addToList => 'Добавить в список';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено',
      many: 'Добавлено',
      few: 'Добавлено',
      one: 'Добавлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$_temp0 $count $_temp1 в список';
  }

  @override
  String get scanToImport => 'Сканировать для импорта рецепта';

  @override
  String xOfY(int current, int total) {
    return '$current из $total';
  }

  @override
  String addItems(int count) {
    return 'Добавить $count товаров';
  }

  @override
  String failedToParse(String error) {
    return 'Обработка не удалась: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Импорт не удался: $error';
  }

  @override
  String get groupBy => 'Группировать по';

  @override
  String get cookbookHint => 'Нажмите для выбора • Удерживайте для редактирования';

  @override
  String get rename => 'Переименовать';

  @override
  String get renameCookbook => 'Переименовать книгу';

  @override
  String get seeAll => 'Смотреть всё';

  @override
  String get imagePlaceholders => 'Заглушки изображений';

  @override
  String get imagePlaceholdersSubtitle => 'Выберите, что показывать, если нет изображения';

  @override
  String get homeScreenSection => 'Главный экран';

  @override
  String get quickAccessSubtitle => 'Настройте, что показывать в быстром доступе';

  @override
  String get manageCoursesSubtitle => 'Добавить, изменить или удалить типы блюд';

  @override
  String get manageCategoriesSubtitle => 'Добавить, изменить или удалить категории';

  @override
  String get shoppingCategoriesSubtitle => 'Распределите товары по отделам магазина';

  @override
  String get syncSection => 'Синхронизация';

  @override
  String get cloudSync => 'Облачная синхронизация';

  @override
  String get comingSoon => 'Скоро';

  @override
  String get resetApp => 'Сбросить приложение';

  @override
  String get resetAppSubtitle => 'Удалить все данные навсегда';

  @override
  String get trashSubtitle => 'Удалённые рецепты (хранятся 30 дней)';

  @override
  String get importRecipeTitle => 'Импорт рецепта';

  @override
  String get importSocialMedia => 'Импортируйте рецепты из социальных сетей или любого сайта.';

  @override
  String get pasteRecipeUrl => 'Вставить URL рецепта';

  @override
  String get orDivider => 'ИЛИ';

  @override
  String get fileOption => 'Файл';

  @override
  String get imageOption => 'Изображение';

  @override
  String get pasteOption => 'Вставить';

  @override
  String get supportedFormats => 'Поддерживает Paprika, Mela, JSON, ZIP';

  @override
  String get pasteRecipeTitle => 'Вставить рецепт';

  @override
  String get pasteRecipeHint => 'Вставьте рецепт здесь...';

  @override
  String get quickAccessHelpIntro => 'Эти значки показывают почему рецепты здесь:';

  @override
  String get quickAccessHelpMealPlan => 'Запланировано на сегодня';

  @override
  String get quickAccessHelpPinned => 'Вы закрепили этот рецепт';

  @override
  String get quickAccessHelpRecent => 'Недавно просмотрено';

  @override
  String get openCalendar => 'Открыть календарь';

  @override
  String get editNotes => 'Редактировать заметки';

  @override
  String get addNotesHint => 'Добавить заметки...';

  @override
  String get moveToAnotherDay => 'Переместить на другой день';

  @override
  String get addToPlan => 'Добавить в план';

  @override
  String importBulkQuestion(int count) {
    return 'Импортировать все $count рецептов или выбрать индивидуально?';
  }

  @override
  String get importingRecipes => 'Импорт рецептов...';

  @override
  String importedRecipesCount(int count) {
    return 'Импортировано $count рецептов';
  }

  @override
  String get extractingArchive => 'Извлечение архива...';

  @override
  String get themeSpellbook => 'Spellbook';

  @override
  String get themeForest => 'Лес';

  @override
  String get themeOcean => 'Океан';

  @override
  String get themeSunset => 'Закат';

  @override
  String get themeMidnight => 'Полночь';

  @override
  String get themeRose => 'Роза';

  @override
  String get colorTheme => 'Цветовая тема';

  @override
  String get colorThemeSubtitle => 'Выберите цветовую палитру';

  @override
  String get preview => 'Предпросмотр';

  @override
  String get previewPrimary => 'Основной';

  @override
  String get previewSecondary => 'Вторичный';

  @override
  String get previewTertiary => 'Третичный';

  @override
  String get previewError => 'Ошибка';

  @override
  String get placeholderDescription => 'Выберите что отображается когда у рецептов или книг нет изображений.';

  @override
  String get recipePlaceholders => 'Изображения рецептов';

  @override
  String get cookbookPlaceholders => 'Изображения книг';

  @override
  String get defaultImages => 'Изображения по умолчанию';

  @override
  String get defaultImagesDescription => 'Стандартные изображения приложения для рецептов и книг';

  @override
  String get themeBased => 'На основе темы';

  @override
  String get themeBasedDescription => 'Градиент с логотипом согласно вашей теме';

  @override
  String get groupBySection => 'По отделу';

  @override
  String get groupByRecipe => 'По рецепту';

  @override
  String get groupByUngrouped => 'Без группировки';

  @override
  String get copyAsText => 'Копировать как текст';

  @override
  String get printList => 'Печать списка';

  @override
  String get manageLists => 'Управление списками';

  @override
  String get newList => 'Новый';

  @override
  String get newShoppingList => 'Новый список покупок';

  @override
  String get listNameHint => 'Название списка';

  @override
  String get recipeLayoutSetting => 'Макет';

  @override
  String get recipeLayoutSettingSubtitle => 'Выберите как отображаются рецепты';

  @override
  String get layoutTabbedOption => 'Вид с вкладками';

  @override
  String get layoutStackedOption => 'Вид стопкой';

  @override
  String get nutrientsTitle => 'Пищевая ценность';

  @override
  String get nutrientsSubtitle => 'Пищевая информация на порцию';

  @override
  String get addNutrients => 'Добавить пищевую информацию';

  @override
  String get calculateNutrients => 'Рассчитать из ингредиентов';

  @override
  String get nutrientsDisclaimer => 'Пищевая ценность является приблизительной.';

  @override
  String get calories => 'Калории';

  @override
  String get protein => 'Белки';

  @override
  String get carbohydrates => 'Углеводы';

  @override
  String get fat => 'Жиры';

  @override
  String get fiber => 'Клетчатка';

  @override
  String get sugar => 'Сахар';

  @override
  String get sodium => 'Натрий';

  @override
  String get cholesterol => 'Холестерин';

  @override
  String get saturatedFat => 'Насыщенные жиры';

  @override
  String get transFat => 'Транс-жиры';

  @override
  String get servingSize => 'Размер порции';

  @override
  String get perServing => 'На порцию';

  @override
  String get calculatingNutrients => 'Расчёт пищевой ценности...';

  @override
  String get nutrientsCalculated => 'Пищевая ценность рассчитана';

  @override
  String nutrientsFailed(String error) {
    return 'Не удалось рассчитать пищевую ценность: $error';
  }

  @override
  String get premiumFeature => 'Функция Premium';

  @override
  String get exportCurrentCookbook => 'Экспортировать текущую книгу';

  @override
  String get exporting => 'Экспорт...';

  @override
  String get exportAllCookbooks => 'Экспортировать все книги';

  @override
  String get importing => 'Импорт...';

  @override
  String get importFromJson => 'Импорт из JSON';

  @override
  String get importFromJsonSubtitle => 'Выбрать файл резервной копии';

  @override
  String get aboutDescription => 'Ваш магический помощник для организации, планирования и приготовления вкусных блюд.';

  @override
  String get madeWithLove => 'Сделано с ❤️ для поваров по всему миру';

  @override
  String get resetAppWarning => 'Это навсегда удалит все ваши рецепты, планы питания, списки покупок и настройки.';

  @override
  String get actionContinue => 'Продолжить';

  @override
  String get finalConfirmation => 'Финальное подтверждение';

  @override
  String get typeDeleteToConfirm => 'Введите УДАЛИТЬ для подтверждения';

  @override
  String get typeDeleteHint => 'УДАЛИТЬ';

  @override
  String get resetScopeLocal => 'локальные данные';

  @override
  String get resetScopeCloud => 'облачные данные';

  @override
  String get resetScopeAll => 'все данные и настройки';

  @override
  String get resetEverything => 'Сбросить всё';

  @override
  String get resettingApp => 'Сброс...';

  @override
  String get appResetSuccess => 'Приложение сброшено';

  @override
  String get resetFailed => 'Сброс не удался';

  @override
  String get successAdded => 'Успешно добавлено';

  @override
  String get selectToday => 'Выбрать сегодня';

  @override
  String get selectTomorrow => 'Выбрать завтра';

  @override
  String get addedManually => 'Добавлено вручную';

  @override
  String get unknownRecipe => 'Неизвестный рецепт';

  @override
  String get shoppingListEmpty => 'Ваш список покупок пуст';

  @override
  String get shoppingListEmptyHint => 'Добавьте товары или импортируйте из рецептов';

  @override
  String get settingsKitchenBuddyActive => 'Призываю магический текст...';

  @override
  String get shoppingCheckAll => 'Отметить всё';

  @override
  String get shoppingUncheckAll => 'Снять все отметки';

  @override
  String get shoppingManageLists => 'Управление списками';

  @override
  String get shoppingNewList => 'Новый список покупок';

  @override
  String get shoppingListName => 'Название списка';

  @override
  String get shoppingLists => 'Списки покупок';

  @override
  String get shoppingRenameList => 'Переименовать список';

  @override
  String get shoppingDeleteList => 'Удалить список?';

  @override
  String get categoryProduce => 'Овощи и фрукты';

  @override
  String get categoryDairy => 'Молочные продукты';

  @override
  String get categoryMeat => 'Мясо';

  @override
  String get categoryBakery => 'Хлебобулочные';

  @override
  String get categoryFrozen => 'Замороженные';

  @override
  String get categoryBeverages => 'Напитки';

  @override
  String get categoryPantry => 'Кладовая';

  @override
  String get categorySpices => 'Специи';

  @override
  String get categoryInternational => 'Международные';

  @override
  String get categorySnacks => 'Снеки';

  @override
  String get categoryOther => 'Другое';

  @override
  String get from => 'из';

  @override
  String get deleted => 'удалено';

  @override
  String get currently => 'Сейчас в';

  @override
  String get autoDetect => 'Автоопределение';

  @override
  String get category => 'Категория';

  @override
  String get actionNew => 'Новый';

  @override
  String get actionCreate => 'Создать';

  @override
  String get tagsAdd => 'Добавить тег';

  @override
  String get tagsSearchOrCreate => 'Поиск или создание тега...';

  @override
  String get tagsNoResults => 'Теги не найдены';

  @override
  String get color => 'Цвет';

  @override
  String get icon => 'Иконка';

  @override
  String get nutritionTitle => 'Пищевая ценность';

  @override
  String get nutritionEmpty => 'Нет данных о питательности';

  @override
  String get nutritionEmptyHint => 'Отредактируйте рецепт и рассчитайте питательность из ингредиентов';

  @override
  String get scaled => 'масштабировано';

  @override
  String get nutritionCalculate => 'Рассчитать питательность';

  @override
  String get nutritionCalculating => 'Расчёт...';

  @override
  String get nutritionMatchingIngredients => 'Сопоставление ингредиентов с базой USDA';

  @override
  String get nutritionCalculationFailed => 'Не удалось рассчитать питательность';

  @override
  String get nutritionDisclaimer => 'Пищевая ценность приблизительна на основе данных USDA.';

  @override
  String get nutritionPerServing => 'На порцию';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'порции',
      many: 'порций',
      few: 'порции',
      one: 'порция',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Разбивка по ингредиентам';

  @override
  String get nutritionIngredientsMatched => 'Сопоставленные ингредиенты';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched из $total сопоставлено';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count для проверки';
  }

  @override
  String get nutritionUncertain => 'проверить сопоставление';

  @override
  String get nutritionNotFound => 'Совпадений нет. Нажмите для поиска';

  @override
  String get nutritionRecalculate => 'Пересчитать';

  @override
  String get nutritionOverwriteTitle => 'Перезаписать данные о питательности?';

  @override
  String get nutritionOverwriteMessage => 'Этот рецепт уже имеет данные о питательности. Пересчитать?';

  @override
  String get nutritionCalculated => 'Питательность успешно рассчитана';

  @override
  String get nutritionSave => 'Сохранить питательность';

  @override
  String get nutritionSelectFood => 'Выбрать продукт USDA';

  @override
  String get nutritionSearchFood => 'Поиск продуктов...';

  @override
  String get nutritionNoResults => 'Нет результатов';

  @override
  String get nutritionCalories => 'Калории';

  @override
  String get nutritionProtein => 'Белки';

  @override
  String get nutritionCarbs => 'Углеводы';

  @override
  String get nutritionFat => 'Общий жир';

  @override
  String get nutritionSaturatedFat => 'Насыщенные жиры';

  @override
  String get nutritionTransFat => 'Транс-жиры';

  @override
  String get nutritionFiber => 'Пищевые волокна';

  @override
  String get nutritionSugar => 'Сахара';

  @override
  String get nutritionCholesterol => 'Холестерин';

  @override
  String get nutritionSodium => 'Натрий';

  @override
  String get nutritionPotassium => 'Калий';

  @override
  String get nutritionCalcium => 'Кальций';

  @override
  String get nutritionIron => 'Железо';

  @override
  String get nutritionVitaminA => 'Витамин А';

  @override
  String get nutritionVitaminC => 'Витамин С';

  @override
  String get nutritionVitaminD => 'Витамин Д';

  @override
  String get layoutInfoText => 'Данные о питательности отображаются в обоих макетах.';

  @override
  String get settingsManageTagsSubtitle => 'Создавать и организовывать теги';

  @override
  String get nutritionTotal => 'Всего';

  @override
  String get nutritionAutoCalculate => 'Автоматический расчёт';

  @override
  String get nutritionManualEntry => 'Ручной ввод';

  @override
  String get nutritionManualEntryTitle => 'Ввести известные значения';

  @override
  String get nutritionManualEntryDescription => 'Если вы знаете точные значения, введите их здесь.';

  @override
  String get nutritionMainNutrients => 'Основные питательные вещества';

  @override
  String get nutritionOtherNutrients => 'Другие питательные вещества';

  @override
  String get nutritionEnterAtLeastOne => 'Введите хотя бы калории или один макронутриент';

  @override
  String get nutritionHowToFix => 'Как исправить';

  @override
  String get nutritionHowToImproveAccuracy => 'Как улучшить точность';

  @override
  String get nutritionEditIngredient => 'Редактировать ингредиент';

  @override
  String get nutritionSearchUsda => 'Поиск USDA';

  @override
  String get nutritionEnterManually => 'Ввести вручную';

  @override
  String get nutritionManualIngredientHint => 'Введите данные о питательности для этого ингредиента.';

  @override
  String get nutritionApplyManual => 'Применить ручные значения';

  @override
  String get nutritionTotalRecipe => 'Общая питательность рецепта';

  @override
  String get nutritionMatchRate => 'Процент сопоставления';

  @override
  String get allergySettingsTitle => 'Настройки аллергий';

  @override
  String get allergyInfoText => 'Выберите ваши аллергены. Recipe Spellbook предупредит вас, когда рецепты их содержат.';

  @override
  String allergySelectedCount(int count) {
    return '$count аллергенов выбрано';
  }

  @override
  String get allergySelectAll => 'Выбрать всё';

  @override
  String get allergyClearAll => 'Очистить всё';

  @override
  String get allergyMajorTitle => 'Основные аллергены';

  @override
  String get allergyMajorSubtitle => 'Пищевые аллергены, признанные FDA';

  @override
  String get allergyAdditionalTitle => 'Дополнительные аллергены';

  @override
  String get allergyAdditionalSubtitle => 'Другие распространённые пищевые непереносимости';

  @override
  String get allergyWillWarn => 'Вы будете предупреждены об этом аллергене';

  @override
  String get allergyWarningTitle => '⚠️ Предупреждение об аллергии';

  @override
  String get allergyWarningTitlePossible => '⚠️ Возможные аллергены';

  @override
  String get allergyContains => 'Содержит:';

  @override
  String get allergyMayContain => 'Может содержать:';

  @override
  String get allergyContainsAllergens => 'Содержит аллергены';

  @override
  String get allergyManageSettings => 'Управление настройками аллергий';

  @override
  String get allergyDetailsTitle => 'Детали аллергенов';

  @override
  String get settingsAllergies => 'Аллергии';

  @override
  String get settingsAllergiesSubtitle => 'Настроить предупреждения об аллергенах';

  @override
  String get allergenMilk => 'Молоко/Молочные продукты';

  @override
  String get allergenEggs => 'Яйца';

  @override
  String get allergenFish => 'Рыба';

  @override
  String get allergenShellfish => 'Ракообразные';

  @override
  String get allergenTreeNuts => 'Орехи';

  @override
  String get allergenPeanuts => 'Арахис';

  @override
  String get allergenWheat => 'Пшеница/Глютен';

  @override
  String get allergenSoy => 'Соя';

  @override
  String get allergenSesame => 'Кунжут';

  @override
  String get allergenMustard => 'Горчица';

  @override
  String get allergenCelery => 'Сельдерей';

  @override
  String get allergenLupin => 'Люпин';

  @override
  String get allergenMollusks => 'Моллюски';

  @override
  String get allergenSulfites => 'Сульфиты';

  @override
  String get allergenCorn => 'Кукуруза';

  @override
  String get allergenNightshades => 'Паслёновые';

  @override
  String get nutritionCopyFromAuto => 'Скопировать из автоматического расчёта';

  @override
  String get nutritionEstimatedDisclaimer => 'Значения приблизительны на основе данных USDA';

  @override
  String get actionDiscard => 'Отменить';

  @override
  String get unsavedChangesTitle => 'Несохранённые изменения';

  @override
  String get unsavedChangesMessage => 'У вас есть несохранённые изменения. Хотите сохранить их?';

  @override
  String get tagsEmptyTitle => 'Нет тегов';

  @override
  String get tagsEmptySubtitle => 'Создайте теги для организации рецептов.';

  @override
  String get tagsLoadDefaults => 'Загрузить теги по умолчанию';

  @override
  String get tagsAddNew => 'Добавить тег';

  @override
  String get tagsEdit => 'Редактировать тег';

  @override
  String get tagsDelete => 'Удалить тег';

  @override
  String tagsDeleteConfirm(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String get tagsNameLabel => 'Название тега';

  @override
  String get tagsIconLabel => 'Иконка (эмодзи)';

  @override
  String get tagsColorLabel => 'Цвет';

  @override
  String get settingsKitchenBuddyEnabled => 'Зарабатывайте монеты и наряжайте своего друга!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Настроить отображение рецептов';

  @override
  String get shareLink => 'Ссылка';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => 'Печать';

  @override
  String get shareLinkDescription => 'Поделитесь ссылкой чтобы другие могли увидеть этот рецепт.';

  @override
  String get shareLinkNote => 'Получателям нужен Recipe Spellbook или они могут просмотреть в интернете.';

  @override
  String get shareCreatingDocument => 'Создаю документ...';

  @override
  String get editLayoutTitle => 'Макет редактирования';

  @override
  String get editLayoutStacked => 'Стопкой';

  @override
  String get editLayoutTabbed => 'Вкладки';

  @override
  String get editLayoutStackedDesc => 'Все разделы в прокручиваемом виде';

  @override
  String get editLayoutTabbedDesc => 'Отдельные вкладки для деталей, ингредиентов, инструкций';

  @override
  String get tabDetails => 'Детали';

  @override
  String get tabIngredients => 'Ингредиенты';

  @override
  String get tabInstructions => 'Инструкции';

  @override
  String get stepImageAdd => 'Добавить изображение';

  @override
  String get stepImageChange => 'Изменить изображение';

  @override
  String get stepImageRemove => 'Удалить изображение';

  @override
  String get stepTimer => 'Таймер';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get recipeAddToCookbook => 'Добавить в книгу';

  @override
  String get recipeMoveToTrash => 'Переместить в корзину';

  @override
  String get tagsEmpty => 'Нет тегов';

  @override
  String get nutritionPerServingLabel => 'На порцию';

  @override
  String get nutritionTotalLabel => 'Весь рецепт';

  @override
  String get trendingRecipes => 'Популярные рецепты';

  @override
  String get addShortcut => 'Добавить ярлык Recipe Spellbook';

  @override
  String get addShortcutSubtitle => 'Импортируйте рецепты одним жестом';

  @override
  String get importGuides => 'Читать руководства по импорту';

  @override
  String get useOnDesktop => 'Использовать Recipe Spellbook на компьютере';

  @override
  String get inviteFriends => 'Пригласить друзей';

  @override
  String get inviteFriendsTitle => 'Поделиться Recipe Spellbook';

  @override
  String get inviteFriendsSubtitle => 'Пригласите друзей и семью готовить вместе!';

  @override
  String get shareApp => 'Поделиться приложением';

  @override
  String get maybeLater => 'Может потом';

  @override
  String get createAccount => 'Создать аккаунт';

  @override
  String get upgradeToPremium => 'Перейти на Premium';

  @override
  String get premiumSubtitle => 'Откройте синхронизацию, неограниченные рецепты и многое другое';

  @override
  String get leaderboards => 'Таблицы лидеров';

  @override
  String get achievements => 'Достижения';

  @override
  String get cookingStats => 'Статистика готовки';

  @override
  String get stepByStepGuides => 'Пошаговые руководства';

  @override
  String get importGuidesSubtitle => 'Узнайте как импортировать из любимых приложений и сайтов';

  @override
  String get importFromOtherApps => 'Импорт из других приложений';

  @override
  String get orderOnline => 'Заказать онлайн';

  @override
  String get helpTitle => 'Помощь';

  @override
  String get navMenu => 'Меню';

  @override
  String get mealPlanTitle => 'Мой план питания';

  @override
  String get noRecipesYet => 'Нет рецептов';

  @override
  String get breakfast => 'Завтрак';

  @override
  String get lunch => 'Обед';

  @override
  String get dinner => 'Ужин';

  @override
  String get snack => 'Перекус';

  @override
  String get allergenGluten => 'Глютен';

  @override
  String get allergenChocolate => 'Шоколад и какао';

  @override
  String get allergenCaffeine => 'Кофеин';

  @override
  String get allergenAlcohol => 'Алкоголь';

  @override
  String get allergenCitrus => 'Цитрусовые';

  @override
  String get allergenStoneFruits => 'Косточковые фрукты';

  @override
  String get allergenCoconut => 'Кокос';

  @override
  String get allergenGarlic => 'Чеснок';

  @override
  String get allergenOnion => 'Лук';

  @override
  String get allergenMushrooms => 'Грибы';

  @override
  String get allergenAvocado => 'Авокадо';

  @override
  String get allergenBanana => 'Банан';

  @override
  String get allergenKiwi => 'Киви';

  @override
  String get allergenLatexFoods => 'Перекрёстная реакция латекса';

  @override
  String get allergenFodmap => 'Высокий FODMAP';

  @override
  String get allergenHistamine => 'Высокий гистамин';

  @override
  String get allergenSalicylates => 'Салицилаты';

  @override
  String get allergenMsg => 'MSG';

  @override
  String get allergenRedMeat => 'Красное мясо (Альфа-гал)';

  @override
  String get allergenGelatin => 'Желатин';

  @override
  String get allergyWarningContains => 'Содержит';

  @override
  String get allergyDismissForRecipe => 'Скрыть для этого рецепта';

  @override
  String get allergyDismissUndo => 'Отменить';

  @override
  String get allergyWarningDismissed => 'Предупреждение скрыто для этого рецепта';

  @override
  String get scaleCustom => 'Пользовательский';

  @override
  String get scaleCustomTitle => 'Пользовательский масштаб';

  @override
  String get scaleCustomHint => 'Введите число (напр., 0,75 для ¾, 2,5 для 2½)';

  @override
  String get scaleApply => 'Применить';

  @override
  String get addStep => 'Добавить шаг';

  @override
  String get noInstructionsYet => 'Нет инструкций';

  @override
  String get addFirstStep => 'Добавить первый шаг';

  @override
  String get enterInstruction => 'Введите инструкцию...';

  @override
  String get addStepImage => 'Добавить изображение к шагу';

  @override
  String get removeStep => 'Удалить шаг';

  @override
  String get plannerNoMeals => 'Нет запланированных блюд';

  @override
  String get plannerAddMealHint => 'Нажмите + чтобы добавить блюдо';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe добавлено в $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Поделиться планом питания';

  @override
  String get plannerAddWeekToShopping => 'Добавить неделю в список покупок';

  @override
  String get plannerClearWeek => 'Очистить эту неделю';

  @override
  String get plannerClearWeekConfirm => 'Это удалит все запланированные блюда на этой неделе.';

  @override
  String get plannerWeekCleared => 'Неделя очищена';

  @override
  String get plannerGoToToday => 'Перейти к сегодня';

  @override
  String get plannerAddAnother => 'Добавить ещё блюдо';

  @override
  String get plannerSearchRecipes => 'Поиск рецептов...';

  @override
  String get mealTypeBreakfast => 'Завтрак';

  @override
  String get mealTypeLunch => 'Обед';

  @override
  String get mealTypeDinner => 'Ужин';

  @override
  String get mealTypeSnack => 'Перекус';

  @override
  String shoppingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$count $_temp0';
  }

  @override
  String get shoppingBySection => 'По отделу';

  @override
  String get shoppingByRecipe => 'По рецепту';

  @override
  String get shoppingUngrouped => 'Без группировки';

  @override
  String get shoppingOrderOnline => 'Заказать онлайн';

  @override
  String get shoppingEditItem => 'Редактировать товар';

  @override
  String get shoppingItemName => 'Название товара';

  @override
  String get shoppingSelectCategory => 'Выбрать категорию';

  @override
  String get shoppingAddedManually => 'Добавлено вручную';

  @override
  String get shoppingEmptyList => 'Ваш список пуст';

  @override
  String get shoppingEmptyHint => 'Нажмите + чтобы добавить товары';

  @override
  String get shoppingAddHint => 'Нажмите Enter для добавления, затем введите следующий';

  @override
  String get categoryDeli => 'Кулинария';

  @override
  String get categoryBreakfast => 'Завтраки и хлопья';

  @override
  String get categoryCanned => 'Консервы и супы';

  @override
  String get categoryCondiments => 'Соусы, приправы и специи';

  @override
  String get categoryAlcohol => 'Пиво, вино и крепкие напитки';

  @override
  String get categoryBaby => 'Детские товары';

  @override
  String get categoryBeauty => 'Красота и гигиена';

  @override
  String get categoryHousehold => 'Товары для дома';

  @override
  String get categoryPet => 'Товары для животных';

  @override
  String importFromPlatform(String platform) {
    return 'Импорт из $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Импорт из $app';
  }

  @override
  String get helpAddingRecipes => 'Добавление рецептов';

  @override
  String get helpAddingRecipesDesc => 'Нажмите + в любой книге чтобы добавить рецепт.';

  @override
  String get helpImporting => 'Импорт из приложений';

  @override
  String get helpImportingDesc => 'Поделитесь рецептом из Instagram, TikTok или любого сайта.';

  @override
  String get helpMealPlanning => 'Планирование питания';

  @override
  String get helpMealPlanningDesc => 'Нажмите вкладку Планировщик чтобы запланировать питание на неделю.';

  @override
  String get helpShopping => 'Списки покупок';

  @override
  String get helpShoppingDesc => 'Добавьте ингредиенты в список. Товары организованы по отделам.';

  @override
  String get helpSyncing => 'Синхронизация';

  @override
  String get helpSyncingDesc => 'Облачная синхронизация скоро появится!';

  @override
  String get helpContactUs => 'Свяжитесь с нами';

  @override
  String get helpContactUsDesc => 'Есть вопросы? Напишите нам на support@recipespellbook.app';

  @override
  String get navCommunity => 'Сообщество';

  @override
  String get navMore => 'Ещё';

  @override
  String get navComingSoon => 'Скоро';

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
  String get keySpace => 'Space';

  @override
  String get sidebarLibrary => 'Библиотека';

  @override
  String get sidebarPlan => 'Планирование';

  @override
  String get sidebarDiscover => 'Обзор';

  @override
  String get sidebarAllRecipes => 'Все рецепты';

  @override
  String get sidebarCollapse => 'Свернуть боковую панель';

  @override
  String get sidebarExpand => 'Развернуть боковую панель';

  @override
  String get sidebarSwitchCookbook => 'Сменить книгу';

  @override
  String get sidebarManageCookbooks => 'Управление книгами';

  @override
  String get sidebarSignInToSync => 'Войдите для синхронизации';

  @override
  String get syncStatusJustNow => 'Синхронизировано только что';

  @override
  String syncStatusMinutes(int minutes) {
    return 'Синхронизировано $minutes мин назад';
  }

  @override
  String syncStatusHours(int hours) {
    return 'Синхронизировано $hours ч назад';
  }

  @override
  String get syncStatusLocal => 'Сохранено на этом устройстве';

  @override
  String get paletteHint => 'Поиск рецептов и команд…';

  @override
  String get paletteSectionRecent => 'Недавние';

  @override
  String get paletteSectionGoTo => 'Перейти';

  @override
  String get paletteSectionActions => 'Действия';

  @override
  String get paletteSectionRecipes => 'Рецепты';

  @override
  String get paletteImportSubtitle => 'По ссылке, с фото или из файла';

  @override
  String get paletteAdvancedSearch => 'Поиск с фильтрами';

  @override
  String get paletteToggleTheme => 'Светлая / тёмная тема';

  @override
  String get paletteAppearance => 'Внешний вид';

  @override
  String paletteSearchAll(String query) {
    return 'Искать «$query» во всех рецептах';
  }

  @override
  String get paletteNoMatches => 'Ничего не найдено';

  @override
  String get paletteNavigateHint => 'Перемещение';

  @override
  String get paletteOpenHint => 'Открыть';

  @override
  String get shortcutsTitle => 'Сочетания клавиш';

  @override
  String get shortcutsGeneral => 'Общие';

  @override
  String get shortcutsNavigation => 'Навигация';

  @override
  String get shortcutsRecipes => 'Рецепты';

  @override
  String get shortcutsShopping => 'Покупки';

  @override
  String get shortcutsEditor => 'Редактор';

  @override
  String get shortcutCommandPalette => 'Палитра команд';

  @override
  String get shortcutNewRecipe => 'Новый рецепт';

  @override
  String get shortcutToggleSidebar => 'Показать или скрыть боковую панель';

  @override
  String get shortcutGoBack => 'Назад';

  @override
  String get shortcutDismiss => 'Закрыть';

  @override
  String get shortcutMoveSelection => 'Переместить выделение';

  @override
  String get shortcutOpenRecipe => 'Открыть рецепт';

  @override
  String get shortcutAddToSelection => 'Добавить к выделению';

  @override
  String get shortcutRangeSelect => 'Выделить диапазон';

  @override
  String get shortcutClick => 'Клик';

  @override
  String get shortcutTrash => 'Переместить в корзину';

  @override
  String get shortcutAddItem => 'Добавить товар';

  @override
  String get shortcutToggleItem => 'Отметить товар';

  @override
  String get shortcutSaveRecipe => 'Сохранить рецепт';

  @override
  String get windowMinimize => 'Свернуть';

  @override
  String get windowMaximize => 'Развернуть';

  @override
  String get windowRestore => 'Свернуть в окно';

  @override
  String get windowClose => 'Закрыть';

  @override
  String selectionCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get selectionClear => 'Снять выделение';

  @override
  String get selectAction => 'Выбрать';

  @override
  String get homeGreetingMorning => 'Доброе утро';

  @override
  String get homeGreetingAfternoon => 'Добрый день';

  @override
  String get homeGreetingEvening => 'Добрый вечер';

  @override
  String get homeNextSevenDays => 'Ближайшие 7 дней';

  @override
  String get homeOpenList => 'Открыть список';

  @override
  String get homeAllCaughtUp => 'Всё готово';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Купить $count товара',
      many: 'Купить $count товаров',
      few: 'Купить $count товара',
      one: 'Купить $count товар',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return 'и ещё $count';
  }

  @override
  String get homeNothingPlanned => 'Ничего не запланировано';

  @override
  String get homePlanAMeal => 'Запланировать блюдо';

  @override
  String get homeJumpBackIn => 'Вернуться к рецептам';

  @override
  String shoppingAddNamed(String name) {
    return 'Добавить «$name»';
  }

  @override
  String get shoppingUncheck => 'Вернуть в список';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги',
      many: '$count книг',
      few: '$count книги',
      one: '$count книга',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Выберите рецепт';

  @override
  String get detailChooseRecipeHint => 'Выберите рецепт в списке, чтобы прочитать его здесь.';

  @override
  String get mealPlanButton => 'План питания';

  @override
  String get groceriesButton => 'Покупки';

  @override
  String get shareButton => 'Поделиться';

  @override
  String get scaleRecipeButton => 'Масштаб';

  @override
  String get convertUnitsButton => 'Конвертировать';

  @override
  String get allergyDismissTooltip => 'Скрыть предупреждение';

  @override
  String get allergyDisablePrompt => 'Навсегда отключить это предупреждение для этого рецепта?';

  @override
  String get allergyDisabledForRecipe => 'Предупреждение отключено для этого рецепта';

  @override
  String get allergyRestoreWarnings => 'Восстановить предупреждения';

  @override
  String get recipeDuplicated => 'Рецепт дублирован';

  @override
  String get recipeDeleted => 'Рецепт перемещён в корзину';

  @override
  String get deleteRecipeTitle => 'Удалить рецепт';

  @override
  String get deleteRecipeConfirm => 'Вы уверены, что хотите удалить этот рецепт? Он будет перемещён в корзину.';

  @override
  String get addToShoppingListTitle => 'Добавить в список покупок';

  @override
  String get viewList => 'Смотреть список';

  @override
  String get selectItems => 'Выбрать товары';

  @override
  String addToListCount(int count) {
    return 'Добавить $count товаров';
  }

  @override
  String get yes => 'Да';

  @override
  String get no => 'Нет';

  @override
  String get cancel => 'Отмена';

  @override
  String get delete => 'Удалить';

  @override
  String get save => 'Сохранить';

  @override
  String get restore => 'Восстановить';

  @override
  String get unselectAll => 'Снять выбор';

  @override
  String get deleteStep => 'Удалить шаг';

  @override
  String get deleteSteps => 'Удалить шаги';

  @override
  String get deleteStepConfirm => 'Удалить этот шаг?';

  @override
  String deleteStepsConfirm(int count) {
    return 'Удалить $count шагов?';
  }

  @override
  String stepSelected(int count) {
    return '$count выбрано';
  }

  @override
  String get selectAllSteps => 'Выбрать всё';

  @override
  String get gradientBased => 'На основе градиента';

  @override
  String get gradientBasedDescription => 'Цветовой градиент вашей темы';

  @override
  String get startCooking => 'Начать готовить';

  @override
  String get fontSizeLabel => 'Размер текста';

  @override
  String get krogerLoginDenied => 'Вход в Kroger отклонён.';

  @override
  String get krogerNoAuthCode => 'Не получен код авторизации от Kroger.';

  @override
  String get krogerConnected => 'Kroger подключён! Вы можете отправлять товары прямо в корзину.';

  @override
  String get krogerConnectFailed => 'Подключение к Kroger не удалось.';

  @override
  String get krogerConnecting => 'Подключение к Kroger…';

  @override
  String get krogerExchanging => 'Обмен авторизацией...';

  @override
  String get krogerConnectedTitle => 'Подключено!';

  @override
  String get krogerConnectionFailed => 'Подключение не удалось';

  @override
  String get goToShoppingList => 'Перейти к списку покупок';

  @override
  String get tryAgain => 'Попробовать снова';

  @override
  String get scannerCameraError => 'Не удалось запустить камеру или сканер штрихкодов.';

  @override
  String get scannerCameraDenied => 'Чтобы сканировать, разрешите Recipe Spellbook доступ к камере в настройках телефона.';

  @override
  String get skipForNow => 'Пропустить';

  @override
  String get skipDuplicates => 'Пропустить дубликаты';

  @override
  String get deselectAll => 'Снять выбор';

  @override
  String get duplicate => 'Дублировать';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта импортировано',
      many: '$count рецептов импортировано',
      few: '$count рецепта импортировано',
      one: '$count рецепт импортирован',
    );
    return '$_temp0';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
    );
    return 'Импортировать $_temp0';
  }

  @override
  String get importSelectRecipes => 'Выберите рецепты для импорта';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
    );
    return 'Найдено $_temp0';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count дубликата',
      many: '$count дубликатов',
      few: '$count дубликата',
      one: '$count дубликат',
    );
    return '$_temp0';
  }

  @override
  String get importCheckingDuplicates => 'проверка дубликатов...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шага',
      many: '$count шагов',
      few: '$count шага',
      one: '$count шаг',
    );
    return 'Ещё $_temp0';
  }

  @override
  String get importRenameRecipe => 'Переименовать рецепт';

  @override
  String get importNeedsReview => 'Часть текста могла быть распознана неверно. После импорта проверьте ингредиенты и шаги.';

  @override
  String importingCount(int current, int total) {
    return 'Импорт $current из $total...';
  }

  @override
  String get importStopping => 'Остановка...';

  @override
  String importStoppedCount(int imported, int total) {
    return 'Импортировано рецептов: $imported из $total';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return 'Импортировано: $imported, с ошибкой: $failed';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изображения',
      many: '$count изображений',
      few: '$count изображения',
      one: '$count изображение',
    );
    return 'не удалось сохранить $_temp0';
  }

  @override
  String importEntriesLeftOut(int count) {
    return 'Пропущено записей без ингредиентов и шагов: $count';
  }

  @override
  String get importNothingToImport => 'Рецепт не найден. Нет ни ингредиентов, ни шагов для импорта.';

  @override
  String get importNoRecipeAtLink => 'По этой ссылке рецепт не найден.';

  @override
  String get importNoRecipeInText => 'В этом тексте рецепт не найден. Нужны ингредиенты или шаги.';

  @override
  String get importNoRecipeInFile => 'В этом файле рецепт не найден.';

  @override
  String get importFileUnreadable => 'Не удалось прочитать этот файл.';

  @override
  String get importPdfMobileOnly => 'PDF можно прочитать только в мобильном приложении. На этом устройстве скопируйте текст рецепта и вставьте его как текст.';

  @override
  String get importPdfScanMobileOnly => 'Этот PDF - скан (изображения страниц), его может прочитать только мобильное приложение. На этом устройстве скопируйте текст рецепта и используйте «Вставить текст».';

  @override
  String get importPhotoMobileOnly => 'Фото можно прочитать только в мобильном приложении.';

  @override
  String get scanProductNoRecipe => 'У этого продукта нет ингредиентов или пищевой ценности, чтобы сохранить его как рецепт.';

  @override
  String get productNotFound => 'Продукт не найден';

  @override
  String barcodeNotFound(String barcode) {
    return 'Продукт не найден по штрихкоду:\n$barcode';
  }

  @override
  String get manualEntryHint => 'Вы можете ввести название продукта вручную.';

  @override
  String get productLookupFailed => 'Не удалось найти продукт';

  @override
  String get productLookupFailedHint => 'База данных продуктов не ответила. Проверьте подключение и попробуйте ещё раз или введите название продукта вручную.';

  @override
  String get scanAgain => 'Сканировать снова';

  @override
  String get enterManually => 'Ввести вручную';

  @override
  String get enterProductName => 'Ввести название продукта';

  @override
  String get productName => 'Название продукта';

  @override
  String get scanBarcode => 'Сканировать штрихкод';

  @override
  String get lookingUpProduct => 'Поиск продукта...';

  @override
  String get pointCameraBarcode => 'Наведите камеру на штрихкод';

  @override
  String get unknownProduct => 'Неизвестный продукт';

  @override
  String get nutritionPer100g => 'Питательность (на 100г)';

  @override
  String get findRecipesWithThis => 'Найти рецепты с этим';

  @override
  String get scanAnother => 'Сканировать ещё';

  @override
  String get exportFormat => 'Формат экспорта';

  @override
  String get gotIt => 'Понятно';

  @override
  String get calendar => 'Календарь';

  @override
  String get today => 'Сегодня';

  @override
  String get shareMealPlan => 'Поделиться планом питания';

  @override
  String get addWeekToShoppingList => 'Добавить неделю в список';

  @override
  String get clearThisWeek => 'Очистить эту неделю?';

  @override
  String get clearWeekWarning => 'Это удалит все запланированные блюда на этой неделе.';

  @override
  String get goToToday => 'Перейти к сегодня';

  @override
  String get addAnotherMeal => 'Добавить ещё блюдо';

  @override
  String get meal => 'Блюдо';

  @override
  String get noMealsPlanned => 'Нет запланированных блюд';

  @override
  String get tapToAddMeal => 'Нажмите + чтобы добавить';

  @override
  String get addMeal => 'Добавить блюдо';

  @override
  String addToDay(String dayName) {
    return 'Добавить на $dayName';
  }

  @override
  String get searchRecipes => 'Поиск рецептов...';

  @override
  String get noRecipesFound => 'Рецепты не найдены';

  @override
  String get exitShoppingListGenerator => 'Выйти из генератора списка?';

  @override
  String get actionExit => 'Выйти';

  @override
  String get shoppingListGenerator => 'Генератор списка покупок';

  @override
  String reviewAndAdd(int count) {
    return 'Просмотреть и добавить ($count товаров)';
  }

  @override
  String addItemsToList(int count) {
    return 'Добавить $count товаров в список';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return '$count товаров добавлено в список покупок';
  }

  @override
  String get createNewList => 'Создать новый список';

  @override
  String get listName => 'Название списка';

  @override
  String get manage => 'Управление';

  @override
  String get myPantry => 'Моя кладовая';

  @override
  String get itemsAlwaysOnHand => 'Товары всегда под рукой';

  @override
  String get whatToDelete => 'Что вы хотите удалить?';

  @override
  String get localData => 'Локальные данные';

  @override
  String get localDataDesc => 'Рецепты, книги, планы питания, списки покупок на этом устройстве';

  @override
  String get allData => 'Все данные';

  @override
  String get allDataDesc => 'Навсегда удаляет ВСЁ: локальные данные, облачные данные и ваш аккаунт. Полностью с чистого листа.';

  @override
  String get allDataWarningTitle => 'Будет удалено всё';

  @override
  String get allDataWarningCloudData => 'Все рецепты, кулинарные книги и планы питания в облаке';

  @override
  String get allDataWarningLocalData => 'Все локальные данные на этом устройстве';

  @override
  String get allDataWarningAccount => 'Твой аккаунт (подписка восстановится автоматически при входе)';

  @override
  String get allDataWarningSettings => 'Все настройки и параметры приложения';

  @override
  String get allDataIUnderstand => 'Я понимаю, что все мои данные будут удалены навсегда';

  @override
  String get allDataNoUndo => 'Я понимаю, что это действие нельзя отменить';

  @override
  String get localNoCloudWarning => 'У тебя нет Cloud Sync, поэтому нет резервной копии для восстановления';

  @override
  String permanentDeleteWarning(String scope) {
    return 'Это навсегда удалит $scope. Действие нельзя отменить.';
  }

  @override
  String get dataResetComplete => 'Данные сброшены';

  @override
  String get noThanks => 'Нет, спасибо';

  @override
  String importFailed(String error) {
    return 'Импорт не удался: $error';
  }

  @override
  String get yesAddThem => 'Да, добавить';

  @override
  String get nutritionDisplay => 'Отображение питательности';

  @override
  String get nutritionDisplaySubtitle => 'Стиль графика, видимые питательные вещества';

  @override
  String get storeIntegrations => 'Интеграции магазинов';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Подключено';

  @override
  String get setCustomApiKey => 'Установить собственный API-ключ';

  @override
  String get useOwnInstacartKey => 'Использовать собственный ключ Instacart Connect';

  @override
  String get instacartApiKey => 'API-ключ Instacart';

  @override
  String get resetToDefaultKey => 'Сбросить до ключа по умолчанию';

  @override
  String get removeCustomKey => 'Удалить собственный ключ';

  @override
  String get signInToKroger => 'Войти в Kroger';

  @override
  String get connectToAddItems => 'Подключитесь чтобы добавлять товары в корзину';

  @override
  String get setPreferredStore => 'Установить предпочитаемый магазин';

  @override
  String get searchByZipCode => 'Поиск по почтовому индексу';

  @override
  String get disconnect => 'Отключить';

  @override
  String get apiKeySaved => 'API-ключ сохранён';

  @override
  String get findYourKrogerStore => 'Найти магазин Kroger';

  @override
  String get enterZipCode => 'Введите почтовый индекс';

  @override
  String storeSet(String name) {
    return 'Магазин установлен: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, сайты...';

  @override
  String get menuSyncToMobile => 'Синхронизировать на телефон';

  @override
  String get menuSyncToDesktop => 'Синхронизировать на компьютер';

  @override
  String get menuTransferToPhone => 'Перенести данные на телефон';

  @override
  String get menuTransferToDevice => 'Перенести данные на другое устройство';

  @override
  String get menuProfile => 'Профиль';

  @override
  String get menuProfileSubtitle => 'Просмотреть статистику и прогресс';

  @override
  String get menuAchievementsSubtitle => 'Разблокировать награды';

  @override
  String get menuCosmetics => 'Косметика';

  @override
  String get menuCosmeticsSubtitle => 'Настроить внешний вид';

  @override
  String get menuLeaderboardsSubtitle => 'Соревноваться с другими';

  @override
  String get menuBossBattles => 'Битвы с боссами';

  @override
  String get menuBossBattlesSubtitle => 'Эпические кулинарные испытания';

  @override
  String get menuImportRecipes => 'Импортировать рецепты';

  @override
  String get menuHelpSupport => 'Помощь и поддержка';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Поделиться Recipe Spellbook';

  @override
  String get menuShareSubtitle => 'Пригласите друзей и семью готовить вместе!';

  @override
  String get menuShareMessage => 'Попробуйте Recipe Spellbook, лучшее приложение для рецептов! https://recipespellbook.app/get';

  @override
  String get signIn => 'Войти';

  @override
  String get helpFromWebsite => 'С веб-сайта';

  @override
  String get helpFromWebsiteDesc => 'Нажмите + в любой книге, затем вставьте URL рецепта.';

  @override
  String get helpFromSocial => 'Из Instagram или TikTok';

  @override
  String get helpFromSocialDesc => 'Скопируйте ссылку на пост с рецептом, нажмите + и вставьте.';

  @override
  String get helpFromPhoto => 'Из фото';

  @override
  String get helpFromPhotoDesc => 'Сфотографируйте рецепт в книге. Нажмите + и выберите Изображение.';

  @override
  String get helpFromPdf => 'Из PDF';

  @override
  String get helpFromPdfDesc => 'Нажмите + и выберите Файл для импорта PDF.';

  @override
  String get helpFromText => 'Из текста';

  @override
  String get helpFromTextDesc => 'Скопируйте текст рецепта, нажмите +, затем Вставить.';

  @override
  String get helpFromPaprika => 'Из Paprika';

  @override
  String get helpFromPaprikaDesc => 'В Paprika перейдите в Экспорт и выберите формат HTML.';

  @override
  String get helpFromOtherApps => 'Из других приложений';

  @override
  String get helpFromOtherAppsDesc => 'Большинство приложений для рецептов умеют экспортировать в HTML или текст.';

  @override
  String get helpCloudSync => 'Облачная синхронизация';

  @override
  String get accountTitle => 'Аккаунт';

  @override
  String get accountCloudSync => 'Облачная синхронизация';

  @override
  String get accountSyncNow => 'Синхронизировать сейчас';

  @override
  String get accountIntegrations => 'Интеграции';

  @override
  String get accountDangerZone => 'Опасная зона';

  @override
  String get purchasesRestored => 'Покупки успешно восстановлены!';

  @override
  String get noPurchasesFound => 'Предыдущие покупки не найдены.';

  @override
  String get restoreFailed => 'Ошибка восстановления. Попробуйте снова.';

  @override
  String get restorePurchasesLong => 'Восстановить покупки';

  @override
  String get cancelled => 'Отменена';

  @override
  String get accessUntil => 'доступ до';

  @override
  String get renews => 'Продление';

  @override
  String get plan => 'План';

  @override
  String get upgradeDescription => 'Разблокируйте облачную синхронизацию, умный импорт и многое другое.';

  @override
  String get syncDescription => 'Синхронизируйте рецепты между устройствами.';

  @override
  String get sync => 'Синхронизация';

  @override
  String get signInToSync => 'Войдите для синхронизации';

  @override
  String get signInSyncDesc => 'Создайте резервную копию рецептов, синхронизируйте на нескольких устройствах и откройте функции premium.';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get continueWithApple => 'Продолжить с Apple';

  @override
  String get signOut => 'Выйти';

  @override
  String get signOutQuestion => 'Выйти?';

  @override
  String get signOutDesc => 'Ваши рецепты остаются на этом устройстве.';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountQuestion => 'Удалить аккаунт?';

  @override
  String get deleteAccountDesc => 'Это навсегда удалит ваш аккаунт и все синхронизированные данные.\n\nЛокально сохранённые рецепты НЕ будут удалены.';

  @override
  String get deletePermanently => 'Удалить навсегда';

  @override
  String get deleteAccountFailed => 'Не удалось удалить аккаунт.';

  @override
  String get signInToApp => 'Войти в Recipe Spellbook';

  @override
  String get signInSyncLong => 'Синхронизируйте рецепты, откройте облачные резервные копии и доступ к функциям Pro.';

  @override
  String get recipesStayOnDevice => 'Ваши рецепты остаются на устройстве даже без аккаунта.';

  @override
  String get upgradeToPro => 'Перейти на Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Отменено: доступ до $date';
  }

  @override
  String get lifetimeNeverExpires => 'Пожизненная: никогда не истекает';

  @override
  String renewsDate(String date) {
    return 'Обновляется $date';
  }

  @override
  String get manageSubscription => 'Управление подпиской';

  @override
  String get tierPremium => 'Premium';

  @override
  String get tierStandard => 'Стандартный';

  @override
  String get tierBasic => 'Базовый';

  @override
  String get tierFree => 'Бесплатный';

  @override
  String tierPlan(String tier) {
    return 'План $tier';
  }

  @override
  String get upgradeArrow => 'Улучшить →';

  @override
  String get syncNow => 'Синхронизировать сейчас';

  @override
  String get syncing => 'Синхронизация...';

  @override
  String lastSynced(String time) {
    return 'Последняя синхр. $time';
  }

  @override
  String get notYetSynced => 'Ещё не синхронизировано';

  @override
  String get cloudSyncSection => 'CLOUD SYNC';

  @override
  String get noRecipesPlannedThisWeek => 'Нет рецептов запланировано на этой неделе';

  @override
  String get todayBadge => 'СЕГОДНЯ';

  @override
  String get noCourseAssigned => 'Без блюда';

  @override
  String get uncategorized => 'Без категории';

  @override
  String get allRecipesHaveCourse => 'Все рецепты имеют блюдо!';

  @override
  String get allRecipesCategorized => 'Все рецепты категоризированы!';

  @override
  String get greatJobOrganizing => 'Отличная организация!';

  @override
  String countOfTotal(int count, int total) {
    return '$count из $total';
  }

  @override
  String get tapToAssignCourse => 'Нажмите чтобы назначить блюдо';

  @override
  String get tapToAssignCategory => 'Нажмите чтобы назначить категорию';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Удалить $count $_temp0?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта перемещено',
      many: 'рецептов перемещено',
      few: 'рецепта перемещено',
      one: 'рецепт перемещён',
    );
    return '$count $_temp0 в корзину';
  }

  @override
  String get setCourse => 'Установить блюдо';

  @override
  String get setCategory => 'Установить категорию';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецептов',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Блюдо установлено для $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецептов',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Категория установлена для $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$count $_temp0 добавлено в избранное';
  }

  @override
  String get bulkCourse => 'Блюдо';

  @override
  String get bulkCategory => 'Категория';

  @override
  String get bulkFavorite => 'Избранное';

  @override
  String get aiImportTitle => 'Импорт через AI';

  @override
  String get aiCopyPrompt => 'Копировать промпт';

  @override
  String get aiCopyPromptSubtitle => 'Вставьте это в ChatGPT, Claude, Gemini или любой AI с вашим рецептом.';

  @override
  String get aiCopied => 'Скопировано!';

  @override
  String get aiCopyToClipboard => 'Копировать промпт';

  @override
  String get aiPreviewPrompt => 'Предпросмотр промпта';

  @override
  String get aiPasteOutput => 'Вставить результат AI';

  @override
  String get aiPasteSubtitle => 'Вставьте JSON от AI или импортируйте файл .json.';

  @override
  String get aiPasteFirst => 'Сначала вставьте или загрузите JSON.';

  @override
  String aiFailedReadFile(String error) {
    return 'Не удалось прочитать файл: $error';
  }

  @override
  String get aiUntitledRecipe => 'Рецепт без названия';

  @override
  String get aiImporting => 'Импорт...';

  @override
  String get aiImportToCookbook => 'Импортировать в книгу';

  @override
  String get aiImportSuccess => 'Рецепт успешно импортирован!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта импортировано в «$cookbook».',
      many: '$count рецептов импортировано в «$cookbook».',
      few: '$count рецепта импортировано в «$cookbook».',
      one: '$count рецепт импортирован в «$cookbook».',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'Нет кулинарной книги для импорта. Сначала добавьте книгу.';

  @override
  String get aiPreviewImport => 'Предпросмотр и импорт';

  @override
  String get aiPromptCopied => 'Промпт скопирован! Вставьте его в любой AI с вашим рецептом.';

  @override
  String get aiLoadJsonFile => 'Загрузить файл .json';

  @override
  String get aiPaste => 'Вставить';

  @override
  String get aiTipsTitle => 'Советы';

  @override
  String get aiTip1 => 'Работает с ChatGPT, Claude, Gemini, Copilot или любым AI';

  @override
  String get aiTip2 => 'Вы также можете сфотографировать рецепт и вставить его с промптом';

  @override
  String get aiTip3 => 'AI конвертирует рукописные, печатные или веб-рецепты';

  @override
  String get aiTip4 => 'Если JSON содержит ошибки, попросите AI исправить их';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'порции',
      many: 'порций',
      few: 'порции',
      one: 'порция',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '$minutesмин подготовки';
  }

  @override
  String aiCookLabel(String minutes) {
    return '$minutesмин готовки';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Ингредиенты ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Шаги ($count)';
  }

  @override
  String get restoreAllWarnings => 'Восстановить все предупреждения';

  @override
  String get warningsRestoredForRecipe => 'Предупреждения восстановлены для этого рецепта';

  @override
  String get restoreAllWarningsQuestion => 'Восстановить все предупреждения?';

  @override
  String get restoreAll => 'Восстановить всё';

  @override
  String get allWarningsRestored => 'Все предупреждения восстановлены';

  @override
  String dismissedWarnings(int count) {
    return '$count скрыто';
  }

  @override
  String get restoringPurchases => 'Восстановление покупок...';

  @override
  String get restorePurchases => 'Восстановить';

  @override
  String get compareAllPlans => 'Сравнить все планы';

  @override
  String get oneTimeTab => 'Единовременный';

  @override
  String get payOnceKeepForever => 'Заплатите один раз, пользуйтесь всегда';

  @override
  String get cloudSyncFreeTrial => 'Попробуйте бесплатно 1 неделю';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync+';

  @override
  String get unableToLoadProducts => 'Не удалось загрузить продукты.';

  @override
  String get noOfferingsAvailable => 'Нет доступных предложений.';

  @override
  String purchaseFailed(String error) {
    return 'Покупка не удалась: $error';
  }

  @override
  String get hintProductExample => 'напр., Органический томатный соус';

  @override
  String get previewPhoto => 'Предпросмотр фото';

  @override
  String get retake => 'Переснять';

  @override
  String get usePhoto => 'Использовать фото';

  @override
  String get takePhoto => 'Сделать фото';

  @override
  String get chooseFromGallery => 'Выбрать из галереи';

  @override
  String get removeImage => 'Удалить изображение';

  @override
  String get tipsPlaceholder => 'Советы, варианты, инструкции хранения...';

  @override
  String get totalCalories => 'Всего ккал';

  @override
  String get caloriesPerServing => 'Ккал/порция';

  @override
  String get totalNutrition => 'Всего';

  @override
  String get linkRecipe => 'Связать рецепт';

  @override
  String get addIngredient => 'Добавить ингредиент';

  @override
  String get searchRecipesToLink => 'Поиск рецептов для связи...';

  @override
  String linkToIngredient(String name) {
    return 'Связать с \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Ошибка при сохранении: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return 'Удалить $count';
  }

  @override
  String get takeAPhoto => 'Сделать фото';

  @override
  String get defaultLabel => 'По умолчанию';

  @override
  String get scaleRecipe => 'Масштабировать рецепт';

  @override
  String get scaleHint => 'напр., 2,5';

  @override
  String get badgePinned => 'Закреплено';

  @override
  String get badgeRecentlyViewed => 'Недавно просмотрено';

  @override
  String get displayOptions => 'Параметры отображения';

  @override
  String get showMealPlan => 'Показать план питания';

  @override
  String get showMealPlanSubtitle => 'Показать запланированные рецепты на сегодня';

  @override
  String get showPinnedRecipes => 'Показать закреплённые рецепты';

  @override
  String get showPinnedSubtitle => 'Показать закреплённые рецепты';

  @override
  String get showRecentHistory => 'Показать историю просмотров';

  @override
  String get showRecentSubtitle => 'Показать недавно просмотренные рецепты';

  @override
  String versionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String get measurementsUS => 'стаканы, ложки, унции, °F';

  @override
  String get measurementsMetric => 'миллилитры, граммы, °C';

  @override
  String defaultRecipesImported(int count) {
    return 'Импортировано $count рецептов по умолчанию!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Генератор списка покупок';

  @override
  String get exitShoppingListGeneratorQuestion => 'Выйти из генератора?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return 'Просмотреть и добавить ($count $_temp0)';
  }

  @override
  String addedTotalItemsToList(int count) {
    return '$count товаров добавлено в список';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Ингредиенты';

  @override
  String get printInstructions => 'Инструкции';

  @override
  String get printNotes => 'Заметки';

  @override
  String printPrep(int minutes) {
    return 'Подготовка: $minutes мин';
  }

  @override
  String printCook(int minutes) {
    return 'Готовка: $minutes мин';
  }

  @override
  String get printFooter => 'Распечатано из Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Страница $current из $total';
  }

  @override
  String get menuNavigation => 'НАВИГАЦИЯ';

  @override
  String get menuImport => 'ИМПОРТ';

  @override
  String get menuKitchenBuddyMode => 'РЕЖИМ RPG';

  @override
  String get menuSocial => 'СООБЩЕСТВО';

  @override
  String get menuApp => 'ПРИЛОЖЕНИЕ';

  @override
  String get historyCount => 'Количество в истории';

  @override
  String get historyCountSubtitle => 'Максимальное количество недавних рецептов для отображения';

  @override
  String get restoreAllWarningsDesc => 'Это повторно активирует предупреждения об аллергиях для всех рецептов.';

  @override
  String get signInToContinue => 'Войдите для продолжения';

  @override
  String get signInForPurchaseDesc => 'Аккаунт требуется перед покупкой.';

  @override
  String get menuAchievements => 'Достижения';

  @override
  String get menuLeaderboards => 'Таблицы лидеров';

  @override
  String get requiresPremium => 'Требует Premium';

  @override
  String deleteCount(int count) {
    return 'Удалить $count';
  }

  @override
  String get tapToSelectPhoto => 'Нажмите чтобы выбрать из галереи или камеры';

  @override
  String get rating => 'Рейтинг';

  @override
  String get usUnits => 'стаканы, столовые ложки, унции, °F';

  @override
  String get metricUnits => 'миллилитры, граммы, °C';

  @override
  String selectedCount(int count) {
    return '$count выбрано';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Удалить $count $_temp0?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Блюдо установлено для $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => 'Рецепт успешно импортирован!';

  @override
  String get promptCopied => 'Промпт скопирован! Вставьте его в любой AI с вашим рецептом.';

  @override
  String get importFromAI => 'Импорт через AI';

  @override
  String get paste => 'Вставить';

  @override
  String get previewAndImport => 'Предпросмотр и импорт';

  @override
  String get signInDescription => 'Сохраняйте рецепты, синхронизируйте на нескольких устройствах.';

  @override
  String get signOutConfirmTitle => 'Выйти?';

  @override
  String get signOutConfirmMessage => 'Ваши рецепты остаются на этом устройстве.';

  @override
  String get deleteAccountConfirmTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountConfirmMessage => 'Это навсегда удалит ваш аккаунт.\n\nЛокальные рецепты НЕ будут удалены.';

  @override
  String planLabel(String label) {
    return 'План $label';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'Это навсегда удалит $scope. Действие нельзя отменить.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count рецепт(ов) перемещено в корзину';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено',
      many: 'Добавлено',
      few: 'Добавлено',
      one: 'Добавлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1 в избранное';
  }

  @override
  String get upgradeRecipeSpellbook => 'Улучшить Recipe Spellbook';

  @override
  String get choosePlanSubtitle => 'Выберите подходящий план для вашей кухни';

  @override
  String get bestValue => 'ЛУЧШАЯ ЦЕННОСТЬ';

  @override
  String get save16Badge => 'ЭКОНОМИЯ 16%';

  @override
  String get monthly => 'Ежемесячно';

  @override
  String get signInRequiredBeforePurchase => 'Требуется вход перед покупкой';

  @override
  String get terms => 'Условия';

  @override
  String get privacy => 'Конфиденциальность';

  @override
  String get comparePlans => 'Сравнить планы';

  @override
  String get featureCloudSyncPersonal => 'Cloud Sync (личный)';

  @override
  String get featurePhotosOnSteps => 'Фото к шагам';

  @override
  String get featureCloudStorageLimited => 'Облачное хранилище: ограничено';

  @override
  String get featureFamilySharing5 => 'Семейный доступ (30 человек)';

  @override
  String get featureCloudStorage => 'Облачное хранилище';

  @override
  String get featureSharedLists => 'Общие списки покупок';

  @override
  String get featureSharedCookbooks => 'Общие кулинарные книги';

  @override
  String get featureSharedMealPlan => 'Общий план питания';

  @override
  String get featureAutoBackups => 'Автоматические резервные копии';

  @override
  String get featureFamilySharing10 => 'Семейный доступ (10 человек)';

  @override
  String get featurePrioritySync => 'Приоритетная синхронизация';

  @override
  String get featureFutureAdvanced => 'Будущие расширенные функции включены';

  @override
  String get tierCloudSync => 'Cloud\nSync';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Цена';

  @override
  String get compareDeviceTransfer => 'Перенос устройства';

  @override
  String get qrCode => 'QR-код';

  @override
  String get cloud => 'Облако';

  @override
  String get comparePhotoStorage => 'Хранилище фото';

  @override
  String get compareStepPhotos => 'Фото шагов';

  @override
  String get compareFamilySharing => 'Семейный доступ';

  @override
  String get compareSharedLists => 'Общие списки';

  @override
  String get compareSharedCookbooks => 'Общие книги';

  @override
  String get compareSharedMealPlan => 'Общий план';

  @override
  String get compareBackups => 'Резервные копии';

  @override
  String get compareCloudStorage => 'Облачное хранилище';

  @override
  String get compareCloudStorageBasic => 'Базовое';

  @override
  String get compareCloudStorageStandard => 'Стандартное';

  @override
  String get compareCloudStorageExtended => 'Расширенное';

  @override
  String get printOf => 'из';

  @override
  String get printRecipe => 'Печать';

  @override
  String get stackedLayout => 'Макет стопкой';

  @override
  String get tabbedLayout => 'Макет с вкладками';

  @override
  String get printLabelIngredients => 'Ингредиенты';

  @override
  String get printLabelInstructions => 'Инструкции';

  @override
  String get printLabelNotes => 'Заметки';

  @override
  String get printLabelPrep => 'Подготовка';

  @override
  String get printLabelCook => 'Готовка';

  @override
  String get printLabelFooter => 'Распечатано из Recipe Spellbook';

  @override
  String get printLabelPage => 'Страница';

  @override
  String get printLabelOf => 'из';

  @override
  String get smallerText => 'Уменьшить текст';

  @override
  String get largerText => 'Увеличить текст';

  @override
  String get textSize => 'Размер текста';

  @override
  String get ingredientPreview => 'Предпросмотр ингредиентов';

  @override
  String get resetToDefault => 'Вернуть по умолчанию';

  @override
  String get learnMore => 'Узнать больше';

  @override
  String get retry => 'Повторить';

  @override
  String get upgrade => 'Улучшить';

  @override
  String get cookingMode => 'Режим готовки';

  @override
  String get mealTypeDessert => 'Десерт';

  @override
  String get noContentToSave => 'Нет контента для сохранения';

  @override
  String get recipeSaved => 'Рецепт сохранён!';

  @override
  String get qrScanningMobileOnly => 'Сканирование QR доступно только на мобильном.';

  @override
  String get communityComingSoon => 'Функции сообщества скоро появятся!';

  @override
  String somethingWentWrong(String error) {
    return 'Что-то пошло не так: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено',
      many: 'Добавлено',
      few: 'Добавлено',
      one: 'Добавлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'начального рецепта',
      many: 'начальных рецептов',
      few: 'начальных рецепта',
      one: 'начальный рецепт',
    );
    return '$_temp0 $count $_temp1! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Введите хотя бы калории или один макронутриент';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Добавлено в $mealType на $date';
  }

  @override
  String get noItemsFoundInText => 'Товары не найдены в тексте';

  @override
  String get noTextFoundInImage => 'Текст не найден на изображении';

  @override
  String get addDayToShoppingList => 'Добавить день в список';

  @override
  String get sendDayToShoppingList => 'Отправить день в список';

  @override
  String get sectionSchedule => 'Расписание';

  @override
  String get sectionMeal => 'Блюдо';

  @override
  String get changeTime => 'Изменить время';

  @override
  String get replaceMeal => 'Заменить блюдо';

  @override
  String get cardColor => 'Цвет карточки';

  @override
  String get mealColorAuto => 'Авто';

  @override
  String get removeMeal => 'Удалить блюдо';

  @override
  String removeMealConfirm(String recipeName) {
    return 'Удалить $recipeName из этого дня?';
  }

  @override
  String get actionRemove => 'Удалить';

  @override
  String get plannerMealRemoved => 'Блюдо удалено';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блюда удалено',
      many: '$count блюд удалено',
      few: '$count блюда удалено',
      one: '$count блюдо удалено',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Перенесено на $date';
  }

  @override
  String get plannerChangeMealType => 'Изменить приём пищи';

  @override
  String get plannerMoveToDate => 'Перенести на другой день';

  @override
  String get weekStartsOn => 'Неделя начинается с';

  @override
  String get monday => 'Понедельник';

  @override
  String get saturday => 'Суббота';

  @override
  String get sunday => 'Воскресенье';

  @override
  String get ingredientHeader => 'Заголовок';

  @override
  String get ingredientHeaderHint => 'напр., Для соуса';

  @override
  String get settingsWeekStartDay => 'Неделя начинается с';

  @override
  String get settingsSurpriseMe => 'Показать карточку «Удиви меня»';

  @override
  String get settingsSurpriseMeSubtitle => 'Показывать карточку с предложением рецепта на главном экране';

  @override
  String get settingsNotifications => 'Уведомления';

  @override
  String get settingsNotifCooking => 'Напоминания о готовке';

  @override
  String get settingsNotifCookingSubtitle => 'Оповещения о плане питания и напоминания о готовке';

  @override
  String get settingsNotifCommunity => 'Обновления сообщества';

  @override
  String get settingsNotifCommunitySubtitle => 'Загрузки, оценки и комментарии к вашим рецептам';

  @override
  String get settingsNotifAchievements => 'Достижения';

  @override
  String get settingsNotifAchievementsSubtitle => 'Разблокированные достижения и оповещения о вехах';

  @override
  String get settingsNotifBuddy => 'Напоминания о заданиях';

  @override
  String get settingsNotifBuddySubtitle => 'Сброс ежедневных заданий и напоминания об XP';

  @override
  String get settingsNotifManagePreferences => 'Управление настройками уведомлений';

  @override
  String get settingsNotifNewDownloads => 'Новые загрузки';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'Когда кто-то скачивает ваш опубликованный рецепт';

  @override
  String get settingsNotifRatingUpdates => 'Обновления рейтинга';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'Когда ваш опубликованный рецепт получает новую оценку';

  @override
  String get settingsNotifComments => 'Комментарии';

  @override
  String get settingsNotifCommentsSubtitle => 'Когда кто-то комментирует ваш рецепт';

  @override
  String get settingsNotifSyncNote => 'Настройки уведомлений синхронизируются с вашей учётной записью.';

  @override
  String get tuesday => 'Вторник';

  @override
  String get wednesday => 'Среда';

  @override
  String get thursday => 'Четверг';

  @override
  String get friday => 'Пятница';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара добавлено',
      many: 'товаров добавлено',
      few: 'товара добавлено',
      one: 'товар добавлен',
    );
    return '$count $_temp0 в \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$added $_temp0 добавлено в \"$listName\", $combined объединено';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$count $_temp0 обновлено в \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get editCookbook => 'Редактировать книгу';

  @override
  String get newCookbook => 'Новая книга';

  @override
  String get tapToAddCoverImage => 'Нажмите чтобы добавить изображение обложки';

  @override
  String get cookbookDescriptionLabel => 'Описание';

  @override
  String get cookbookDescriptionHint => 'Коллекция рецептов...';

  @override
  String get cookbookNameRequired => 'Введите название';

  @override
  String get addCover => 'Добавить обложку';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
    );
    return '$_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Эта книга содержит $count $_temp0. Всё будет перемещено в корзину.\n\nВы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String get cookbookLeave => 'Покинуть книгу';

  @override
  String cookbookLeaveConfirm(String name) {
    return 'Покинуть \"$name\"? Книга исчезнет с этого устройства, а все рецепты останутся у владельца. Чтобы вернуться, попросите новое приглашение.';
  }

  @override
  String get cookbookLeaveFailed => 'Не удалось покинуть книгу. Проверьте подключение и попробуйте снова.';

  @override
  String get shareCookbook => 'Поделиться книгой';

  @override
  String get cookbookEmpty => 'В этой книге нет рецептов для обмена';

  @override
  String get recipes => 'рецептов';

  @override
  String get sendSuggestion => 'Отправить предложение';

  @override
  String get sendSuggestionSubtitle => 'Помогите нам улучшить Recipe Spellbook';

  @override
  String get reportBug => 'Сообщить об ошибке';

  @override
  String get reportBugSubtitle => 'Что-то не работает?';

  @override
  String get joinDiscord => 'Присоединиться к Discord';

  @override
  String get joinDiscordSubtitle => 'Получите помощь и делитесь рецептами';

  @override
  String get mealTypeAppetizer => 'Закуска';

  @override
  String get allergenContains => 'Содержит';

  @override
  String get settingsIngredientLayout => 'Макет ингредиентов';

  @override
  String get ingredientLayoutInline => 'В строку: 1 ч. л. масла';

  @override
  String get ingredientLayoutColumnar => 'Колонки: количества выровнены';

  @override
  String get settingsIngredientLayoutDescription => 'Выберите как отображаются количества и названия ингредиентов.';

  @override
  String get ingredientLayoutInlineDescription => 'Количество, единица и название в естественном потоке';

  @override
  String get ingredientLayoutColumnarDescription => 'Количества выровнены в фиксированной колонке';

  @override
  String get ingredientLayoutInfoText => 'Этот параметр применяется к просмотру рецепта, генератору списка и печатным рецептам.';

  @override
  String get searchCookbooks => 'Поиск книг...';

  @override
  String get aboutWebsite => 'Сайт';

  @override
  String get aboutPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get aboutPrivacyPolicySub => 'Как мы обрабатываем ваши данные';

  @override
  String get aboutTermsOfService => 'Условия использования';

  @override
  String get aboutTermsOfServiceSub => 'Условия пользования';

  @override
  String get aboutCommunity => 'Сообщество';

  @override
  String get aboutCommunitySub => 'Присоединиться к нашему серверу Discord';

  @override
  String get aboutReportBug => 'Сообщить об ошибке';

  @override
  String get aboutReportBugSub => 'Помогите нам улучшить приложение';

  @override
  String get aboutRateApp => 'Оценить приложение';

  @override
  String get aboutRateAppSub => 'Оставить отзыв в магазине';

  @override
  String get aboutLicenses => 'Лицензии с открытым исходным кодом';

  @override
  String get aboutLicensesSub => 'Используемые сторонние программы';

  @override
  String get sortOrder => 'Порядок сортировки';

  @override
  String get ingredientAddHeader => 'Добавить заголовок';

  @override
  String get saveAsRecipe => 'Сохранить как рецепт';

  @override
  String get exportFullBackup => 'Полная резервная копия';

  @override
  String get exportCookbooksRecipes => 'Кулинарные книги и рецепты';

  @override
  String get exportShoppingLists => 'Списки покупок';

  @override
  String get exportMealPlans => 'Планы питания';

  @override
  String get exportTags => 'Теги';

  @override
  String get exportCategories => 'Пользовательские категории';

  @override
  String get exportCourses => 'Пользовательские курсы';

  @override
  String get createRecipeManually => 'Или создайте рецепт вручную';

  @override
  String get transferYourRecipes => 'Перенесите свои рецепты';

  @override
  String get transferUpgradeBanner => 'Хотите автоматическую синхронизацию? Перейдите на Premium для облачной синхронизации на всех устройствах.';

  @override
  String get transferCodeLength => 'Код должен содержать 6 символов';

  @override
  String get transferItemRecipes => 'Все рецепты';

  @override
  String get transferItemCookbooks => 'Кулинарные книги и категории';

  @override
  String get transferItemMealPlans => 'Планы питания';

  @override
  String get transferItemShoppingLists => 'Списки покупок';

  @override
  String get transferItemSettings => 'Настройки приложения';

  @override
  String get transferItemAccount => 'Вход в аккаунт (если отправитель вошёл)';

  @override
  String get codeCopied => 'Код скопирован!';

  @override
  String get transferTitle => 'Передача данных';

  @override
  String get transferReceiveSubtitle => 'Введите код или отсканируйте QR с отправляющего устройства';

  @override
  String get transferPreparing => 'Подготовка данных...';

  @override
  String get transferFailed => 'Передача не удалась';

  @override
  String get transferScanDesc => 'Отсканируйте этот QR на другом устройстве или введите код ниже.';

  @override
  String get transferReady => 'Готов к передаче';

  @override
  String get transferCodeExpires => 'Код действует 15 минут';

  @override
  String transferCodeExpiresAt(String time) {
    return 'Код действует до $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото не поместились в передачу и останутся на этом устройстве.',
      many: '$count фото не поместились в передачу и останутся на этом устройстве.',
      few: '$count фото не поместились в передачу и останутся на этом устройстве.',
      one: '$count фото не поместилось в передачу и останется на этом устройстве.',
    );
    return '$_temp0 Чтобы перенести всё вместе со всеми фото, не используйте этот код. Вместо этого используйте «Экспорт данных» в настройках на этом устройстве и «Импорт данных» на другом.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'Не все фото помещаются';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото не помещаются в передачу и останутся на этом устройстве.',
      many: '$count фото не помещаются в передачу и останутся на этом устройстве.',
      few: '$count фото не помещаются в передачу и останутся на этом устройстве.',
      one: '$count фото не помещается в передачу и останется на этом устройстве.',
    );
    return '$_temp0 В файле резервной копии есть все фото: отмените передачу, затем используйте «Экспорт данных» в настройках на этом устройстве и «Импорт данных» на другом. Выберите что-то одно. Резервная копия, импортированная после передачи, добавит все рецепты ещё раз.';
  }

  @override
  String get transferSendWithoutPhotos => 'Отправить без них';

  @override
  String get transferSignInToSend => 'Войдите, чтобы отправить рецепты на другое устройство. Принимающему устройству аккаунт не нужен.';

  @override
  String get transferComplete => 'Передача завершена!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта уже были на этом устройстве и остались без изменений.',
      many: '$count рецептов уже были на этом устройстве и остались без изменений.',
      few: '$count рецепта уже были на этом устройстве и остались без изменений.',
      one: '$count рецепт уже был на этом устройстве и остался без изменений.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Аккаунт вошёл от отправителя';

  @override
  String get transferScanQr => 'Сканировать QR-код';

  @override
  String get transferScanQrDesc => 'Наведите камеру на QR-код на другом устройстве';

  @override
  String get transferEnterCode => 'Введите код передачи';

  @override
  String get transferWhatMoves => 'Что будет перенесено:';

  @override
  String get transferMergeNote => 'Существующие данные на этом устройстве будут объединены. Дубликаты пропускаются.';

  @override
  String get transferErrorTooLarge => 'Ваша библиотека слишком большая для одной передачи. Создайте файл резервной копии через «Экспорт данных» в настройках и используйте «Импорт данных» на другом устройстве.';

  @override
  String get transferErrorOffline => 'Не удалось связаться с сервером. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get transferErrorServer => 'Сервер не смог завершить передачу. Попробуйте ещё раз чуть позже.';

  @override
  String get transferErrorCodeNotFound => 'Код передачи не найден. Проверьте код и попробуйте ещё раз.';

  @override
  String get transferErrorCodeExpired => 'Срок действия этого кода передачи истёк. Создайте новый на отправляющем устройстве.';

  @override
  String get transferErrorCodeUsed => 'Этот код передачи уже использован. Если передача не завершилась, создайте новый код на отправляющем устройстве. Ничего не будет импортировано дважды.';

  @override
  String get transferErrorSyncRunning => 'Идёт синхронизация. Попробуйте ещё раз чуть позже.';

  @override
  String get transferErrorUnreadable => 'Не удалось прочитать эту передачу. Создайте новый код на отправляющем устройстве.';

  @override
  String get transferErrorNotSaved => 'Данные получены, но сохранить их не удалось. На этом устройстве ничего не изменилось. Попробуйте ещё раз с тем же кодом.';

  @override
  String get transferPointCamera => 'Наведите на QR-код на отправляющем устройстве';

  @override
  String get labelPrepMin => 'Подготовка (мин)';

  @override
  String get labelCookMin => 'Готовка (мин)';

  @override
  String get labelTotalCal => 'Всего ккал';

  @override
  String get labelCalPerServing => 'Ккал/порция';

  @override
  String get tooltipViewSize => 'Размер отображения';

  @override
  String get pantryClearTitle => 'Очистить кладовую?';

  @override
  String get pantryAddHint => 'Добавить товар в кладовую...';

  @override
  String get pantryAddStaples => 'Добавить все основные продукты';

  @override
  String get pantrySearchHint => 'Поиск в кладовой...';

  @override
  String get settingsRecipesShopping => 'Рецепты и покупки';

  @override
  String get settingsAdvanced => 'Расширенные настройки';

  @override
  String get settingsAdvancedSubtitle => 'Теги, блюда, категории и другое';

  @override
  String get settingsRestoreDefaults => 'Восстановить стандартные рецепты';

  @override
  String get settingsRestoreDefaultsSubtitle => 'Снова добавить 10 стартовых рецептов';

  @override
  String get settingsRestoreDefaultsConfirm => 'Добавить 10 стартовых рецептов в вашу книгу? Существующие рецепты не изменятся.';

  @override
  String get settingsDeleteData => 'Удалить данные';

  @override
  String get settingsDeleteDataSubtitle => 'Стереть данные приложения или облака';

  @override
  String get settingsUpgradeSubtitle => 'Облачная синхронизация, фото и другое';

  @override
  String get settingsTextSizeSubtitle => 'Настроить размер текста во всём приложении';

  @override
  String get settingsGoogleOrApple => 'Google или Apple';

  @override
  String get alwaysVisible => 'Всегда видно';

  @override
  String get chartNumbers => 'Числа';

  @override
  String get chartDonut => 'Кольцо';

  @override
  String get chartBars => 'Столбцы';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Пользовательский масштаб';

  @override
  String get nutritionScaleLabel => 'Множитель масштаба';

  @override
  String get nutritionScaleHint => 'напр. 0,5, 1,5, 3,0';

  @override
  String get nutritionSet => 'Установить';

  @override
  String get nutritionApplyRecalculate => 'Применить и пересчитать';

  @override
  String get calAbbrev => 'ккал';

  @override
  String get nutritionServingSizeHint => 'напр. 1 стакан, 100г';

  @override
  String get shoppingExportList => 'Экспорт списка';

  @override
  String get shoppingExportListSubtitle => 'Поделиться текстовым файлом или резервной копией';

  @override
  String get shoppingImportList => 'Импорт списка';

  @override
  String get shoppingImportListSubtitle => 'Добавить товары из файла, фото или текста';

  @override
  String get shoppingScanBarcodeSubtitle => 'Найти товар для добавления';

  @override
  String get exportBackupFile => 'Файл резервной копии';

  @override
  String get exportBackupFileSubtitle => 'Для переноса на другое устройство или приложение';

  @override
  String get exportFormattedList => 'Форматированный список';

  @override
  String get exportFormattedListSubtitle => 'С галочками, удобно для заметок';

  @override
  String get exportPlainText => 'Простой текст';

  @override
  String get exportPlainTextSubtitle => 'Простой список, вставьте куда угодно';

  @override
  String get importFromBackupFile => 'Из файла резервной копии';

  @override
  String get importFromBackupSubtitle => 'Импортировать резервную копию Recipe Spellbook';

  @override
  String get importFromTextShoppingSubtitle => 'Вставьте или введите список товаров';

  @override
  String get importFromPhotoOcrSubtitle => 'OCR-сканирование рукописного или печатного списка';

  @override
  String get importFromPhotoGallerySubtitle => 'Сделать фото или выбрать из галереи';

  @override
  String get shoppingSendToStore => 'Отправить в магазин';

  @override
  String get shoppingSendToCart => 'Отправить в корзину';

  @override
  String get shoppingCopyToClipboard => 'Копировать список в буфер';

  @override
  String get shoppingGoToCart => 'Перейти в корзину';

  @override
  String get shoppingAddItems => 'Добавить товары';

  @override
  String get shoppingAddItemHintLong => 'напр. 2 стакана муки, куриная грудка...';

  @override
  String get importReviewItems => 'Просмотр товаров';

  @override
  String get importNoItemsDetected => 'Товары не обнаружены';

  @override
  String get mealPlanDate => 'Дата';

  @override
  String get mealPlanThisWeekend => 'В эти выходные';

  @override
  String get menuKitchenBuddy => 'Профиль RPG';

  @override
  String get menuTools => 'Инструменты';

  @override
  String get menuSupport => 'Поддержка';

  @override
  String get menuHowCanWeHelp => 'Чем можем помочь?';

  @override
  String get menuGetInTouch => 'Свяжитесь с нами или просмотрите наши руководства.';

  @override
  String get menuVisitWebsite => 'Посетить наш сайт';

  @override
  String get feedbackTitleLabel => 'Заголовок';

  @override
  String get feedbackDetailsLabel => 'Подробности';

  @override
  String get feedbackDescriptionLabel => 'Описание';

  @override
  String get menuSigningIn => 'Вход…';

  @override
  String get menuSignInSync => 'Войдите для синхронизации и резервного копирования';

  @override
  String get tagsSave => 'Сохранить теги';

  @override
  String get recipeFieldCategories => 'Категории';

  @override
  String get selectCategories => 'Выбрать категории';

  @override
  String get searchOrCreateNew => 'Поиск или создание нового...';

  @override
  String get noMatchesFound => 'Совпадений не найдено';

  @override
  String get taxonomyAddCategoryNew => 'Добавить как новую категорию';

  @override
  String get ingredientSubstitutionsTitle => 'Замены ингредиентов';

  @override
  String get ingredientSubstitutionsSearch => 'Поиск ингредиента...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Искать все замены';

  @override
  String get ingredientName => 'Название ингредиента';

  @override
  String get ingredientNameHint => 'напр. куркума, тахини, мисо';

  @override
  String get ingredientBulkHint => 'Введите по одному ингредиенту на строку:\n\n2 стакана муки\n1 ч. л. соли\n3 яйца';

  @override
  String get viewPlans => 'Просмотр планов';

  @override
  String get renewsLabel => 'Обновляется';

  @override
  String get upgradeToProUnlock => 'Перейдите на Pro для разблокировки';

  @override
  String get kitchenBuddyTitle => 'Кухонный друг';

  @override
  String get kitchenBuddyCloset => 'Гардероб';

  @override
  String get kitchenBuddyShop => 'Магазин';

  @override
  String get kitchenBuddyAchievements => 'Достижения';

  @override
  String kitchenBuddyStreakDays(int count) {
    return 'Дней подряд: $count';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'Пока ничего нет! Загляните в магазин, чтобы начать.';

  @override
  String get kitchenBuddyShopOwnEverything => 'У вас уже есть всё!';

  @override
  String get kitchenBuddyShopCheckBack => 'Загляните позже, когда появятся новые вещи.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return 'Купить $itemName?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'Стоимость в пряных монетах: 🪙 $price.';
  }

  @override
  String get kitchenBuddyBuy => 'Купить';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return 'Куплено: $itemName!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'Недостаточно монет';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Требуется: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Назовите своего друга';

  @override
  String get kitchenBuddyIntroTitle => 'Знакомьтесь, ваш кухонный друг!';

  @override
  String get kitchenBuddyIntroDescription => 'Этот маленький шеф станет вашим спутником на кухне.\nГотовьте по рецептам и зарабатывайте монеты, чтобы его наряжать!';

  @override
  String get kitchenBuddyNameLabel => 'Имя друга';

  @override
  String get kitchenBuddyNameHint => 'Введите имя...';

  @override
  String get kitchenBuddyCreate => 'Создать друга';

  @override
  String get settingsNoMatchingSettings => 'Нет подходящих настроек';

  @override
  String get settingsSearchHint => 'Поиск настроек...';

  @override
  String get textSizeSmall => 'Маленький';

  @override
  String get textSizeDefault => 'По умолчанию';

  @override
  String get textSizeMedium => 'Средний';

  @override
  String get textSizeLarge => 'Большой';

  @override
  String get textSizeExtraLarge => 'Очень большой';

  @override
  String get resetDataClearedDesc => 'Все данные успешно очищены.\n\nХотите импортировать 10 стартовых рецептов по умолчанию?';

  @override
  String get yesImport => 'Да, импортировать';

  @override
  String get importingDefaultRecipes => 'Импорт рецептов по умолчанию...';

  @override
  String get checking => 'Проверка...';

  @override
  String get connectedTapToManage => 'Подключено • Нажмите для управления';

  @override
  String get notConnected => 'Не подключено';

  @override
  String get tapToSignIn => 'Нажмите для входа';

  @override
  String get noneSelected => 'Ничего не выбрано';

  @override
  String get partialBackup => 'Частичная резервная копия';

  @override
  String get settingsShopping => 'Покупки и планирование';

  @override
  String get settingsManage => 'Управление';

  @override
  String get manageTags => 'Управление тегами';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Применено',
      many: 'Применено',
      few: 'Применено',
      one: 'Применён',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'тега',
      many: 'тегов',
      few: 'тега',
      one: 'тег',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String tagsEditTitle(String name) {
    return 'Редактировать \"$name\"';
  }

  @override
  String get tagsEditComingSoon => 'Редактирование тегов скоро!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'Мои публикации';

  @override
  String get communitySearchCookbooks => 'Поиск кулинарных книг...';

  @override
  String get communitySortRecent => 'Новые';

  @override
  String get communitySortPopular => 'Популярные';

  @override
  String get communitySortMostDownloaded => 'Самые скачиваемые';

  @override
  String communityNoResultsFor(String query) {
    return 'Нет результатов для \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'Пока нет кулинарных книг';

  @override
  String get communityClearSearch => 'Очистить поиск';

  @override
  String get communityPublish => 'Опубликовать';

  @override
  String communityByPublisher(String name) {
    return 'от $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count рецептов';
  }

  @override
  String get communityPublishCookbook => 'Опубликовать кулинарную книгу';

  @override
  String get communitySignInToPublish => 'Войдите для публикации';

  @override
  String get communitySignInToPublishMessage => 'Для публикации кулинарных книг в сообщество нужен аккаунт.';

  @override
  String get communityGoToSettings => 'Перейти в настройки';

  @override
  String get communityNoCookbooksToPublish => 'Нет книг для публикации';

  @override
  String get communityPublishInfo => 'Для публикации в книге должно быть минимум 5 рецептов. Ваши рецепты будут опубликованы как снимок, обновления не синхронизируются.';

  @override
  String get communitySelectCookbook => 'Выберите книгу для публикации';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Нужно минимум 5 рецептов для публикации (сейчас $count)';
  }

  @override
  String get communityPublishConfirmTitle => 'Опубликовать в сообщество?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return '\"$name\" ($count рецептов) станет публичной. Любой сможет просматривать и скачивать.\n\nВы можете отменить публикацию в любое время.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '\"$name\" опубликовано в сообществе!';
  }

  @override
  String get communityPublishFailed => 'Публикация не удалась';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count рецептов (нужно 5+)';
  }

  @override
  String get communityNoPublicationsYet => 'Пока нет публикаций';

  @override
  String get communityNoPublicationsMessage => 'Опубликуйте кулинарную книгу, чтобы поделиться ей с сообществом.';

  @override
  String get communityUnpublish => 'Снять с публикации';

  @override
  String get communityUnpublishConfirmTitle => 'Снять с публикации?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return 'Удалить \"$title\" из сообщества? Те, кто уже скачал, сохранят свою копию.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" снято с публикации';
  }

  @override
  String get communityUnpublishFailed => 'Не удалось снять с публикации';

  @override
  String get communityRemovedByModeration => 'Удалено модерацией';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount рецептов, $downloadCount скачиваний, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Публикация не найдена';

  @override
  String get communityReport => 'Пожаловаться';

  @override
  String get communityReportTitle => 'Пожаловаться на эту книгу';

  @override
  String get communityReportSpam => 'Спам или низкое качество';

  @override
  String get communityReportInappropriate => 'Неприемлемый контент';

  @override
  String get communityReportStolen => 'Украденные / скопированные рецепты';

  @override
  String get communityReportOther => 'Другое';

  @override
  String get communityReportSuccess => 'Жалоба отправлена. Спасибо!';

  @override
  String get communitySignInToReport => 'Войдите, чтобы пожаловаться на контент';

  @override
  String get communityDownloadFailed => 'Скачивание не удалось';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'добавлено',
      many: 'добавлено',
      few: 'добавлено',
      one: 'добавлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Скачано \"$title\", $_temp0 $count $_temp1!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Скачивание не удалось: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count скачиваний';
  }

  @override
  String get communityDownloading => 'Скачивание...';

  @override
  String get communityDownloadToMyCookbooks => 'Скачать в мои книги';

  @override
  String communityPrepTime(int minutes) {
    return '$minutesм подготовки';
  }

  @override
  String communityCookTime(int minutes) {
    return '$minutesм готовки';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'порции',
      many: 'порций',
      few: 'порции',
      one: 'порция',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ингредиента',
      many: 'ингредиентов',
      few: 'ингредиента',
      one: 'ингредиент',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Рецепты будут перемещены в корзину. Вы сможете восстановить их позже.';

  @override
  String get hintTitleExample => 'напр. Бабушкин яблочный пирог';

  @override
  String get hintDescription => 'Краткое описание рецепта';

  @override
  String get hintServingsExample => 'напр. 4';

  @override
  String get prepMin => 'Подготовка (мин)';

  @override
  String get cookMin => 'Готовка (мин)';

  @override
  String get hintNotes => 'Советы, варианты, инструкции хранения...';

  @override
  String get pinchToZoomCropped => 'Сведите пальцы для увеличения. Обрезанная область будет сохранена';

  @override
  String get pinchToZoomOrUseAsIs => 'Сведите пальцы для увеличения и обрезки. Или используйте как есть';

  @override
  String get savingLabel => 'Сохранение...';

  @override
  String get emptyHeader => '(пустой заголовок)';

  @override
  String get emptyIngredient => '(пустой ингредиент)';

  @override
  String get recipeUpdated => 'Рецепт обновлён!';

  @override
  String get nutritionLessInfo => 'Меньше информации';

  @override
  String get nutritionMoreInfo => 'Больше информации';

  @override
  String scaleOriginal(String servings) {
    return 'Оригинал: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Настроить количества ингредиентов';

  @override
  String get scaleOriginalLabel => '1x (Оригинал)';

  @override
  String get stepWillBeRemoved => 'Этот шаг будет безвозвратно удалён.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'удалено',
      many: 'удалено',
      few: 'удалено',
      one: 'удалён',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'шага',
      many: 'шагов',
      few: 'шага',
      one: 'шаг',
    );
    return 'Будет безвозвратно $_temp0 $count $_temp1.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count шага',
      many: '$count шагов',
      few: '$count шага',
      one: '$count шаг',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'Пока нет инструкций';

  @override
  String get instructionsAddStepsGuide => 'Добавьте шаги для пошагового руководства';

  @override
  String get pinchToZoomPreview => 'Сведите пальцы для увеличения. Так будет выглядеть ваше фото';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ингредиента',
      many: '$count ингредиентов',
      few: '$count ингредиента',
      one: '$count ингредиент',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Введите по одному ингредиенту на строку:\n\n2 стакана муки\n1 ч. л. соли\n3 яйца';

  @override
  String get ingredientTip => 'Совет: Вводите по одному ингредиенту на строку. Нажимайте Enter после каждого ингредиента.';

  @override
  String get cookbookEditSubtitle => 'Переименовать, фото обложки';

  @override
  String get shareCookbookSubtitle => 'Ссылка, семья или сообщество';

  @override
  String shareNamedCookbook(String name) {
    return 'Поделиться \"$name\"';
  }

  @override
  String shareNamedList(String name) {
    return 'Поделиться \"$name\"';
  }

  @override
  String get shareAsTextDescription => 'Отправить элементы списка как текст';

  @override
  String get oneTimeLink => 'Одноразовая ссылка';

  @override
  String get oneTimeLinkDescription => 'Бесплатно • Истекает через 24ч • Любой может скачать';

  @override
  String get familyShare => 'Семейный доступ';

  @override
  String get familyShareDescription => 'Синхронизация в реальном времени с членами семьи';

  @override
  String get postToCommunity => 'Опубликовать в сообществе';

  @override
  String get postToCommunityDescription => 'Опубликуйте, чтобы все могли найти и скачать';

  @override
  String get signInToShare => 'Войдите для создания ссылок';

  @override
  String get generatingLink => 'Создание ссылки...';

  @override
  String get failedToCreateLink => 'Не удалось создать ссылку';

  @override
  String get linkCreated => 'Ссылка создана!';

  @override
  String get expiresIn24Hours => 'Истекает через 24 часа';

  @override
  String get linkCopied => 'Ссылка скопирована!';

  @override
  String unlockFeature(String feature) {
    return 'Разблокировать $feature';
  }

  @override
  String get notNow => 'Не сейчас';

  @override
  String get upgradeButton => 'Улучшить';

  @override
  String publishMinRecipes(int count) {
    return 'Нужно минимум 10 рецептов для публикации (сейчас $count)';
  }

  @override
  String get publishConfirmTitle => 'Опубликовать в сообщество?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count рецептов) будет публично видна. Любой сможет просматривать и скачивать.\n\nВы можете удалить её в любое время из Сообщество → Мои публикации.';
  }

  @override
  String get publishButton => 'Опубликовать';

  @override
  String get selectCourse => 'Выбрать блюдо';

  @override
  String get selectCategory => 'Выбрать категорию';

  @override
  String get taxonomyNone => 'Нет';

  @override
  String createTaxonomy(String name) {
    return 'Создать \"$name\"';
  }

  @override
  String get addAsNewCourse => 'Добавить как новое блюдо';

  @override
  String get addAsNewCategory => 'Добавить как новую категорию';

  @override
  String doneWithCount(int count) {
    return 'Готово ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'Пока нет рецептов в быстром доступе';

  @override
  String get quickAccessEmptyMealPlan => 'Нет запланированных блюд';

  @override
  String get quickAccessEmptyPinned => 'Нет закреплённых рецептов';

  @override
  String get quickAccessEmptyRecent => 'Нет недавних рецептов';

  @override
  String get importingRecipe => 'Импорт рецепта…';

  @override
  String errorWithMessage(String message) {
    return 'Ошибка: $message';
  }

  @override
  String get minutesPrepSuffix => 'м подготовки';

  @override
  String get minutesCookSuffix => 'м готовки';

  @override
  String couldNotOpenUrl(String url) {
    return 'Не удалось открыть $url';
  }

  @override
  String get familyCodeCopied => 'Код приглашения скопирован!';

  @override
  String get familyCopyLink => 'Копировать ссылку';

  @override
  String get familyCreate => 'Создать семью';

  @override
  String get familyCreateFailed => 'Не удалось создать семью';

  @override
  String get familyCreateTitle => 'Создать семью';

  @override
  String get familyCreated => 'Семья создана!';

  @override
  String get familyDelete => 'Удалить семью';

  @override
  String get familyDeleteConfirm => 'Вы уверены, что хотите удалить эту семью? Все участники будут удалены.';

  @override
  String get familyDeleted => 'Семья удалена';

  @override
  String get familyEnterInviteCode => 'Введите код приглашения';

  @override
  String get familyInvite => 'Пригласить участников';

  @override
  String get familyJoinAction => 'Присоединиться';

  @override
  String get familyJoinFailed => 'Не удалось присоединиться к семье';

  @override
  String get familyJoinTitle => 'Присоединиться к семье';

  @override
  String get familyJoinWithCode => 'Присоединиться по коду';

  @override
  String familyJoined(String familyName) {
    return 'Вы присоединились к $familyName!';
  }

  @override
  String get familyLeave => 'Покинуть семью';

  @override
  String get familyLeaveAction => 'Покинуть';

  @override
  String get familyLeaveConfirm => 'Вы уверены, что хотите покинуть эту семью?';

  @override
  String get familyLeft => 'Семья покинута';

  @override
  String get familyLinkCopied => 'Ссылка-приглашение скопирована!';

  @override
  String get familyManage => 'Управление семьёй';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName удалён';
  }

  @override
  String get familyMembers => 'Участники';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'участника',
      many: 'участников',
      few: 'участников',
      one: 'участника',
    );
    return '$current из $max $_temp0';
  }

  @override
  String get familyNameHint => 'Название семьи';

  @override
  String get familyNewCodeGenerated => 'Новый код приглашения создан';

  @override
  String get familyOwner => 'ВЛАДЕЛЕЦ';

  @override
  String get familyRegenerateCode => 'Сгенерировать новый код';

  @override
  String get familyRemoveMember => 'Удалить участника';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return 'Удалить $displayName из семьи?';
  }

  @override
  String get familyRename => 'Переименовать семью';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Присоединяйтесь к моей семье в Recipe Spellbook! Код: $inviteCode или используйте ссылку: $shareLink';
  }

  @override
  String get familyShareSubject => 'Присоединяйтесь к моей семье в Recipe Spellbook';

  @override
  String get familyShareUpgradeMessage => 'Перейдите на более высокий план, чтобы делиться кулинарными книгами с семьёй в реальном времени.';

  @override
  String get familySharing => 'Семейный доступ';

  @override
  String get familySharingDescription => 'Делитесь кулинарными книгами, списками покупок и планами питания с семьёй.';

  @override
  String get familySharingSubtitle => 'Делитесь книгами, списками и планами питания';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Замены для $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'Замены не найдены';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'Замены не найдены для $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Попробуйте другой ингредиент';

  @override
  String get integrationsChecking => 'Проверка...';

  @override
  String get integrationsConnectedManage => 'Подключено. Нажмите для управления';

  @override
  String get integrationsNotConnected => 'Не подключено';

  @override
  String get integrationsTapToSignIn => 'Нажмите для входа';

  @override
  String get nutritionCalculateFromEdit => 'Рассчитать из экрана редактирования';

  @override
  String get nutritionCaloriesAlwaysShow => 'Всегда показывать калории';

  @override
  String get nutritionChartStyle => 'Стиль графика';

  @override
  String get nutritionResetDefaults => 'Сбросить по умолчанию';

  @override
  String get nutritionSettingsLink => 'Настройки питательности';

  @override
  String get nutritionTapToCalculate => 'Нажмите для расчёта питательности';

  @override
  String get nutritionVisibleNutrients => 'Видимые питательные вещества';

  @override
  String pantryAddedStaples(int count) {
    return 'Добавлено $count основных продуктов в кладовую';
  }

  @override
  String get pantryClearAll => 'Очистить всё';

  @override
  String get pantryClearMessage => 'Удалить все товары из кладовой?';

  @override
  String get pantryCommonStaples => 'Основные продукты';

  @override
  String get pantryEmpty => 'Ваша кладовая пуста';

  @override
  String get pantryEmptySubtitle => 'Добавьте продукты, которые всегда под рукой';

  @override
  String get pantryInfoMessage => 'Продукты в кладовой будут исключены из списков покупок при добавлении ингредиентов рецепта.';

  @override
  String pantryItemCount(int count) {
    return '$count товаров';
  }

  @override
  String get mealPlanAddTitle => 'Добавить в план питания';

  @override
  String get mealPlanMealLabel => 'Приём пищи';

  @override
  String get mealPlanAdding => 'Добавление...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday, $day $month';
  }

  @override
  String get splashRecipe => 'Рецепт';

  @override
  String get splashSpellbook => 'Книга заклинаний';

  @override
  String get splashTagline => 'Ваше кулинарное приключение ждёт';

  @override
  String get servingSizeHint => 'напр., 1 стакан, 100г';

  @override
  String get mainNutrients => 'Основные нутриенты';

  @override
  String get additionalNutrients => 'Дополнительные нутриенты';

  @override
  String get onboardingWelcomeTo => 'Добро пожаловать в';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 отборных рецептов со всего мира для вашего старта.';

  @override
  String get onboardingDeleteLater => 'Вы всегда сможете удалить их позже.';

  @override
  String get onboardingAdding => 'Добавление...';

  @override
  String get onboardingAddStarter => 'Добавить стартовые рецепты';

  @override
  String get onboardingBlankCookbook => 'Начать с пустой книги рецептов';

  @override
  String get onboardingBlankConfirmTitle => 'Начать с нуля?';

  @override
  String get onboardingBlankConfirmBody => 'Стартовые рецепты всегда можно добавить позже в настройках.';

  @override
  String get onboardingBlankConfirmYes => 'Да, начать с пустой';

  @override
  String get onboardingSpellbookAwaits => 'Ваша книга заклинаний ждёт';

  @override
  String get onboardingYourSpellbookAwaits => 'Ваша книга заклинаний ждёт...';

  @override
  String get onboardingSummoning => 'Призываем...';

  @override
  String get onboardingBlankSpellbook => 'Начать с пустой книги заклинаний';

  @override
  String get onboardingSkip => 'Пропустить';

  @override
  String get communitySearchHint => 'Поиск рецептов и книг';

  @override
  String get badgeNewThisWeek => 'Новинка недели';

  @override
  String bylineByAuthor(String author) {
    return 'автор: $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count порции',
      many: '$count порций',
      few: '$count порции',
      one: '$count порция',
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
      other: '$countString сохранения',
      many: '$countString сохранений',
      few: '$countString сохранения',
      one: '$countString сохранение',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото',
      many: '$count фото',
      few: '$count фото',
      one: '$count фото',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration на подготовку';
  }

  @override
  String durationCook(String duration) {
    return '$duration на готовку';
  }

  @override
  String get filterHasPhotosOnly => 'Только с фото';

  @override
  String get filterHasPhotosOnlySub => 'Скрыть рецепты без изображения';

  @override
  String filterApply(int count) {
    return 'Показать результаты: $count';
  }

  @override
  String get filterNoMatches => 'Ничего не найдено';

  @override
  String get previewSavedRecipe => 'Сохранено';

  @override
  String cookbookDownloadAll(int count) {
    return 'Скачать все рецепты: $count';
  }

  @override
  String get cookbookChooseRecipes => 'Выбрать рецепты';

  @override
  String get cookbookInside => 'В ЭТОЙ КНИГЕ';

  @override
  String cookbookSize(String size) {
    return '$size МБ';
  }

  @override
  String get publicationStateLive => 'Опубликовано';

  @override
  String get publicationStatePending => 'На проверке';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Обновлено $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Опубликовать обновление';

  @override
  String get publicationChanged => 'Изменено';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги изменено после публикации',
      many: '$count книг изменено после публикации',
      few: '$count книги изменены после публикации',
      one: '$count книга изменена после публикации',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Обновить все изменённые';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновить $count книги?',
      many: 'Обновить $count книг?',
      few: 'Обновить $count книги?',
      one: 'Обновить $count книгу?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Обновление опубликованных книг';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Поиск изменений ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Книга $current из $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Остановить';

  @override
  String get publicationsUpdateAllStopping => 'Остановка...';

  @override
  String get publicationsUpdateAllDone => 'Обновление завершено';

  @override
  String get publicationsUpdateAllStopped => 'Обновление остановлено';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Обновлено $count',
      many: 'Обновлено $count',
      few: 'Обновлено $count',
      one: 'Обновлена $count',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count уже актуальны',
      many: '$count уже актуальны',
      few: '$count уже актуальны',
      one: '$count уже актуальна',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count не связаны с книгами на этом устройстве. Обновите их по одной кнопкой «Опубликовать обновление».',
      many: '$count не связаны с книгами на этом устройстве. Обновите их по одной кнопкой «Опубликовать обновление».',
      few: '$count не связаны с книгами на этом устройстве. Обновите их по одной кнопкой «Опубликовать обновление».',
      one: '$count не связана с книгой на этом устройстве. Обновите её отдельно кнопкой «Опубликовать обновление».',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось обновить $count:',
      many: 'Не удалось обновить $count:',
      few: 'Не удалось обновить $count:',
      one: 'Не удалось обновить $count:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё $count не обновлены. Запустите «Обновить все изменённые» снова, чтобы закончить.',
      many: 'Ещё $count не обновлено. Запустите «Обновить все изменённые» снова, чтобы закончить.',
      few: 'Ещё $count не обновлены. Запустите «Обновить все изменённые» снова, чтобы закончить.',
      one: 'Ещё $count не обновлена. Запустите «Обновить все изменённые» снова, чтобы закончить.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'Сообщество сейчас ограничивает загрузки. Попробуйте остальное позже.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'Рецепты обновлены, но новое название не сохранено.';

  @override
  String get publicationsUpdateAllNothing => 'Обновлять ничего не потребовалось.';

  @override
  String get publicationNotRated => 'Нет оценок';

  @override
  String get publicationStatRecipes => 'рецепты';

  @override
  String get publicationStatSaves => 'сохранения';

  @override
  String get publicationStatRating => 'оценка';

  @override
  String unpublishConfirmTitle(String name) {
    return 'Снять с публикации $name?';
  }

  @override
  String get unpublishCancel => 'Оставить опубликованным';

  @override
  String get communityKindRecipe => 'Рецепт';

  @override
  String get communityKindCookbook => 'Книга';

  @override
  String get preparationTitle => 'Приготовление';

  @override
  String get settingsBrowseCommunity => 'Обзор сообщества';

  @override
  String get settingsBrowseCommunitySubtitle => 'Откройте публичные кулинарные книги';

  @override
  String get settingsCommunity => 'Сообщество';

  @override
  String get settingsFamily => 'Семья';

  @override
  String get settingsIntegrations => 'Интеграции';

  @override
  String get settingsMyPublications => 'Мои публикации';

  @override
  String get settingsMyPublicationsSubtitle => 'Управление опубликованными книгами';

  @override
  String get settingsShoppingPlanning => 'Покупки и планирование';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return 'Добавить $count $_temp0';
  }

  @override
  String get shoppingAddIngredient => 'Добавить ингредиент';

  @override
  String shoppingAddedItemName(String name) {
    return 'Добавлено \"$name\"';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added добавлено, $failed не найдено';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Добавление в $provider…';
  }

  @override
  String get shoppingCamera => 'камера';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Отмеченные товары ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'Не удалось получить доступ к $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count добавлено';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Создание списка на $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товаров',
      one: 'товара',
    );
    return '$current из $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Ошибка чтения изображения: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Экспорт не удался: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return 'Экспорт \"$name\"';
  }

  @override
  String get shoppingFamilyShare => 'Семейный доступ';

  @override
  String get shoppingFamilyShareSubtitle => 'Поделиться списком с семьёй или одноразовой ссылкой';

  @override
  String get shoppingFromPhoto => 'Из фото';

  @override
  String get shoppingFromText => 'Из текста';

  @override
  String get shoppingGallery => 'галерея';

  @override
  String get shoppingImportItems => 'Импорт товаров';

  @override
  String get shoppingImportShoppingList => 'Импорт списка покупок';

  @override
  String get shoppingImportTextHint => '2 стакана муки\nкуриная грудка\n1 фунт говяжьего фарша\nмолоко\n...';

  @override
  String get shoppingImportedList => 'Импортированный список';

  @override
  String get shoppingIngredientHint => 'напр. куриная грудка, оливковое масло';

  @override
  String get shoppingIngredientName => 'Название ингредиента';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступно',
      many: 'Доступно',
      few: 'Доступно',
      one: 'Доступен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ингредиента',
      many: 'ингредиентов',
      few: 'ингредиента',
      one: 'ингредиент',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено',
      many: 'Добавлено',
      few: 'Добавлено',
      one: 'Добавлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String get shoppingItemsAddedSuccess => 'Товары добавлены!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'скопировано',
      many: 'скопировано',
      few: 'скопировано',
      one: 'скопирован',
    );
    return '$count $_temp0 $_temp1 в буфер';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$count $_temp0 в корзине $provider';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'товара',
      many: 'товаров',
      few: 'товара',
      one: 'товар',
    );
    return '$count $_temp0 в списке Instacart';
  }

  @override
  String get shoppingJustAdded => 'Только что добавлено';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'Список скопирован! Открываем $name...';
  }

  @override
  String get shoppingListReady => 'Список покупок готов!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'Не найдено: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'Один товар на строку';

  @override
  String get shoppingPartiallyAdded => 'Частично добавлено';

  @override
  String get shoppingProviderConnected => 'Подключено';

  @override
  String get shoppingRemoveFromList => 'Удалить из списка';

  @override
  String get shoppingStartTyping => 'Начните вводить для подсказок';

  @override
  String get shoppingTapToAddToCart => 'Нажмите для добавления товаров прямо в корзину';

  @override
  String get shoppingTapToCreateShoppableList => 'Нажмите для создания списка покупок';

  @override
  String get swipeToSwitch => 'Проведите для смены раздела';

  @override
  String get syncFailed => 'Синхронизация не удалась';

  @override
  String get syncPhotosStuck => 'Фото не загружаются';

  @override
  String get syncPhotosStuckDetail => 'Рецепты синхронизированы, но некоторые фото сейчас не удаётся загрузить. Приложение будет пробовать снова автоматически.';

  @override
  String get syncHealthSharedPush => 'Ваши изменения в общих книгах ещё не отправлены. Следующая синхронизация отправит их.';

  @override
  String get syncHealthSharedPull => 'Не удалось обновить общие книги и списки. Следующая синхронизация попробует снова.';

  @override
  String get syncHealthPantry => 'Кладовая не синхронизировалась. Следующая синхронизация попробует снова.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Синхронизировано: $pushed отправлено, $pulled получено';
  }

  @override
  String get textSizePreview => 'Предпросмотр';

  @override
  String get transferDeviceDesktop => 'компьютер';

  @override
  String get transferDeviceMobileApp => 'мобильное приложение';

  @override
  String get transferDeviceThisDevice => 'это устройство';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Перенесите все рецепты, кулинарные книги и планы питания с $currentDevice на $targetDevice. Это одноразовое копирование, не синхронизация.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count элемента.',
      many: 'Импортировано $count элементов.',
      few: 'Импортировано $count элемента.',
      one: 'Импортирован $count элемент.',
      zero: 'Ничего нового не импортировано.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'ИЛИ';

  @override
  String transferReceiveOn(String device) {
    return 'Принять на $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Отправить с $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Сгенерируйте код, чтобы $device мог принять';
  }

  @override
  String get importGuidesTitle => 'Руководства по импорту';

  @override
  String get importGuidesOpenInBrowser => 'Открыть руководства в браузере';

  @override
  String get importGuideHeroTitle => 'Перенесите рецепты откуда угодно';

  @override
  String get importGuideHeroSubtitle => 'Нажмите любое руководство ниже для пошаговых инструкций со скриншотами.';

  @override
  String get importGuideQuickTipLabel => 'Быстрый совет';

  @override
  String get importGuideQuickTipText => 'Самый быстрый способ? Скопируйте любую ссылку на рецепт и поделитесь ею в Recipe Spellbook. Это работает почти из любого приложения.';

  @override
  String get importGuideWebButton => 'Сайт';

  @override
  String get importGuideFollowInBrowser => 'Следуйте в браузере';

  @override
  String get importGuideTagPopular => 'Популярное';

  @override
  String get importGuideTagEasiest => 'Самое простое';

  @override
  String get importGuideDifficultyEasy => 'Легко';

  @override
  String get importGuideDifficultyMedium => 'Средне';

  @override
  String get importGuideTime15Sec => '15 сек';

  @override
  String get importGuideTime30Sec => '30 сек';

  @override
  String get importGuideTime1Min => '1 мин';

  @override
  String get importGuideTime2To5Min => '2-5 мин';

  @override
  String importGuideStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'шага',
      many: 'шагов',
      few: 'шага',
      one: 'шаг',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Социальные сети';

  @override
  String get importGuideCategoryWebsites => 'Веб-сайты';

  @override
  String get importGuideCategoryPhotos => 'Фото и файлы';

  @override
  String get importGuideCategoryOtherApps => 'Другие приложения для рецептов';

  @override
  String get importGuideCategoryAi => 'Импорт через ИИ';

  @override
  String get importGuideTagNew => 'Новое';

  @override
  String get importGuideScreenshotNeeded => 'Нужен скриншот';

  @override
  String get importGuideGifNeeded => 'Нужен GIF';

  @override
  String get importGuideVideoNeeded => 'Нужно видео';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Импорт из Reels, постов и историй';

  @override
  String get importGuideInstagramStep1Title => 'Найдите пост или Reel с рецептом';

  @override
  String get importGuideInstagramStep1Desc => 'Откройте Instagram и найдите рецепт, который хотите сохранить. Работает с постами, Reels и каруселями.';

  @override
  String get importGuideInstagramStep2Title => 'Нажмите кнопку поделиться';

  @override
  String get importGuideInstagramStep2Desc => 'Нажмите на иконку самолёта (поделиться) под постом.';

  @override
  String get importGuideInstagramStep3Title => 'Поделиться в Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Прокрутите ряд приложений и нажмите Recipe Spellbook. Если не видите, нажмите \"Ещё\" и найдите в списке.';

  @override
  String get importGuideInstagramStep3Tip => 'Можно также скопировать ссылку, нажать + в приложении и вставить её.';

  @override
  String get importGuideInstagramStep4Title => 'Просмотрите извлечённый рецепт';

  @override
  String get importGuideInstagramStep4Desc => 'Наш AI читает описание, хэштеги и текст на изображении для создания рецепта. Проверьте ингредиенты и шаги, затем сохраните.';

  @override
  String get importGuideInstagramStep5Title => 'Выберите книгу и сохраните';

  @override
  String get importGuideInstagramStep5Desc => 'Выберите в какую книгу сохранить, добавьте теги и нажмите Сохранить. Готово!';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Сохраняйте рецепты из кулинарных видео';

  @override
  String get importGuideTiktokStep1Title => 'Найдите TikTok с рецептом';

  @override
  String get importGuideTiktokStep1Desc => 'Откройте TikTok и найдите кулинарное видео, которое хотите сохранить.';

  @override
  String get importGuideTiktokStep2Title => 'Нажмите стрелку поделиться';

  @override
  String get importGuideTiktokStep2Desc => 'Нажмите иконку стрелки справа от видео.';

  @override
  String get importGuideTiktokStep3Title => 'Выберите \"Копировать ссылку\" или поделитесь напрямую';

  @override
  String get importGuideTiktokStep3Desc => 'Нажмите \"Копировать ссылку\" и вставьте в Recipe Spellbook, или найдите Recipe Spellbook в вариантах отправки.';

  @override
  String get importGuideTiktokStep3Tip => '\"Копировать ссылку\" часто самый надёжный способ для TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Вставьте ссылку в Recipe Spellbook';

  @override
  String get importGuideTiktokStep4Desc => 'Откройте Recipe Spellbook, нажмите +, выберите \"С сайта/ссылки\" и вставьте URL TikTok.';

  @override
  String get importGuideTiktokStep5Title => 'Проверьте и сохраните';

  @override
  String get importGuideTiktokStep5Desc => 'AI извлекает рецепт из описания видео и комментариев. Проверьте и сохраните в книгу.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Импорт из кулинарных каналов и Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Найдите видео с рецептом';

  @override
  String get importGuideYoutubeStep1Desc => 'Откройте YouTube и найдите кулинарное видео. Работает с обычными видео, Shorts и повторами трансляций.';

  @override
  String get importGuideYoutubeStep2Title => 'Нажмите Поделиться';

  @override
  String get importGuideYoutubeStep2Desc => 'Нажмите кнопку Поделиться под названием видео.';

  @override
  String get importGuideYoutubeStep3Title => 'Скопируйте ссылку или поделитесь в приложение';

  @override
  String get importGuideYoutubeStep3Desc => 'Нажмите \"Копировать ссылку\" или найдите Recipe Spellbook в меню отправки.';

  @override
  String get importGuideYoutubeStep3Tip => 'Многие авторы на YouTube размещают полный рецепт в описании видео, поэтому извлечение получается точнее.';

  @override
  String get importGuideYoutubeStep4Title => 'Вставьте и импортируйте';

  @override
  String get importGuideYoutubeStep4Desc => 'В Recipe Spellbook нажмите + > \"С сайта/ссылки\" и вставьте. AI читает описание видео для поиска ингредиентов и шагов.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Сохраните закреплённые рецепты в книгу';

  @override
  String get importGuidePinterestStep1Title => 'Откройте пин с рецептом';

  @override
  String get importGuidePinterestStep1Desc => 'Нажмите на пин с рецептом, чтобы открыть его. Большинство пинов ведут на оригинальный сайт с рецептом.';

  @override
  String get importGuidePinterestStep2Title => 'Нажмите на ссылку источника';

  @override
  String get importGuidePinterestStep2Desc => 'Нажмите ссылку вверху или внизу пина, чтобы перейти на оригинальную страницу рецепта.';

  @override
  String get importGuidePinterestStep2Tip => 'Если у пина нет ссылки на источник, попробуйте метод ниже.';

  @override
  String get importGuidePinterestStep3Title => 'Скопируйте URL сайта';

  @override
  String get importGuidePinterestStep3Desc => 'Когда сайт с рецептом откроется в браузере, скопируйте URL из адресной строки.';

  @override
  String get importGuidePinterestStep4Title => 'Импортируйте в Recipe Spellbook';

  @override
  String get importGuidePinterestStep4Desc => 'Нажмите + > \"С сайта/ссылки\", вставьте URL, и рецепт будет извлечён автоматически.';

  @override
  String get importGuideWebsiteTitle => 'Любой сайт с рецептами';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, блоги и другие';

  @override
  String get importGuideWebsiteStep1Title => 'Откройте страницу рецепта';

  @override
  String get importGuideWebsiteStep1Desc => 'Перейдите к любому рецепту на сайтах AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking или любом кулинарном блоге.';

  @override
  String get importGuideWebsiteStep2Title => 'Скопируйте URL';

  @override
  String get importGuideWebsiteStep2Desc => 'Нажмите на адресную строку и скопируйте полный URL рецепта.';

  @override
  String get importGuideWebsiteStep3Title => 'Нажмите + в Recipe Spellbook';

  @override
  String get importGuideWebsiteStep3Desc => 'Откройте приложение и нажмите кнопку + для добавления нового рецепта.';

  @override
  String get importGuideWebsiteStep4Title => 'Выберите \"С сайта/ссылки\"';

  @override
  String get importGuideWebsiteStep4Desc => 'Выберите опцию импорта с сайта и вставьте скопированный URL.';

  @override
  String get importGuideWebsiteStep5Title => 'Проверьте и сохраните';

  @override
  String get importGuideWebsiteStep5Desc => 'Проверьте извлечённый рецепт и нажмите «Импортировать», чтобы сохранить его в кулинарную книгу.';

  @override
  String get importGuideWebsiteStep5Tip => 'Работает с более чем 10 000 сайтов рецептов. Если извлечение не удастся, попробуйте метод \"Из текста\".';

  @override
  String get importGuidePhotoTitle => 'Фото / Камера';

  @override
  String get importGuidePhotoSubtitle => 'Сканируйте рецепты из книг, журналов или рукописных карточек';

  @override
  String get importGuidePhotoStep1Title => 'Сфотографируйте рецепт';

  @override
  String get importGuidePhotoStep1Desc => 'Сделайте чёткое, хорошо освещённое фото рецепта из кулинарной книги, журнала или рукописной карточки. Убедитесь, что весь текст читаем.';

  @override
  String get importGuidePhotoStep1Tip => 'Для лучших результатов: хорошее освещение, устойчивая рука и весь рецепт в кадре. Избегайте теней.';

  @override
  String get importGuidePhotoStep2Title => 'Нажмите +, затем «Сканировать страницу или фото»';

  @override
  String get importGuidePhotoStep2Desc => 'Откройте Recipe Spellbook, нажмите + и выберите «Сканировать страницу или фото».';

  @override
  String get importGuidePhotoStep3Title => 'AI сканирует текст';

  @override
  String get importGuidePhotoStep3Desc => 'Технология OCR считывает текст с фото, а AI интеллектуально разделяет название, ингредиенты и инструкции.';

  @override
  String get importGuidePhotoStep4Title => 'Проверьте и исправьте ошибки';

  @override
  String get importGuidePhotoStep4Desc => 'Проверьте извлечённый рецепт. OCR иногда ошибается: \"1/2\" может стать \"1l2\". Исправьте ошибки и сохраните.';

  @override
  String get importGuidePhotoStep4Tip => 'Рукописные рецепты тоже работают, но печатный текст даёт лучшие результаты.';

  @override
  String get importGuidePdfTitle => 'Документ PDF';

  @override
  String get importGuidePdfSubtitle => 'Импорт из PDF-книг или загруженных файлов';

  @override
  String get importGuidePdfStep1Title => 'Подготовьте PDF с рецептом';

  @override
  String get importGuidePdfStep1Desc => 'Работает со скачанными PDF-рецептами, электронными кулинарными книгами, сканированными документами или PDF, полученными по email.';

  @override
  String get importGuidePdfStep2Title => 'Нажмите +, затем «Импортировать файл»';

  @override
  String get importGuidePdfStep2Desc => 'Откройте Recipe Spellbook, нажмите + и выберите «Импортировать файл».';

  @override
  String get importGuidePdfStep3Title => 'Выберите рецепты';

  @override
  String get importGuidePdfStep3Desc => 'В списке все рецепты, найденные в PDF. Снимите отметку с ненужных.';

  @override
  String get importGuidePdfStep4Title => 'Проверьте и сохраните';

  @override
  String get importGuidePdfStep4Desc => 'Рецепт извлекается из PDF. Проверьте ингредиенты и шаги, затем сохраните в книгу.';

  @override
  String get importGuideTextTitle => 'Текст / Вставка';

  @override
  String get importGuideTextSubtitle => 'Вставьте рецепт из сообщений, email или заметок';

  @override
  String get importGuideTextStep1Title => 'Скопируйте текст рецепта';

  @override
  String get importGuideTextStep1Desc => 'Скопируйте текст рецепта из сообщения, email, заметок, WhatsApp или любого другого места.';

  @override
  String get importGuideTextStep2Title => 'Нажмите +, затем «Вставить текст рецепта»';

  @override
  String get importGuideTextStep2Desc => 'Откройте Recipe Spellbook, нажмите + и выберите «Вставить текст рецепта».';

  @override
  String get importGuideTextStep3Title => 'Вставьте свой рецепт';

  @override
  String get importGuideTextStep3Desc => 'Вставьте скопированный текст в поле. Приложение разделит его на название, ингредиенты и шаги.';

  @override
  String get importGuideTextStep3Tip => 'Форматирование не нужно. Заголовки вроде «Ингредиенты» и «Приготовление» повышают точность.';

  @override
  String get importGuideTextStep4Title => 'Проверьте и сохраните';

  @override
  String get importGuideTextStep4Desc => 'Проверьте обработанный рецепт, внесите правки и сохраните.';

  @override
  String get importGuideAiTitle => 'ИИ (ChatGPT, Claude и др.)';

  @override
  String get importGuideAiSubtitle => 'Генерируйте рецепты с помощью ИИ и импортируйте их мгновенно';

  @override
  String get importGuideAiStep1Title => 'Откройте импорт через ИИ';

  @override
  String get importGuideAiStep1Desc => 'Нажмите +, чтобы добавить рецепт, и выберите «ИИ (ChatGPT, Claude и др.)».';

  @override
  String get importGuideAiStep2Title => 'Скопируйте промпт';

  @override
  String get importGuideAiStep2Desc => 'Нажмите кнопку копирования промпта. Затем откройте ваш любимый ИИ, ChatGPT, Claude, Gemini или любой другой, и вставьте промпт.';

  @override
  String get importGuideAiStep3Title => 'Скопируйте ответ ИИ';

  @override
  String get importGuideAiStep3Desc => 'ИИ сгенерирует рецепт в формате JSON. Скопируйте весь ответ.';

  @override
  String get importGuideAiStep4Title => 'Вставьте в Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Вернитесь в Recipe Spellbook, нажмите кнопку вставки, затем нажмите «Предпросмотр», чтобы увидеть обработанный рецепт.';

  @override
  String get importGuideAiStep5Title => 'Предпросмотр и импорт';

  @override
  String get importGuideAiStep5Desc => 'Проверьте, что всё выглядит правильно, затем нажмите «Импортировать», чтобы сохранить рецепт в вашу кулинарную книгу.';

  @override
  String get importGuideOtherAppsTitle => 'Другие приложения для рецептов';

  @override
  String get importGuideOtherAppsSubtitle => 'Любое приложение, которое умеет экспортировать рецепты';

  @override
  String get importGuideOtherAppsStep1Title => 'Экспортируйте из текущего приложения';

  @override
  String get importGuideOtherAppsStep1Desc => 'Большинство приложений для рецептов поддерживают экспорт в JSON, HTML или текст. Проверьте раздел Настройки > Экспорт или Резервная копия.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON сохраняет больше всего. HTML, PDF, Word и обычный текст тоже подходят. Если в приложении нет экспорта, скопируйте текст рецепта и выберите «Вставить текст рецепта».';

  @override
  String get importGuideOtherAppsStep2Title => 'Перенесите файл на устройство';

  @override
  String get importGuideOtherAppsStep2Desc => 'Сохраните или перенесите экспортированный файл на телефон через email, облачное хранилище или другой метод передачи.';

  @override
  String get importGuideOtherAppsStep3Title => 'Импортируйте через Настройки';

  @override
  String get importGuideOtherAppsStep3Desc => 'В Recipe Spellbook нажмите +, выберите «Импортировать файл» и укажите экспортированный файл.';

  @override
  String get importGuideOtherAppsStep4Title => 'Проверьте свои рецепты';

  @override
  String get importGuideOtherAppsStep4Desc => 'Рецепты попадут в открытую кулинарную книгу. Позже их можно перенести в другие.';

  @override
  String get importGuideDeviceTransferTitle => 'Передача между устройствами';

  @override
  String get importGuideDeviceTransferSubtitle => 'Скопируйте рецепты на новое устройство по коду';

  @override
  String get importGuideDeviceTransferStep1Title => 'Откройте Передачу на СТАРОМ устройстве';

  @override
  String get importGuideDeviceTransferStep1Desc => 'На старом устройстве войдите в аккаунт, откройте Настройки, Передача данных, и выберите «Мои рецепты на этом устройстве».';

  @override
  String get importGuideDeviceTransferStep2Title => 'Получите код передачи';

  @override
  String get importGuideDeviceTransferStep2Desc => 'Появится код из 6 символов. Он действует 15 минут.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Введите код на НОВОМ устройстве';

  @override
  String get importGuideDeviceTransferStep3Desc => 'На новом устройстве откройте Настройки, Передача данных, выберите «Это новое устройство» и введите код. Аккаунт там не нужен.';

  @override
  String get importGuideDeviceTransferStep4Title => 'Рецепты перенесены!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'Все рецепты, кулинарные книги, списки покупок и планы питания перенесены на новое устройство.';

  @override
  String get importGuideDeviceTransferStep4Tip => 'Есть платный аккаунт? Просто войдите на новом устройстве и всё синхронизируется автоматически.';

  @override
  String get faqTitle => 'ЧаВо';

  @override
  String get faqHeroTitle => 'Часто задаваемые вопросы';

  @override
  String get faqHeroSubtitle => 'Найдите ответы и пошаговые руководства по основным функциям.';

  @override
  String get faqHowToGuides => 'Пошаговые руководства';

  @override
  String get faqCommonQuestions => 'Часто задаваемые вопросы';

  @override
  String get faqSeeHowTo => 'Смотреть руководство';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'шага',
      many: 'шагов',
      few: 'шага',
      one: 'шаг',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'Как добавить заголовки';

  @override
  String get faqAddHeadersSubtitle => 'Организуйте ингредиенты и шаги рецепта по разделам';

  @override
  String get faqAddHeadersStep1Title => 'Откройте редактор рецептов';

  @override
  String get faqAddHeadersStep1Desc => 'Откройте рецепт и нажмите на значок редактирования.';

  @override
  String get faqAddHeadersStep2Title => 'Добавьте заголовок';

  @override
  String get faqAddHeadersStep2Desc => 'Нажмите кнопку «Добавить заголовок», чтобы вставить заголовок раздела.';

  @override
  String get faqAddHeadersStep3Title => 'Откройте меню заголовка';

  @override
  String get faqAddHeadersStep3Desc => 'Нажмите на три точки (⋮) рядом с заголовком для дополнительных параметров.';

  @override
  String get faqAddHeadersStep4Title => 'Измените порядок заголовков';

  @override
  String get faqAddHeadersStep4Desc => 'Нажмите «Порядок сортировки» для изменения расположения. Перетащите значок ≡, чтобы переместить заголовки вверх или вниз.';

  @override
  String get faqAddHeadersStep4Tip => 'Вы можете перетаскивать заголовки, удерживая значок ≡ (две линии) на левой стороне.';

  @override
  String get faqAddHeadersStep5Title => 'Сохраните изменения';

  @override
  String get faqAddHeadersStep5Desc => 'Нажмите кнопку сохранения, чтобы сохранить новые заголовки.';

  @override
  String get faqAddHeadersStep6Title => 'Готово!';

  @override
  String get faqAddHeadersStep6Desc => 'Ваш рецепт теперь имеет организованные разделы с заголовками.';

  @override
  String get faqAddSublinkedTitle => 'Как добавить связанные рецепты';

  @override
  String get faqAddSublinkedSubtitle => 'Свяжите связанные рецепты для быстрого доступа';

  @override
  String get faqAddSublinkedStep1Title => 'Откройте редактор рецептов';

  @override
  String get faqAddSublinkedStep1Desc => 'Откройте рецепт и нажмите на значок редактирования.';

  @override
  String get faqAddSublinkedStep2Title => 'Откройте меню';

  @override
  String get faqAddSublinkedStep2Desc => 'Нажмите на три точки (⋮) на экране редактирования.';

  @override
  String get faqAddSublinkedStep3Title => 'Нажмите «Связать рецепт»';

  @override
  String get faqAddSublinkedStep3Desc => 'Выберите «Связать рецепт» в меню.';

  @override
  String get faqAddSublinkedStep4Title => 'Выберите рецепт для связывания';

  @override
  String get faqAddSublinkedStep4Desc => 'Нажмите на значок ссылки рядом с рецептом, который хотите связать (например, Тесто для пиццы).';

  @override
  String get faqAddSublinkedStep5Title => 'Сохраните изменения';

  @override
  String get faqAddSublinkedStep5Desc => 'Нажмите на значок сохранения, чтобы сохранить связанный рецепт.';

  @override
  String get faqAddSublinkedStep6Title => 'Готово!';

  @override
  String get faqAddSublinkedStep6Desc => 'Связанный рецепт теперь отображается в вашем рецепте, готовый к просмотру по нажатию.';

  @override
  String get faqWhatAreHeadersTitle => 'Что такое заголовки?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Организуйте рецепты по разделам';

  @override
  String get faqWhatAreHeadersAnswer => 'Заголовки позволяют разделить ингредиенты и шаги рецепта на разделы. Например, в рецепте пиццы можно создать отдельные разделы для «Соуса», «Теста» и «Начинки». Они значительно упрощают следование длинным рецептам.';

  @override
  String get faqWhatAreSublinkedTitle => 'Что такое связанные рецепты?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Соедините связанные рецепты вместе';

  @override
  String get faqWhatAreSublinkedAnswer => 'Связанные рецепты позволяют соединять связанные рецепты вместе. Например, рецепт пиццы «Маргарита» может ссылаться на ваш рецепт теста для пиццы. При просмотре основного рецепта вы можете нажать на связанный рецепт, чтобы сразу перейти к нему без поиска.';

  @override
  String get faqMacroCalcTitle => 'Как использовать Калькулятор макросов';

  @override
  String get faqMacroCalcSubtitle => 'Автоматический расчёт калорий и макросов для любого рецепта';

  @override
  String get faqMacroCalcStep1Title => 'Откройте рецепт';

  @override
  String get faqMacroCalcStep1Desc => 'Откройте любой рецепт и прокрутите до раздела Питание.';

  @override
  String get faqMacroCalcStep2Title => 'Нажмите для расчёта';

  @override
  String get faqMacroCalcStep2Desc => 'Нажмите на пустой раздел питания, чтобы открыть калькулятор. Там написано «Нажмите для расчёта».';

  @override
  String get faqMacroCalcStep3Title => 'Автоматический анализ';

  @override
  String get faqMacroCalcStep3Desc => 'Калькулятор автоматически сопоставляет ваши ингредиенты с базой данных продуктов USDA и рассчитывает калории, белки, углеводы, жиры и другое.';

  @override
  String get faqMacroCalcStep4Title => 'Ввести вручную';

  @override
  String get faqMacroCalcStep4Desc => 'Нажмите «Ввести вручную», чтобы редактировать пищевую ценность вручную.';

  @override
  String get faqMacroCalcStep5Title => 'Проверьте соответствия';

  @override
  String get faqMacroCalcStep5Desc => 'Прокрутите вниз, чтобы увидеть каждый ингредиент, сопоставленный с продуктом USDA. Связанные рецепты используют собственные данные о питании.';

  @override
  String get faqMacroCalcStep5Tip => 'Не знаете, что такое связанный рецепт? Посмотрите раздел FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'Поиск в базе USDA';

  @override
  String get faqMacroCalcStep6Desc => 'Нажмите на ингредиент, чтобы найти лучшее соответствие в базе USDA.';

  @override
  String get faqMacroCalcStep7Title => 'Питание связанных рецептов';

  @override
  String get faqMacroCalcStep7Desc => 'Ингредиенты, связанные с другими рецептами, показывают данные о питании связанного рецепта. Можно настроить масштаб.';

  @override
  String get faqMacroCalcStep8Title => 'Сохраните результаты';

  @override
  String get faqMacroCalcStep8Desc => 'Нажмите Сохранить. Макросы появятся в рецепте с графиками и подробной разбивкой на порцию.';

  @override
  String get faqMacroCalcStep9Title => 'Настройте отображение';

  @override
  String get faqMacroCalcStep9Desc => 'Перейдите в Настройки > Отображение питания, чтобы выбрать нутриенты и стиль графиков.';

  @override
  String get faqWhatIsMacroCalcTitle => 'Что такое Калькулятор макросов?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Автоматическая оценка пищевой ценности рецептов';

  @override
  String get faqWhatIsMacroCalcAnswer => 'Калькулятор макросов автоматически оценивает пищевую ценность ваших рецептов, сопоставляя каждый ингредиент с базой данных продуктов USDA. Он рассчитывает калории, белки, углеводы, жиры, клетчатку, сахар, натрий и другое, всё на порцию. Найти его можно в разделе Питание любого рецепта.';

  @override
  String get faqImportFailedTitle => 'Почему мой импорт не удался?';

  @override
  String get faqImportFailedSubtitle => 'Распространённые причины и решения';

  @override
  String get faqImportFailedAnswer => 'Импорт может не удаться по нескольким причинам:\n\n• Сайт может блокировать автоматический доступ. Попробуйте скопировать текст рецепта и использовать текстовый импорт.\n• Ссылка могла устареть или быть приватной. Убедитесь, что это публичная ссылка.\n• Некоторые сайты используют форматы, которые сложнее обработать. Попробуйте импорт через ИИ как альтернативу.\n• Проверьте подключение к интернету и попробуйте снова.';

  @override
  String get faqDeviceTransferTitle => 'Можно ли импортировать с других устройств?';

  @override
  String get faqDeviceTransferSubtitle => 'Перенос рецептов между телефонами и планшетами';

  @override
  String get faqDeviceTransferAnswer => 'Да! Используйте функцию «Перенос между устройствами» в Настройки > Данные > Перенос между устройствами. Сгенерируйте код на старом устройстве и введите его на новом. Все ваши рецепты, кулинарные книги и изображения будут перенесены.';

  @override
  String get themeFrost => 'Мороз';

  @override
  String get themeEmber => 'Уголь';

  @override
  String get themeSpring => 'Весна';

  @override
  String get themeAlchemist => 'Алхимик';

  @override
  String get themeMatcha => 'Матча';

  @override
  String get themeCustom => 'Свой';

  @override
  String get communitySortTopRated => 'Лучшие по оценке';

  @override
  String get communityHasImages => 'С изображениями';

  @override
  String get communityListView => 'Список';

  @override
  String get communityGridView => 'Сетка';

  @override
  String get communityDownloadOptions => 'Параметры загрузки';

  @override
  String communityDownloadWithImages(String size) {
    return 'С изображениями ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    return 'Вместе с $count фото';
  }

  @override
  String get communityDownloadTextOnly => 'Только текст';

  @override
  String get communityDownloadTextOnlySubtitle => 'Быстрая загрузка, без изображений';

  @override
  String get communityTapToPreview => 'Нажмите на рецепт для предпросмотра';

  @override
  String communityImageCountLabel(int count) {
    return '$count изображений';
  }

  @override
  String get communityYourRating => 'Ваша оценка:';

  @override
  String get communityRateThis => 'Оцените эту книгу рецептов:';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Загрузка изображений... $current/$total';
  }

  @override
  String get communityViewFullRecipe => 'Посмотреть полный рецепт';

  @override
  String communityMoreIngredients(int count) {
    return '+ ещё $count';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'шага',
      many: 'шагов',
      few: 'шага',
      one: 'шаг',
    );
    return '$count $_temp0';
  }

  @override
  String get communityNotes => 'Заметки';

  @override
  String get communityStatPrep => 'Подготовка';

  @override
  String get communityStatCook => 'Готовка';

  @override
  String get communityStatTotal => 'Итого';

  @override
  String get communityStatServings => 'Порции';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes мин';
  }

  @override
  String get communityEditPublication => 'Редактировать публикацию';

  @override
  String get communityEditDescription => 'Описание';

  @override
  String get communityEditDescriptionHint => 'Расскажите об этой книге рецептов...';

  @override
  String get communityEditTags => 'Теги';

  @override
  String get communityEditSuccess => 'Публикация обновлена!';

  @override
  String get communityEditFailed => 'Не удалось обновить публикацию';

  @override
  String get communityNoRatingsYet => 'Пока нет оценок';

  @override
  String get communityStatusPublished => 'Опубликовано';

  @override
  String get communityStatusUnderReview => 'На проверке';

  @override
  String get communityStatusRemoved => 'Удалено';

  @override
  String get communityUnderReview => 'Эта книга рецептов проходит проверку нашей командой модерации.';

  @override
  String get communityPublishPreparing => 'Подготовка книги рецептов...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Загрузка изображений ($current/$total)';
  }

  @override
  String get communityPublishPublishing => 'Публикация в сообществе...';

  @override
  String get communityPublishBackground => 'Вы можете покинуть этот экран, публикация продолжается в фоновом режиме.';

  @override
  String get communityPublishDone => 'Опубликовано!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count изображений пропущено (отклонено модерацией)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'изображения',
      many: 'изображений',
      few: 'изображения',
      one: 'изображение',
    );
    return 'Не удалось загрузить $count $_temp0';
  }

  @override
  String get communityConfigurePublication => 'Настройка публикации';

  @override
  String get communityPublishTitle => 'Название';

  @override
  String get communityPublishTitleHint => 'Название книги рецептов';

  @override
  String get communityPublishDescription => 'Описание';

  @override
  String get communityPublishDescriptionHint => 'Расскажите об этой книге рецептов...';

  @override
  String get communityPublishTags => 'Теги';

  @override
  String get communityPublishIncludeImages => 'Включить изображения';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Загрузить изображения рецептов вместе с книгой. Изображения проверяются на безопасность.';

  @override
  String get communityPublishSummary => 'Сводка';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count рецептов';
  }

  @override
  String get communityPublishImagesWillUpload => 'Изображения будут загружены';

  @override
  String get communityPublishTextOnlyNoImages => 'Только текст (без изображений)';

  @override
  String get communityPublishTryAgain => 'Попробовать снова';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Публикация... ($current/$total изображений)';
  }

  @override
  String get surpriseMeTitle => 'Удиви меня!';

  @override
  String get surpriseMeSubtitle => 'Что приготовить?';

  @override
  String get hintNutritionCalculator => 'Знаете ли вы? Нажмите на значок питания, чтобы автоматически рассчитать пищевую ценность любого рецепта.';

  @override
  String get hintCookingScreen => 'Попробуйте режим готовки! Нажмите «Готовить» на любом рецепте для пошаговых инструкций без рук.';

  @override
  String get hintIngredientHeaders => 'Совет: Введите строку, заканчивающуюся на \':\', в ингредиентах, чтобы создать заголовок раздела.';

  @override
  String get hintImportMethods => 'Импортируйте рецепты из URL, фото, PDF или даже Instagram и TikTok!';

  @override
  String get hintMealPlanAutoFill => 'Перетащите рецепты в план питания или коснитесь дня, чтобы выбрать из коллекции.';

  @override
  String get hintRecipeScaling => 'Нажмите на количество порций в рецепте, чтобы пересчитать ингредиенты.';

  @override
  String get hintShoppingListGen => 'Добавьте ингредиенты рецепта в список покупок одним нажатием.';

  @override
  String get hintRecipeNotes => 'Добавляйте к рецептам личные заметки: советы, изменения или воспоминания.';

  @override
  String get hintCookbookOrganization => 'Создавайте несколько кулинарных книг для организации рецептов по теме или случаю.';

  @override
  String get hintTagSystem => 'Помечайте рецепты тегами для простой фильтрации. Создавайте свои теги: «Быстрый», «Любимый» и др.';

  @override
  String get allergyMyAllergies => 'Мои аллергии';

  @override
  String get allergyDisabledTab => 'Отключенные';

  @override
  String get allergyNoDisabledTitle => 'Нет отключённых предупреждений';

  @override
  String get allergyNoDisabledSubtitle => 'Когда вы отключаете предупреждения об аллергии, они появятся здесь для восстановления.';

  @override
  String get allergyDisabledInfo => 'У этих рецептов отключены предупреждения об аллергии. Нажмите для восстановления.';

  @override
  String trashRestoredMessage(String title) {
    return '«$title» восстановлено';
  }

  @override
  String get nutrientCalories => 'Калории';

  @override
  String get nutrientTotalFat => 'Жиры';

  @override
  String get nutrientSaturatedFat => 'Насыщенные жиры';

  @override
  String get nutrientTransFat => 'Транс-жиры';

  @override
  String get nutrientMonounsaturatedFat => 'Мононенасыщенные жиры';

  @override
  String get nutrientPolyunsaturatedFat => 'Полиненасыщенные жиры';

  @override
  String get nutrientCarbohydrates => 'Углеводы';

  @override
  String get nutrientFiber => 'Клетчатка';

  @override
  String get nutrientSugars => 'Сахар';

  @override
  String get nutrientProtein => 'Белок';

  @override
  String get nutrientCholesterol => 'Холестерин';

  @override
  String get nutrientSodium => 'Натрий';

  @override
  String get nutrientPotassium => 'Калий';

  @override
  String get nutrientCalcium => 'Кальций';

  @override
  String get nutrientIron => 'Железо';

  @override
  String get nutrientMagnesium => 'Магний';

  @override
  String get nutrientPhosphorus => 'Фосфор';

  @override
  String get nutrientZinc => 'Цинк';

  @override
  String get nutrientCopper => 'Медь';

  @override
  String get nutrientManganese => 'Марганец';

  @override
  String get nutrientSelenium => 'Селен';

  @override
  String get nutrientVitaminA => 'Витамин A';

  @override
  String get nutrientVitaminC => 'Витамин C';

  @override
  String get nutrientVitaminD => 'Витамин D';

  @override
  String get nutrientVitaminE => 'Витамин E';

  @override
  String get nutrientVitaminK => 'Витамин K';

  @override
  String get nutrientThiaminB1 => 'Тиамин (B1)';

  @override
  String get nutrientRiboflavinB2 => 'Рибофлавин (B2)';

  @override
  String get nutrientNiacinB3 => 'Ниацин (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'Пантотеновая кислота (B5)';

  @override
  String get nutrientVitaminB6 => 'Витамин B6';

  @override
  String get nutrientVitaminB12 => 'Витамин B12';

  @override
  String get nutrientFolate => 'Фолат';

  @override
  String get nutrientCholine => 'Холин';

  @override
  String get nutrientCategoryMacronutrients => 'Макронутриенты';

  @override
  String get nutrientCategoryMinerals => 'Минералы';

  @override
  String get nutrientCategoryVitamins => 'Витамины';

  @override
  String get nutrientCarbs => 'Углеводы';

  @override
  String get nutrientFat => 'Жиры';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count ккал на порцию';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count ккал всего';
  }

  @override
  String get shareShoppingList => 'Поделиться списком покупок';

  @override
  String get shareOneTimeLink => 'Одноразовая ссылка';

  @override
  String get shareOneTimeLinkSubtitle => 'Бесплатно • Действует 24 ч • Только просмотр/скачивание';

  @override
  String get shareGenerateLink => 'Создать ссылку';

  @override
  String get shareFamilyShare => 'Семейный доступ';

  @override
  String get shareFamilySyncSubtitle => 'Синхронизация в реальном времени, Права для каждого участника';

  @override
  String get shareFamilyCreateJoin => 'Создайте семью или присоединитесь к ней для совместного доступа';

  @override
  String get shareFamilyUpgradeMessage => 'Перейдите на Cloud Sync, чтобы делиться книгами рецептов и списками с семьёй в реальном времени.';

  @override
  String get shareFamilySignIn => 'Войдите для использования семейного доступа';

  @override
  String get shareFamilySetupInSettings => 'Создайте семью или присоединитесь в Настройки → Семейный доступ';

  @override
  String get shareSharedWith => 'Доступ открыт для';

  @override
  String get shareRevoked => 'Совместный доступ отозван';

  @override
  String get shareSignInRequired => 'Войдите для создания ссылок общего доступа';

  @override
  String get shareCreateFailed => 'Не удалось создать ссылку';

  @override
  String get shareNoFamilyMembers => 'Нет других членов семьи для совместного доступа';

  @override
  String get shareAddFamilyMembers => 'Добавить членов семьи';

  @override
  String get shareWith => 'Поделиться с';

  @override
  String shareSharedWithMember(String name) {
    return 'Доступ открыт для $name';
  }

  @override
  String get shareShareFailed => 'Не удалось поделиться';

  @override
  String get shareLinkCopied => 'Ссылка скопирована!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Истекает через $hours ч';
  }

  @override
  String get shareRevoke => 'Отозвать';

  @override
  String get shareUpgrade => 'Обновить';

  @override
  String get sharePermReadOnly => 'Только чтение';

  @override
  String get sharePermAddOnly => 'Только добавление';

  @override
  String get sharePermFullEdit => 'Полное редактирование';

  @override
  String get sharePermFullAccess => 'Полный доступ';

  @override
  String get sharePermViewRecipes => 'Может просматривать рецепты';

  @override
  String get sharePermAddRecipes => 'Может добавлять новые рецепты';

  @override
  String get sharePermEditRecipes => 'Может редактировать любой рецепт';

  @override
  String get sharePermViewItems => 'Может просматривать элементы';

  @override
  String get sharePermAddItems => 'Может добавлять элементы, редактировать свои';

  @override
  String get sharePermEditItems => 'Может редактировать и удалять элементы';

  @override
  String get shareUnknownMember => 'Неизвестный';

  @override
  String get subscriptionTitle => 'Подписка';

  @override
  String get subscriptionUpgradeToPro => 'Перейти на Pro';

  @override
  String get subscriptionUnlockFeatures => 'Откройте облачную синхронизацию, умный импорт и многое другое.';

  @override
  String get subscriptionViewPlans => 'Посмотреть тарифы';

  @override
  String get subscriptionRestored => 'Покупки успешно восстановлены!';

  @override
  String get subscriptionNoPurchases => 'Предыдущие покупки не найдены.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Ошибка восстановления: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Восстановить покупки';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Отменена: доступ до $date';
  }

  @override
  String get subscriptionRenews => 'Продление';

  @override
  String get subscriptionPlan => 'Тариф';

  @override
  String get subscriptionLifetime => 'Пожизненная: без срока действия';

  @override
  String get subscriptionManage => 'Управление подпиской';

  @override
  String get subscriptionUnknownDate => 'Неизвестно';

  @override
  String get subscriptionUpgradeToUnlock => 'Перейдите на Pro для разблокировки';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Пользовательская тема';

  @override
  String get customThemeColors => 'Цвета';

  @override
  String get customThemeBackground => 'Фон';

  @override
  String get customThemeBackgroundDesc => 'Фон приложения, scaffold';

  @override
  String get customThemePrimary => 'Основной';

  @override
  String get customThemePrimaryDesc => 'Кнопки, акценты, панель приложения';

  @override
  String get customThemeAccent => 'Акцент';

  @override
  String get customThemeAccentDesc => 'FAB, переключатели, вторичные акценты';

  @override
  String get customThemeStartFromPreset => 'Начать с пресета';

  @override
  String get customThemeLightMode => 'Светлый';

  @override
  String get customThemeDarkMode => 'Тёмный';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'Цвета автоматически генерируются из темы $mode';
  }

  @override
  String get customThemeUnlockButton => 'Настроить цвета';

  @override
  String customThemeLinkButton(String mode) {
    return 'Связать с $mode';
  }

  @override
  String get customThemeLivePreview => 'Предпросмотр';

  @override
  String get settingsUserFallback => 'Пользователь';

  @override
  String get settingsManageSection => 'Управление';

  @override
  String get settingsExportNone => 'Ничего не выбрано';

  @override
  String get settingsExportPartial => 'Частичная резервная копия';

  @override
  String get settingsSystemLanguage => 'Системный';

  @override
  String get tierFamily => 'Семейный';

  @override
  String get tierCreator => 'Создатель';

  @override
  String get tierFreeName => 'Бесплатный';

  @override
  String get tierPremiumName => 'Премиум';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Семья';

  @override
  String get tierCreatorName => 'Создатель';

  @override
  String get nutritionEstimated => 'Ориентировочные значения';

  @override
  String get nutritionTipMatch => 'Нажмите на ингредиент, чтобы изменить соответствие USDA';

  @override
  String get nutritionTipManual => 'Введите точные значения пищевой ценности, если они вам известны';

  @override
  String get nutritionTipSpecific => 'Выбирайте конкретные виды (напр., «мука пшеничная» вместо просто «мука»)';

  @override
  String get nutritionTipSaved => 'Ваши исправления сохраняются для будущих рецептов';

  @override
  String get nutritionGotIt => 'Понятно';

  @override
  String get nutritionScaleMultiplier => 'Множитель масштаба';

  @override
  String get nutritionScaleHelper => '1,0 = весь рецепт';

  @override
  String nutritionOpenRecipe(String title) {
    return 'Открыть $title';
  }

  @override
  String get nutrientCal => 'ккал';

  @override
  String get nutrientSugar => 'Сахар';

  @override
  String get appearanceCustomThemeRequiresPremium => 'Пользовательская тема требует Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'Все';

  @override
  String substitutionsCount(int count, String category) {
    return '$count заменителей • $category';
  }

  @override
  String get colorPickerTitle => 'Выберите цвет';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Выбрать';

  @override
  String get scanSelectPages => 'Выбрать несколько страниц';

  @override
  String get scanNoTextPdf => 'Текст в PDF не найден. Попробуйте более чёткий скан или вставку текста.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'символа',
      many: 'символов',
      few: 'символа',
      one: 'символ',
    );
    return 'В PDF обнаружено очень мало текста ($count $_temp0). Скан может быть слишком размытым. Попробуйте PDF лучшего качества или вставку текста.';
  }

  @override
  String get scanNoRecipePdf => 'В PDF рецепт не найден. Проверьте, что на страницах видны ингредиенты или шаги, или вставьте текст вместо этого.';

  @override
  String get scanNoTextImage => 'Текст на изображении не найден. Попробуйте сфотографировать при лучшем освещении или воспользуйтесь вставкой текста.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'символа',
      many: 'символов',
      few: 'символа',
      one: 'символ',
    );
    return 'Обнаружено очень мало текста ($count $_temp0). Попробуйте сделать более чёткое фото при лучшем освещении или воспользуйтесь вставкой текста.';
  }

  @override
  String get scanNoRecipeImage => 'На изображении рецепт не найден. Проверьте, что на фото видны ингредиенты или шаги, или вставьте текст вместо этого.';

  @override
  String scanProgress(int current, int total) {
    return 'Сканирование страницы $current из $total...';
  }

  @override
  String get communityTagHint => 'Добавить свой тег...';

  @override
  String get tagPickerOrganize => 'Теги помогают организовать ваши рецепты';

  @override
  String get tagPickerLoadDefaults => 'Загрузить стандартные теги';

  @override
  String get tagPickerExampleHint => 'напр., Романтический ужин';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Магазин';

  @override
  String get communityUnpublishDialogTitle => 'Снять с публикации эту книгу?';

  @override
  String get communityUnpublishDialogMessage => 'Книга будет удалена из сообщества. Твои рецепты не пострадают.';

  @override
  String get communityPublishAnotherCookbook => '+ Опубликовать ещё одну книгу';

  @override
  String get communityShareMoreWithCommunity => 'Поделись ещё с сообществом';

  @override
  String get communityUploading => 'Загрузка...';

  @override
  String get communityStatRecipes => 'рецептов';

  @override
  String get communityStatDownloads => 'скачиваний';

  @override
  String get communityStatRating => 'рейтинг';

  @override
  String get communityRemovedByModerator => 'Эта кулинарная книга была удалена модератором.';

  @override
  String get communityBrowseRecipes => 'Рецепты';

  @override
  String get communityBrowseCookbooks => 'Кулинарные книги';

  @override
  String get communityNoRecipesYet => 'Пока нет рецептов сообщества';

  @override
  String get communityTryDifferentSearch => 'Попробуй другой запрос или сбрось фильтры';

  @override
  String get communityBeFirstToShare => 'Стань первым, кто поделится кулинарной книгой с сообществом!';

  @override
  String get communityPublishToShare => 'Опубликуй кулинарную книгу, чтобы поделиться рецептами со всеми!';

  @override
  String communityFromCookbook(String name) {
    return 'из $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count ингредиентов';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return 'Сохранить \"$title\" в...';
  }

  @override
  String get communityNewCookbook => 'Новая кулинарная книга';

  @override
  String get communityExistingCookbook => 'Существующая кулинарная книга';

  @override
  String get communityAddToExistingCookbook => 'Добавить в одну из твоих кулинарных книг';

  @override
  String get communityChooseCookbook => 'Выбрать кулинарную книгу';

  @override
  String get communityNoCookbooksYetSaveNew => 'Пока нет кулинарных книг. Рецепты будут сохранены в новую книгу.';

  @override
  String get communityCreateCookbookFirstToSave => 'Сначала создай кулинарную книгу, чтобы сохранять рецепты';

  @override
  String get communitySaveTo => 'Сохранить в:';

  @override
  String communitySaveRecipeCount(int count) {
    return 'Сохранить $count рецептов';
  }

  @override
  String get communityFailedToSaveRating => 'Не удалось сохранить оценку. Попробуй ещё раз.';

  @override
  String get communityDownloadingCookbook => 'Скачивание кулинарной книги...';

  @override
  String get communitySavingRecipes => 'Сохранение рецептов...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранено',
      many: 'Сохранено',
      few: 'Сохранено',
      one: 'Сохранён',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1 из \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'Нельзя пожаловаться на свою публикацию';

  @override
  String get communityEditCookbook => 'Редактировать кулинарную книгу';

  @override
  String get communityEditTitle => 'Название';

  @override
  String get communityEditDescriptionLabel => 'Описание';

  @override
  String get communityEditTagsLabel => 'Теги';

  @override
  String get communityCookbookUpdated => 'Кулинарная книга обновлена';

  @override
  String get communityFailedToUpdate => 'Не удалось обновить';

  @override
  String get communitySaveChanges => 'Сохранить изменения';

  @override
  String get communityEditTooltip => 'Редактировать';

  @override
  String get communitySelectAllRecipes => 'Выбрать все';

  @override
  String get communityDeselectAllRecipes => 'Снять выделение';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return 'Выбрано $selected из $total';
  }

  @override
  String communityDownloadRecipes(int count) {
    return 'Скачать $count рецептов';
  }

  @override
  String get communityNotCurrentlyRated => 'Пока без оценки';

  @override
  String get communityCannotRateOwnCookbook => 'Нельзя оценить свою кулинарную книгу';

  @override
  String get communitySelectIndividualRecipes => 'Выбрать отдельные рецепты';

  @override
  String communityWithImages(String size) {
    return '$size с изображениями';
  }

  @override
  String get communitySaveRecipe => 'Сохранить рецепт';

  @override
  String get communityNoCookbooksYetCreate => 'Пока нет кулинарных книг';

  @override
  String get communityCreateCookbookFirst => 'Сначала создай кулинарную книгу';

  @override
  String get communitySavingRecipe => 'Сохранение рецепта...';

  @override
  String communityRecipeSaved(String title) {
    return '\"$title\" сохранён!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Не удалось сохранить: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Сохранить в мои кулинарные книги';

  @override
  String get communityViewCookbook => 'Посмотреть кулинарную книгу';

  @override
  String get communityPublishInProgress => 'Публикация уже идёт, сначала отмени загрузку';

  @override
  String get communityUnknownError => 'Неизвестная ошибка';

  @override
  String get communityUploadCancelled => 'Загрузка отменена';

  @override
  String get communityCancelUpload => 'Отменить загрузку';

  @override
  String get communityCancelling => 'Отмена...';

  @override
  String get communityPublishingFailed => 'Публикация не удалась';

  @override
  String communityTagsSummary(int count) {
    return '$count тегов';
  }

  @override
  String get creatorNotFound => 'Автор не найден';

  @override
  String creatorMemberSince(String date) {
    return 'Участник с $date';
  }

  @override
  String get creatorStatRecipes => 'Рецепты';

  @override
  String get creatorStatCookbooks => 'Кулинарные книги';

  @override
  String get creatorStatDownloads => 'Скачивания';

  @override
  String get creatorStatAvgRating => 'Средний рейтинг';

  @override
  String get creatorPublishedCookbooks => 'Опубликованные кулинарные книги';

  @override
  String get creatorNoCookbooksYet => 'Пока нет опубликованных кулинарных книг';

  @override
  String creatorRecipesCount(int count) {
    return '$count рецептов';
  }

  @override
  String get follow => 'Подписаться';

  @override
  String get following => 'Подписки';

  @override
  String get unfollow => 'Отписаться';

  @override
  String get followers => 'Подписчики';

  @override
  String get followingLabel => 'Подписки';

  @override
  String get cannotFollowSelf => 'Нельзя подписаться на себя';

  @override
  String get paywallUpgradeTitle => 'Улучшить Recipe Spellbook';

  @override
  String get paywallSubtitle => 'Твои рецепты на каждом устройстве.\nНавсегда.';

  @override
  String get paywallPremiumTitle => 'Премиум';

  @override
  String get paywallFamilyTitle => 'Семейный';

  @override
  String get paywallPremiumFeature1 => 'Облачная синхронизация на всех устройствах';

  @override
  String get paywallPremiumFeature2 => 'Пошаговые фото';

  @override
  String get paywallPremiumFeature3 => 'Автоматические резервные копии';

  @override
  String get paywallFamilyFeature1 => 'Всё из Премиум';

  @override
  String get paywallFamilyFeature2 => 'Синхронизация для семьи до 30 человек';

  @override
  String get paywallFamilyFeature3 => 'Общие кулинарные книги и списки покупок';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return 'Выбрать $planName: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Восстановить покупки';

  @override
  String get paywallCompleteYourPurchase => 'Заверши покупку';

  @override
  String get paywallCompleteMessage => 'После завершения покупки нажми \"Обновить\" ниже, чтобы активировать.';

  @override
  String get paywallRefresh => 'Обновить';

  @override
  String get paywallYoureAllSet => 'Всё готово!';

  @override
  String get paywallPurchaseNotDetected => 'Покупка пока не обнаружена. Попробуй обновить ещё раз.';

  @override
  String get paywallWebComingSoon => 'Покупки через веб скоро';

  @override
  String get paywallWebMessage => 'А пока обнови через Android или iOS, и синхронизация заработает везде.';

  @override
  String get paywallFreeLabel => 'Бесплатно';

  @override
  String get paywallPremiumLabel => 'Премиум';

  @override
  String get paywallFamilyLabel => 'Семейный';

  @override
  String get paywallUnlimitedRecipes => 'Неограниченное количество рецептов';

  @override
  String get paywallCloudSync => 'Облачная синхронизация';

  @override
  String get paywallFamilySharing => 'Семейный доступ';

  @override
  String get adminModerationPanel => 'Панель модерации';

  @override
  String get adminPendingReview => 'На проверке';

  @override
  String get adminPendingFlags => 'Ожидающие флаги';

  @override
  String get adminPendingReports => 'Ожидающие жалобы';

  @override
  String get adminUserReports => 'Жалобы пользователей';

  @override
  String get adminAllClear => 'Всё чисто!';

  @override
  String get adminNoPendingItems => 'Нет элементов для проверки.';

  @override
  String get adminFailedToApprove => 'Не удалось одобрить';

  @override
  String get adminFailedToRemove => 'Не удалось удалить';

  @override
  String get adminFlagApproved => 'Флаг одобрен (публикация удалена)';

  @override
  String get adminFailedToApproveFlag => 'Не удалось одобрить флаг';

  @override
  String get adminFlagRejected => 'Флаг отклонён (публикация сохранена)';

  @override
  String get adminFailedToRejectFlag => 'Не удалось отклонить флаг';

  @override
  String get adminContentRemovedResolved => 'Контент удалён, жалоба решена';

  @override
  String get adminReportDismissed => 'Жалоба отклонена';

  @override
  String get adminFailedToResolveReport => 'Не удалось решить жалобу';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Одобрить';

  @override
  String get adminRemove => 'Удалить';

  @override
  String adminReportedBy(String name) {
    return 'Пожаловался: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Причина: $reason';
  }

  @override
  String get adminRemoveContent => 'Удалить контент';

  @override
  String get adminDismissReport => 'Отклонить жалобу';

  @override
  String get adminDismissFlag => 'Отклонить флаг';

  @override
  String get accountProfileUpdated => 'Профиль обновлён';

  @override
  String get accountProfileUpdateFailed => 'Не удалось обновить профиль';

  @override
  String get accountProfilePictureUpdated => 'Фото профиля обновлено';

  @override
  String get accountProfilePictureUpdateFailed => 'Не удалось обновить фото профиля';

  @override
  String get accountFailedToUploadImage => 'Не удалось загрузить изображение';

  @override
  String get accountDisplayNameHint => 'Отображаемое имя';

  @override
  String get menuDrawerYourStuff => 'Твоё';

  @override
  String get menuDrawerOrganize => 'Организуй свои коллекции рецептов';

  @override
  String get menuDrawerImportSubtitle => 'Из URL, фото или файла';

  @override
  String get menuDrawerTransferSubtitle => 'Перенос рецептов между устройствами';

  @override
  String get menuDrawerApp => 'Приложение';

  @override
  String get menuDrawerSettingsSubtitle => 'Тема, язык и настройки';

  @override
  String get moreAddRecipes => 'Добавить рецепты';

  @override
  String get moreSharing => 'Общий доступ и семья';

  @override
  String get moreScanProduct => 'Сканировать штрихкод продукта';

  @override
  String get moreScanProductSubtitle => 'Найти упакованный продукт';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'Не удалось открыть $url';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'Не удалось открыть ссылку: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'Не удалось открыть почтовый клиент';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'Не удалось открыть почту: $error';
  }

  @override
  String get menuDrawerGuest => 'Гость';

  @override
  String get menuDrawerCommunity => 'СООБЩЕСТВО';

  @override
  String get menuDrawerPublishToBuildStats => 'Опубликуй кулинарную книгу, чтобы начать собирать статистику';

  @override
  String get menuDrawerRecipesUploaded => 'рецептов\nзагружено';

  @override
  String get menuDrawerDownloads => 'скачиваний';

  @override
  String get menuDrawerRating => 'рейтинг';

  @override
  String get recipeListCopyToCookbook => 'Копировать в книгу';

  @override
  String get recipeListMoveToCookbook => 'Переместить в книгу';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Копирование $count $_temp0...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Перемещение $count $_temp0...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Сначала создай другую кулинарную книгу';

  @override
  String get recipeListSortNewest => 'Новые';

  @override
  String get recipeListSortOldest => 'Старые';

  @override
  String get recipeListSortRating => 'По рейтингу';

  @override
  String get recipeListSortQuickest => 'Быстрые';

  @override
  String get recipeListSizeSmall => 'Мелкий';

  @override
  String get recipeListSizeMedium => 'Средний';

  @override
  String get recipeListSizeLarge => 'Крупный';

  @override
  String get recipeListPinned => 'Закреплено';

  @override
  String get recipeListDeselectAll => 'Снять выделение';

  @override
  String get recipeListSelectAll => 'Выбрать все';

  @override
  String get plannerPreviousWeek => 'Предыдущая неделя';

  @override
  String get plannerNextWeek => 'Следующая неделя';

  @override
  String get plannerMoreOptions => 'Ещё';

  @override
  String get homeScreenSwitchCookbook => 'Сменить кулинарную книгу';

  @override
  String get homeScreenNewCookbook => 'Новая кулинарная книга';

  @override
  String get shareViewerSharedRecipe => 'Общий рецепт';

  @override
  String get shareViewerGoHome => 'На главную';

  @override
  String shareViewerSharedBy(String name) {
    return 'Поделился: $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Истекает: $date';
  }

  @override
  String get importIssues => 'Проблемы импорта';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    return 'Навсегда удалить $count рецептов? Это нельзя отменить.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return 'Удаление $count рецептов...';
  }

  @override
  String get trashDeletingAllRecipes => 'Удаление рецептов...';

  @override
  String cookbooksError(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Поделиться из Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Публикация не удалась';

  @override
  String get displayName => 'Отображаемое имя';

  @override
  String get editDisplayName => 'Изменить отображаемое имя';

  @override
  String get displayNameHelper => 'Используется в профиле и в сообществе.';

  @override
  String get saveName => 'Сохранить имя';

  @override
  String get nameContainsUnsupported => 'Имя содержит неподдерживаемые символы';

  @override
  String get nameTooShort => 'Имя должно быть не менее 2 символов';

  @override
  String get communitySection => 'Сообщество';

  @override
  String get subscriptionSection => 'Подписка';

  @override
  String get integrationsSection => 'ИНТЕГРАЦИИ';

  @override
  String get dangerZoneSection => 'ОПАСНАЯ ЗОНА';

  @override
  String get unlockPremium => 'Разблокировать Премиум';

  @override
  String get oneTimePurchaseDesc => 'Разовая покупка, навсегда, без подписки';

  @override
  String get viewPlansPrice => 'Тарифы: \$6.99';

  @override
  String get premiumActive => 'Премиум: активен';

  @override
  String get familyActive => 'Семейный: активен';

  @override
  String get cloudSyncEnabled => 'Облачная синхронизация включена';

  @override
  String get sharedWithMembers => 'Для семьи до 30 человек';

  @override
  String get yourForever => 'навсегда';

  @override
  String get publishCookbookToStart => 'Опубликуй кулинарную книгу, чтобы начать собирать статистику';

  @override
  String get removePhoto => 'Удалить фото';

  @override
  String get chooseFromLibrary => 'Выбрать из библиотеки';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт навсегда?';

  @override
  String get deleteAccountWarning => 'Будет удалено:\n· Все сохранённые рецепты\n· Все кулинарные книги\n· Публикации в сообществе\n· Все данные аккаунта\n\nЭто нельзя отменить.';

  @override
  String get typeDeleteToConfirmAccount => 'Введи УДАЛИТЬ для подтверждения:';

  @override
  String get deleteForever => 'Удалить навсегда';

  @override
  String nameCooldownMessage(String date) {
    return 'Ты сможешь сменить имя снова $date';
  }

  @override
  String get reportAccount => 'Пожаловаться на аккаунт';

  @override
  String get reportAccountTitle => 'Почему ты жалуешься на этот аккаунт?';

  @override
  String get reportSpam => 'Спам или фейковый аккаунт';

  @override
  String get reportInappropriate => 'Неприемлемый контент';

  @override
  String get reportStolen => 'Украденные рецепты / авторские права';

  @override
  String get reportHarassment => 'Домогательства';

  @override
  String get reportOther => 'Другое';

  @override
  String get submitReport => 'Отправить жалобу';

  @override
  String get reportSubmitted => 'Спасибо за жалобу. Мы скоро рассмотрим её.';

  @override
  String get alreadyReportedRecently => 'Ты уже недавно пожаловался на этот аккаунт';

  @override
  String get cannotReportSelf => 'Нельзя пожаловаться на себя';

  @override
  String get pendingAccountReports => 'Жалобы на аккаунты';

  @override
  String get accountReportsResolved => 'Жалоба на аккаунт решена';

  @override
  String get accountReportDismissed => 'Жалоба на аккаунт отклонена';

  @override
  String get communityTrending => 'ПОПУЛЯРНОЕ';

  @override
  String get communitySearchTags => 'Поиск тегов...';

  @override
  String communityNoTagsFound(String query) {
    return 'Теги по запросу \"$query\" не найдены';
  }

  @override
  String get communityConfirm => 'Подтвердить';

  @override
  String get cravingCardTitle => 'Чего тебе хочется?';

  @override
  String get cravingCardSubtitle => 'Найди рецепты под настроение';

  @override
  String get cravingStep1Title => 'Какое у тебя настроение?';

  @override
  String get cravingStep2Title => 'Что-нибудь конкретное?';

  @override
  String get cravingStep3Title => 'Где искать?';

  @override
  String get cravingResultsTitle => 'Вот что мы нашли';

  @override
  String get cravingPickOneOrMore => 'Выбери один или несколько';

  @override
  String get cravingMoodHint => 'Мы найдём что-то, что тебе понравится';

  @override
  String cravingCountSelected(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get cravingCategoryHint => 'Необязательно. Пропусти, если открыт ко всему';

  @override
  String get cravingCategoryNarrowHint => 'Сузь выбор или пропусти';

  @override
  String get cravingMoodSweet => 'Сладкое';

  @override
  String get cravingMoodSavory => 'Солёное';

  @override
  String get cravingMoodLight => 'Лёгкое';

  @override
  String get cravingMoodFilling => 'Сытное';

  @override
  String get cravingMoodQuick => 'Быстрое';

  @override
  String get cravingMoodSpecial => 'Что-то особенное';

  @override
  String get cravingCatDessert => 'Десерт';

  @override
  String get cravingCatPastry => 'Кондитерские изделия';

  @override
  String get cravingCatBakedGoods => 'Выпечка';

  @override
  String get cravingCatBreakfast => 'Завтрак';

  @override
  String get cravingCatDinner => 'Ужин';

  @override
  String get cravingCatLunch => 'Обед';

  @override
  String get cravingCatAppetizer => 'Закуска';

  @override
  String get cravingCatSoup => 'Суп';

  @override
  String get cravingCatSauce => 'Соус';

  @override
  String get cravingCatSalad => 'Салат';

  @override
  String get cravingCatSnack => 'Перекус';

  @override
  String get cravingCatMainDish => 'Основное блюдо';

  @override
  String get cravingCatPasta => 'Паста';

  @override
  String get cravingCatRice => 'Блюда с рисом';

  @override
  String get cravingCatCasserole => 'Запеканка';

  @override
  String get cravingCatUnder20 => 'До 20 мин';

  @override
  String get cravingCatUnder30 => 'До 30 мин';

  @override
  String get cravingCat5Ings => '5 ингредиентов или меньше';

  @override
  String get cravingCatImpressive => 'Впечатляющее';

  @override
  String get cravingCatCrowdPleaser => 'Для компании';

  @override
  String get cravingCatFavorites => 'Избранное';

  @override
  String get cravingSourceMyRecipesTitle => 'Мои сохранённые рецепты';

  @override
  String get cravingSourceMyRecipesSubtitle => 'Из твоей личной библиотеки';

  @override
  String get cravingSourceCommunityTitle => 'Открыть что-то новое';

  @override
  String get cravingSourceCommunitySubtitle => 'Из сообщества';

  @override
  String get cravingSourceBothTitle => 'Оба: удиви меня';

  @override
  String get cravingSourceBothSubtitle => 'Твои рецепты и рецепты сообщества';

  @override
  String get cravingReshuffle => 'Перемешать';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено',
      many: 'Найдено',
      few: 'Найдено',
      one: 'Найден',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1 под твоё настроение';
  }

  @override
  String get cravingNothingFound => 'По этим фильтрам ничего не найдено';

  @override
  String get cravingTryBroader => 'Попробуй более широкие параметры или перемешай';

  @override
  String get cravingAdjustFilters => 'Настроить фильтры';

  @override
  String get cravingCookThis => 'Приготовить этот рецепт';

  @override
  String get cravingViewRecipe => 'Посмотреть рецепт';

  @override
  String get cravingNext => 'Далее';

  @override
  String get cravingBack => 'Назад';

  @override
  String get cravingSkipStep => 'Пропустить этот шаг →';

  @override
  String get cravingFindRecipes => 'Найти рецепты';

  @override
  String get mergeCookbooksMenu => 'Объединить книги';

  @override
  String get mergeCookbooksTitle => 'Объединить кулинарные книги';

  @override
  String get mergeCookbooksNameLabel => 'Название новой книги';

  @override
  String get mergeCookbooksDefaultName => 'Объединённая книга';

  @override
  String get mergeCookbooksNeedTwo => 'Для объединения нужно минимум 2 книги';

  @override
  String get mergeCookbooksNoRecipes => 'Нет рецептов для объединения';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Объединение $count $_temp0...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептами',
      few: 'рецептами',
      one: 'рецептом',
    );
    return 'Создана \"$name\" с $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Объединение не удалось: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'книги',
      many: 'книг',
      few: 'книги',
      one: 'книгу',
    );
    return 'Объединить $count $_temp0';
  }

  @override
  String get mergeCookbooksCancel => 'Отмена';

  @override
  String get combinedIngredients => 'Объединённые ингредиенты';

  @override
  String get communitySubRecipe => 'Подрецепт';

  @override
  String get copyToCookbook => 'Копировать в кулинарную книгу';

  @override
  String get moveToCookbook => 'Переместить в кулинарную книгу';

  @override
  String get hintCookbookSwitcher => 'Нажми на название кулинарной книги вверху, чтобы переключиться!';

  @override
  String get paywallPlanPremium => 'Премиум';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'разовая, навсегда';

  @override
  String get paywallFeatureCloudSync => 'Облачная синхронизация между устройствами';

  @override
  String get paywallFeatureStepPhotos => 'Пошаговые фото';

  @override
  String get paywallFeatureAutoBackups => 'Автоматические резервные копии';

  @override
  String get paywallPlanFamily => 'Семейный';

  @override
  String get paywallSublineFamily => 'разовая, для 30 человек';

  @override
  String get paywallFeatureEverythingPremium => 'Всё из Премиум';

  @override
  String get paywallFeatureFamilySync => 'Синхронизация для семьи до 30 человек';

  @override
  String get paywallFeatureSharedCookbooks => 'Общие кулинарные книги и списки покупок';

  @override
  String get paywallPriceAnchor => 'Большинство приложений с рецептами берут \$5-10/мес. Это не тот случай.';

  @override
  String get paywallTrustLine => 'Плати один раз, пользуйся всегда.';

  @override
  String get paywallPrivacyPolicy => 'Политика конфиденциальности';

  @override
  String get paywallTerms => 'Условия';

  @override
  String get paywallPurchaseSuccess => 'Покупка прошла успешно!';

  @override
  String get paywallCheckoutOpened => 'Заверши покупку в только что открывшемся окне браузера.';

  @override
  String get paywallWebComingSoonDesc => 'Покупки через веб скоро будут доступны. Пока используй мобильное приложение.';

  @override
  String get paywallCompareFree => 'Бесплатно';

  @override
  String get paywallCompareUnlimitedRecipes => 'Неограниченное количество рецептов';

  @override
  String get paywallCompareCloudSync => 'Облачная синхронизация';

  @override
  String get paywallCompareFamilySharing => 'Семейный доступ';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count связано';
  }

  @override
  String get linkSearchRecipes => 'Поиск рецептов...';

  @override
  String linkAvailable(int count) {
    return '$count доступно';
  }

  @override
  String linkNoMatch(String query) {
    return 'Ничего не найдено по запросу \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'Нет доступных рецептов';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count найдено в других книгах';
  }

  @override
  String get linkCopyToCookbookNote => 'Рецепты из других книг будут скопированы в эту книгу при связывании.';

  @override
  String get linkWillBeCopied => 'Будет скопировано в эту книгу';

  @override
  String get bulkCopyLabel => 'Копировать';

  @override
  String get bulkDeleteLabel => 'Удалить';

  @override
  String get bulkMoveLabel => 'Переместить';

  @override
  String get bulkPinned => 'Закреплено';

  @override
  String get recipeListCreateCookbookFirst => 'Сначала создай другую кулинарную книгу';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Скопировано',
      many: 'Скопировано',
      few: 'Скопировано',
      one: 'Скопирован',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Перемещено',
      many: 'Перемещено',
      few: 'Перемещено',
      one: 'Перемещён',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return 'Выбрано $selectedCount из $totalCount';
  }

  @override
  String get sortAToZ => 'От А до Я';

  @override
  String get sortZToA => 'От Я до А';

  @override
  String get sortNewest => 'Новые';

  @override
  String get sortOldest => 'Старые';

  @override
  String get sortRating => 'По рейтингу';

  @override
  String get sortQuickest => 'Быстрые';

  @override
  String get sortFavorites => 'Избранное';

  @override
  String get viewSizeSmall => 'Мелкий';

  @override
  String get viewSizeMedium => 'Средний';

  @override
  String get viewSizeLarge => 'Крупный';

  @override
  String trashSelectedCount(int count) {
    return 'Выбрано: $count';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Восстановлено',
      many: 'Восстановлено',
      few: 'Восстановлено',
      one: 'Восстановлен',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return 'Навсегда удалить $count $_temp0? Это нельзя отменить.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецептов',
      one: 'рецепта',
    );
    return 'Удаление $count $_temp0...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено',
      many: 'Удалено',
      few: 'Удалено',
      one: 'Удалён',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$_temp0 $count $_temp1';
  }

  @override
  String get shareViewerExpired => 'Срок действия этой ссылки истёк';

  @override
  String get shareViewerExpiredLabel => 'Истекло';

  @override
  String get shareViewerFailed => 'Не удалось загрузить общие рецепты';

  @override
  String get shareViewerNoConnection => 'Нет подключения к интернету';

  @override
  String shareViewerHoursRemaining(int hours) {
    return 'Осталось $hours ч';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return 'Осталось $minutes мин';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'рецепта',
      many: 'рецептов',
      few: 'рецепта',
      one: 'рецепт',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Рецепт без названия';

  @override
  String get subRecipeSheetCopyTitle => 'Скопировать с суб-рецептами?';

  @override
  String get subRecipeSheetMoveTitle => 'Переместить с суб-рецептами?';

  @override
  String get subRecipeSheetDeleteTitle => 'Удалить рецепт и суб-рецепты?';

  @override
  String get subRecipeSheetPublishTitle => 'Опубликовать с суб-рецептами?';

  @override
  String get subRecipeSheetDownloadTitle => 'Скачать с суб-рецептами?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Этот рецепт ссылается на $count суб-рецепта',
      many: 'Этот рецепт ссылается на $count суб-рецептов',
      few: 'Этот рецепт ссылается на $count суб-рецепта',
      one: 'Этот рецепт ссылается на $count суб-рецепт',
    );
    return '$_temp0. Снимите отметку с тех, которые не нужно включать.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count других рецептах',
      many: '$count других рецептах',
      few: '$count других рецептах',
      one: '$count другом рецепте',
    );
    return 'Используется в $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'Не используется в других рецептах';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'автоматически связано $count суб-рецепта',
      many: 'автоматически связано $count суб-рецептов',
      few: 'автоматически связано $count суб-рецепта',
      one: 'автоматически связан $count суб-рецепт',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Похожий уже есть';

  @override
  String get importNearDuplicateInternal => 'Похожий в наборе';

  @override
  String get backupReminderTitle => 'Облачная синхронизация выключена';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Последняя резервная копия была $count дня назад',
      many: 'Последняя резервная копия была $count дней назад',
      few: 'Последняя резервная копия была $count дня назад',
      one: 'Последняя резервная копия была $count день назад',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Войдите, чтобы синхронизировать рецепты, или сделайте резервную копию вручную.';

  @override
  String get backupReminderAction => 'Войти';

  @override
  String get backupReminderSnooze => 'Напомнить позже';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'Включить связанные суб-рецепты?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Выбранные рецепты ссылаются на $count суб-рецепта. Включить их, чтобы ссылки не сломались?',
      many: 'Выбранные рецепты ссылаются на $count суб-рецептов. Включить их, чтобы ссылки не сломались?',
      few: 'Выбранные рецепты ссылаются на $count суб-рецепта. Включить их, чтобы ссылки не сломались?',
      one: 'Выбранные рецепты ссылаются на $count суб-рецепт. Включить его, чтобы ссылка не сломалась?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Включить суб-рецепты';

  @override
  String get communityDownloadSkipSubRecipes => 'Пропустить их';

  @override
  String get actionMove => 'Переместить';

  @override
  String get communityDownload => 'Скачать';

  @override
  String get exportFullZip => 'Полная резервная копия (ZIP)';

  @override
  String get exportFullZipSubtitle => 'Все данные + изображения в портативном архиве';

  @override
  String get importFromFileSubtitle => 'Поддерживает файлы .json и .zip';

  @override
  String get importErrorNoPicker => 'Не удалось открыть выбор файлов. Попробуйте ещё раз.';

  @override
  String get importErrorUnreadable => 'Не удалось прочитать этот файл резервной копии. Возможно, он повреждён или неполный.';

  @override
  String get importErrorNotABackup => 'Этот файл не является резервной копией Recipe Spellbook.';

  @override
  String get importErrorMissingData => 'Этот zip-файл не является резервной копией Recipe Spellbook. В нём нет data.json.';

  @override
  String get importErrorRestoreFailed => 'Не удалось восстановить эту резервную копию. Ничего не импортировано.';

  @override
  String get exportAdvanced => 'Расширенные параметры';

  @override
  String get exportCurrentCookbookSubtitle => 'JSON-файл только текущей кулинарной книги';

  @override
  String get exportJsonCustom => 'Пользовательский экспорт JSON';

  @override
  String get editAsText => 'Править как текст';

  @override
  String get editAsList => 'Править как список';

  @override
  String get stepsBulkEditHint => 'Разделяйте каждый шаг пустой строкой';

  @override
  String get stepsBulkEditImagesWarning => 'Некоторые фото шагов могут быть потеряны, если изменить число шагов.';

  @override
  String get publishToCommunity => 'Опубликовать в сообществе';

  @override
  String get publishSingleRecipeTitle => 'Опубликовать рецепт';

  @override
  String get publishSingleRecipeBody => 'Поделитесь этим рецептом в ленте сообщества. Обновления не синхронизируются, поэтому опубликуйте заново, чтобы отправить изменения.';

  @override
  String get publishSingleRecipeAction => 'Опубликовать';

  @override
  String get publishSingleRecipeSuccess => 'Опубликовано!';

  @override
  String get creatorsYouFollow => 'Авторы, на которых вы подписаны';

  @override
  String get noCreatorsYouFollow => 'Подпишитесь на авторов, чтобы видеть здесь их новые публикации.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Также добавить в план питания';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count рецепта в план питания',
      many: 'Добавлено $count рецептов в план питания',
      few: 'Добавлено $count рецепта в план питания',
      one: 'Добавлен $count рецепт в план питания',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount рецепта',
      many: '$recipeCount рецептов',
      few: '$recipeCount рецепта',
      one: '$recipeCount рецепт',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: 'выбрано $ingredientCount ингредиента',
      many: 'выбрано $ingredientCount ингредиентов',
      few: 'выбрано $ingredientCount ингредиента',
      one: 'выбран $ingredientCount ингредиент',
    );
    return '$_temp0 • $_temp1';
  }

  @override
  String shoppingItemsFromRecipes(int itemCount, int recipeCount) {
    String _temp0 = intl.Intl.pluralLogic(
      itemCount,
      locale: localeName,
      other: '$itemCount товара',
      many: '$itemCount товаров',
      few: '$itemCount товара',
      one: '$itemCount товар',
    );
    String _temp1 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount рецепта',
      many: '$recipeCount рецептов',
      few: '$recipeCount рецептов',
      one: '$recipeCount рецепта',
    );
    return '$_temp0 из $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count товара в список',
      many: 'Добавить $count товаров в список',
      few: 'Добавить $count товара в список',
      one: 'Добавить $count товар в список',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Добавляем…';

  @override
  String get shoppingMarkBought => 'Отметить как купленное';

  @override
  String get shoppingDeleteChecked => 'Удалить отмеченные';

  @override
  String get shareLinkEditDesc => 'Любой, у кого есть ссылка, может присоединиться и редактировать этот список';

  @override
  String get shareLinkCheckDesc => 'Любой, у кого есть ссылка, может присоединиться и отмечать товары';

  @override
  String get shareLinkViewDesc => 'Любой, у кого есть ссылка, может просматривать этот список';

  @override
  String get communityICookedThis => 'Я это готовил(а)';

  @override
  String get communityICookedThisActive => 'Приготовлено';

  @override
  String get communitySignInToMarkCooked => 'Войдите, чтобы отмечать приготовленные рецепты и добавлять их в счётчик.';

  @override
  String get communityRepublishRecipes => 'Обновить опубликованную версию';

  @override
  String get communityRepublishRecipesBody => 'Заменяет содержимое опубликованного рецепта вашей текущей версией. Оценки и скачивания сохраняются.';

  @override
  String get communityRepublishRecipesAction => 'Обновить';

  @override
  String get communityRepublishSuccess => 'Опубликованная версия обновлена';

  @override
  String get shoppingItemRemoved => 'Позиция удалена';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Удалено $count позиции',
      many: 'Удалено $count позиций',
      few: 'Удалено $count позиции',
      one: 'Удалена $count позиция',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Снято с публикации';

  @override
  String get cookModeVoiceTitle => 'Голосовое управление';

  @override
  String get cookModeVoiceListening => 'Слушаю… скажите «next», «back», «pause» или «set timer»';

  @override
  String get cookModeVoiceUnavailable => 'Голосовое управление недоступно на этом устройстве';

  @override
  String get communityRepublishSourceMissing => 'Не удалось найти исходный рецепт на этом устройстве. Опубликуйте его снова из рецепта, чтобы поделиться обновлённой версией.';

  @override
  String get importNothingSaved => 'Импорт не удался: ничего не сохранено. Попробуйте ещё раз.';

  @override
  String get unsavedChangesBody => 'У вас есть несохранённые изменения. Выйти без сохранения?';

  @override
  String get unsavedKeepEditing => 'Продолжить редактирование';

  @override
  String get unsavedDiscard => 'Отменить';

  @override
  String get ingredientMakeHeader => 'Сделать заголовком раздела';

  @override
  String get ingredientMakeIngredient => 'Сделать ингредиентом';

  @override
  String get shoppingMoveToList => 'Переместить в список';

  @override
  String get shoppingNoOtherLists => 'Нет других списков для перемещения';

  @override
  String shoppingMovedToList(String name) {
    return 'Перемещено в $name';
  }

  @override
  String get exportSaveToDevice => 'Сохранить на устройство';

  @override
  String get exportSaveToDeviceSubtitle => 'Сохраните zip-архив резервной копии в файлы или Загрузки';

  @override
  String get exportShareZip => 'Поделиться копией';

  @override
  String get exportShareZipSubtitle => 'Отправьте резервную копию в другое приложение или на устройство';

  @override
  String get exportSaved => 'Резервная копия сохранена';

  @override
  String get exportZipIncludeShopping => 'Включить списки покупок';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Добавьте списки покупок в полную резервную копию';

  @override
  String get communityPublishCookbookOption => 'Опубликовать кулинарную книгу';

  @override
  String get communityPublishCookbookOptionSub => 'Поделитесь целой кулинарной книгой (от 5 рецептов)';

  @override
  String get communityPublishSingleRecipeOption => 'Опубликовать один рецепт';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Поделитесь одним рецептом, кулинарная книга не нужна';

  @override
  String get communityPickRecipeToPublish => 'Выберите рецепт для публикации';

  @override
  String get communitySearchYourRecipes => 'Поиск по вашим рецептам…';

  @override
  String get chartCompactDonut => 'Компактно';

  @override
  String get nutritionPaletteTitle => 'Цветовая палитра';

  @override
  String get paletteClassic => 'Классическая';

  @override
  String get paletteWarm => 'Тёплая';

  @override
  String get paletteCool => 'Холодная';

  @override
  String get paletteMono => 'Моно';

  @override
  String get plannerMonth => 'Месяц';

  @override
  String get plannerWeek => 'Неделя';

  @override
  String get plannerDay => 'День';

  @override
  String get addItem => 'Добавить элемент';

  @override
  String get quickAddHint => 'Добавить элемент…';

  @override
  String get recentlyAdded => 'Только что добавлено';

  @override
  String get recipeEditIngredientsSteps => 'Ингредиенты и инструкции';

  @override
  String get plannerPrevMonth => 'Предыдущий месяц';

  @override
  String get plannerNextMonth => 'Следующий месяц';

  @override
  String get plannerPrevDay => 'Предыдущий день';

  @override
  String get plannerNextDay => 'Следующий день';

  @override
  String get joinLinkMenuLabel => 'Присоединиться по ссылке';

  @override
  String get joinLinkMenuSubtitle => 'Общий список, книга или семья';

  @override
  String get joinLinkTitle => 'Присоединиться по ссылке-приглашению';

  @override
  String get joinLinkTitleList => 'Присоединиться к общему списку';

  @override
  String get joinLinkTitleCookbook => 'Присоединиться к общей книге';

  @override
  String get joinLinkTitleFamily => 'Присоединиться к семье';

  @override
  String get joinLinkListSubtitle => 'Вставьте ссылку-приглашение, которую вам прислали';

  @override
  String get joinLinkBody => 'Вставьте ссылку-приглашение или код, которые вам прислали. Подходит для общих списков покупок, кулинарных книг и приглашений в семью.';

  @override
  String get joinLinkHint => 'Вставьте ссылку-приглашение или код';

  @override
  String get joinLinkFromClipboard => 'Вставлено из буфера обмена';

  @override
  String get joinLinkInvalid => 'Это не похоже на ссылку-приглашение или код';

  @override
  String get joinLinkOffline => 'Не удалось проверить код. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get inviteTryAnother => 'Попробовать другую ссылку';

  @override
  String get inviteErrorNetwork => 'Нет подключения. Проверьте интернет и попробуйте ещё раз.';

  @override
  String get inviteErrorSessionExpired => 'Сеанс истёк. Войдите снова, чтобы продолжить.';

  @override
  String get shareViewerTitleList => 'Общий список покупок';

  @override
  String get shareViewerTitleCookbook => 'Общая кулинарная книга';

  @override
  String get shareViewerTitleLink => 'Общая ссылка';

  @override
  String get shareViewerLoadFailed => 'Не удалось загрузить эту ссылку';

  @override
  String get shareViewerExpiredHint => 'Попросите того, кто поделился, прислать новую ссылку, или вставьте другую.';

  @override
  String get shareViewerJoinList => 'Присоединиться к списку';

  @override
  String get shareViewerAddToLists => 'Добавить в мои списки';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Присоединиться к «$name»';
  }

  @override
  String get shareViewerSignInToJoinList => 'Войдите, чтобы присоединиться к этому списку покупок. Вы будете добавлены сразу после входа.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Войдите, чтобы работать над этой кулинарной книгой вместе. Вы будете добавлены сразу после входа.';

  @override
  String get shareViewerJoinedList => 'Готово! Список теперь во вкладке «Покупки».';

  @override
  String get shareViewerJoinedCookbook => 'Готово! Книга теперь среди ваших кулинарных книг.';

  @override
  String get shareViewerOwnItem => 'Это ваше, оно у вас уже есть.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Для совместной работы над кулинарными книгами нужна подписка.';

  @override
  String get shareViewerOwnerLapsed => 'Подписка владельца больше не активна, поэтому сейчас этой книгой нельзя поделиться.';

  @override
  String get shareViewerNotCollab => 'Эта ссылка ведёт на разовую копию, а не на приглашение к совместной работе.';

  @override
  String get shareViewerJoinFailed => 'Не удалось присоединиться. Попробуйте ещё раз.';

  @override
  String get familyJoinWithCodeOrLink => 'Присоединиться по коду или ссылке';

  @override
  String get familySignInToUse => 'Войдите, чтобы создать семью или присоединиться к ней.';

  @override
  String get familyInviteMember => 'Пригласить члена семьи';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Приглашение в «$familyName»';
  }

  @override
  String get familyInviteSheetBody => 'Попросите отсканировать этот код камерой телефона или отправьте ссылку. Ссылку или код также можно вставить в разделе Семья → Присоединиться по коду или ссылке.';

  @override
  String get familyInviteCode => 'Код приглашения';

  @override
  String get familyInviteLink => 'Ссылка-приглашение';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Осталось $count места',
      many: 'Осталось $count мест',
      few: 'Осталось $count места',
      one: 'Осталось $count место',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'В семье нет мест';

  @override
  String familyFullOwnerBody(int max) {
    return 'Все места ($max) заняты. Удалите участника или повысьте тариф, чтобы пригласить кого-то нового.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'Все места ($max) заняты. Попросите владельца семьи освободить место.';
  }

  @override
  String get familyAloneHint => 'Пока никто не присоединился. Пригласите кого-нибудь, чтобы начать делиться.';

  @override
  String get familyYou => 'Вы';

  @override
  String get familyPantrySwitch => 'Делиться кладовой с семьёй';

  @override
  String get familyPantryHint => 'Все, кто включит это, пользуются одной кладовой: что один добавит или израсходует, видят остальные.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Кладовой делятся: $names';
  }

  @override
  String get familyPantryNobody => 'Пока никто не делится своей кладовой.';

  @override
  String get familyPantryOn => 'Теперь ваша кладовая стала семейной.';

  @override
  String get familyPantryOff => 'Кладовая снова ваша, с копией того, что было в семейной кладовой.';

  @override
  String get familyPantryFailed => 'Не удалось изменить общий доступ к кладовой. Попробуйте ещё раз.';

  @override
  String get pantryFamilyShared => 'Это семейная кладовая: изменения здесь видят все, кто ею делится.';

  @override
  String get familyErrorSubscription => 'Чтобы создать семью, нужен тариф Premium.';

  @override
  String get familyErrorFull => 'В этой семье нет свободных мест.';

  @override
  String get familyErrorAlreadyInFamily => 'Вы уже состоите в семье. Чтобы присоединиться к другой, сначала покиньте текущую.';

  @override
  String get familyErrorInvalidCode => 'Этот код приглашения недействителен. Проверьте его или попросите новую ссылку.';

  @override
  String get familyJoinScreenTitle => 'Приглашение в семью';

  @override
  String familyJoinPrompt(String familyName) {
    return 'Присоединиться к «$familyName»?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name приглашает вас вместе пользоваться кулинарными книгами, списками покупок и планами питания.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return 'Присоединиться к семье по коду приглашения $code?';
  }

  @override
  String get familyJoinSignIn => 'Войдите, чтобы присоединиться к этой семье. Вы присоединитесь сразу после входа.';

  @override
  String get familyJoinConfirm => 'Присоединиться';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'Вы уже состоите в «$familyName».';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'Вы уже состоите в «$familyName». Чтобы присоединиться к этой семье, сначала покиньте ту.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return 'В «$familyName» нет мест ($max из $max участников). Попросите владельца удалить кого-нибудь или повысить тариф.';
  }

  @override
  String get familyJoinOpenFamily => 'Открыть семью';

  @override
  String get familyJoinInvalid => 'Это приглашение в семью больше недействительно';

  @override
  String get familyJoinInvalidHint => 'Возможно, код приглашения изменили. Попросите новую ссылку или вставьте другую.';

  @override
  String get importLinksNotSaved => 'не удалось сохранить связи между рецептами';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    return 'Импортировано рецептов: $imported из $total, с ошибкой: $failed';
  }

  @override
  String get importDuplicateCheckFailed => 'не удалось проверить дубликаты';

  @override
  String scanProductFrom(String brand) {
    return 'Отсканированный продукт $brand';
  }

  @override
  String get scanProductNoName => 'У этого продукта нет названия для списка покупок.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используется в $count рецептах',
      one: 'Используется в $count рецепте',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось скачать фото: $count',
      one: 'Не удалось скачать $count фото',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return 'Выбрано $selected из $total';
  }

  @override
  String get communityPublishUnderReview => 'Ваша публикация на проверке. Она станет видна после одобрения.';

  @override
  String communityTagsSelected(int count, int max) {
    return 'Выбрано тегов: $count/$max';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Фото, не прошедшие модерацию ($count), не вошли в:',
      one: '$count фото не прошло модерацию и не вошло в:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Не все фото загрузились';

  @override
  String get communityPublishPhotosFailedBody => 'Ничего не опубликовано. В этих рецептах есть фото, которые не удалось загрузить:';

  @override
  String get communityRetryFailedPhotos => 'Повторить для неудачных фото';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Достигнут лимит загрузки. Продолжим через $seconds секунд',
      few: 'Достигнут лимит загрузки. Продолжим через $seconds секунды',
      one: 'Достигнут лимит загрузки. Продолжим через $seconds секунду',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Другая загрузка ещё обрабатывается. Попробуйте снова через несколько минут.';

  @override
  String get communityPublishDailyLimit => 'Так будет превышен дневной лимит загрузки фото. Попробуйте завтра или опубликуйте без фото.';

  @override
  String get communityFeedLoadMoreFailed => 'Не удалось загрузить ещё';

  @override
  String get notifDownloadsOffer => 'Сообщать о скачиваниях';

  @override
  String get notifDownloadsOn => 'Вы получите уведомление, когда кто-нибудь это скачает.';

  @override
  String get notifPermissionDenied => 'Уведомления Recipe Spellbook выключены. Включите их в настройках устройства.';

  @override
  String get notifPushUnavailable => 'Не удалось зарегистрировать это устройство для уведомлений. Попробуйте позже.';

  @override
  String get signInFailed => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get signInTransferExpired => 'Вход, переданный с другого устройства, истёк. Войдите снова на этом устройстве.';

  @override
  String get paywallPurchasePending => 'Покупка обрабатывается. Premium откроется, как только магазин её подтвердит.';

  @override
  String get syncNotInPlan => 'Облачная синхронизация не входит в ваш тариф';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось сохранить $count элемента на этом устройстве.',
      many: 'Не удалось сохранить $count элементов на этом устройстве.',
      few: 'Не удалось сохранить $count элемента на этом устройстве.',
      one: 'Не удалось сохранить $count элемент на этом устройстве.',
    );
    return '$_temp0 Чтобы попробовать ещё раз, введите тот же код в течение суток.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Резервная копия сохранена, но в ней нет $count фото.',
      many: 'Резервная копия сохранена, но в ней нет $count фото.',
      few: 'Резервная копия сохранена, но в ней нет $count фото.',
      one: 'Резервная копия сохранена, но в ней нет $count фото.',
    );
    return '$_temp0 Для фото, которые есть только в облаке, нужно подключение к интернету. Подключитесь и создайте копию ещё раз, чтобы они вошли в неё.';
  }

  @override
  String get deleteAllDataAccountFailed => 'Не удалось удалить аккаунт, поэтому ничего не удалено. Проверьте подключение к интернету и попробуйте ещё раз.';

  @override
  String get addRecipeSheetTitle => 'Добавить рецепт';

  @override
  String get addRecipeSheetSubtitle => 'Вставьте ссылку из Instagram, TikTok, с сайта или откуда угодно.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return 'Ссылка из $platform';
  }

  @override
  String get addRecipeSheetLinkHint => 'Вставьте ссылку на рецепт…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Вставить ссылку из буфера обмена';

  @override
  String get addRecipeSheetImportFromLink => 'Импортировать рецепт по ссылке';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Импортировать из $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Импортировать рецепт';

  @override
  String get addRecipeSheetOtherWay => 'или другим способом';

  @override
  String get addRecipeSheetPhoto => 'Фото';

  @override
  String get addRecipeSheetPasteText => 'Вставить текст';

  @override
  String get addRecipeSheetAi => 'ИИ';

  @override
  String get addRecipeSheetScan => 'Сканер';

  @override
  String get addRecipeSheetHowToImport => 'Как импортировать';

  @override
  String get addRecipeSheetTypeItIn => 'Ввести вручную';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Загружаем рецепт из $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'Нечего вставить. Сначала скопируйте ссылку на рецепт.';

  @override
  String get addRecipePasteLinkFirst => 'Сначала вставьте ссылку на рецепт.';

  @override
  String get addRecipeNotALink => 'Это не похоже на ссылку на рецепт. Вставьте ссылку, которая начинается с https://, или используйте «Вставить текст» ниже.';

  @override
  String get addRecipeNoRecipeInJson => 'Не удалось прочитать рецепт из этого JSON. Для рецептов, созданных ИИ, используйте вариант «ИИ» ниже.';

  @override
  String get addRecipeInvalidJson => 'Похоже на данные рецепта, но это некорректный JSON. Скопируйте всё целиком и попробуйте ещё раз.';

  @override
  String get addRecipeNoRecipeInText => 'Не удалось найти рецепт в этом тексте. Для длинных рецептов используйте «Вставить текст» ниже.';

  @override
  String get addRecipeLinkUnreachable => 'Не удалось открыть ссылку. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get addRecipeLinkNeedsLogin => 'Для этой страницы нужен вход в аккаунт, поэтому мы не можем её прочитать. Попробуйте публичную ссылку.';

  @override
  String get addRecipeLinkNotFound => 'Страница по этой ссылке не найдена. Проверьте URL.';

  @override
  String get addRecipeLinkUnreadable => 'Не удалось прочитать рецепт по этой ссылке. Попробуйте другую ссылку или вставьте текст рецепта ниже.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Добавлено в список покупок: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'Не удалось добавить в список покупок: $error';
  }

  @override
  String get paywallHeadline => 'Синхронизируйте рецепты, книги\nи многое другое с семьёй';

  @override
  String get recipeEnhanceWithAi => 'Улучшить с ИИ';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Нужен тариф $tier или выше';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'Для этой функции нужен тариф $tier или выше. Перейдите на него, чтобы открыть $feature и многое другое.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Страница автора';

  @override
  String get gatedFeatureCustomDomain => 'Свой домен';

  @override
  String get storageLimitReachedTitle => 'Хранилище заполнено';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'Вы использовали $used MB из $limit. Удалите часть фото или повысьте тариф, чтобы получить больше места.';
  }

  @override
  String get familySheetPermCanEdit => 'Может редактировать';

  @override
  String get familySheetPermCanEditDesc => 'Добавлять и редактировать рецепты';

  @override
  String get familySheetPermViewOnly => 'Только просмотр';

  @override
  String get familySheetPermViewOnlyDesc => 'Не может ничего менять';

  @override
  String get familySheetPermEditItems => 'Редактирование товаров';

  @override
  String get familySheetPermEditItemsDesc => 'Добавлять, удалять и отмечать';

  @override
  String get familySheetPermCheckItems => 'Отметка товаров';

  @override
  String get familySheetPermCheckItemsDesc => 'Только отмечать купленное';

  @override
  String get familySheetCollaborateLive => 'Совместная работа в реальном времени';

  @override
  String get familySheetInviteViewCookbook => 'Пригласите людей посмотреть эту книгу';

  @override
  String get familySheetInviteEditCookbook => 'Пригласите людей смотреть или редактировать эту книгу';

  @override
  String get familySheetCookbookNeedsPlan => 'Для совместной работы над книгами в реальном времени нужна подписка. Делиться списками покупок можно бесплатно.';

  @override
  String get familySheetPeopleWithAccess => 'У кого есть доступ';

  @override
  String get familySheetInviteWithLink => 'Пригласить по ссылке';

  @override
  String get familySheetCreateInviteLink => 'Создать ссылку-приглашение';

  @override
  String get familySheetSendCopy => 'Отправить копию';

  @override
  String get familySheetSendCopySubtitle => 'Разовый снимок, который можно импортировать (действует 24 ч)';

  @override
  String get familySheetInviteCopied => 'Ссылка-приглашение скопирована. Отправьте её кому угодно.';

  @override
  String get familySheetAnyoneCanJoin => 'Присоединиться может любой, у кого есть эта ссылка';

  @override
  String get enhanceCopied => 'Скопировано! Вставьте в ChatGPT, Claude или любой другой ИИ.';

  @override
  String get enhanceRecipeUpdated => 'Рецепт обновлён.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'Не удалось обновить рецепт: $error';
  }

  @override
  String get enhanceBackToEdit => 'Вернуться к редактированию';

  @override
  String get enhanceLoadFailed => 'Не удалось загрузить этот рецепт.';

  @override
  String get enhanceIntroTitle => 'Приведите рецепт в порядок с помощью любого ИИ';

  @override
  String get enhanceIntroBody => 'ИИ добавит заголовки разделов, впишет точные количества в каждый шаг и аккуратно оформит текст, не меняя ингредиенты и способ приготовления. Ваши фото, оценка и заметки сохранятся.';

  @override
  String get enhanceStep1Title => 'Скопируйте рецепт и инструкции';

  @override
  String get enhanceCopyButton => 'Копировать рецепт + промпт';

  @override
  String get enhanceStep2Title => 'Вставьте в ChatGPT, Claude или любой другой ИИ';

  @override
  String get enhanceStep2Body => 'ИИ вернёт обновлённый рецепт в формате JSON. Скопируйте этот JSON.';

  @override
  String get enhanceStep3Title => 'Вставьте JSON от ИИ сюда';

  @override
  String get enhancePreviewChanges => 'Предпросмотр изменений';

  @override
  String get enhanceAccept => 'Принять и обновить рецепт';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count раздела',
      many: '+$count разделов',
      few: '+$count раздела',
      one: '+$count раздел',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Ингредиенты: $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Шаги: $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Тип блюда добавлен';

  @override
  String get enhanceCategoryAdded => 'Категория добавлена';

  @override
  String get enhanceFormattingRefined => 'Оформление улучшено';

  @override
  String get enhanceWhatChanged => 'Что изменилось';

  @override
  String get enhanceIngredientCountWarning => 'Внимание: число ингредиентов изменилось. Прежде чем принять, проверьте, что ничего не потерялось.';

  @override
  String get enhanceResult => 'Результат';

  @override
  String get enhanceCompare => 'Сравнить';

  @override
  String get enhanceAdded => 'Добавлено';

  @override
  String get enhanceRemoved => 'Удалено';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count рецепта',
      many: 'Найдено $count рецептов',
      few: 'Найдено $count рецепта',
      one: 'Найден $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Скопируйте этот промпт, вставьте его в любой ИИ (ChatGPT, Claude, Gemini) вместе с рецептом, а затем вставьте ответ ниже.';

  @override
  String get aiWeirdFormatTip => 'Рецепты в необычном формате? Вставьте их вместе с этим промптом в любой бесплатный ИИ (ChatGPT, Claude и др.), и он всё преобразует. Работает с таблицами, письмами, скриншотами и не только!';

  @override
  String get aiPasteResponseTitle => 'Вставьте ответ ИИ';

  @override
  String get aiTipsBody => 'Работает с любым ИИ. Можно также сфотографировать рецепт и вставить фото вместе с промптом. Если в JSON есть ошибки, попросите ИИ их исправить.';

  @override
  String get nutriSheetReviewTitle => 'Проверка пищевой ценности';

  @override
  String get nutriSheetReviewHint => 'Нажмите на ингредиент ниже, чтобы изменить соответствие USDA или ввести значения вручную.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return 'Изменено вручную: $count';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count ккал';
  }

  @override
  String get nutritionCalUnit => 'ккал';

  @override
  String get nutriSheetTapIngredientHint => 'Нажмите на любой ингредиент, чтобы изменить соответствие USDA или ввести пищевую ценность вручную.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Найдено $count результата',
      many: 'Найдено $count результатов',
      few: 'Найдено $count результата',
      one: 'Найден $count результат',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count ккал на порцию';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Связанный рецепт';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Связано $count рецепта',
      many: 'Связано $count рецептов',
      few: 'Связано $count рецепта',
      one: 'Связан $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return 'Всего $count ккал';
  }

  @override
  String get nutriSheetNoData => 'Нет данных о пищевой ценности';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Пищевая ценность из «$recipe»';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Пищевая ценность из связанного рецепта';

  @override
  String get nutriSheetNoDataOpenRecipe => 'Нет данных о пищевой ценности. Сначала откройте рецепт, чтобы рассчитать её.';

  @override
  String get nutriSheetRecipeScale => 'Доля рецепта';

  @override
  String get nutriSheetRecipeScaleHint => 'Какую часть связанного рецепта использует этот ингредиент?';

  @override
  String get nutritionFactsTitle => 'Пищевая ценность';

  @override
  String get recipeEditDetailedNutrition => 'Подробная пищевая ценность';

  @override
  String get listGenExitBody => 'Вы уверены, что хотите выйти из генератора списка покупок? Несохранённые изменения будут потеряны.';

  @override
  String get listGenChooseLinked => 'Выберите связанные рецепты';

  @override
  String get listGenChooseLinkedBody => 'Некоторые ингредиенты связаны с несколькими рецептами. Выберите, какие включить.';

  @override
  String get listGenSelectIngredients => 'Выберите ингредиенты';

  @override
  String get listGenReviewAdd => 'Проверить и добавить';

  @override
  String listGenInRecipe(String recipe) {
    return 'из «$recipe»';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Связан с $count рецептами. Выберите, какие включить:',
      many: 'Связан с $count рецептами. Выберите, какие включить:',
      few: 'Связан с $count рецептами. Выберите, какие включить:',
      one: 'Связан с $count рецептом. Выберите, какие включить:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    return 'Ингредиентов: $selected/$total';
  }

  @override
  String get listGenLinkedBadge => 'связан';

  @override
  String get listGenPantryBadge => 'в кладовой';

  @override
  String listGenSeeBelow(String title) {
    return 'См. «$title» ниже';
  }

  @override
  String get shoppingSharingStopped => 'Общий доступ закрыт';

  @override
  String get shoppingStopSharingOnly => 'Только закрыть доступ';

  @override
  String get shoppingShopOnInstacart => 'Купить в Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return 'Удалено: $name';
  }

  @override
  String get exportLinkedTitle => 'Экспортировать связанные рецепты?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У этого рецепта $count связанных рецепта:',
      many: 'У этого рецепта $count связанных рецептов:',
      few: 'У этого рецепта $count связанных рецепта:',
      one: 'У этого рецепта $count связанный рецепт:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'Включить их в экспорт, чтобы связи сохранились при импорте?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Только «$title»';
  }

  @override
  String get exportLinkedAll => 'Экспортировать все';

  @override
  String get pdfLinkedRecipes => 'Связанные рецепты';

  @override
  String taxonomyCourseExists(String name) {
    return 'Тип блюда «$name» уже существует';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'Категория «$name» уже существует';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Ошибка при создании: $error';
  }

  @override
  String get shareViewerLiveCollab => 'совместная работа в реальном времени';

  @override
  String get shareViewerAddedToLists => 'Добавлено в ваши списки';

  @override
  String get cookbookPeopleTitle => 'Участники этой книги';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ ещё $count шага',
      many: '+ ещё $count шагов',
      few: '+ ещё $count шага',
      one: '+ ещё $count шаг',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Вы вошли как $name';
  }

  @override
  String get authSignedOut => 'Вы вышли из аккаунта';

  @override
  String get accountStatFollowers => 'подписчики';

  @override
  String get accountStatFollowing => 'подписки';

  @override
  String get settingsSwitchedToImported => 'Открыта импортированная книга';

  @override
  String get resetFailedNothingDeleted => 'Сброс не удался: данные не удалены.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected из $total';
  }

  @override
  String get platformStripSemantics => 'Работает с Instagram, TikTok, YouTube, Pinterest и любым сайтом с рецептами';

  @override
  String get previewRecipeTitle => 'Бабушкин знаменитый шоколадный торт';

  @override
  String get previewRecipeIngredients => '2 стакана муки, 1 стакан сахара, 3 яйца';

  @override
  String get previewIngredientFlour => '• 2 стакана пшеничной муки';

  @override
  String get previewIngredientVanilla => '• 1 ч. л. ванильного экстракта';

  @override
  String get themePreviewRecipe => 'Курица в сливочном соусе';

  @override
  String get themePreviewPrimary => 'Основной';

  @override
  String get themePreviewSecondary => 'Вторичный';

  @override
  String get nutriSheetEditedStatus => 'Изменено вручную';

  @override
  String get nutriSheetZeroWater => 'Вода, без калорий';

  @override
  String get nutriSheetZeroBones => 'Кости для бульона, их не едят';

  @override
  String get nutriSheetZeroNotEaten => 'Не едят, без калорий';

  @override
  String get nutriSheetZeroToTaste => 'По вкусу, слишком мало для подсчёта';

  @override
  String get nutriSheetZeroPinch => 'Щепотка, слишком мало для подсчёта';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: нет данных о пищевой ценности';
  }

  @override
  String get productReportMismatch => 'Не совпадает с этикеткой? Посмотреть или исправить';

  @override
  String get clipScreenTitle => 'Рецепт из браузера';

  @override
  String get clipChooseCookbookTitle => 'В какую книгу сохранить?';

  @override
  String get clipChooseCookbookMessage => 'Выберите кулинарную книгу для рецепта из браузера.';

  @override
  String get clipNoCookbook => 'Нет кулинарной книги, в которую можно сохранить рецепт. Создайте её, а затем сохраните рецепт ещё раз.';

  @override
  String get webClipperGuideTitle => 'Веб-клиппер';

  @override
  String get webClipperGuideSubtitle => 'Сохраняйте рецепты из Chrome, Edge, Brave или Firefox одним щелчком';

  @override
  String get webClipperStep1Title => 'Добавьте расширение';

  @override
  String get webClipperStep1Desc => 'Установите Recipe Spellbook Web Clipper в Chrome, Edge, Brave или Firefox на компьютере.';

  @override
  String get webClipperStep2Title => 'Откройте рецепт';

  @override
  String get webClipperStep2Desc => 'Перейдите в этом браузере на любую страницу с рецептом.';

  @override
  String get webClipperStep3Title => 'Нажмите Save';

  @override
  String get webClipperStep3Desc => 'Нажмите кнопку Recipe Spellbook на панели инструментов, а затем Save. Или щёлкните страницу правой кнопкой мыши и выберите «Save to Recipe Spellbook».';

  @override
  String get webClipperStep4Title => 'Проверьте и сохраните';

  @override
  String get webClipperStep4Desc => 'Разрешите браузеру открыть Recipe Spellbook, выберите кулинарную книгу и сохраните рецепт из предпросмотра.';

  @override
  String get webClipperTip => 'Работает с приложением Recipe Spellbook для Windows и Mac. Расширение читает страницу, только когда вы нажимаете на него, и ничего не отправляет ни на какой сервер.';

  @override
  String get webClipperGetExtension => 'Установить расширение';

  @override
  String get videoImportFromDescription => 'Из описания видео';

  @override
  String get videoImportFromCaptions => 'Из субтитров';

  @override
  String get videoImportCheckText => 'Прочитано из текста видео. Проверьте ингредиенты и шаги перед сохранением.';

  @override
  String get videoImportNoRecipeTitle => 'Записанный рецепт не найден';

  @override
  String get videoImportNoRecipeBody => 'В описании видео нет списка ингредиентов. Импорт через AI может прочитать текст видео и превратить его в рецепт.';

  @override
  String get videoImportUseAi => 'Использовать импорт через AI';

  @override
  String get videoImportNoRecipe => 'В описании и субтитрах этого видео рецепт не найден.';

  @override
  String get videoImportUnavailable => 'Это видео закрыто, удалено или недоступно.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform сейчас ограничивает запросы. Попробуйте ещё раз через несколько минут.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'Не удалось подключиться к $platform. Проверьте подключение к интернету и попробуйте ещё раз.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform слишком долго не отвечает. Попробуйте ещё раз.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform не позволил приложению прочитать это видео. Скопируйте описание и используйте «Вставить текст».';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram не показал подпись к этой публикации. Откройте публикацию, скопируйте подпись и используйте «Вставить текст».';

  @override
  String get videoImportUnreadable => 'Не удалось прочитать страницу этого видео. Попробуйте позже или скопируйте описание и используйте «Вставить текст».';

  @override
  String get aiVideoTextIncluded => 'Текст видео копируется вместе с промптом. Вставьте и то и другое в чат с ИИ, а затем вставьте его ответ ниже.';

  @override
  String get plannedServingsHeading => 'На сколько человек';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count человека',
      many: '$count человек',
      few: '$count человека',
      one: '$count человек',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Порции по рецепту';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'По рецепту: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'На $count чел.';
  }

  @override
  String get plannedServingsSaveUsual => 'Сохранить как обычное';

  @override
  String get plannedServingsUsual => 'Как обычно';

  @override
  String get plannedServingsFewer => 'Меньше человек';

  @override
  String get plannedServingsMore => 'Больше человек';

  @override
  String get settingsHouseholdServings => 'Размер семьи';

  @override
  String get settingsHouseholdServingsUnset => 'Порции каждого рецепта';

  @override
  String get settingsHouseholdServingsHint => 'Новые блюда в планировщике начинаются с этого числа человек, а списки покупок пересчитываются под него.';

  @override
  String get cookbookUpdateAvailable => 'Доступно обновление';

  @override
  String get cookbookUpdateBannerBody => 'Автор изменил эту кулинарную книгу после того, как вы её скачали.';

  @override
  String get cookbookUpdateReview => 'Посмотреть';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return 'Обновить «$name»';
  }

  @override
  String get cookbookUpdateChecking => 'Проверяем, что изменилось…';

  @override
  String get cookbookUpdateLoadFailed => 'Не удалось загрузить обновление. Проверьте подключение и попробуйте снова.';

  @override
  String get cookbookUpdateUpToDate => 'Эта кулинарная книга уже актуальна.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count нового рецепта',
      many: '$count новых рецептов',
      few: '$count новых рецепта',
      one: '$count новый рецепт',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменённого рецепта',
      many: '$count изменённых рецептов',
      few: '$count изменённых рецепта',
      one: '$count изменённый рецепт',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта удалено автором',
      many: '$count рецептов удалены автором',
      few: '$count рецепта удалены автором',
      one: '$count рецепт удалён автором',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'Новое название или описание от автора';

  @override
  String get cookbookUpdateWillUpdate => 'Обновится до новой версии';

  @override
  String get cookbookUpdateYoursDiffers => 'В вашей копии есть свои изменения';

  @override
  String get cookbookUpdateKeepMine => 'Оставить мою';

  @override
  String get cookbookUpdateUseNew => 'Взять новую версию';

  @override
  String get cookbookUpdateRemovedHint => 'Отметьте те, что нужно переместить в корзину. Остальные останутся в вашей книге.';

  @override
  String get cookbookUpdateApply => 'Обновить книгу';

  @override
  String get cookbookUpdateSkip => 'Пропустить это обновление';

  @override
  String get cookbookUpdateApplying => 'Обновляем кулинарную книгу…';

  @override
  String cookbookUpdateDone(String name) {
    return 'Книга «$name» обновлена';
  }

  @override
  String get cookbookUpdateFailed => 'Не удалось сохранить обновление. В вашей книге ничего не изменилось.';

  @override
  String get widgetTodaysMealsTitle => 'Меню на сегодня';

  @override
  String get widgetTodaysMealsEmpty => 'На сегодня ничего не запланировано';

  @override
  String get widgetTodaysMealsDescription => 'Блюда, запланированные на сегодня. Нажмите на блюдо, чтобы открыть рецепт.';

  @override
  String get widgetShoppingListTitle => 'Список покупок';

  @override
  String get widgetShoppingListEmpty => 'Ваш список пуст';

  @override
  String get widgetShoppingListDescription => 'Что ещё осталось купить по вашему списку покупок.';

  @override
  String get pantryCookTitle => 'Что можно приготовить?';

  @override
  String get pantryCookHomeEmpty => 'Добавь продукты из кладовой и узнай, какие рецепты можно приготовить';

  @override
  String get pantryCookHomeSetUp => 'Добавить продукты';

  @override
  String get pantryCookHomeOpen => 'Смотреть рецепты';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count можно приготовить сразу',
      many: '$count можно приготовить сразу',
      few: '$count можно приготовить сразу',
      one: '$count можно приготовить сразу',
      zero: 'Пока ничего не готово',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count рецепта не хватает 1 или 2 продуктов',
      many: 'В $count рецептах не хватает 1 или 2 продуктов',
      few: 'В $count рецептах не хватает 1 или 2 продуктов',
      one: 'В $count рецепте не хватает 1 или 2 продуктов',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта в кладовой',
      many: '$count продуктов в кладовой',
      few: '$count продукта в кладовой',
      one: '$count продукт в кладовой',
      zero: 'Кладовая пуста',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используются в $count рецепта',
      many: 'Используются в $count рецептах',
      few: 'Используются в $count рецептах',
      one: 'Используются в $count рецепте',
      zero: 'Пока ни один рецепт их не использует',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Изменить кладовую';

  @override
  String get pantryCookEmptyTitle => 'Что у тебя в кладовой?';

  @override
  String get pantryCookEmptyBody => 'Добавь продукты, которые есть под рукой, и узнай, какие рецепты можно приготовить прямо сейчас и чего не хватает для остальных.';

  @override
  String get pantryCookFilterAll => 'Все';

  @override
  String get pantryCookFilterReady => 'Можно сразу';

  @override
  String get pantryCookFilterFew => 'Не хватает 1 или 2';

  @override
  String get pantryCookAllCourses => 'Все блюда';

  @override
  String get pantryCookAllCookbooks => 'Все кулинарные книги';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count из $total';
  }

  @override
  String get pantryCookNoResults => 'Пока ни один рецепт не использует твою кладовую';

  @override
  String get pantryCookNoResultsHint => 'Добавь ещё несколько продуктов, которые у тебя есть, чтобы увидеть здесь рецепты.';

  @override
  String get pantryCookNoFilterResults => 'Нет рецептов по этим фильтрам';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered из $total есть в кладовой';
  }

  @override
  String get pantryCookMissingLabel => 'Не хватает:';

  @override
  String pantryCookHaveIt(String item) {
    return 'Есть $item? Нажми, чтобы добавить в кладовую';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return 'ещё $count';
  }

  @override
  String get pantryCookAddMissing => 'Добавить недостающее';

  @override
  String get pantryCookAddMissingTooltip => 'Добавить недостающее в список покупок';

  @override
  String pantryCookAddedToPantry(String item) {
    return 'Добавлено в кладовую: $item';
  }

  @override
  String get pantryCookRecentlyBought => 'Недавно куплено';

  @override
  String get pantryCookAddAll => 'Добавить всё';

  @override
  String get pantryCookAlwaysHave => 'Всегда есть';

  @override
  String get pantryCookAlwaysHaveHint => 'Не учитываются ни в одном рецепте, поэтому никогда не отмечаются как недостающие.';

  @override
  String get pantryCookAddBasicHint => 'Добавить базовый продукт';

  @override
  String get pantryCookPaletteSubtitle => 'Рецепты из того, что у тебя есть';

  @override
  String get pantryCookSeeRecipes => 'Посмотреть, что можно приготовить';

  @override
  String get dinnerTitle => 'Что на ужин?';

  @override
  String get dinnerShowOthers => 'Показать другие';

  @override
  String get dinnerPlannerSuggestions => 'Идеи';

  @override
  String get dinnerReasonAllInPantry => 'Всё есть в кладовой';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Любимое, не готовилось $weeks недели',
      many: 'Любимое, не готовилось $weeks недель',
      few: 'Любимое, не готовилось $weeks недели',
      one: 'Любимое, не готовилось $weeks неделю',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'Одно из любимых';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Купить всего $count продукта',
      many: 'Купить всего $count продуктов',
      few: 'Купить всего $count продукта',
      one: 'Купить всего $count продукт',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Быстро: $minutes мин';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Готовилось $weeks недели назад',
      many: 'Готовилось $weeks недель назад',
      few: 'Готовилось $weeks недели назад',
      one: 'Готовилось $weeks неделю назад',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Не открывалось $weeks недели',
      many: 'Не открывалось $weeks недель',
      few: 'Не открывалось $weeks недели',
      one: 'Не открывалось $weeks неделю',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Оценка: $stars звезды',
      many: 'Оценка: $stars звёзд',
      few: 'Оценка: $stars звезды',
      one: 'Оценка: $stars звезда',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Ещё не пробовали';

  @override
  String get dinnerReasonFromLibrary => 'Из твоих кулинарных книг';

  @override
  String get pantryNowTitle => 'Сейчас есть';

  @override
  String get pantryNowHint => 'То, что у вас есть сейчас. После покупок очистите список и добавьте купленное.';

  @override
  String get pantryClearNow => 'Очистить всё';

  @override
  String get pantryClearNowTitle => 'Очистить всё, что есть сейчас?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Будет удалено $count продукта. Список Всегда есть останется.',
      many: 'Будет удалено $count продуктов. Список Всегда есть останется.',
      few: 'Будет удалено $count продукта. Список Всегда есть останется.',
      one: 'Будет удалён $count продукт. Список Всегда есть останется.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count дня назад',
      many: 'Добавлено $count дней назад',
      few: 'Добавлено $count дня назад',
      one: 'Добавлено $count день назад',
      zero: 'Добавлено сегодня',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count недели назад',
      many: 'Добавлено $count недель назад',
      few: 'Добавлено $count недели назад',
      one: 'Добавлено $count неделю назад',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заморожено $count дня назад',
      many: 'Заморожено $count дней назад',
      few: 'Заморожено $count дня назад',
      one: 'Заморожено $count день назад',
      zero: 'Заморожено сегодня',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заморожено $count недели назад',
      many: 'Заморожено $count недель назад',
      few: 'Заморожено $count недели назад',
      one: 'Заморожено $count неделю назад',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'Положить в морозилку';

  @override
  String get pantryTakeOutOfFreezer => 'Достать из морозилки';

  @override
  String get pantryMakeAlwaysHave => 'Перенести во Всегда есть';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return '$item: перенесено во Всегда есть';
  }

  @override
  String get pantryFreezerSection => 'Морозилка';

  @override
  String get pantryStillHaveTitle => 'Это ещё есть?';

  @override
  String get pantryStillHaveHint => 'Скорее всего, это уже закончилось или испортилось. Оставьте то, что ещё есть.';

  @override
  String get pantryKeep => 'Оставить';

  @override
  String get pantryRemoveThese => 'Удалить эти';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count продукта проверить',
      many: '$count продуктов проверить',
      few: '$count продукта проверить',
      one: '$count продукт проверить',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Добавить популярные продукты';

  @override
  String get pantryCommonTitle => 'Популярные продукты';

  @override
  String get pantryCommonHint => 'Отметьте, что есть на кухне, и добавьте всё сразу.';

  @override
  String get pantryCommonAlwaysHint => 'Всегда есть: никогда не считается недостающим. Подходит для муки, специй и масел.';

  @override
  String get pantryCommonNowHint => 'Сейчас есть: учитывается, пока не закончится. Подходит для свежих продуктов.';

  @override
  String get pantryCommonSelectAll => 'Выбрать всё';

  @override
  String get pantryCommonSelectNone => 'Снять выбор';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавить $count продукта',
      many: 'Добавить $count продуктов',
      few: 'Добавить $count продукта',
      one: 'Добавить $count продукт',
      zero: 'Добавить',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count продукта',
      many: 'Добавлено $count продуктов',
      few: 'Добавлено $count продукта',
      one: 'Добавлен $count продукт',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Мука и выпечка';

  @override
  String get pantryPackSpices => 'Специи и приправы';

  @override
  String get pantryPackHerbs => 'Сушёные травы';

  @override
  String get pantryPackOils => 'Масла и уксусы';

  @override
  String get pantryPackSauces => 'Соусы и приправы';

  @override
  String get pantryPackGrains => 'Рис, крупы и макароны';

  @override
  String get pantryPackCanned => 'Консервы и бульоны';

  @override
  String get pantryPackFridge => 'Основное из холодильника';

  @override
  String get pantryPackFresh => 'Свежее основное';

  @override
  String get pantryMoveToNow => 'Перенести в Сейчас есть';

  @override
  String get moreKitchen => 'Кухня';

  @override
  String get moreMyPantrySubtitle => 'Что есть сейчас и что есть всегда';

  @override
  String get faqPantryTitle => 'Как пользоваться кладовой';

  @override
  String get faqPantrySubtitle => 'Следите за тем, что у вас есть, и смотрите, что можно приготовить';

  @override
  String get faqPantryStep1Title => 'Откройте кладовую';

  @override
  String get faqPantryStep1Desc => 'Нажмите «Ещё» внизу экрана, затем «Моя кладовая». «Что можно приготовить?» находится прямо над ней и на главном экране.';

  @override
  String get faqPantryStep2Title => 'Добавьте то, что есть';

  @override
  String get faqPantryStep2Desc => 'Введите, что у вас есть, и нажмите галочку. Несколько продуктов сразу можно добавить через запятую, например яйца, молоко, масло.';

  @override
  String get faqPantryStep3Title => 'Добавьте популярные продукты';

  @override
  String get faqPantryStep3Desc => 'Нажмите «Добавить популярные продукты» и отметьте, что у вас есть, или нажмите «Выбрать всё» для целой группы. Выберите «Всегда есть» для того, что редко заканчивается, например муки и специй, или «Сейчас есть» для свежих продуктов.';

  @override
  String get faqPantryStep4Title => 'Сейчас есть и Всегда есть';

  @override
  String get faqPantryStep4Desc => 'В «Сейчас есть» то, что у вас есть на этой неделе, с датой добавления. Нажмите на кнопку, чтобы перенести продукт во «Всегда есть», или на снежинку, когда он отправляется в морозилку.';

  @override
  String get faqPantryStep4Tip => 'Продукты из «Всегда есть» никогда не считаются недостающими, поэтому рецепты с ними могут быть готовы.';

  @override
  String get faqPantryStep5Title => 'После покупок';

  @override
  String get faqPantryStep5Desc => 'Нажмите «Очистить всё», ответьте «Да» и добавьте купленное. Список «Всегда есть» не меняется.';

  @override
  String get faqPantryStep6Title => 'Это ещё есть?';

  @override
  String get faqPantryStep6Desc => 'Через некоторое время приложение спрашивает о свежих продуктах: примерно через 3 дня о мясе и через неделю о большинстве овощей. Нажмите «Оставить», если продукт ещё есть, или удалите его. Замороженное хранится около 6 месяцев.';

  @override
  String get faqPantryStep7Title => 'Посмотрите, что можно приготовить';

  @override
  String get faqPantryStep7Desc => '«Что можно приготовить?» показывает ваши рецепты, сначала те, что можно приготовить сразу. Нажмите «Добавить недостающее», чтобы внести это в список покупок.';

  @override
  String get faqPantryQTitle => 'Чем отличаются «Сейчас есть» и «Всегда есть»?';

  @override
  String get faqPantryQSubtitle => 'Два списка в вашей кладовой';

  @override
  String get faqPantryQAnswer => 'В «Сейчас есть» продукты, которые заканчиваются, например молоко, яйца и мясо. Приложение спрашивает о них через некоторое время, а после покупок список можно очистить. «Всегда есть» нужен для того, что редко заканчивается: соль, мука, специи и масло. Эти продукты не считаются недостающими и не очищаются.';

  @override
  String get pantryHowItWorks => 'Как это работает';

  @override
  String get shoppingPutAway => 'Убрать в кладовую';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В кладовую добавлено $count продукта',
      many: 'В кладовую добавлено $count продуктов',
      few: 'В кладовую добавлено $count продукта',
      one: 'В кладовую добавлен $count продукт',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Удалить из списка';

  @override
  String get shoppingPutAwayNothing => 'Из отмеченного в кладовую ничего не идёт';

  @override
  String get guidesTipTitle => 'Вы здесь впервые?';

  @override
  String get guidesTipBody => 'Короткие руководства с картинками показывают, как всё работает.';

  @override
  String get guidesTipOpen => 'Открыть руководства';

  @override
  String get faqPlanTitle => 'Как спланировать неделю и сходить за покупками';

  @override
  String get faqPlanSubtitle => 'Планируйте блюда, составляйте список покупок, убирайте покупки';

  @override
  String get faqPlanStep1Title => 'Откройте Планировщик';

  @override
  String get faqPlanStep1Desc => 'Нажмите «Планировщик» внизу. Выберите день вверху и нажмите «Добавить блюдо».';

  @override
  String get faqPlanStep2Title => 'Выберите приём пищи и число людей';

  @override
  String get faqPlanStep2Desc => 'Выберите завтрак, обед или ужин и на сколько человек готовите, затем нажмите на рецепт. Количество в списке покупок зависит от числа людей.';

  @override
  String get faqPlanStep3Title => 'Неделя одним взглядом';

  @override
  String get faqPlanStep3Desc => 'Запланированные блюда видны в свой день с числом порций. Нажмите, чтобы открыть рецепт.';

  @override
  String get faqPlanStep4Title => 'Составьте список покупок';

  @override
  String get faqPlanStep4Desc => 'Нажмите «Покупки». Здесь всё, что нужно для рецептов, а то, что уже есть в кладовой, не отмечено. Нажмите «Проверить и добавить».';

  @override
  String get faqPlanStep4Tip => 'Следите за кладовой, и список покупок станет короче сам.';

  @override
  String get faqPlanStep5Title => 'Покупки';

  @override
  String get faqPlanStep5Desc => 'Список разбит по отделам магазина. Нажмите на кружок рядом с товаром, когда он в корзине.';

  @override
  String get faqPlanStep6Title => 'Уберите покупки';

  @override
  String get faqPlanStep6Desc => 'Дома нажмите «Убрать в кладовую» над отмеченными товарами. Продукты попадут в кладовую с сегодняшней датой.';

  @override
  String get faqPlanStep7Title => 'Очистите список';

  @override
  String get faqPlanStep7Desc => 'Нажмите «Удалить из списка» в сообщении, чтобы убрать отмеченное, или удалите позже.';

  @override
  String get faqCommTitle => 'Как получить кулинарные книги от сообщества';

  @override
  String get faqCommSubtitle => 'Скачивайте бесплатные кулинарные книги и делитесь своими';

  @override
  String get faqCommStep1Title => 'Откройте Сообщество';

  @override
  String get faqCommStep1Desc => 'Нажмите «Сообщество» внизу, затем «Кулинарные книги», чтобы видеть целые книги, а не отдельные рецепты.';

  @override
  String get faqCommStep2Title => 'Скачайте книгу';

  @override
  String get faqCommStep2Desc => 'Откройте книгу и нажмите «Скачать все рецепты». Если нужны не все, нажмите «Выбрать отдельные рецепты».';

  @override
  String get faqCommStep2Tip => 'Когда автор улучшит скачанную вами книгу, приложение предложит новую версию и сохранит ваши изменения.';

  @override
  String get faqCommStep3Title => 'Выберите, куда сохранить';

  @override
  String get faqCommStep3Desc => 'Нажмите стрелку рядом со скачиванием, чтобы сохранить как новую кулинарную книгу или добавить в существующую.';

  @override
  String get faqCommStep4Title => 'Посмотрите перед скачиванием';

  @override
  String get faqCommStep4Desc => 'Нажмите на рецепт, чтобы быстро его просмотреть, или «Посмотреть полный рецепт», чтобы увидеть всё.';

  @override
  String get faqCommStep5Title => 'Поделитесь своими';

  @override
  String get faqCommStep5Desc => 'Нажмите «Опубликовать», чтобы поделиться своей книгой или рецептом со всеми. Нужно войти в аккаунт.';

  @override
  String get bulkNutritionAction => 'Рассчитать питательность';

  @override
  String get bulkNutritionCookbookSubtitle => 'Заполнить пищевую ценность рецептов этой книги';

  @override
  String get bulkNutritionAllCookbooks => 'Все ваши кулинарные книги';

  @override
  String get bulkNutritionLibraryTitle => 'Рассчитать питательность всех рецептов';

  @override
  String get bulkNutritionLibrarySubtitle => 'Заполнить пищевую ценность во всех ваших кулинарных книгах';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count рецепта ещё нет пищевой ценности',
      many: 'У $count рецептов ещё нет пищевой ценности',
      few: 'У $count рецептов ещё нет пищевой ценности',
      one: 'У $count рецепта ещё нет пищевой ценности',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'У $count рецепта уже есть пищевая ценность',
      many: 'У $count рецептов уже есть пищевая ценность',
      few: 'У $count рецептов уже есть пищевая ценность',
      one: 'У $count рецепта уже есть пищевая ценность',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Из них у $count она введена вручную или пришла вместе с рецептом',
      many: 'Из них у $count она введена вручную или пришла вместе с рецептом',
      few: 'Из них у $count она введена вручную или пришла вместе с рецептом',
      one: 'Из них у $count она введена вручную или пришла вместе с рецептом',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'Нет рецептов для расчёта.';

  @override
  String get bulkNutritionOnlyMissing => 'Только рецепты без пищевой ценности';

  @override
  String get bulkNutritionOnlyMissingHint => 'Уже заполненные значения останутся как есть.';

  @override
  String get bulkNutritionAll => 'Все рецепты';

  @override
  String get bulkNutritionAllHint => 'Заново рассчитывает каждый рецепт и заменяет его пищевую ценность, в том числе введённую вручную.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Расчёт рецепта $current из $total';
  }

  @override
  String get bulkNutritionStop => 'Остановить';

  @override
  String get bulkNutritionStopped => 'Остановлено. Уже рассчитанные рецепты сохранены.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Рассчитано $count рецепта',
      many: 'Рассчитано $count рецептов',
      few: 'Рассчитано $count рецепта',
      one: 'Рассчитан $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Пропущено $count рецепта',
      many: 'Пропущено $count рецептов',
      few: 'Пропущено $count рецепта',
      one: 'Пропущен $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В том числе $count вложенного рецепта из других книг',
      many: 'В том числе $count вложенных рецептов из других книг',
      few: 'В том числе $count вложенных рецепта из других книг',
      one: 'В том числе $count вложенный рецепт из другой книги',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В $count рецепта распознано меньше 70% ингредиентов',
      many: 'В $count рецептах распознано меньше 70% ингредиентов',
      few: 'В $count рецептах распознано меньше 70% ингредиентов',
      one: 'В $count рецепте распознано меньше 70% ингредиентов',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось рассчитать $count рецепта',
      many: 'Не удалось рассчитать $count рецептов',
      few: 'Не удалось рассчитать $count рецепта',
      one: 'Не удалось рассчитать $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'Нет ингредиентов';

  @override
  String get bulkNutritionNoMatch => 'Ни один ингредиент не распознан';

  @override
  String get pressBackAgainToExit => 'Нажмите «Назад» ещё раз, чтобы выйти';

  @override
  String get mealPlanNextWeekend => 'В следующие выходные';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Уже в плане питания: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'Посмотреть полный рецепт';

  @override
  String plannerDateRange(String start, String end) {
    return 'С $start по $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'Это удалит все блюда, запланированные с $start по $end. Это действие нельзя отменить.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Доступ к этому списку есть у $count человека. Если удалить его, синхронизация прекратится для всех.',
      many: 'Доступ к этому списку есть у $count человек. Если удалить его, синхронизация прекратится для всех.',
      few: 'Доступ к этому списку есть у $count человек. Если удалить его, синхронизация прекратится для всех.',
      one: 'Доступ к этому списку есть у $count человека. Если удалить его, синхронизация прекратится для всех.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'Из вашей кладовой: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Остановить таймер';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Запустить таймер на $duration';
  }

  @override
  String durationSeconds(int count) {
    return '$count сек';
  }

  @override
  String get notifChannelCookingTimers => 'Кухонные таймеры';

  @override
  String get notifChannelCookingTimersDesc => 'Когда заканчивается таймер в режиме готовки';

  @override
  String get communityFollowFailed => 'Не удалось изменить подписку. Проверьте подключение и попробуйте снова.';

  @override
  String get communityPublishPhotosUnsupported => 'Некоторые фото в формате, который это устройство не может прочитать (например, HEIC), поэтому они не вошли в:';

  @override
  String get communityPublishIncludeNotes => 'Включить мои заметки';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Публикует заметки, которые вы написали к каждому рецепту. Ваши собственные оценки звёздами никогда не публикуются.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Каждая получит рецепты из своей книги на этом устройстве. Фото добавятся только к опубликованным с фото, а ваши заметки только там, где вы решили их включить. Оценки и скачивания сохраняются.';

  @override
  String get communityRepublishDetailsNotSaved => 'Рецепты обновлены, но новое название, описание или теги не сохранились. Попробуйте ещё раз в разделе «Мои публикации».';

  @override
  String get communityRepublishDetailsUnavailable => 'Не удалось загрузить название, описание и теги публикации, поэтому они останутся прежними. Рецепты всё равно обновятся.';

  @override
  String get communitySaveRecipeFailed => 'Не удалось сохранить рецепт. Проверьте подключение и попробуйте снова.';

  @override
  String get communityRecipeNoLongerAvailable => 'Этот рецепт больше не доступен в сообществе.';

  @override
  String get communityLoadFailed => 'Не удалось загрузить. Проверьте подключение и попробуйте снова.';

  @override
  String get cookbookUpdateSourceGone => 'Эта кулинарная книга больше не доступна в сообществе, поэтому обновлять нечего. Ваша копия остаётся как есть.';

  @override
  String get communityDownloadSelectionChanged => 'Автор только что изменил эту кулинарную книгу. Проверьте выбор и попробуйте снова.';

  @override
  String get communityReportFailed => 'Не удалось отправить жалобу. Проверьте подключение и попробуйте снова.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'В ссылку не попали $count фотографии: они загружались слишком долго.',
      many: 'В ссылку не попали $count фотографий: они загружались слишком долго.',
      few: 'В ссылку не попали $count фотографии: они загружались слишком долго.',
      one: 'В ссылку не попала $count фотография: она загружалась слишком долго.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'Не удалось создать ссылку';

  @override
  String get shareLinkFailedBody => 'Проверьте подключение и попробуйте снова или поделитесь рецептом в виде текста.';

  @override
  String get shareLinkShareAsText => 'Поделиться текстом';

  @override
  String get shareCookbookTooLarge => 'Эта кулинарная книга слишком велика для одноразовой ссылки. Делитесь рецептами по одному или опубликуйте книгу в сообществе.';

  @override
  String get nutriSheetAmountNotWeighed => 'проверить количество';

  @override
  String get nutriSheetLookupFailed => 'Не удалось найти данные';

  @override
  String get fileImportEmpty => 'Этот файл пуст.';

  @override
  String get fileImportUnsupported => 'Этот тип файлов не поддерживается.';

  @override
  String get fileImportNotText => 'Этот файл повреждён или не является текстовым.';

  @override
  String get fileImportRichText => 'В этом документе нет текста. Сохраните рецепт как обычный текст и попробуйте снова.';

  @override
  String get fileImportUnknownXml => 'Этот XML-файл не является экспортом рецептов, который может прочитать приложение.';

  @override
  String get fileImportDamagedZip => 'Этот ZIP-файл повреждён или неполон. Экспортируйте его заново и повторите попытку.';

  @override
  String get fileImportOwnBackup => 'Это резервная копия Recipe Spellbook. Восстановите её в разделе «Настройки», «Импорт данных».';

  @override
  String fileImportDamaged(String app) {
    return 'Этот файл $app повреждён или неполон. Экспортируйте его заново и повторите попытку.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'В этом файле нет рецептов $app.';
  }

  @override
  String get fileImportTooLarge => 'В распакованном виде этот файл больше, чем приложение может прочитать за раз. Экспортируйте меньше рецептов за раз и повторите попытку.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, рецепт $number';
  }

  @override
  String get aiImportPasteFirst => 'Сначала вставьте или загрузите ответ ИИ.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count рецепта.',
      many: 'Импортировано $count рецептов.',
      few: 'Импортировано $count рецепта.',
      one: 'Импортирован $count рецепт.',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Рецепт $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'Рецепты не найдены. В ответе должен быть хотя бы один рецепт.';

  @override
  String get aiImportErrInvalidJson => 'Это не корректный JSON рецепта. Проверьте, что ответ скопирован целиком.';

  @override
  String get aiImportErrCutOff => 'Скобка открыта, но не закрыта. Возможно, ответ обрезан.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '«$field» стоит вне скобок рецепта. Возможно, не хватает скобки или кавычки, либо это примечание, которое нужно убрать.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'Не удалось прочитать блок $block из $count. Возможно, не хватает скобки или кавычки.';
  }

  @override
  String get aiImportErrMissingTitle => 'Отсутствует поле «title».';

  @override
  String get aiImportErrMissingIngredients => 'Отсутствует список «ingredients».';

  @override
  String get aiImportErrNoIngredients => 'Список «ingredients» пуст. В рецепте должен быть хотя бы один ингредиент.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'Ингредиент $number не является корректным объектом.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'У ингредиента $number нет поля «name».';
  }

  @override
  String get aiImportErrMissingSteps => 'Отсутствует список «steps».';

  @override
  String get aiImportErrNoSteps => 'Список «steps» пуст. В рецепте должен быть хотя бы один шаг.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'Шаг $number не является корректным объектом.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'У шага $number нет поля «instruction».';
  }

  @override
  String get barcodeDataSource => 'Данные Open Food Facts (собраны сообществом)';

  @override
  String barcodeDataUpdated(String date) {
    return 'обновлено: $date';
  }

  @override
  String get barcodeRecordIncomplete => 'Эта запись выглядит неполной. Некоторые данные могут отсутствовать или устареть.';

  @override
  String get importGuidePopularTag => 'ПОПУЛЯРНО';

  @override
  String get importGuideOpenInApp => 'Откройте в Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Проверьте и импортируйте';

  @override
  String get importGuideExportRecipes => 'Экспортируйте рецепты';

  @override
  String importGuideOpenApp(String app) {
    return 'Откройте $app';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Экспортируйте в $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Перейдите на $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Откройте Recipe Spellbook, нажмите +, выберите «Импортировать файл» и укажите файл $file.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Откройте $app и перейдите в настройки.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Войдите в свой экземпляр $app на компьютере.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Импорт всех рецептов из Paprika 3 с фотографиями';

  @override
  String get importGuidePaprikaStep1 => 'Откройте Paprika 3 на устройстве. Перейдите в настройки или меню «Файл».';

  @override
  String get importGuidePaprikaStep2Title => 'Экспортируйте все рецепты';

  @override
  String get importGuidePaprikaStep2 => 'Нажмите «Export» и выберите «Paprika Export Format» (.paprikarecipes). Будет создан файл со всеми рецептами и фото.';

  @override
  String get importGuidePaprikaStep2Tip => 'На iOS/Android: Настройки > Export. На компьютере: Файл > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Просмотрите рецепты, снимите отметку с ненужных и нажмите «Импорт». Фото добавятся автоматически.';

  @override
  String get importGuideMelaSubtitle => 'Импорт рецептов из менеджера рецептов Mela';

  @override
  String get importGuideMelaStep2 => 'Нажмите «Export» и выберите экспорт всех рецептов. Будет создан файл .melarecipes.';

  @override
  String get importGuideMelaStep2Tip => 'Отдельные рецепты можно также отправлять файлами .melarecipe.';

  @override
  String get importGuideMelaStep4 => 'Просмотрите и импортируйте рецепты. Категории станут тегами.';

  @override
  String get importGuideCroutonSubtitle => 'Импорт рецептов из приложения Crouton';

  @override
  String get importGuideCroutonStep2Title => 'Экспортируйте данные';

  @override
  String get importGuideCroutonStep2 => 'Нажмите «Export», чтобы создать файл .crumb со всеми рецептами.';

  @override
  String get importGuideCroutonStep4 => 'Просмотрите рецепты и импортируйте их. Разделы ингредиентов сохраняются.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Импорт из Recipe Keeper (ZIP или HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Откройте Recipe Keeper и перейдите в Настройки > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Выберите «Export as ZIP» или «Export as HTML». Формат ZIP включает фотографии.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'Рекомендуем экспорт в ZIP. Он включает все фото рецептов.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Откройте Recipe Spellbook, нажмите +, выберите «Импортировать файл» и укажите файл ZIP / HTML.';

  @override
  String get importGuideRecipeKeeperStep4 => 'Все рецепты будут найдены автоматически. Проверьте и импортируйте их вместе с фото.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Импорт из HTML-экспорта CopyMeThat';

  @override
  String get importGuideCopyMeThatStep1 => 'Войдите на CopyMeThat.com с компьютера.';

  @override
  String get importGuideCopyMeThatStep2 => 'Перейдите в Settings > Export и скачайте HTML-файл со всеми рецептами.';

  @override
  String get importGuideCopyMeThatStep4 => 'Все рецепты из HTML-файла будут прочитаны и готовы к импорту.';

  @override
  String get importGuideMealieSubtitle => 'Импорт из Mealie, менеджера рецептов на своём сервере';

  @override
  String get importGuideMealieStep2 => 'Перейдите в Admin > Backups и создайте новую копию. Скачайте экспорт JSON.';

  @override
  String get importGuideMealieStep2Tip => 'Отдельные рецепты можно также экспортировать в JSON со страницы рецепта.';

  @override
  String get importGuideMealieStep4 => 'Данные рецептов Mealie хорошо структурированы. Все поля будут импортированы точно.';

  @override
  String get importGuideTandoorSubtitle => 'Импорт из Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Перейдите в Admin > Export. Выберите рецепты и скачайте их в JSON.';

  @override
  String get importGuideTandoorStep4 => 'Ключевые слова и подробности ингредиентов сохраняются. Проверьте и импортируйте.';

  @override
  String get importGuideCookmateSubtitle => 'Импорт из экспорта .mcb Cookmate';

  @override
  String get importGuideCookmateStep1 => 'Откройте Cookmate (раньше «My CookBook») и перейдите в настройки.';

  @override
  String get importGuideCookmateStep2 => 'Нажмите Export и выберите формат .mcb. Он включает рецепты и фото.';

  @override
  String get importGuideCookmateStep4 => 'Все рецепты будут импортированы с категориями и фото.';

  @override
  String get importGuidePlanToEatSubtitle => 'Импорт из CSV-экспорта Plan to Eat';

  @override
  String get importGuidePlanToEatStep1 => 'Войдите в аккаунт Plan to Eat на компьютере.';

  @override
  String get importGuidePlanToEatStep2 => 'Перейдите в Settings > Export Data и скачайте рецепты в виде CSV-файла.';

  @override
  String get importGuidePlanToEatStep4 => 'Читаются все столбцы: название, ингредиенты, приготовление, теги, время и другое.';

  @override
  String get importGuideMasterCookSubtitle => 'Импорт файлов .mxp из MasterCook';

  @override
  String get importGuideMasterCookStep1 => 'Откройте MasterCook и выберите рецепты для экспорта.';

  @override
  String get importGuideMasterCookStep2 => 'Перейдите в Файл > Export и выберите формат .mxp.';

  @override
  String get importGuideMasterCookStep4 => 'Формат с фиксированной шириной читается автоматически. Проверьте и импортируйте рецепты.';

  @override
  String get importGuideMealMasterSubtitle => 'Импорт файлов .mmf из Meal-Master';

  @override
  String get importGuideMealMasterStep1Title => 'Найдите файлы';

  @override
  String get importGuideMealMasterStep1 => 'Найдите на компьютере файлы Meal-Master .mmf или .mk.';

  @override
  String get importGuideMealMasterStep2Tip => 'Один файл Meal-Master может содержать сотни рецептов.';

  @override
  String get importGuideMealMasterStep3 => 'Все рецепты из файла будут прочитаны. Ингредиенты в две колонки поддерживаются.';

  @override
  String get importGuideCooklangSubtitle => 'Импорт файлов рецептов Cooklang .cook';

  @override
  String get importGuideCooklangStep1Title => 'Найдите файлы .cook';

  @override
  String get importGuideCooklangStep1 => 'Найдите файлы рецептов Cooklang. Это обычные текстовые файлы с расширением .cook.';

  @override
  String get importGuideCooklangStep2Tip => 'Разметка Cooklang (@ингредиенты, #посуда, ~таймеры) читается автоматически.';

  @override
  String get importGuideCooklangStep3 => 'Ингредиенты извлекаются из разметки, а шаги превращаются в читаемый текст.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Импорт файлов .fdx из Living Cookbook';

  @override
  String get importGuideLivingCookbookStep1 => 'Откройте Living Cookbook и перейдите в Файл > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Выберите формат FDX (Food Data Exchange) и экспортируйте рецепты.';

  @override
  String get importGuideLivingCookbookStep4 => 'Данные XML превращаются в упорядоченные рецепты с ингредиентами и шагами.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Импорт из JSON-экспорта Samsung Food';

  @override
  String get importGuideSamsungFoodStep1Title => 'Запросите свои данные';

  @override
  String get importGuideSamsungFoodStep1 => 'Откройте приложение или сайт Samsung Food и перейдите в Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Скачайте экспорт';

  @override
  String get importGuideSamsungFoodStep2 => 'Вы получите ссылку для скачивания (это может занять время). Скачайте JSON-файл.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'Если раньше вы пользовались Whisk, формат тот же.';

  @override
  String get importGuideSamsungFoodStep4 => 'Данные рецептов Samsung Food будут прочитаны и готовы к импорту.';

  @override
  String get communityPublishDailyLimitReached => 'Дневной лимит загрузки фото исчерпан. Попробуйте завтра.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сервер не сохранил $count фото, поэтому они не вошли в публикацию. Они будут отправлены снова при следующем обновлении.',
      many: 'Сервер не сохранил $count фото, поэтому они не вошли в публикацию. Они будут отправлены снова при следующем обновлении.',
      few: 'Сервер не сохранил $count фото, поэтому они не вошли в публикацию. Они будут отправлены снова при следующем обновлении.',
      one: 'Сервер не сохранил $count фото, поэтому оно не вошло в публикацию. Оно будет отправлено снова при следующем обновлении.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'Файл не выбран.';

  @override
  String get backupRestoreTooLarge => 'В распакованном виде эта резервная копия больше, чем может обработать приложение, поэтому ничего не импортировано. Возможно, она повреждена.';

  @override
  String get backupRestoreNothing => 'Нечего импортировать.';

  @override
  String backupRestoreImported(String items) {
    return 'Импортировано: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count книги',
      many: '$count книг',
      few: '$count книги',
      one: '$count книга',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта',
      many: '$count рецептов',
      few: '$count рецепта',
      one: '$count рецепт',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count списка покупок',
      many: '$count списков покупок',
      few: '$count списка покупок',
      one: '$count список покупок',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count запланированного блюда',
      many: '$count запланированных блюд',
      few: '$count запланированных блюда',
      one: '$count запланированное блюдо',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreTags(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count тега',
      many: '$count тегов',
      few: '$count тега',
      one: '$count тег',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '(пропущено $count дубликата)',
      many: '(пропущено $count дубликатов)',
      few: '(пропущено $count дубликата)',
      one: '(пропущен $count дубликат)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Экспорт Recipe Spellbook ($count рецепта)',
      many: 'Экспорт Recipe Spellbook ($count рецептов)',
      few: 'Экспорт Recipe Spellbook ($count рецепта)',
      one: 'Экспорт Recipe Spellbook ($count рецепт)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Без обработки';

  @override
  String get barcodeNovaProcessedIngredients => 'Обработанные ингредиенты';

  @override
  String get barcodeNovaProcessedFood => 'Обработанный продукт';

  @override
  String get barcodeNovaUltraProcessed => 'Ультраобработанный';

  @override
  String get barcodeScoreUnknown => 'Неизвестно';

  @override
  String get barcodeNutriScoreExcellent => 'Отлично';

  @override
  String get barcodeNutriScoreGood => 'Хорошо';

  @override
  String get barcodeNutriScoreAverage => 'Средне';

  @override
  String get barcodeNutriScorePoor => 'Плохо';

  @override
  String get barcodeNutriScoreBad => 'Очень плохо';

  @override
  String get barcodeAdditives => 'Пищевые добавки';

  @override
  String barcodeAdditivesFound(int count) {
    return 'Найдено: $count';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return 'Осторожно: $count';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return 'Умеренно: $count';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'Нет в базе данных';

  @override
  String get shoppingSharedCanTick => 'Общий список: можно отмечать позиции, но нельзя добавлять или удалять их';

  @override
  String get shoppingSharedViewOnly => 'Общий список: только просмотр';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Импортировано $count позиции',
      many: 'Импортировано $count позиций',
      few: 'Импортировано $count позиции',
      one: 'Импортирована $count позиция',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'Этот файл не является экспортом списка покупок Recipe Spellbook.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts и ещё более 1500 магазинов';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter и другие';

  @override
  String get webImportBlocked => 'Сайт заблокировал наш запрос. Вместо этого скопируйте текст рецепта и вставьте его.';

  @override
  String get webImportRateLimited => 'Сайт сейчас отклоняет запросы. Попробуйте ещё раз через минуту.';

  @override
  String webImportSiteError(int code) {
    return 'На сайте сейчас неполадки (HTTP $code). Попробуйте позже.';
  }

  @override
  String webImportHttpError(int code) {
    return 'Не удалось загрузить страницу (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'Рецепт не найден: эта ссылка ведёт на PDF, а не на веб-страницу.',
        'image': 'Рецепт не найден: эта ссылка ведёт на изображение, а не на веб-страницу.',
        'video': 'Рецепт не найден: эта ссылка ведёт на видео, а не на веб-страницу.',
        'audio': 'Рецепт не найден: эта ссылка ведёт на аудиофайл, а не на веб-страницу.',
        'zip': 'Рецепт не найден: эта ссылка ведёт на ZIP-файл, а не на веб-страницу.',
        'other': 'Рецепт не найден: эта ссылка ведёт на файл, а не на веб-страницу.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'Рецепт не найден: эта страница слишком велика для чтения.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'Эта страница использует кодировку текста ($charset), которую приложение не может прочитать.';
  }

  @override
  String get webImportNoRecipeInVideo => 'В описании этого видео рецепт не найден.';

  @override
  String get webImportTimedOut => 'Сайт слишком долго не отвечал. Попробуйте позже.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'По желанию: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Используются в $count рецепта из книги $cookbook',
      many: 'Используются в $count рецептах из книги $cookbook',
      few: 'Используются в $count рецептах из книги $cookbook',
      one: 'Используются в $count рецепте из книги $cookbook',
      zero: 'Пока ни один рецепт из книги $cookbook их не использует',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Главный экран';

  @override
  String get settingsHomeScreenSubtitle => 'Выберите, что показывать на главной';

  @override
  String get homeSettingsIntro => 'Выключите то, чем не пользуетесь, чтобы главная оставалась аккуратной. Приветствие, строка поиска и кнопка добавления остаются всегда.';

  @override
  String get homeSettingsGroupPlanning => 'Планирование';

  @override
  String get homeSettingsGroupTips => 'Подсказки и напоминания';

  @override
  String get homeSectionLibraryChips => 'Быстрые ссылки на рецепты';

  @override
  String get homeSectionLibraryChipsDesc => 'Все рецепты, Избранное и Кулинарные книги под строкой поиска';

  @override
  String get homeSectionNextSevenDaysDesc => 'Блюда, запланированные на неделю вперёд';

  @override
  String get homeSectionShoppingList => 'Список покупок';

  @override
  String get homeSectionShoppingListDesc => 'Сколько ещё нужно купить';

  @override
  String get homeSectionWhatCanIMakeDesc => 'Сколько рецептов покрывают продукты из кладовой';

  @override
  String get homeSectionDinnerDesc => 'Несколько идей для ужина, у каждой своя причина';

  @override
  String get homeSectionJumpBackInDesc => 'Блюда на сегодня, закреплённые и недавно просмотренные рецепты';

  @override
  String get homeSectionFavoritesDesc => 'Ваши избранные рецепты в один ряд';

  @override
  String get homeSectionBrowse => 'Блюда и категории';

  @override
  String get homeSectionBrowseDesc => 'Просматривайте книгу по блюдам и категориям';

  @override
  String get homeSectionCookbooksDesc => 'Полка с вашими кулинарными книгами, переключение одним касанием';

  @override
  String get homeSectionCravingDesc => 'Предлагает рецепт под настроение';

  @override
  String get homeSectionGuides => 'Подсказка о руководствах';

  @override
  String get homeSectionGuidesDesc => 'Вы здесь впервые? Карточка с руководствами, пока вы её не закроете';

  @override
  String get homeSectionBackup => 'Напоминание о резервной копии';

  @override
  String get homeSectionBackupDesc => 'Напоминание, когда облачная синхронизация выключена и у рецептов нет резервной копии';

  @override
  String get homeSectionCookbookUpdates => 'Обновления книг';

  @override
  String get homeSectionCookbookUpdatesDesc => 'Уведомление, когда у книги из Сообщества есть обновление';

  @override
  String get homeJumpBackInMeals => 'Блюда, запланированные на сегодня';

  @override
  String get homeJumpBackInPinned => 'Закреплённые рецепты';

  @override
  String get homeJumpBackInRecent => 'Недавно просмотренные рецепты';

  @override
  String get homeJumpBackInRecentCount => 'Сколько недавних рецептов показывать';

  @override
  String get homeEditHomeScreen => 'Настроить главный экран';

  @override
  String get homeAllSectionsHidden => 'Все разделы главной выключены.';

  @override
  String get cookbookPdfAction => 'Печать или сохранение в PDF';

  @override
  String get cookbookPdfSubtitle => 'Обложка, оглавление и все рецепты, готово к печати или отправке';

  @override
  String get cookbookPdfIncludePhotos => 'Добавить фото';

  @override
  String get cookbookPdfPhotosHint => 'Без фото файл меньше и расходует меньше чернил.';

  @override
  String get cookbookPdfPageSize => 'Размер страницы';

  @override
  String get cookbookPdfLetter => 'US Letter';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Создать PDF';

  @override
  String get cookbookPdfPreparing => 'Подготовка рецептов';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Добавление рецепта $current из $total';
  }

  @override
  String get cookbookPdfFinishing => 'Сборка страниц';

  @override
  String get cookbookPdfReady => 'PDF готов';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count страницы',
      many: '$count страниц',
      few: '$count страницы',
      one: '$count страница',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось добавить $count рецепта.',
      many: 'Не удалось добавить $count рецептов.',
      few: 'Не удалось добавить $count рецепта.',
      one: 'Не удалось добавить $count рецепт.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'Не удалось создать PDF. Попробуйте ещё раз.';

  @override
  String get cookbookPdfNoRecipes => 'В этой книге пока нет рецептов.';

  @override
  String get cookbookPdfContents => 'Содержание';

  @override
  String get cookbookPdfOtherRecipes => 'Другие рецепты';

  @override
  String printLabelServes(String servings) {
    return 'Порций: $servings';
  }

  @override
  String get prepRemindersName => 'Напоминания о подготовке';

  @override
  String get prepRemindersDesc => 'Вечером накануне запланированного блюда: что достать из морозилки, замочить или замариновать';

  @override
  String get prepReminderTitle => 'Подготовка на завтра';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Достаньте из морозилки: $items ($recipe).';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Замочите: $items ($recipe).';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Замаринуйте: $items ($recipe).';
  }

  @override
  String prepReminderAhead(String recipe) {
    return 'Для блюда «$recipe» нужна подготовка заранее. Загляните в рецепт сегодня вечером.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items и $last';
  }

  @override
  String prepReminderMore(int count) {
    return 'ещё $count';
  }

  @override
  String get prepReminderTime => 'Время напоминания';

  @override
  String get plannerPrepAhead => 'Подготовить накануне';

  @override
  String get translateRecipe => 'Перевести рецепт';

  @override
  String translateToLanguage(String language) {
    return 'Перевести на $language';
  }

  @override
  String get translatingRecipe => 'Перевод...';

  @override
  String translatedToLanguage(String language) {
    return 'Переведено на $language';
  }

  @override
  String get showOriginal => 'Показать оригинал';

  @override
  String get chooseLanguage => 'Выбрать язык';

  @override
  String get saveTranslation => 'Сохранить перевод';

  @override
  String get saveTranslationConfirmTitle => 'Сохранить перевод?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'Рецепт в вашей библиотеке сменится переводом ($language). Оригинальный текст сохранится, и к нему можно вернуться.';
  }

  @override
  String get translationSaved => 'Перевод сохранен в рецепте';

  @override
  String get translationFailed => 'Не удалось перевести рецепт. Проверьте подключение и попробуйте снова.';

  @override
  String recipeTimePrep(String time) {
    return '$time подготовка';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time готовка';
  }

  @override
  String get cookingNextStep => 'Следующий шаг';

  @override
  String cookingUpNext(String step) {
    return 'Далее: $step';
  }

  @override
  String get homeChangeMeal => 'Изменить блюдо';

  @override
  String get homeStartCooking => 'Готовить';

  @override
  String get yesterday => 'Вчера';

  @override
  String get browseShowEmpty => 'Показать пустые';

  @override
  String get browseHideEmpty => 'Скрыть пустые';

  @override
  String get uncategorizedHint => 'Нажмите на вариант, чтобы распределить рецепт.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, открыта сейчас';
  }

  @override
  String get searchInPantry => 'Из моих запасов';

  @override
  String get addSheetPhoto => 'Сканировать страницу или фото';

  @override
  String get addSheetPhotoSub => 'Печатный или рукописный';

  @override
  String get addSheetText => 'Вставить текст рецепта';

  @override
  String get addSheetTextSub => 'Из заметок, письма или чата';

  @override
  String get addSheetFile => 'Импортировать файл';

  @override
  String get addSheetFileSub => 'Из другого приложения или резервной копии';

  @override
  String get addSheetWrite => 'Написать самому';

  @override
  String get addSheetPaste => 'Вставить';

  @override
  String get editChangePhoto => 'Сменить фото';

  @override
  String get editChangeCover => 'Сменить обложку';

  @override
  String get addBarIngredient => 'Ингредиент';

  @override
  String get addBarStep => 'Шаг';

  @override
  String get stepPhoto => 'Фото';

  @override
  String get editAllAsText => 'Редактировать всё текстом';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString подписчиков',
      few: '$countString подписчика',
      one: '$countString подписчик',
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
      other: 'оценка $rating от $countString человек',
      one: 'оценка $rating от $countString человека',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Оценка: $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Опубликовано: $countString, всего $saves',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Опубликовать последние изменения';

  @override
  String get communityChooseSome => 'Выбрать некоторые';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Сохранить все рецепты ($count)',
      one: 'Сохранить $count рецепт',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Сохранить в мои рецепты';

  @override
  String communityPublishStep(int current, int total) {
    return 'Шаг $current из $total.';
  }

  @override
  String get communityPublishPick => 'Выберите кулинарную книгу, которой хотите поделиться.';

  @override
  String get communityPublishCheck => 'Проверьте, как это будет выглядеть.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, можно публиковать';
  }

  @override
  String get communityNeedsMore => 'Нужно больше рецептов';

  @override
  String communityNeedsMoreHint(int count) {
    return 'В кулинарной книге должно быть не меньше $count.';
  }

  @override
  String communityAddMore(int count) {
    return 'Добавить ещё $count';
  }

  @override
  String get communityPublishSnapshot => 'Люди получат копию в нынешнем виде. Изменения можно опубликовать позже.';

  @override
  String get settingsGroupLook => 'Оформление и текст';

  @override
  String get settingsGroupLookSub => 'Тема, размер текста, язык';

  @override
  String get settingsGroupRecipesSub => 'Единицы, ингредиенты, питательность';

  @override
  String get settingsGroupPlanningSub => 'Отделы, кладовая, напоминания';

  @override
  String get settingsGroupLabels => 'Теги и категории';

  @override
  String get settingsGroupLabelsSub => 'Как упорядочены рецепты';

  @override
  String get settingsGroupData => 'Резервная копия и данные';

  @override
  String get settingsGroupDataSub => 'Экспорт, перенос, корзина';

  @override
  String get settingsAllergiesNone => 'Не выбрано';

  @override
  String get convertUnitsSub => 'Когда в рецепте другая система мер';

  @override
  String get importUpdateTitle => 'Импортировать и обновить имеющееся';

  @override
  String get importUpdateSub => 'Обновляет совпадающие книги и рецепты и добавляет новые';

  @override
  String get getPremium => 'Получить Premium';

  @override
  String get premiumOnceNote => 'Один платёж, без подписки';

  @override
  String get premiumPitch => 'Premium синхронизирует рецепты на всех устройствах и делится ими с семьёй.';

  @override
  String get trashIntro => 'Когда срок истечёт, рецепты удалятся навсегда.';

  @override
  String get allergyIntro => 'Выберите, чего избегать. Рецепты с этим покажут предупреждение.';

  @override
  String get allergyCheckLabel => 'Предупреждения читают названия ингредиентов и могут что-то упустить. Всегда проверяйте этикетку.';

  @override
  String get themeOthers => 'Другие темы';

  @override
  String get themeMakeOwn => 'Создать свою тему';

  @override
  String get themeMatchDevice => 'Как на устройстве';

  @override
  String get moreBringIn => 'Добавить рецепты';

  @override
  String get moreSharingHelp => 'Общий доступ и помощь';

  @override
  String get substitutionsShort => 'Замены';

  @override
  String get aboutWhatsNew => 'Что нового';

  @override
  String get autoConvertTitle => 'Переводить единицы за меня';

  @override
  String get restoreAPurchase => 'Восстановить покупку';

  @override
  String get accountFollowersRow => 'Подписчики';

  @override
  String get premiumHeadline => 'Ваши рецепты на каждом устройстве';

  @override
  String premiumPayOnce(String price) {
    return 'Один платёж $price. Без подписки.';
  }

  @override
  String get premiumFreeStays => 'Неограниченное число рецептов в любом случае остаётся бесплатным.';

  @override
  String get familyHeadline => 'Одна кухня, телефон у каждого';

  @override
  String get familyPitch => 'До 30 человек. Всё всегда совпадает.';

  @override
  String get familyPitchCookbooks => 'Общие кулинарные книги';

  @override
  String get familyPitchList => 'Один список покупок';

  @override
  String get familyPitchPlan => 'Один план питания';

  @override
  String get familyHaveCode => 'У меня есть код';

  @override
  String get familyStart => 'Создать семью';

  @override
  String get familyOwnerWord => 'Владелец';

  @override
  String get helpSearchHint => 'С чем нужна помощь?';

  @override
  String get helpGetInTouch => 'Связаться с нами';

  @override
  String get helpEmailUs => 'Написать нам';

  @override
  String get helpReportProblem => 'Сообщить о проблеме';

  @override
  String get helpSuggest => 'Предложить идею';

  @override
  String get helpSeeAll => 'Все вопросы';

  @override
  String get helpImportSocial => 'Импорт из Instagram или TikTok';

  @override
  String get helpMoveDevice => 'Перенести рецепты на новый телефон';

  @override
  String get transferMoveTitle => 'Перенести на другое устройство';

  @override
  String get transferOnceNote => 'Один раз копирует рецепты, книги и планы питания.';

  @override
  String get transferThisHas => 'Мои рецепты на этом устройстве';

  @override
  String get transferThisHasSub => 'Покажет код для другого устройства';

  @override
  String get transferThisNew => 'Это новое устройство';

  @override
  String get transferThisNewSub => 'Введите код или отсканируйте его';

  @override
  String get transferThisNewSubTyped => 'Введите код с другого устройства';

  @override
  String get transferStepNote => 'Хотите, чтобы они всегда совпадали? Для этого есть синхронизация Premium.';

  @override
  String get guidesFastest => 'Самый быстрый способ';

  @override
  String get guidesFastestBody => 'Откройте рецепт где угодно, нажмите «Поделиться» и выберите Recipe Spellbook.';

  @override
  String get guidesSocial => 'Соцсети';

  @override
  String get guidesElse => 'Всё остальное';

  @override
  String get isbnScanBack => 'Отсканируйте обложку сзади';

  @override
  String get isbnFitFrame => 'Поместите штрихкод в рамку';

  @override
  String get isbnTypeInstead => 'Ввести номер вручную';

  @override
  String get flashLabel => 'Вспышка';

  @override
  String get nutritionExample => 'Пример, на порцию';

  @override
  String get nutritionChartRow => 'Диаграмма';

  @override
  String get nutritionColorsRow => 'Цвета';

  @override
  String get nutritionShownRow => 'Показываемые вещества';

  @override
  String get nutritionFillTitle => 'Заполнить недостающую пищевую ценность';

  @override
  String get nutritionFillSub => 'Для всех рецептов';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ещё $count',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Нужно: $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items и ещё $count';
  }

  @override
  String get pantryCookHaveThis => 'У меня есть';

  @override
  String get pantryCookDetails => 'Посмотреть, что нужно';

  @override
  String get plannerSetTime => 'Выбрать время';

  @override
  String get settingsLightOrDark => 'Светлая или тёмная';

  @override
  String get recipeTitleMissing => 'Сначала дайте рецепту название';

  @override
  String get servingsFewer => 'Меньше порций';

  @override
  String get servingsMore => 'Больше порций';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Приготовлено $count раза, последний раз $date',
      many: 'Приготовлено $count раз, последний раз $date',
      few: 'Приготовлено $count раза, последний раз $date',
      one: 'Приготовлено один раз, $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Журнал готовки';

  @override
  String get cookLogNote => 'Заметка (необязательно)';

  @override
  String get cookLogNoteHint => 'В следующий раз меньше соли';

  @override
  String get cookLogFinished => 'Приятного аппетита';

  @override
  String get cookLogFinishedBody => 'Запись добавлена в журнал готовки. Есть что запомнить на следующий раз?';

  @override
  String get cookLogAdded => 'Добавлено в журнал готовки';

  @override
  String get cookLogDeleteConfirm => 'Удалить эту запись из журнала готовки?';

  @override
  String cookLogDate(String date) {
    return 'Приготовлено $date';
  }

  @override
  String get morePhotosTitle => 'Ещё фото';

  @override
  String morePhotosCount(int count, int max) {
    return '$count из $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Фото $current из $total';
  }

  @override
  String get videoLinkLabel => 'Ссылка на видео';

  @override
  String get videoLinkInvalid => 'Это не ссылка на сайт';

  @override
  String videoWatch(String site) {
    return 'Смотреть видео на $site';
  }

  @override
  String get videoOpenFailed => 'Не удалось открыть видео';

  @override
  String get cookingReturn => 'Вернуться к готовке';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Перейти к: $recipe';
  }

  @override
  String get exactAlarmTitle => 'Чтобы таймеры звонили вовремя';

  @override
  String get exactAlarmBody => 'Когда телефон спит, Android может задержать таймер на несколько минут. Разрешите Recipe Spellbook будильники и напоминания на следующем экране, чтобы сигнал приходил вовремя.';

  @override
  String get exactAlarmAllow => 'Открыть настройки';

  @override
  String get cookModeVoiceHint => 'Слушаю. Скажите дальше, назад, стоп или таймер 5 минут';

  @override
  String get communitySignInToBlock => 'Войдите, чтобы заблокировать пользователя';

  @override
  String get communityBlock => 'Заблокировать';

  @override
  String communityBlockPerson(String name) {
    return 'Заблокировать: $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Заблокировать: $name?';
  }

  @override
  String get communityBlockBody => 'Книги и рецепты этого человека исчезнут из вашего Сообщества, и вы перестанете быть подписаны друг на друга. Уже сохранённые рецепты останутся в вашей библиотеке. Разблокировать можно в любое время в аккаунте.';

  @override
  String communityBlocked(String name) {
    return 'Заблокировано: $name';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name: скрыто на этом устройстве. Сохранить это в аккаунте пока не удалось, поэтому на других ваших устройствах публикации могут ещё показываться.';
  }

  @override
  String get communityUnblock => 'Разблокировать';

  @override
  String communityUnblocked(String name) {
    return 'Разблокировано: $name';
  }

  @override
  String get communityUnblockFailed => 'Не удалось разблокировать. Проверьте подключение и попробуйте снова.';

  @override
  String communityYouBlocked(String name) {
    return 'Вы заблокировали: $name';
  }

  @override
  String get communityYouBlockedBody => 'Разблокируйте, чтобы снова видеть публикации этого человека.';

  @override
  String get communityReportRecipeTitle => 'Пожаловаться на этот рецепт';

  @override
  String get communityReportSentTitle => 'Жалоба отправлена';

  @override
  String communityReportSentBody(String name) {
    return 'Спасибо. Мы скоро всё проверим. Вы также можете заблокировать автора ($name), чтобы больше не видеть его публикации.';
  }

  @override
  String get communityReportNote => 'Комментарий (необязательно)';

  @override
  String get communityReportNoteHint => 'Напишите, что не так, чтобы мы быстрее это нашли.';

  @override
  String get communityReportSend => 'Отправить жалобу';

  @override
  String get blockedPeople => 'Заблокированные';

  @override
  String get blockedPeopleIntro => 'Вы не видите, чем эти люди делятся в Сообществе.';

  @override
  String get blockedPeopleEmpty => 'Вы никого не заблокировали. Это можно сделать на странице автора или в меню любой его публикации в Сообществе.';

  @override
  String get blockedOnThisDevice => 'Пока только на этом устройстве';

  @override
  String get adminOpenAndReview => 'Открыть и проверить';

  @override
  String get adminBan => 'Забанить';

  @override
  String get adminWarn => 'Предупредить';

  @override
  String adminBanTitle(String name) {
    return 'Забанить: $name?';
  }

  @override
  String get adminBanBody => 'Человек выйдет из аккаунта на всех устройствах и не сможет войти снова. Его публикации будут скрыты в Сообществе. Отменить можно в разделе «Обработанные жалобы на аккаунты».';

  @override
  String adminWarnTitle(String name) {
    return 'Вынести предупреждение: $name?';
  }

  @override
  String get adminWarnBody => 'Жалоба будет закрыта с записью о предупреждении. Аккаунт и публикации останутся без изменений.';

  @override
  String adminBanned(String name) {
    return 'Забанено: $name';
  }

  @override
  String adminWarned(String name) {
    return 'Предупреждение записано: $name';
  }

  @override
  String get adminUnban => 'Снять бан';

  @override
  String adminUnbanned(String name) {
    return '$name: вход снова открыт';
  }

  @override
  String get adminUnbanFailed => 'Не удалось снять бан. Возможно, сервер этого пока не поддерживает.';

  @override
  String get adminHandledReports => 'Обработанные жалобы на аккаунты';

  @override
  String adminRemoveTitle(String title) {
    return 'Удалить «$title»?';
  }

  @override
  String get adminRemoveBody => 'Публикация исчезнет из Сообщества для всех. Уже сохранённые копии останутся.';

  @override
  String adminApprovedItem(String title) {
    return 'Опубликовано: «$title»';
  }

  @override
  String adminRemovedItem(String title) {
    return 'Удалено: «$title»';
  }

  @override
  String get adminLoadPartFailed => 'Часть данных не загрузилась. Обновите, чтобы попробовать снова.';

  @override
  String get adminReasonNone => 'Причина не указана';

  @override
  String get adminReasonBadText => 'Слова, которые могут быть недопустимы';

  @override
  String get adminReasonUserReport => 'Пожаловался пользователь';

  @override
  String get adminReasonUnscanned => 'Фотографии не прошли автоматическую проверку. Посмотрите их, прежде чем решать.';

  @override
  String get communityUpdateUnderReview => 'Сохранено. Изменение на проверке и появится после одобрения.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На проверке ($countString): $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'Участники сразу видят ваши изменения. Ссылка работает, пока вы её не отключите.';

  @override
  String get shareCopyExplained => 'Копия в текущем виде. Любой, у кого есть ссылка, может открыть и сохранить её в течение 24 часов. Последующие изменения в неё не попадут.';

  @override
  String get shareNotesHint => 'Выключено: ваши заметки остаются у вас. Ваша оценка никогда не передаётся.';

  @override
  String get shareTurnOff => 'Отключить';

  @override
  String get shareLiveLinkOff => 'Ссылка отключена. Те, кто уже присоединился, остаются.';

  @override
  String get shareCopyLinkOff => 'Ссылка больше не работает';

  @override
  String get shareTurnOffFailed => 'Не удалось отключить ссылку, она ещё работает. Проверьте соединение и попробуйте снова.';

  @override
  String get shareStop => 'Прекратить доступ';

  @override
  String shareStopTitle(String name) {
    return 'Прекратить доступ к «$name»?';
  }

  @override
  String get shareStopBody => 'Ссылка-приглашение перестанет работать, и остальные потеряют доступ. На ваших устройствах ничего не удалится.';

  @override
  String get shareStopFailed => 'Не удалось полностью прекратить доступ. Возможно, у кого-то он ещё есть. Проверьте соединение и попробуйте снова.';

  @override
  String shareRemovePersonTitle(String name) {
    return 'Убрать участника $name?';
  }

  @override
  String get shareRemovePersonBody => 'Этот человек потеряет доступ. Ссылка-приглашение тоже перестанет работать, чтобы по ней нельзя было вернуться. Чтобы пригласить других, создайте новую ссылку.';

  @override
  String sharePersonRemoved(String name) {
    return 'Доступ закрыт: $name';
  }

  @override
  String get shareRemoveFailed => 'Не удалось полностью закрыть доступ. Проверьте соединение и попробуйте снова.';

  @override
  String get sharePermissionFailed => 'Не удалось изменить права. Попробуйте снова.';

  @override
  String get shareLoadFailed => 'Не удалось загрузить список тех, у кого есть доступ. Проверьте соединение.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Работает ещё $countString часов',
      few: 'Работает ещё $countString часа',
      one: 'Работает ещё $countString час',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'Мои ссылки';

  @override
  String get myShareLinksEmpty => 'Сейчас нет активных ссылок. Ссылки, которыми вы делитесь, появятся здесь, и их можно отключить.';

  @override
  String get myShareLinksLive => 'Постоянные ссылки';

  @override
  String get myShareLinksCopies => 'Временные ссылки';

  @override
  String get familyLoadFailed => 'Не удалось загрузить семью. Проверьте соединение и попробуйте снова.';

  @override
  String get familyActionFailed => 'Не получилось, ничего не изменилось. Проверьте соединение и попробуйте снова.';

  @override
  String familyRemoveEnds(String name) {
    return '$name потеряет доступ к кулинарным книгам и спискам семьи, а семья потеряет доступ к общим материалам этого участника. Общая кладовая тоже станет недоступна. Код семьи изменится, и для возвращения понадобится новое приглашение.';
  }

  @override
  String get familyLeaveEnds => 'Вы потеряете доступ к кулинарным книгам и спискам семьи, а семья к вашим. Общая кладовая тоже станет недоступна. Ваши собственные рецепты останутся у вас. Чтобы вернуться, понадобится приглашение.';

  @override
  String get familyDeleteEnds => 'Все участники будут удалены. Общие кулинарные книги, списки и кладовая перестанут быть общими, а код семьи перестанет работать. Собственные рецепты останутся у каждого. Это нельзя отменить.';

  @override
  String get premiumGet => 'Купить Premium';

  @override
  String get priceBeforePay => 'Цена будет показана перед оплатой.';

  @override
  String get priceLoadAgain => 'Загрузить цену снова';

  @override
  String get purchaseNotAllowed => 'Покупки отключены на этом устройстве или в аккаунте магазина. Проверьте настройки магазина.';

  @override
  String get purchaseUnavailable => 'Магазин сейчас не может продать Premium. Попробуйте позже.';

  @override
  String get purchaseOtherAccount => 'Эта покупка принадлежит другому аккаунту Recipe Spellbook. Войдите в него, чтобы ею пользоваться.';

  @override
  String get purchaseBusy => 'Другая покупка ещё не завершена. Подождите немного.';

  @override
  String get purchaseDidNotGoThrough => 'Покупка не прошла. Попробуйте ещё раз чуть позже.';

  @override
  String get filterWithIngredients => 'С этими ингредиентами';

  @override
  String get filterWithoutIngredients => 'Без этих ингредиентов';

  @override
  String get filterAddIngredient => 'Добавить ингредиент';

  @override
  String get filterMaxTime => 'Готово не дольше чем за';

  @override
  String get filterMinRating => 'Оценка не ниже';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count звезды или больше',
      many: '$count звёзд или больше',
      few: '$count звезды или больше',
      one: '$count звезда или больше',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Только избранное';

  @override
  String get filterAllergyFree => 'Без моих аллергенов';

  @override
  String get filterSaved => 'Сохранённые фильтры';

  @override
  String get filterSave => 'Сохранить этот фильтр';

  @override
  String get filterName => 'Название фильтра';

  @override
  String filterDeleted(String name) {
    return '«$name» удалён';
  }

  @override
  String get plannerCopyDay => 'Скопировать этот день';

  @override
  String get plannerCopyWeek => 'Скопировать эту неделю';

  @override
  String get plannerCopyTo => 'Скопировать на';

  @override
  String get plannerCopyWeekTo => 'Выберите любой день нужной недели';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блюда добавлено',
      many: '$count блюд добавлено',
      few: '$count блюда добавлено',
      one: '$count блюдо добавлено',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'Эти блюда там уже запланированы';

  @override
  String get plannerSaveMenu => 'Сохранить эту неделю как меню';

  @override
  String get plannerMenus => 'Мои меню';

  @override
  String get plannerMenusEmpty => 'Меню пока нет. Сохраните удачную неделю и планируйте её снова в любое время.';

  @override
  String get plannerMenuName => 'Название меню';

  @override
  String plannerMenuSaved(String name) {
    return '«$name» сохранено в ваших меню';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '«$name» удалено';
  }

  @override
  String get plannerMenuStart => 'Первый день меню';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count блюда',
      many: '$count блюд',
      few: '$count блюда',
      one: '$count блюдо',
      zero: 'Нет блюд',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Повторять каждую неделю';

  @override
  String get plannerRepeatHowLong => 'Ещё сколько недель?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count недели',
      many: '$count недель',
      few: '$count недели',
      one: '$count неделя',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Пищевая ценность';

  @override
  String get plannerNutritionPerPerson => 'На одного человека';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing из $total блюд без данных о пищевой ценности и не учтены',
      many: '$missing из $total блюд без данных о пищевой ценности и не учтены',
      few: '$missing из $total блюд без данных о пищевой ценности и не учтены',
      one: '$missing из $total блюд без данных о пищевой ценности и не учтено',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'Ни у одного из запланированных рецептов пока нет данных о пищевой ценности. Их можно добавить на странице рецепта.';

  @override
  String get plannerNutritionWeekTotal => 'Вся неделя';

  @override
  String get plannerSendToCalendar => 'Отправить в календарь';

  @override
  String get plannerSendToCalendarHint => 'Создаёт файл календаря (.ics), который открывает любое приложение календаря. Повторная отправка обновляет те же события.';

  @override
  String get plannerThisDay => 'Этот день';

  @override
  String get plannerChooseDates => 'Выбрать даты';

  @override
  String get plannerCalendarSaved => 'Файл календаря сохранён';

  @override
  String get plannerNoMealsInDates => 'На эти даты ничего не запланировано';

  @override
  String get sharedChooseCookbookMessage => 'Выберите кулинарную книгу для того, чем вы поделились.';

  @override
  String get clipPastePrompt => 'Рецепт длинный, поэтому браузер скопировал его. Нажмите «Вставить рецепт», чтобы перенести его.';

  @override
  String get clipPasteAction => 'Вставить рецепт';

  @override
  String get clipReadPageInstead => 'Прочитать страницу';

  @override
  String get clipPasteOther => 'В буфере обмена теперь что-то другое. Сохраните рецепт из браузера ещё раз или прочитайте страницу.';

  @override
  String get translateSentToGoogle => 'Текст рецепта отправляется в Google для перевода.';

  @override
  String get translateIncludeNotes => 'Включить мои заметки';

  @override
  String get savedTranslationNote => 'Этот текст является сохранённым переводом.';

  @override
  String get backToOriginal => 'Вернуть оригинал';

  @override
  String get backToOriginalMessage => 'Рецепт получит текст, который был до перевода. Изменения, внесённые в текст после этого, будут потеряны.';

  @override
  String get backToOriginalDone => 'Оригинальный текст возвращён';

  @override
  String get bringRecipesTitle => 'Перенести мои рецепты из другого приложения';

  @override
  String get bringRecipesQuestion => 'Где сейчас ваши рецепты?';

  @override
  String get bringRecipesHaveFile => 'Файл уже есть';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook на другом устройстве';

  @override
  String get bringRecipesChooseFile => 'Выбрать файл';

  @override
  String get guideCopyLinkTitle => 'Скопируйте ссылку';

  @override
  String get guideCopyLinkDesc => 'Откройте рецепт в браузере и скопируйте адрес страницы.';

  @override
  String get guidePasteLinkTitle => 'Вставьте её здесь';

  @override
  String get guidePasteLinkDesc => 'В Recipe Spellbook нажмите +, затем Вставить.';

  @override
  String get guidesFastestBodyDesktop => 'Скопируйте адрес страницы с рецептом, нажмите +, затем Вставить.';

  @override
  String get allergyNothingFound => 'Ваши аллергены не найдены. Всегда проверяйте этикетки.';

  @override
  String get allergyNotChecked => 'Не удалось проверить этот рецепт на аллергены. Прочитайте состав и этикетки сами.';

  @override
  String get allergyPartlyChecked => 'Некоторые ингредиенты не удалось проверить.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Содержит: $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'Может содержать следы: $allergens';
  }

  @override
  String get barcodeAllergyNone => 'Ваши аллергены не указаны. На всякий случай проверьте этикетку.';

  @override
  String get barcodeAllergyUnknown => 'Нет данных об аллергенах этого продукта. Проверьте этикетку.';

  @override
  String get shoppingFavoriteAdd => 'Добавить в избранное';

  @override
  String get shoppingFavoriteRemove => 'Удалить из избранного';

  @override
  String get shoppingFavoritesEmpty => 'Отметьте товар в списке звёздочкой, и его можно будет добавить отсюда одним касанием.';

  @override
  String get shoppingRepeat => 'Повторять';

  @override
  String get shoppingRepeatNever => 'Никогда';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Каждые $count дня',
      many: 'Каждые $count дней',
      few: 'Каждые $count дня',
      one: 'Каждый $count день',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count повторяющегося товара',
      many: 'Добавлено $count повторяющихся товаров',
      few: 'Добавлено $count повторяющихся товара',
      one: 'Добавлен $count повторяющийся товар',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Заметка';

  @override
  String get sessionEndedMessage => 'Войдите снова, чтобы синхронизация продолжалась.';

  @override
  String get signOutEverywhere => 'Выйти на всех устройствах';

  @override
  String get signOutEverywhereBody => 'Будет выполнен выход на всех других телефонах, планшетах и компьютерах с вашим аккаунтом. На этом устройстве вы останетесь в аккаунте.';

  @override
  String get signOutEverywhereDone => 'На всех других ваших устройствах выполнен выход.';

  @override
  String get signOutEverywhereFailed => 'Не получилось. Проверьте подключение и попробуйте ещё раз.';

  @override
  String get accountSwitchTitle => 'Чьи это рецепты?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'На этом устройстве $count рецептов из другого аккаунта.',
      few: 'На этом устройстве $count рецепта из другого аккаунта.',
      one: 'На этом устройстве $count рецепт из другого аккаунта.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Добавить эти рецепты в этот аккаунт';

  @override
  String get accountSwitchAddDetail => 'Они станут частью ваших рецептов и будут синхронизироваться с другими устройствами.';

  @override
  String get accountSwitchSeparate => 'Хранить отдельно';

  @override
  String get accountSwitchSeparateDetail => 'У вас будет здесь своя библиотека. Ничего не удаляется: другие рецепты вернутся, когда их аккаунт войдёт снова.';

  @override
  String get syncStatusTitle => 'Состояние синхронизации';

  @override
  String get syncStatusDetail => 'Посмотрите, что сохранено в облаке, а что нет';

  @override
  String get syncStatusLast => 'Последняя синхронизация';

  @override
  String get syncStatusNever => 'Ещё не было';

  @override
  String get syncStatusAllGood => 'Всё сохранено в облаке.';

  @override
  String get syncStatusOff => 'Cloud Sync выключен. Ваши рецепты есть только на этом устройстве.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фото ещё не в облаке',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'Не удалось синхронизировать';

  @override
  String get syncRefusedIntro => 'Пока это есть только на этом устройстве. Всё остальное продолжает синхронизироваться.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Слишком длинно: $field. Сократите, и синхронизация пройдёт.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Здесь что-то не так: $field. Проверьте и сохраните рецепт ещё раз.';
  }

  @override
  String get syncRefusedTooLarge => 'Этот рецепт слишком большой для синхронизации. Сократите его или разделите на два.';

  @override
  String get syncRefusedOther => 'Сервер не принял этот рецепт. Откройте его, проверьте и сохраните ещё раз.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не принято ещё $count элементов, например покупки или запланированные блюда',
      few: 'Не приняты ещё $count элемента, например покупки или запланированные блюда',
      one: 'Не принят ещё $count элемент, например покупка или запланированное блюдо',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Автоматические резервные копии';

  @override
  String get autoBackupDetail => 'Полная копия ваших рецептов и фото, сохраняется сама';

  @override
  String get autoBackupHowOften => 'Как часто';

  @override
  String get autoBackupDaily => 'Каждый день';

  @override
  String get autoBackupWeekly => 'Каждую неделю';

  @override
  String get autoBackupKeep => 'Сколько копий хранить';

  @override
  String get autoBackupFolder => 'Папка';

  @override
  String get autoBackupInApp => 'В приложении';

  @override
  String get autoBackupInAppHint => 'Копии в приложении исчезнут при его удалении. Время от времени отправляйте одну из них, чтобы хранить в другом месте.';

  @override
  String get autoBackupChooseFolder => 'Выбрать папку';

  @override
  String get autoBackupUseApp => 'Хранить в приложении';

  @override
  String get autoBackupLast => 'Последняя копия';

  @override
  String get autoBackupNow => 'Создать копию сейчас';

  @override
  String get autoBackupRunning => 'Создание копии...';

  @override
  String get autoBackupDone => 'Копия сохранена.';

  @override
  String get autoBackupFailed => 'Не удалось сохранить копию. Прежние копии на месте.';

  @override
  String get autoBackupNoSpace => 'Недостаточно места для копии. Освободите место и попробуйте ещё раз.';

  @override
  String get autoBackupNoFolder => 'Приложение не может сохранять в эту папку. Выберите другую.';

  @override
  String get autoBackupList => 'Сохранённые копии';

  @override
  String get autoBackupRestoreTitle => 'Восстановить эту копию?';

  @override
  String get autoBackupRestoreBody => 'Рецепты, которых здесь нет, будут добавлены. Те, что здесь новее, останутся как есть. Ничего не удаляется.';

  @override
  String get safetyCopiesTitle => 'Страховочные копии';

  @override
  String get safetyCopiesDetail => 'Вернуться к состоянию до обновления, восстановления или сброса';

  @override
  String get safetyCopiesEmpty => 'Пока копий нет. Приложение само создаёт их перед обновлением, восстановлением или сбросом и хранит последние три.';

  @override
  String get safetyCopyUpgrade => 'Перед обновлением приложения';

  @override
  String get safetyCopyRestore => 'Перед восстановлением';

  @override
  String get safetyCopyReset => 'Перед удалением данных с устройства';

  @override
  String get safetyCopyGoBack => 'Перед возвратом к копии';

  @override
  String get safetyCopyUse => 'Вернуться';

  @override
  String get safetyCopyUseTitle => 'Вернуться к этой копии?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Рецепты вернутся к состоянию на $date. Нынешнее состояние тоже сохранится как копия, так что это можно отменить.';
  }

  @override
  String get safetyCopyUsed => 'Готово. Ваши рецепты вернулись.';

  @override
  String get safetyCopyFailed => 'Не удалось использовать эту копию. Ничего не изменилось.';

  @override
  String get trashRecipesHeading => 'Рецепты';

  @override
  String trashCookbookDelete(String name) {
    return 'Удалить «$name» и все рецепты в нём навсегда? Это нельзя отменить.';
  }

  @override
  String get resetSaving => 'Сначала сохраняем всё в облаке...';

  @override
  String get resetNotSaved => 'Не всё удалось сохранить в облаке. То, что есть только на этом устройстве, пропадёт.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось восстановить $count фото.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'На устройстве недостаточно места, поэтому ничего не импортировано. Освободите место и попробуйте ещё раз.';

  @override
  String get restoreAlreadyHere => 'Всё из этой резервной копии уже есть здесь.';

  @override
  String get errorTryAgainHint => 'Попробуйте ещё раз.';

  @override
  String get errorDeviceFull => 'На этом устройстве недостаточно места. Освободите место и попробуйте ещё раз.';

  @override
  String get communityPublishTooLarge => 'В этой кулинарной книге слишком много фотографий для публикации. Уберите часть и попробуйте ещё раз.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Не удалось прочитать $count рецептов из этого файла, их нет в списке.',
      few: 'Не удалось прочитать $count рецепта из этого файла, их нет в списке.',
      one: 'Не удалось прочитать $count рецепт из этого файла, его нет в списке.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Снимите отметку с тех, которые не нужно импортировать.';

  @override
  String aiKeepCount(int count, int total) {
    return 'Будет импортировано: $count из $total.';
  }

  @override
  String get aiNothingSelected => 'Ничего не выбрано';

  @override
  String get aiHidePrompt => 'Скрыть запрос';

  @override
  String get aiViewPrompt => 'Показать запрос';

  @override
  String aiIncludeRecipe(String title) {
    return 'Импортировать: $title';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return 'Не импортировать: $title';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'По умолчанию: $system';
  }

  @override
  String get unitsDefaultOriginal => 'По умолчанию: всегда как в рецепте';

  @override
  String get unitsChangeDefault => 'Изменить в настройках';

  @override
  String exampleValue(String example) {
    return 'напр. $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта перемещено в \"$name\"',
      many: '$count рецептов перемещено в \"$name\"',
      few: '$count рецепта перемещено в \"$name\"',
      one: '$count рецепт перемещён в \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count рецепта скопировано в \"$name\"',
      many: '$count рецептов скопировано в \"$name\"',
      few: '$count рецепта скопировано в \"$name\"',
      one: '$count рецепт скопирован в \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'По важности';

  @override
  String get listGenPickAll => 'Выберите рецепт для каждого ингредиента';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Учитываются только первые рецепты (не больше $count). Некоторых связанных рецептов может не быть.';
  }

  @override
  String get listGenLinksTooDeep => 'Эти рецепты связаны на многих уровнях. Некоторых может не быть.';

  @override
  String get storeListTitle => 'Список покупок Recipe Spellbook';

  @override
  String storeCreatingList(String store) {
    return 'Создаём список в $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'Клетчатки ($grams г) слишком много. Обычно в рецепте всего от 5 до 30 г.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'Сахара ($sugar г) больше, чем всех углеводов ($carbs г). Проверьте, как подобраны ингредиенты.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Белка ($grams г) необычно много. Проверьте, как подобраны ингредиенты.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'Калории не сходятся с белками, углеводами и жирами. Ожидалось около $calories ккал.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'Жира ($grams г) многовато. Проверьте количество масла.';
  }

  @override
  String importedFromSource(String source) {
    return 'Импортировано: $source';
  }

  @override
  String get importedFromWeb => 'Импортировано из интернета';

  @override
  String get platformWeb => 'сайт';

  @override
  String get backupCollecting => 'Собираем данные...';

  @override
  String backupDownloadingPhotos(int count) {
    return 'Скачиваем фото: $count...';
  }

  @override
  String get backupWriting => 'Записываем данные...';

  @override
  String get backupCompressing => 'Сжимаем...';

  @override
  String backupWritingPhotos(int count) {
    return 'Записываем копию, фото: $count...';
  }

  @override
  String get exportSaveRecipes => 'Сохранить рецепты';

  @override
  String get exportSaveBackup => 'Сохранить полную копию';

  @override
  String get exportSubject => 'Экспорт из Recipe Spellbook';

  @override
  String get backupSubject => 'Полная копия Recipe Spellbook';

  @override
  String get importedCookbookName => 'Импортированная книга';

  @override
  String nameImported(String name) {
    return '$name (импорт)';
  }

  @override
  String nameCopy(String name) {
    return '$name (копия)';
  }

  @override
  String get communityAnonymousChef => 'Анонимный повар';

  @override
  String get untitled => 'Без названия';

  @override
  String recipeRestingNote(String time) {
    return 'Отдых или охлаждение: $time';
  }

  @override
  String get shareSomeone => 'Кто-то';

  @override
  String get cookbookMember => 'Участник';

  @override
  String guidePictureLabel(String title) {
    return 'Снимок экрана: $title';
  }
}
