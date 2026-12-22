// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get plannerPrevWeek => 'Previous week';

  @override
  String get convertToSection => 'Convert to section';

  @override
  String get convertToStep => 'Convert to step';

  @override
  String get addSection => 'Add section';

  @override
  String get sectionLabel => 'Section';

  @override
  String stepsSectionsCount(int steps, int sections) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '1 step',
    );
    String _temp1 = intl.Intl.pluralLogic(
      sections,
      locale: localeName,
      other: '$sections sections',
      one: '1 section',
    );
    return '$_temp0, $_temp1';
  }

  @override
  String get appTitle => 'Recipe Spellbook';

  @override
  String get navHome => 'Home';

  @override
  String get navCookbooks => 'Cookbooks';

  @override
  String get navPlanner => 'Planner';

  @override
  String get navShopping => 'Shopping';

  @override
  String get navSettings => 'Settings';

  @override
  String get homeGreeting => 'Welcome back!';

  @override
  String get homeQuickAccess => 'Quick Access';

  @override
  String get homeMealPlan => 'Today\'s Meals';

  @override
  String get homePinnedRecipes => 'Pinned Recipes';

  @override
  String get homeRecentRecipes => 'Recently viewed';

  @override
  String get homeNoMealsPlanned => 'No meals planned for today';

  @override
  String get homeNoPinnedRecipes => 'No pinned recipes yet';

  @override
  String get homeNoRecentRecipes => 'No recent recipes';

  @override
  String get recipesTitle => 'Recipes';

  @override
  String get recipesEmpty => 'No recipes yet';

  @override
  String get recipesEmptySubtitle => 'Add your first recipe to get started';

  @override
  String get recipeAdd => 'Add recipe';

  @override
  String get recipeEdit => 'Edit recipe';

  @override
  String get recipeDelete => 'Delete Recipe';

  @override
  String get recipeDeleteConfirm => 'Are you sure you want to delete this recipe?';

  @override
  String get recipeFavorite => 'Add to favorites';

  @override
  String get recipeUnfavorite => 'Remove from favorites';

  @override
  String get recipePin => 'Pin recipe';

  @override
  String get recipeUnpin => 'Unpin recipe';

  @override
  String get recipeShare => 'Share recipe';

  @override
  String get recipePrint => 'Print recipe';

  @override
  String get recipeDuplicate => 'Duplicate recipe';

  @override
  String get recipeAddToMealPlan => 'Add to meal plan';

  @override
  String get recipeAddToShoppingList => 'Add to shopping list';

  @override
  String get recipeStartCooking => 'Start Cooking';

  @override
  String get recipeFieldTitle => 'Title';

  @override
  String get recipeFieldDescription => 'Description';

  @override
  String get recipeFieldIngredients => 'Ingredients';

  @override
  String get recipeFieldInstructions => 'Instructions';

  @override
  String get recipeFieldNotes => 'Notes';

  @override
  String get notesTitle => 'Notes';

  @override
  String get recipeFieldServings => 'Servings';

  @override
  String get recipeFieldPrepTime => 'Prep Time';

  @override
  String get recipeFieldCookTime => 'Cook Time';

  @override
  String get recipeFieldTotalTime => 'Total Time';

  @override
  String get recipeFieldSource => 'Source';

  @override
  String get recipeFieldCourse => 'Course';

  @override
  String get recipeFieldCategory => 'Category';

  @override
  String get recipeFieldTags => 'Tags';

  @override
  String get recipeFieldRating => 'Rating';

  @override
  String get ratingCommon => 'Common';

  @override
  String get ratingUncommon => 'Uncommon';

  @override
  String get ratingRare => 'Rare';

  @override
  String get ratingEpic => 'Epic';

  @override
  String get ratingLegendary => 'Legendary';

  @override
  String get ratingUnrated => 'Unrated';

  @override
  String get minutesAbbrev => 'min';

  @override
  String get hoursAbbrev => 'hr';

  @override
  String get servingsUnit => 'servings';

  @override
  String get ingredientsTitle => 'Ingredients';

  @override
  String get ingredientsEmpty => 'No ingredients added';

  @override
  String get ingredientAdd => 'Add ingredient';

  @override
  String get ingredientPlaceholder => 'e.g., 2 cups flour';

  @override
  String get instructionsTitle => 'Instructions';

  @override
  String get instructionsEmpty => 'No instructions added';

  @override
  String get instructionAdd => 'Add step';

  @override
  String get instructionPlaceholder => 'Describe this step...';

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get cookbooksTitle => 'Cookbooks';

  @override
  String get cookbooksEmpty => 'No cookbooks yet';

  @override
  String get cookbookAdd => 'New cookbook';

  @override
  String get isbnScreenTitle => 'Add a cookbook by barcode';

  @override
  String get isbnAddFromBarcode => 'Add a printed cookbook';

  @override
  String get isbnAddFromBarcodeSubtitle => 'Add a printed cookbook from its ISBN';

  @override
  String get isbnCreateBlank => 'Create a new cookbook';

  @override
  String get isbnCreateBlankSubtitle => 'Start an empty collection';

  @override
  String get isbnPointCamera => 'Point your camera at the barcode on the back cover';

  @override
  String get isbnTypeLabel => 'ISBN';

  @override
  String get isbnTypeHint => '978-0-00-000000-0';

  @override
  String get isbnTypeHelp => 'Or type the ISBN printed above the barcode';

  @override
  String get isbnLookUp => 'Look up';

  @override
  String get isbnInvalid => 'That doesn\'t look like a valid ISBN. Check the 10 or 13 digits and try again.';

  @override
  String get isbnLookingUp => 'Looking up the book…';

  @override
  String get isbnNotFound => 'We couldn\'t find this book in the catalogues. Fill in the details and we\'ll add it anyway.';

  @override
  String get isbnTitleLabel => 'Title';

  @override
  String get isbnAuthorLabel => 'Author';

  @override
  String get isbnAddToLibrary => 'Add to my cookbooks';

  @override
  String get isbnScanAnother => 'Scan another book';

  @override
  String get isbnAlreadyAdded => 'This book is already in your cookbooks.';

  @override
  String get isbnOpenCookbook => 'Open cookbook';

  @override
  String get isbnAddedTitle => 'Added to your cookbooks';

  @override
  String get isbnAddedBody => 'Now add the recipes you cook from it.';

  @override
  String get isbnAddRecipes => 'Add recipes from this book';

  @override
  String isbnPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'pages',
      one: 'page',
    );
    return '$count $_temp0';
  }

  @override
  String get isbnScanBookDetected => 'That\'s a book barcode. Opening the cookbook scanner.';

  @override
  String get isbnCameraUnavailable => 'Camera unavailable. You can still type the ISBN below.';

  @override
  String get bookScanAction => 'Scan pages';

  @override
  String get bookScanFromBook => 'Scan pages from this book';

  @override
  String get bookScanIntroTitle => 'Scan pages from this book';

  @override
  String bookScanIntroBody(String book) {
    return 'Photograph the recipe pages one after another. They are read on this device and each recipe is filed under $book.';
  }

  @override
  String get bookScanTipLightTitle => 'Flat page, good light';

  @override
  String get bookScanTipLightBody => 'Shadows and curled pages are harder to read.';

  @override
  String get bookScanTipOrderTitle => 'One page after another';

  @override
  String get bookScanTipOrderBody => 'A recipe that runs onto the next page is joined up for you.';

  @override
  String get bookScanTipPagesTitle => 'Page numbers are kept';

  @override
  String get bookScanTipPagesBody => 'Each recipe is saved with the page it came from.';

  @override
  String get bookScanStart => 'Start scanning';

  @override
  String get bookScanChoosePhotos => 'Choose photos instead';

  @override
  String get bookScanChoosePhotosShort => 'Choose photos';

  @override
  String get bookScanTile => 'Book pages';

  @override
  String get bookScanMoreSubtitle => 'Turn printed cookbook pages into recipes';

  @override
  String get bookScanPrivacy => 'Pages are read on this device. Nothing is uploaded.';

  @override
  String get bookScanPrivacySynced => 'Pages are read on this device. The recipes you add are synced with their pictures.';

  @override
  String get bookScanCameraDenied => 'Camera access is off for Recipe Spellbook. Turn it on in Settings, or choose photos you already took.';

  @override
  String get bookScanScannerFailed => 'The scanner could not be opened. You can still choose photos you already took.';

  @override
  String bookScanLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'An earlier scan was interrupted. Its $count pages are still on this device.',
      one: 'An earlier scan was interrupted. Its page is still on this device.',
    );
    return '$_temp0';
  }

  @override
  String bookScanReadLostPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Read $count pages',
      one: 'Read 1 page',
    );
    return '$_temp0';
  }

  @override
  String get bookScanReadOnly => 'You can only view this cookbook, so recipes cannot be added to it.';

  @override
  String get bookScanReadingTitle => 'Reading your pages';

  @override
  String bookScanReadingProgress(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get bookScanFindingRecipes => 'Finding the recipes';

  @override
  String bookScanFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Found $count recipes',
      one: 'Found 1 recipe',
      zero: 'No recipes found',
    );
    return '$_temp0';
  }

  @override
  String bookScanPageCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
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
  String get bookScanNoPageNumbers => 'No page numbers found';

  @override
  String get bookScanSetPageNumbers => 'Set page numbers';

  @override
  String get bookScanChangePageNumbers => 'Page numbers';

  @override
  String get bookScanPageNumbersTitle => 'Page numbers';

  @override
  String get bookScanFirstPageLabel => 'First page';

  @override
  String get bookScanFirstPageHelp => 'The number printed on the first page you scanned. The rest follow in order.';

  @override
  String bookScanIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
      zero: 'No ingredients',
    );
    return '$_temp0';
  }

  @override
  String bookScanStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
      zero: 'No steps',
    );
    return '$_temp0';
  }

  @override
  String get bookScanIssueTitle => 'Needs a title';

  @override
  String get bookScanIssueIngredients => 'No ingredients found';

  @override
  String get bookScanIssueSteps => 'No steps found';

  @override
  String get bookScanDuplicate => 'Already in this book';

  @override
  String get bookScanUntitled => 'Untitled recipe';

  @override
  String get bookScanMergeNext => 'Merge with next';

  @override
  String get bookScanSplit => 'Split in two';

  @override
  String get bookScanDiscarded => 'Recipe discarded';

  @override
  String get bookScanMerged => 'Recipes merged';

  @override
  String get bookScanSplitHelp => 'Tap the line where the second recipe starts.';

  @override
  String get bookScanSplitEditedNote => 'Both halves are read again from the page, so your edits to this recipe will be replaced.';

  @override
  String get bookScanSplitFailed => 'That line cannot start a second recipe.';

  @override
  String bookScanAddAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count recipes',
      one: 'Add 1 recipe',
    );
    return '$_temp0';
  }

  @override
  String bookScanAdding(int current, int total) {
    return 'Adding $current of $total';
  }

  @override
  String bookScanAdded(int count, String book) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count recipes to $book',
      one: 'Added 1 recipe to $book',
    );
    return '$_temp0';
  }

  @override
  String bookScanAddFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes could not be added',
      one: '1 recipe could not be added',
    );
    return '$_temp0';
  }

  @override
  String get bookScanChooseCookbookTitle => 'Choose a cookbook';

  @override
  String get bookScanChooseCookbook => 'Choose the cookbook the scanned recipes should go to.';

  @override
  String get bookScanNoCookbook => 'There is no cookbook that recipes can be added to.';

  @override
  String bookScanCookbookGoneChoose(String book) {
    return '$book is no longer on this device. Choose the cookbook these recipes should go to.';
  }

  @override
  String bookScanCookbookGone(String book) {
    return '$book is no longer on this device, and there is no other cookbook to add these recipes to.';
  }

  @override
  String get bookScanMore => 'Scan more pages';

  @override
  String get bookScanEmptyTitle => 'No recipes found';

  @override
  String get bookScanEmptyBody => 'The pages were read, but none of them looked like a recipe. Try again with the whole page in the photo.';

  @override
  String get bookScanNothingReadTitle => 'Nothing could be read';

  @override
  String bookScanNothingReadBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'None of the $count pages could be read. Try again in good light, with the whole page in the photo.',
      one: 'The page could not be read. Try again in good light, with the whole page in the photo.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanNothingLeftTitle => 'Nothing left to add';

  @override
  String get bookScanNothingLeftBody => 'Every recipe that was found has been added or discarded. Scan more pages, or go back.';

  @override
  String get bookScanTryAgain => 'Scan again';

  @override
  String bookScanUnreadPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages could not be read. Scan them again to add what is missing.',
      one: '1 page could not be read. Scan it again to add what is missing.',
    );
    return '$_temp0';
  }

  @override
  String bookScanUnreadPhotos(int count, String photos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Photos $photos could not be read. Scan those pages again to add what is missing.',
      one: 'Photo $photos could not be read. Scan that page again to add what is missing.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanDiscardTitle => 'Discard this scan?';

  @override
  String bookScanDiscardBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The $count recipes that were found will not be added.',
      one: 'The recipe that was found will not be added.',
    );
    return '$_temp0';
  }

  @override
  String get bookScanKeepReviewing => 'Keep reviewing';

  @override
  String get bookScanEditTitle => 'Edit recipe';

  @override
  String get bookScanFieldPage => 'Page';

  @override
  String get bookScanFieldSteps => 'Steps';

  @override
  String get bookScanIngredientsHelp => 'One per line. End a line with a colon to make it a heading.';

  @override
  String get bookScanStepsHelp => 'One step per line.';

  @override
  String get bookScanViewPage => 'View the page';

  @override
  String bookScanPageOf(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get bookScanOptions => 'More options';

  @override
  String get recipeSourceOpen => 'Open the source';

  @override
  String get cookbookEdit => 'Edit Cookbook';

  @override
  String get cookbookDelete => 'Delete cookbook';

  @override
  String get cookbookDeleteConfirm => 'Delete this cookbook and all its recipes?';

  @override
  String cookbookRecipeCount(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recipes',
      one: '1 recipe',
      zero: 'No recipes',
    );
    return '$_temp0';
  }

  @override
  String get shoppingDeli => 'Deli';

  @override
  String get shoppingCannedGoods => 'Canned Goods & Soups';

  @override
  String get shoppingCondiments => 'Condiments & Sauces';

  @override
  String get shoppingGrainsAndPasta => 'Grains, Pasta & Rice';

  @override
  String get shoppingCookingAndBaking => 'Cooking & Baking';

  @override
  String get shoppingBreakfastCereal => 'Breakfast & Cereal';

  @override
  String get shoppingBeerWineSpirits => 'Beer, Wine & Spirits';

  @override
  String get shoppingBaby => 'Baby';

  @override
  String get shoppingPet => 'Pet';

  @override
  String get shoppingHousehold => 'Household';

  @override
  String get shoppingPersonalCare => 'Personal Care';

  @override
  String get plannerTitle => 'Meal planner';

  @override
  String get plannerEmpty => 'No meals planned';

  @override
  String get plannerEmptySubtitle => 'Tap + to add a meal for this day';

  @override
  String get plannerAddMeal => 'Add meal';

  @override
  String get plannerToday => 'Today';

  @override
  String get plannerThisWeek => 'This Week';

  @override
  String get plannerBreakfast => 'Breakfast';

  @override
  String get plannerLunch => 'Lunch';

  @override
  String get plannerDinner => 'Dinner';

  @override
  String get plannerSnack => 'Snack';

  @override
  String get shoppingTitle => 'Shopping list';

  @override
  String get addFirstItem => 'Add your first item';

  @override
  String get addAMeal => 'Add a meal';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get shoppingEmpty => 'Your list is empty';

  @override
  String get shoppingEmptySubtitle => 'Add items or import from recipes';

  @override
  String get shoppingAddItem => 'Add item...';

  @override
  String get shoppingCheckedItems => 'Checked Items';

  @override
  String get shoppingClearChecked => 'Clear checked items';

  @override
  String get shoppingClearAll => 'Clear all items';

  @override
  String get shoppingCategories => 'Shopping categories';

  @override
  String get shoppingUncategorized => 'Uncategorized';

  @override
  String shoppingItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get shoppingSharedLabel => 'Shared';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get settingsThemeMode => 'Theme mode';

  @override
  String get settingsThemeModeSystem => 'System';

  @override
  String get settingsThemeModeLight => 'Light';

  @override
  String get settingsThemeModeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsMeasurements => 'Units';

  @override
  String get settingsMeasurementsUS => 'US (cups, oz)';

  @override
  String get settingsMeasurementsMetric => 'Metric (ml, g)';

  @override
  String get settingsKitchenBuddy => 'Kitchen Buddy';

  @override
  String get settingsKitchenBuddySubtitle => 'A cute chef companion you dress up with coins';

  @override
  String get settingsRecipes => 'Recipes';

  @override
  String get settingsManageCourses => 'Manage courses';

  @override
  String get settingsManageCategories => 'Manage categories';

  @override
  String get settingsManageTags => 'Manage tags';

  @override
  String get settingsData => 'Data';

  @override
  String get settingsExport => 'Export data';

  @override
  String get settingsExportSubtitle => 'Backup your recipes';

  @override
  String get settingsImport => 'Import data';

  @override
  String get settingsImportSubtitle => 'Restore from backup';

  @override
  String get settingsImportFromApps => 'Import from Other Apps';

  @override
  String get settingsImportFromAppsSubtitle => 'Paprika, Crouton, Mela & more';

  @override
  String get settingsAbout => 'About';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get settingsPrivacy => 'Privacy Policy';

  @override
  String get settingsTerms => 'Terms of Service';

  @override
  String get settingsFeedback => 'Send Feedback';

  @override
  String get importTitle => 'Import';

  @override
  String get importCreate => 'Create';

  @override
  String get importCreateSubtitle => 'Write your own recipe';

  @override
  String get importSubtitle => 'From URL, image, or file';

  @override
  String get importChooseMethod => 'How would you like to add your recipe?';

  @override
  String get importProgress => 'Importing recipe...';

  @override
  String get importFromURL => 'From URL';

  @override
  String get importFromImage => 'From Image';

  @override
  String get importFromFile => 'Import from file';

  @override
  String get importFromText => 'Import from text';

  @override
  String get importProcessing => 'Processing...';

  @override
  String get importSuccess => 'Recipe imported successfully';

  @override
  String get importError => 'Failed to import recipe';

  @override
  String get importBulkTitle => 'Import Recipes';

  @override
  String importBulkFound(int count) {
    return 'Found $count recipes';
  }

  @override
  String get importBulkImportAll => 'Import All';

  @override
  String get importBulkImportFirst => 'Import First';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search recipes...';

  @override
  String get searchNoResults => 'No recipes found';

  @override
  String get searchFilters => 'Filters';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionAdd => 'Add';

  @override
  String get actionDone => 'Done';

  @override
  String get actionClose => 'Close';

  @override
  String get actionConfirm => 'Confirm';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionRetry => 'Retry';

  @override
  String get actionCopy => 'Copy';

  @override
  String get actionPaste => 'Paste';

  @override
  String get actionOk => 'OK';

  @override
  String get actionShare => 'Share';

  @override
  String get actionClear => 'Clear';

  @override
  String get errorGeneric => 'Something went wrong';

  @override
  String get errorNetwork => 'Network error. Please check your connection.';

  @override
  String get errorNotFound => 'Not found';

  @override
  String get errorInvalidURL => 'Invalid URL';

  @override
  String get successSaved => 'Saved successfully';

  @override
  String get successDeleted => 'Deleted successfully';

  @override
  String get successCopied => 'Copied to clipboard';

  @override
  String get confirmDeleteTitle => 'Confirm Delete';

  @override
  String get confirmDeleteMessage => 'This action cannot be undone.';

  @override
  String get emptyStateTitle => 'Nothing here yet';

  @override
  String get emptyStateSubtitle => 'Get started by adding your first item';

  @override
  String get dateToday => 'Today';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String timeMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'minutes',
      one: 'minute',
    );
    return '$count $_temp0';
  }

  @override
  String timeHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'hours',
      one: 'hour',
    );
    return '$count $_temp0';
  }

  @override
  String get trashTitle => 'Trash';

  @override
  String get trashEmpty => 'Trash is empty';

  @override
  String get trashEmptySubtitle => 'Deleted recipes will appear here for 30 days';

  @override
  String get trashRestore => 'Restore';

  @override
  String get trashRestored => 'restored';

  @override
  String get trashDeletePermanently => 'Delete permanently';

  @override
  String get trashEmptyTrash => 'Empty trash';

  @override
  String get trashEmptyConfirm => 'This will permanently delete all recipes in the trash. This action cannot be undone.';

  @override
  String get trashEmptied => 'Trash emptied';

  @override
  String get trashDeleted => 'Deleted';

  @override
  String get trashDeletedToday => 'Deleted today';

  @override
  String get trashDeletedYesterday => 'Deleted yesterday';

  @override
  String trashDeletedDaysAgo(int days) {
    return 'Deleted $days days ago';
  }

  @override
  String get trashExpiresToday => 'Expires today';

  @override
  String trashDaysLeft(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$days $_temp0 left';
  }

  @override
  String get cookingModeTitle => 'Cooking Mode';

  @override
  String get cookingSetTimer => 'Set timer';

  @override
  String get cookingTimerDone => 'Timer done!';

  @override
  String get cookingTimerFinished => 'Your timer has finished.';

  @override
  String get cookingExitTitle => 'Exit Cooking Mode?';

  @override
  String get cookingExitMessage => 'Your progress will be lost.';

  @override
  String get cookingExit => 'Exit';

  @override
  String get cookingFinish => 'Finish';

  @override
  String get taxonomyAddCourse => 'Add course';

  @override
  String get taxonomyEditCourse => 'Edit course';

  @override
  String get taxonomyDeleteCourse => 'Delete course?';

  @override
  String get taxonomyAddCategory => 'Add category';

  @override
  String get taxonomyEditCategory => 'Edit category';

  @override
  String get taxonomyDeleteCategory => 'Delete category?';

  @override
  String get taxonomyBuiltIn => 'Built-in';

  @override
  String get taxonomyCustom => 'Custom';

  @override
  String get taxonomyRestoreDefaults => 'Restore defaults';

  @override
  String get taxonomyDefaultsRestored => 'Custom items deleted, defaults restored';

  @override
  String get taxonomyCourseName => 'Course name';

  @override
  String get taxonomyCourseNameHint => 'e.g., Brunch, Appetizer';

  @override
  String get taxonomyCategoryName => 'Category name';

  @override
  String get taxonomyCategoryNameHint => 'e.g., Gluten-Free, Low-Carb';

  @override
  String get taxonomyEmojiHint => 'Tap the emoji field to change it';

  @override
  String taxonomyDeleteCourseMessage(String name) {
    return 'Delete \"$name\"? Recipes using this course will become uncategorized.';
  }

  @override
  String taxonomyDeleteCategoryMessage(String name) {
    return 'Delete \"$name\"? Recipes using this category will become uncategorized.';
  }

  @override
  String get settingsQuickAccess => 'Quick access';

  @override
  String get settingsPlaceholders => 'Image Placeholders';

  @override
  String get actionView => 'View';

  @override
  String get browseViewAll => 'View all recipes';

  @override
  String browseRecipesTotal(int count) {
    return '$count recipes total';
  }

  @override
  String get browseCourses => 'Courses';

  @override
  String get browseCategories => 'Categories';

  @override
  String get browseNoCourse => 'No course';

  @override
  String get browseUncategorized => 'Uncategorized';

  @override
  String get favoritesTitle => 'Favorites';

  @override
  String get favoritesEmpty => 'No favorite recipes yet';

  @override
  String get favoritesEmptySubtitle => 'Tap the star on any recipe to add it here';

  @override
  String get favoritesRemoved => 'Removed from favorites';

  @override
  String get recentTitle => 'Recently viewed';

  @override
  String get recentEmpty => 'No recently viewed recipes';

  @override
  String get recentEmptySubtitle => 'Recipes you view will appear here';

  @override
  String get recentJustNow => 'Just now';

  @override
  String recentMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String recentHoursAgo(int count) {
    return '$count hours ago';
  }

  @override
  String get recentYesterday => 'Yesterday';

  @override
  String recentDaysAgo(int count) {
    return '$count days ago';
  }

  @override
  String get importFromUrl => 'Import from URL';

  @override
  String get importUrlHint => 'Recipe URL';

  @override
  String get importUrlPlaceholder => 'https://example.com/recipe';

  @override
  String get importFetch => 'Fetch Recipe';

  @override
  String get importFetching => 'Fetching...';

  @override
  String get importPreview => 'Preview';

  @override
  String get importRecipeFound => 'Recipe found!';

  @override
  String get importReviewSave => 'Review & Save';

  @override
  String get importEditBeforeSave => 'You can edit the recipe before saving';

  @override
  String get importSupportedSites => 'Supported Sites';

  @override
  String get importSupportedSitesInfo => 'Works with most recipe sites including AllRecipes, Food Network, Tasty, BBC Good Food, Epicurious, Serious Eats, Bon Appétit, and many more!';

  @override
  String get importFromScan => 'Scan Recipe';

  @override
  String get importFromPdf => 'Import from PDF';

  @override
  String get cookbookNew => 'New cookbook';

  @override
  String get cookbookNameLabel => 'Cookbook name';

  @override
  String get cookbookNameHint => 'e.g., Family Favorites';

  @override
  String get cookbookDescLabel => 'Description';

  @override
  String get cookbookDescHint => 'A collection of recipes...';

  @override
  String get cookbookAddCover => 'Add Cover';

  @override
  String get cookbookTapToAdd => 'Tap to add cover image';

  @override
  String get cookbookDeleteTitle => 'Delete Cookbook?';

  @override
  String cookbookDeleteMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They',
      one: 'It',
    );
    return 'This cookbook contains $count $_temp0. $_temp1 will be moved to trash.';
  }

  @override
  String get cookbookCannotDelete => 'Cannot delete your only cookbook';

  @override
  String get fontSizeTitle => 'Text size';

  @override
  String get fontSizeReset => 'Reset to Default';

  @override
  String get fontSizeSmaller => 'Smaller text';

  @override
  String get fontSizeLarger => 'Larger text';

  @override
  String get defaultCookbookName => 'My Recipes';

  @override
  String get defaultCookbookDescription => 'Your personal recipe collection';

  @override
  String get defaultShoppingListName => 'Shopping list';

  @override
  String get courseBreakfast => 'Breakfast';

  @override
  String get courseLunch => 'Lunch';

  @override
  String get courseDinner => 'Dinner';

  @override
  String get courseAppetizer => 'Appetizer';

  @override
  String get courseSoup => 'Soup';

  @override
  String get courseSalad => 'Salad';

  @override
  String get courseMain => 'Main Course';

  @override
  String get courseSide => 'Side Dish';

  @override
  String get courseDessert => 'Dessert';

  @override
  String get courseSnack => 'Snack';

  @override
  String get courseBeverage => 'Beverage';

  @override
  String get categoryQuick => 'Quick & Easy';

  @override
  String get categoryHealthy => 'Healthy';

  @override
  String get categoryComfort => 'Comfort Food';

  @override
  String get categoryVegetarian => 'Vegetarian';

  @override
  String get categoryVegan => 'Vegan';

  @override
  String get categoryGlutenFree => 'Gluten-Free';

  @override
  String get categoryDairyFree => 'Dairy-Free';

  @override
  String get categoryLowCarb => 'Low Carb';

  @override
  String get categorySpicy => 'Spicy';

  @override
  String get categoryFamilyFriendly => 'Family Friendly';

  @override
  String get categoryParty => 'Party';

  @override
  String get categoryHoliday => 'Holiday';

  @override
  String get categoryBbq => 'BBQ & Grill';

  @override
  String get categoryBaking => 'Baking';

  @override
  String get shoppingProduce => 'Produce';

  @override
  String get shoppingDairy => 'Dairy & Eggs';

  @override
  String get shoppingMeat => 'Meat & Poultry';

  @override
  String get shoppingSeafood => 'Seafood';

  @override
  String get shoppingBakery => 'Bakery';

  @override
  String get shoppingFrozen => 'Frozen';

  @override
  String get shoppingPantry => 'Pantry';

  @override
  String get shoppingSpices => 'Spices & Seasonings';

  @override
  String get shoppingBeverages => 'Beverages';

  @override
  String get shoppingSnacks => 'Snacks';

  @override
  String get shoppingInternational => 'International';

  @override
  String get shoppingOther => 'Other';

  @override
  String get unitCup => 'cup';

  @override
  String get unitCups => 'cups';

  @override
  String get unitTablespoon => 'tablespoon';

  @override
  String get unitTablespoonAbbrev => 'tbsp';

  @override
  String get unitTeaspoon => 'teaspoon';

  @override
  String get unitTeaspoonAbbrev => 'tsp';

  @override
  String get unitFluidOunce => 'fluid ounce';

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
  String get unitOunce => 'ounce';

  @override
  String get unitOunceAbbrev => 'oz';

  @override
  String get unitPound => 'pound';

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
  String get unitPinch => 'pinch';

  @override
  String get unitDash => 'dash';

  @override
  String get unitClove => 'clove';

  @override
  String get unitCloves => 'cloves';

  @override
  String get unitHead => 'head';

  @override
  String get unitBunch => 'bunch';

  @override
  String get unitCan => 'can';

  @override
  String get unitPackage => 'package';

  @override
  String get unitSlice => 'slice';

  @override
  String get unitSlices => 'slices';

  @override
  String get unitPiece => 'piece';

  @override
  String get unitPieces => 'pieces';

  @override
  String get unitWhole => 'whole';

  @override
  String get unitLarge => 'large';

  @override
  String get unitMedium => 'medium';

  @override
  String get unitSmall => 'small';

  @override
  String get unitFahrenheit => '°F';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitInch => 'inch';

  @override
  String get unitInches => 'inches';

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
  String get convertUnitsTitle => 'Convert units';

  @override
  String get convertMetricToImperial => 'Metric → Imperial';

  @override
  String get convertMetricToImperialDesc => 'ml → fl oz, g → oz, kg → lb';

  @override
  String get convertImperialToMetric => 'Imperial → Metric';

  @override
  String get convertImperialToMetricDesc => 'cups → ml, oz → g, tsp → ml';

  @override
  String get convertResetToOriginal => 'Reset to original';

  @override
  String get settingsRecipeLayout => 'Recipe Layout';

  @override
  String get settingsRecipeLayoutDescription => 'Choose how ingredients and instructions are displayed';

  @override
  String get settingsRecipeDisplay => 'Recipe Display';

  @override
  String get layoutStacked => 'Stacked';

  @override
  String get layoutStackedDescription => 'Show all content in a scrollable list';

  @override
  String get layoutTabbed => 'Tabbed';

  @override
  String get layoutTabbedDescription => 'Swipe between ingredients and instructions';

  @override
  String get recipeSwipeHint => 'Swipe to switch sections';

  @override
  String get recipeIngredients => 'Ingredients';

  @override
  String get recipeInstructions => 'Instructions';

  @override
  String get dateNextWeek => 'Next week';

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes ago',
      one: '1 minute ago',
    );
    return '$_temp0';
  }

  @override
  String timeHoursAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String timeDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String timeWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks ago',
      one: '1 week ago',
    );
    return '$_temp0';
  }

  @override
  String timeMonthsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months ago',
      one: '1 month ago',
    );
    return '$_temp0';
  }

  @override
  String timeYearsAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years ago',
      one: '1 year ago',
    );
    return '$_temp0';
  }

  @override
  String timeInMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return 'in $_temp0';
  }

  @override
  String timeInHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return 'in $_temp0';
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
      other: '$count hrs',
      one: '1 hr',
    );
    return '$_temp0';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours hr $minutes min';
  }

  @override
  String countRecipes(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString recipes',
      one: '1 recipe',
      zero: 'No recipes',
    );
    return '$_temp0';
  }

  @override
  String countIngredients(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
      zero: 'No ingredients',
    );
    return '$_temp0';
  }

  @override
  String countSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
      zero: 'No steps',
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
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String countSelected(int count) {
    return '$count selected';
  }

  @override
  String get errorGenericTitle => 'Error';

  @override
  String get errorGenericMessage => 'Something went wrong. Please try again.';

  @override
  String get errorNetworkTitle => 'Connection Error';

  @override
  String get errorNetworkMessage => 'Please check your internet connection and try again.';

  @override
  String get errorNotFoundTitle => 'Not Found';

  @override
  String get errorNotFoundMessage => 'The requested content could not be found.';

  @override
  String get errorInvalidUrlTitle => 'Invalid URL';

  @override
  String get errorInvalidUrlMessage => 'Please enter a valid URL starting with http:// or https://';

  @override
  String get errorPermissionDenied => 'Permission denied';

  @override
  String get errorStorageFull => 'Storage is full';

  @override
  String get errorFileNotFound => 'File not found';

  @override
  String get errorUnsupportedFormat => 'Unsupported file format';

  @override
  String get errorParsingFailed => 'Failed to parse content';

  @override
  String get errorSaveFailed => 'Failed to save';

  @override
  String get errorLoadFailed => 'Failed to load';

  @override
  String get errorDeleteFailed => 'Failed to delete';

  @override
  String get errorImportFailed => 'Failed to import';

  @override
  String get errorExportFailed => 'Failed to export';

  @override
  String get errorCameraAccess => 'Cannot access camera';

  @override
  String get errorGalleryAccess => 'Cannot access photo library';

  @override
  String get errorTimeout => 'Request timed out';

  @override
  String get errorServerError => 'Server error. Please try again later.';

  @override
  String get errorNoRecipeFound => 'No recipe data found on this page';

  @override
  String get errorInvalidRecipe => 'Invalid recipe data';

  @override
  String get errorDuplicateRecipe => 'This recipe already exists';

  @override
  String get validationRequired => 'This field is required';

  @override
  String validationTooShort(int min) {
    return 'Must be at least $min characters';
  }

  @override
  String validationTooLong(int max) {
    return 'Must be less than $max characters';
  }

  @override
  String get validationInvalidEmail => 'Please enter a valid email';

  @override
  String get validationInvalidUrl => 'Please enter a valid URL';

  @override
  String get validationInvalidNumber => 'Please enter a valid number';

  @override
  String validationMinValue(int min) {
    return 'Must be at least $min';
  }

  @override
  String validationMaxValue(int max) {
    return 'Must be at most $max';
  }

  @override
  String get photoTakePhoto => 'Take photo';

  @override
  String get photoChooseFromGallery => 'Choose from gallery';

  @override
  String get photoRemoveImage => 'Remove Image';

  @override
  String get shareAsText => 'Text';

  @override
  String get shareAsImage => 'Image';

  @override
  String get shareAsFile => 'File (.json)';

  @override
  String get shareQrCode => 'Recipe QR Code';

  @override
  String get languageSystem => 'System Default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageSpanish => 'Español';

  @override
  String get languageGerman => 'Deutsch';

  @override
  String get scalingOriginal => 'Original';

  @override
  String get scalingHalf => 'Half';

  @override
  String get scalingDouble => 'Double';

  @override
  String get scalingTriple => 'Triple';

  @override
  String get scalingCustom => 'Custom';

  @override
  String scalingServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String get importRecipe => 'Import a recipe';

  @override
  String get importFile => 'File';

  @override
  String get importImage => 'Image';

  @override
  String get importPaste => 'Paste';

  @override
  String get importPasteUrl => 'Paste recipe URL';

  @override
  String get importOr => 'OR';

  @override
  String get importSupportsFormats => 'Supports Paprika, Mela, JSON, ZIP exports';

  @override
  String get importFromSocialMedia => 'Import your recipes from any social media platform or website.';

  @override
  String get tagsTitle => 'Tags';

  @override
  String get tagsSelect => 'Select tags';

  @override
  String get tagsNoTags => 'No tags yet';

  @override
  String get tagsCreate => 'Create tag';

  @override
  String get tagsCreateNew => 'Create new tag';

  @override
  String get tagsEnterName => 'Enter tag name';

  @override
  String get tagsSearch => 'Search tags...';

  @override
  String get tagsSuggested => 'Suggested Tags';

  @override
  String get tagsRecent => 'Recently Used';

  @override
  String get tagsAll => 'All Tags';

  @override
  String get tagVegetarian => 'Vegetarian';

  @override
  String get tagVegan => 'Vegan';

  @override
  String get tagGlutenFree => 'Gluten-Free';

  @override
  String get tagDairyFree => 'Dairy-Free';

  @override
  String get tagNutFree => 'Nut-Free';

  @override
  String get tagLowCarb => 'Low Carb';

  @override
  String get tagKeto => 'Keto';

  @override
  String get tagPaleo => 'Paleo';

  @override
  String get tagWhole30 => 'Whole30';

  @override
  String get tagQuick => 'Quick';

  @override
  String get tagEasy => 'Easy';

  @override
  String get tagHealthy => 'Healthy';

  @override
  String get tagComfortFood => 'Comfort Food';

  @override
  String get tagFamilyFriendly => 'Family Friendly';

  @override
  String get tagKidFriendly => 'Kid Friendly';

  @override
  String get tagMealPrep => 'Meal Prep';

  @override
  String get tagOnePot => 'One Pot';

  @override
  String get tagInstantPot => 'Instant Pot';

  @override
  String get tagSlowCooker => 'Slow Cooker';

  @override
  String get tagAirFryer => 'Air Fryer';

  @override
  String get tagGrill => 'Grill';

  @override
  String get tagBBQ => 'BBQ';

  @override
  String get tagHoliday => 'Holiday';

  @override
  String get tagParty => 'Party';

  @override
  String get tagBudget => 'Budget';

  @override
  String get tagSpicy => 'Spicy';

  @override
  String get tagSweet => 'Sweet';

  @override
  String get tagSavory => 'Savory';

  @override
  String get tagLight => 'Light';

  @override
  String get tagHearty => 'Hearty';

  @override
  String get tagSummer => 'Summer';

  @override
  String get tagWinter => 'Winter';

  @override
  String get tagFall => 'Fall';

  @override
  String get tagSpring => 'Spring';

  @override
  String get settingsImagePlaceholders => 'Image Placeholders';

  @override
  String get settingsImagePlaceholdersSubtitle => 'Choose what shows when images are missing';

  @override
  String get settingsQuickAccessSubtitle => 'Configure what appears in Quick Access';

  @override
  String get settingsManageCoursesSubtitle => 'Add, edit, or remove courses';

  @override
  String get settingsManageCategoriesSubtitle => 'Add, edit, or remove categories';

  @override
  String get settingsShoppingCategories => 'Shopping categories';

  @override
  String get settingsShoppingCategoriesSubtitle => 'Organize items by aisle';

  @override
  String get shoppingIngredientMappings => 'Ingredient mappings';

  @override
  String shoppingPriority(int priority) {
    return 'Priority: $priority';
  }

  @override
  String get shoppingAddCategory => 'Add category';

  @override
  String get shoppingEditCategory => 'Edit category';

  @override
  String get shoppingDeleteCategory => 'Delete category?';

  @override
  String shoppingDeleteCategoryMessage(String name) {
    return 'Delete \"$name\"? Items in this category will become uncategorized.';
  }

  @override
  String get shoppingCategoryName => 'Name';

  @override
  String get shoppingSearchIngredients => 'Search ingredients...';

  @override
  String shoppingMappingsInfo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'mappings',
      one: 'mapping',
    );
    return 'Tap the category to change where an ingredient goes. ($count $_temp0)';
  }

  @override
  String shoppingCategoryFor(String ingredient) {
    return 'Category for \"$ingredient\"';
  }

  @override
  String shoppingMovedTo(String ingredient, String category) {
    return '\"$ingredient\" moved to $category';
  }

  @override
  String shoppingResetToDefault(String ingredient) {
    return '\"$ingredient\" reset to default';
  }

  @override
  String get actionReset => 'Reset';

  @override
  String shoppingMappingMoved(String ingredient, String category) {
    return '\"$ingredient\" moved to $category';
  }

  @override
  String shoppingMappingReset(String ingredient) {
    return '\"$ingredient\" reset to default';
  }

  @override
  String get addPhoto => 'Add photo';

  @override
  String get addPhotoSubtitle => 'Tap to select from gallery or camera';

  @override
  String get viewAllRecipes => 'View all recipes';

  @override
  String recipesTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 total';
  }

  @override
  String get coursesTitle => 'Courses';

  @override
  String get categoriesTitle => 'Categories';

  @override
  String get courseBrunch => 'Brunch';

  @override
  String get courseMainDish => 'Main Dish';

  @override
  String get courseSideDish => 'Side Dish';

  @override
  String get courseSauce => 'Sauce';

  @override
  String get courseBread => 'Bread';

  @override
  String get categoryBean => 'Bean';

  @override
  String get categoryBread => 'Bread';

  @override
  String get categoryBurritoTaco => 'Burrito/Taco';

  @override
  String get categoryCasserole => 'Casserole';

  @override
  String get categoryChickenSteakMeat => 'Chicken/Steak/Meat';

  @override
  String get categoryDessert => 'Dessert';

  @override
  String get categoryFish => 'Fish';

  @override
  String get categoryFruit => 'Fruit';

  @override
  String get categoryPasta => 'Pasta';

  @override
  String get categoryPizza => 'Pizza';

  @override
  String get categoryPork => 'Pork';

  @override
  String get categoryRice => 'Rice';

  @override
  String get categorySandwich => 'Sandwich';

  @override
  String get categorySeafood => 'Seafood';

  @override
  String get categorySoup => 'Soup';

  @override
  String get categoryVegetable => 'Vegetable';

  @override
  String get or => 'or';

  @override
  String get and => 'and';

  @override
  String get wordOf => 'of';

  @override
  String get items => 'items';

  @override
  String get more => 'more';

  @override
  String get moreLabel => 'More';

  @override
  String get less => 'less';

  @override
  String get all => 'All';

  @override
  String get none => 'None';

  @override
  String get other => 'Other';

  @override
  String get custom => 'Custom';

  @override
  String get defaultValue => 'Default';

  @override
  String get required => 'Required';

  @override
  String get optional => 'Optional';

  @override
  String get photoChooseGallery => 'Choose from gallery';

  @override
  String get importFirstRecipe => 'Import First';

  @override
  String get importAllRecipes => 'Import All';

  @override
  String get parseRecipe => 'Parse recipe';

  @override
  String get shareRecipe => 'Share recipe';

  @override
  String get shareExport => 'Export';

  @override
  String shareServings(int count) {
    return 'Servings: $count';
  }

  @override
  String sharePrep(int minutes) {
    return 'Prep: $minutes min';
  }

  @override
  String shareCook(int minutes) {
    return 'Cook: $minutes min';
  }

  @override
  String get shareFromApp => 'Shared from Recipe Spellbook';

  @override
  String get shareCreatingCard => 'Creating recipe card...';

  @override
  String shareCheckRecipe(String title) {
    return 'Check out this recipe: $title';
  }

  @override
  String shareErrorImage(String error) {
    return 'Error creating image: $error';
  }

  @override
  String get editItem => 'Edit Item';

  @override
  String get selectAll => 'Select all';

  @override
  String get selectNone => 'Select None';

  @override
  String get viewPlanner => 'View Planner';

  @override
  String get planNow => 'Plan Now';

  @override
  String get loadingText => 'Loading...';

  @override
  String get errorText => 'Error';

  @override
  String get errorLoadingMeals => 'Error loading meals';

  @override
  String get readingImage => 'Reading image...';

  @override
  String get parsingRecipe => 'Parsing recipe...';

  @override
  String get noTextInImage => 'No text found in image';

  @override
  String failedProcessImage(String error) {
    return 'Failed to process image: $error';
  }

  @override
  String get cookingModeExit => 'Exit Cooking Mode';

  @override
  String cookingModeStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get cookingModePrevious => 'Previous';

  @override
  String get cookingModeNext => 'Next';

  @override
  String get cookingModeFinish => 'Finish';

  @override
  String get cookingModeCompleted => 'Recipe Completed!';

  @override
  String get cookingModeGreatJob => 'Great job! Enjoy your meal.';

  @override
  String get mealPlanBreakfast => 'Breakfast';

  @override
  String get mealPlanLunch => 'Lunch';

  @override
  String get mealPlanDinner => 'Dinner';

  @override
  String get mealPlanSnack => 'Snack';

  @override
  String get mealPlanAddMeal => 'Add Meal';

  @override
  String get mealPlanRemove => 'Remove from Plan';

  @override
  String get mealPlanNoMeals => 'No meals planned';

  @override
  String get mealPlanTapToAdd => 'Tap + to add a meal';

  @override
  String get thisWeek => 'This week';

  @override
  String get itemName => 'Item name';

  @override
  String get addToShoppingList => 'Add to shopping list';

  @override
  String get addToList => 'Add to list';

  @override
  String addedItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count items to your shopping list',
      one: 'Added 1 item to your shopping list',
    );
    return '$_temp0';
  }

  @override
  String get scanToImport => 'Scan to import recipe';

  @override
  String xOfY(int current, int total) {
    return '$current of $total';
  }

  @override
  String addItems(int count) {
    return 'Add $count items';
  }

  @override
  String failedToParse(String error) {
    return 'Failed to parse: $error';
  }

  @override
  String failedToImport(String error) {
    return 'Failed to import: $error';
  }

  @override
  String get groupBy => 'Group by';

  @override
  String get cookbookHint => 'Tap to select • Long press to edit';

  @override
  String get rename => 'Rename';

  @override
  String get renameCookbook => 'Rename Cookbook';

  @override
  String get seeAll => 'See all';

  @override
  String get imagePlaceholders => 'Image Placeholders';

  @override
  String get imagePlaceholdersSubtitle => 'Choose what shows when images are missing';

  @override
  String get homeScreenSection => 'Home Screen';

  @override
  String get quickAccessSubtitle => 'Configure what appears in Quick Access';

  @override
  String get manageCoursesSubtitle => 'Add, edit, or remove courses';

  @override
  String get manageCategoriesSubtitle => 'Add, edit, or remove categories';

  @override
  String get shoppingCategoriesSubtitle => 'Organize items by aisle';

  @override
  String get syncSection => 'Sync';

  @override
  String get cloudSync => 'Cloud Sync';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get resetApp => 'Reset app';

  @override
  String get resetAppSubtitle => 'Delete all data permanently';

  @override
  String get trashSubtitle => 'Deleted recipes (30-day retention)';

  @override
  String get importRecipeTitle => 'Import Recipe';

  @override
  String get importSocialMedia => 'Import your recipes from any social media platform or website.';

  @override
  String get pasteRecipeUrl => 'Paste recipe URL';

  @override
  String get orDivider => 'OR';

  @override
  String get fileOption => 'File';

  @override
  String get imageOption => 'Image';

  @override
  String get pasteOption => 'Paste';

  @override
  String get supportedFormats => 'Supports Paprika, Mela, JSON, ZIP exports';

  @override
  String get pasteRecipeTitle => 'Paste recipe';

  @override
  String get pasteRecipeHint => 'Paste your recipe here...';

  @override
  String get quickAccessHelpIntro => 'These badges indicate why recipes appear here:';

  @override
  String get quickAccessHelpMealPlan => 'Scheduled for today';

  @override
  String get quickAccessHelpPinned => 'You\'ve pinned this recipe';

  @override
  String get quickAccessHelpRecent => 'Recently viewed';

  @override
  String get openCalendar => 'Open calendar';

  @override
  String get editNotes => 'Edit notes';

  @override
  String get addNotesHint => 'Add notes...';

  @override
  String get moveToAnotherDay => 'Move to another day';

  @override
  String get addToPlan => 'Add to Plan';

  @override
  String importBulkQuestion(int count) {
    return 'Would you like to import all $count recipes or select individually?';
  }

  @override
  String get importingRecipes => 'Importing recipes...';

  @override
  String importedRecipesCount(int count) {
    return 'Imported $count recipes';
  }

  @override
  String get extractingArchive => 'Extracting archive...';

  @override
  String get themeSpellbook => 'Spellbook';

  @override
  String get themeForest => 'Forest';

  @override
  String get themeOcean => 'Ocean';

  @override
  String get themeSunset => 'Sunset';

  @override
  String get themeMidnight => 'Midnight';

  @override
  String get themeRose => 'Rose';

  @override
  String get colorTheme => 'Color theme';

  @override
  String get colorThemeSubtitle => 'Choose your app\'s color palette';

  @override
  String get preview => 'Preview';

  @override
  String get previewPrimary => 'Primary';

  @override
  String get previewSecondary => 'Secondary';

  @override
  String get previewTertiary => 'Tertiary';

  @override
  String get previewError => 'Error';

  @override
  String get placeholderDescription => 'Choose what to display when recipes or cookbooks don\'t have images.';

  @override
  String get recipePlaceholders => 'Recipe Placeholders';

  @override
  String get cookbookPlaceholders => 'Cookbook Placeholders';

  @override
  String get defaultImages => 'Default Images';

  @override
  String get defaultImagesDescription => 'Default app artwork for recipes and cookbooks';

  @override
  String get themeBased => 'Theme-based';

  @override
  String get themeBasedDescription => 'Gradient with logo based on your color theme';

  @override
  String get groupBySection => 'By Section';

  @override
  String get groupByRecipe => 'By Recipe';

  @override
  String get groupByUngrouped => 'Ungrouped';

  @override
  String get copyAsText => 'Copy as Text';

  @override
  String get printList => 'Print List';

  @override
  String get manageLists => 'Manage Lists';

  @override
  String get newList => 'New';

  @override
  String get newShoppingList => 'New Shopping List';

  @override
  String get listNameHint => 'List name';

  @override
  String get recipeLayoutSetting => 'Recipe Layout';

  @override
  String get recipeLayoutSettingSubtitle => 'Choose how recipe details are displayed';

  @override
  String get layoutTabbedOption => 'Tabbed View';

  @override
  String get layoutStackedOption => 'Stacked View';

  @override
  String get nutrientsTitle => 'Nutrition';

  @override
  String get nutrientsSubtitle => 'Nutritional information per serving';

  @override
  String get addNutrients => 'Add nutrition info';

  @override
  String get calculateNutrients => 'Calculate from ingredients';

  @override
  String get nutrientsDisclaimer => 'Nutritional values are estimates. Accuracy depends on ingredient measurements. Using a food scale with gram measurements provides the best accuracy.';

  @override
  String get calories => 'Calories';

  @override
  String get protein => 'Protein';

  @override
  String get carbohydrates => 'Carbs';

  @override
  String get fat => 'Fat';

  @override
  String get fiber => 'Fiber';

  @override
  String get sugar => 'Sugar';

  @override
  String get sodium => 'Sodium';

  @override
  String get cholesterol => 'Cholesterol';

  @override
  String get saturatedFat => 'Saturated fat';

  @override
  String get transFat => 'Trans fat';

  @override
  String get servingSize => 'Serving size';

  @override
  String get perServing => 'Per serving';

  @override
  String get calculatingNutrients => 'Calculating nutrition...';

  @override
  String get nutrientsCalculated => 'Nutrition calculated';

  @override
  String nutrientsFailed(String error) {
    return 'Could not calculate nutrition: $error';
  }

  @override
  String get premiumFeature => 'Premium Feature';

  @override
  String get exportCurrentCookbook => 'Export current cookbook';

  @override
  String get exporting => 'Exporting...';

  @override
  String get exportAllCookbooks => 'Export All Cookbooks';

  @override
  String get importing => 'Importing...';

  @override
  String get importFromJson => 'Import from JSON';

  @override
  String get importFromJsonSubtitle => 'Select a backup file';

  @override
  String get aboutDescription => 'Your magical recipe companion for organizing, planning, and cooking delicious meals.';

  @override
  String get madeWithLove => 'Made with ❤️ for home cooks everywhere';

  @override
  String get resetAppWarning => 'This will permanently delete all your recipes, meal plans, shopping lists, and settings. This cannot be undone.';

  @override
  String get actionContinue => 'Continue';

  @override
  String get finalConfirmation => 'Final confirmation';

  @override
  String get typeDeleteToConfirm => 'Type DELETE to confirm';

  @override
  String get typeDeleteHint => 'DELETE';

  @override
  String get resetScopeLocal => 'local data';

  @override
  String get resetScopeCloud => 'cloud data';

  @override
  String get resetScopeAll => 'all data, cloud sync, and your account';

  @override
  String get resetEverything => 'Reset Everything';

  @override
  String get resettingApp => 'Resetting app...';

  @override
  String get appResetSuccess => 'App reset successfully';

  @override
  String get resetFailed => 'Reset failed';

  @override
  String get successAdded => 'Added successfully';

  @override
  String get selectToday => 'Select Today';

  @override
  String get selectTomorrow => 'Select Tomorrow';

  @override
  String get addedManually => 'Added Manually';

  @override
  String get unknownRecipe => 'Unknown Recipe';

  @override
  String get shoppingListEmpty => 'Your shopping list is empty';

  @override
  String get shoppingListEmptyHint => 'Add items or import from recipes';

  @override
  String get settingsKitchenBuddyActive => 'Your Kitchen Buddy is ready to cook!';

  @override
  String get shoppingCheckAll => 'Check all';

  @override
  String get shoppingUncheckAll => 'Uncheck all';

  @override
  String get shoppingManageLists => 'Manage Lists';

  @override
  String get shoppingNewList => 'New shopping list';

  @override
  String get shoppingListName => 'List name';

  @override
  String get shoppingLists => 'Shopping lists';

  @override
  String get shoppingRenameList => 'Rename list';

  @override
  String get shoppingDeleteList => 'Delete list?';

  @override
  String get categoryProduce => 'Produce';

  @override
  String get categoryDairy => 'Dairy';

  @override
  String get categoryMeat => 'Meat';

  @override
  String get categoryBakery => 'Bakery';

  @override
  String get categoryFrozen => 'Frozen';

  @override
  String get categoryBeverages => 'Beverages';

  @override
  String get categoryPantry => 'Pantry';

  @override
  String get categorySpices => 'Spices';

  @override
  String get categoryInternational => 'International';

  @override
  String get categorySnacks => 'Snacks';

  @override
  String get categoryOther => 'Other';

  @override
  String get from => 'from';

  @override
  String get deleted => 'deleted';

  @override
  String get currently => 'Currently in';

  @override
  String get autoDetect => 'Auto-detect';

  @override
  String get category => 'Category';

  @override
  String get actionNew => 'New';

  @override
  String get actionCreate => 'Create';

  @override
  String get tagsAdd => 'Add tag';

  @override
  String get tagsSearchOrCreate => 'Search or create tag...';

  @override
  String get tagsNoResults => 'No matching tags found';

  @override
  String get color => 'Color';

  @override
  String get icon => 'Icon';

  @override
  String get nutritionTitle => 'Nutrition';

  @override
  String get nutritionEmpty => 'No nutrition data';

  @override
  String get nutritionEmptyHint => 'Edit this recipe and calculate nutrition from ingredients';

  @override
  String get scaled => 'scaled';

  @override
  String get nutritionCalculate => 'Calculate nutrition';

  @override
  String get nutritionCalculating => 'Calculating nutrition...';

  @override
  String get nutritionMatchingIngredients => 'Matching ingredients to USDA database';

  @override
  String get nutritionCalculationFailed => 'Could not calculate nutrition';

  @override
  String get nutritionDisclaimer => 'Nutrition values are estimates based on USDA data. Actual values may vary depending on specific products, preparation methods, and portion sizes.';

  @override
  String get nutritionPerServing => 'Per serving';

  @override
  String nutritionServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'servings',
      one: 'serving',
    );
    return '$count $_temp0';
  }

  @override
  String get nutritionIngredientBreakdown => 'Ingredient breakdown';

  @override
  String get nutritionIngredientsMatched => 'Ingredients Matched';

  @override
  String nutritionMatchedCount(int matched, int total) {
    return '$matched of $total matched';
  }

  @override
  String nutritionUncertainCount(int count) {
    return '$count need review';
  }

  @override
  String get nutritionUncertain => 'verify match';

  @override
  String get nutritionNotFound => 'No match found - tap to search';

  @override
  String get nutritionRecalculate => 'Recalculate';

  @override
  String get nutritionOverwriteTitle => 'Overwrite Nutrition Data?';

  @override
  String get nutritionOverwriteMessage => 'This recipe already has nutrition data. Do you want to recalculate and replace it with new values?';

  @override
  String get nutritionCalculated => 'Nutrition calculated successfully';

  @override
  String get nutritionSave => 'Save nutrition';

  @override
  String get nutritionSelectFood => 'Select USDA Food';

  @override
  String get nutritionSearchFood => 'Search foods...';

  @override
  String get nutritionNoResults => 'No results found';

  @override
  String get nutritionCalories => 'Calories';

  @override
  String get nutritionProtein => 'Protein';

  @override
  String get nutritionCarbs => 'Carbohydrates';

  @override
  String get nutritionFat => 'Total fat';

  @override
  String get nutritionSaturatedFat => 'Saturated fat';

  @override
  String get nutritionTransFat => 'Trans fat';

  @override
  String get nutritionFiber => 'Dietary fiber';

  @override
  String get nutritionSugar => 'Sugars';

  @override
  String get nutritionCholesterol => 'Cholesterol';

  @override
  String get nutritionSodium => 'Sodium';

  @override
  String get nutritionPotassium => 'Potassium';

  @override
  String get nutritionCalcium => 'Calcium';

  @override
  String get nutritionIron => 'Iron';

  @override
  String get nutritionVitaminA => 'Vitamin A';

  @override
  String get nutritionVitaminC => 'Vitamin C';

  @override
  String get nutritionVitaminD => 'Vitamin D';

  @override
  String get layoutInfoText => 'Nutrition data (if calculated) will appear in both layouts. Tabbed layout allows swiping between sections.';

  @override
  String get settingsManageTagsSubtitle => 'Create and organize recipe tags';

  @override
  String get nutritionTotal => 'Total';

  @override
  String get nutritionAutoCalculate => 'Auto-Calculate';

  @override
  String get nutritionManualEntry => 'Enter manually';

  @override
  String get nutritionManualEntryTitle => 'Enter known values';

  @override
  String get nutritionManualEntryDescription => 'If you know the exact nutrition values (from packaging, website, etc.), enter them here.';

  @override
  String get nutritionMainNutrients => 'Main nutrients';

  @override
  String get nutritionOtherNutrients => 'Other nutrients';

  @override
  String get nutritionEnterAtLeastOne => 'Enter at least calories or one macro nutrient';

  @override
  String get nutritionHowToFix => 'How to fix';

  @override
  String get nutritionHowToImproveAccuracy => 'How to improve accuracy';

  @override
  String get nutritionEditIngredient => 'Edit ingredient';

  @override
  String get nutritionSearchUsda => 'Search USDA';

  @override
  String get nutritionEnterManually => 'Enter manually';

  @override
  String get nutritionManualIngredientHint => 'Enter the nutrition values for this ingredient amount. Check the package label or a nutrition database.';

  @override
  String get nutritionApplyManual => 'Apply manual values';

  @override
  String get nutritionTotalRecipe => 'Total recipe nutrition';

  @override
  String get nutritionMatchRate => 'Match rate';

  @override
  String get allergySettingsTitle => 'Allergy Settings';

  @override
  String get allergyInfoText => 'Select your allergens below. Recipe Spellbook will warn you when recipes contain ingredients you\'re allergic to.';

  @override
  String allergySelectedCount(int count) {
    return '$count allergens selected';
  }

  @override
  String get allergySelectAll => 'Select All';

  @override
  String get allergyClearAll => 'Clear all';

  @override
  String get allergyMajorTitle => 'Major Allergens';

  @override
  String get allergyMajorSubtitle => 'FDA-recognized major food allergens';

  @override
  String get allergyAdditionalTitle => 'Other allergens';

  @override
  String get allergyAdditionalSubtitle => 'Other common food sensitivities';

  @override
  String get allergyWillWarn => 'You\'ll be warned about this allergen';

  @override
  String get allergyWarningTitle => '⚠️ Allergy warning';

  @override
  String get allergyWarningTitlePossible => '⚠️ Possible Allergens';

  @override
  String get allergyContains => 'Contains:';

  @override
  String get allergyMayContain => 'May contain:';

  @override
  String get allergyContainsAllergens => 'Contains allergens';

  @override
  String get allergyManageSettings => 'Manage allergy settings';

  @override
  String get allergyDetailsTitle => 'Allergen Details';

  @override
  String get settingsAllergies => 'Allergies';

  @override
  String get settingsAllergiesSubtitle => 'Set up allergen warnings';

  @override
  String get allergenMilk => 'Milk/dairy';

  @override
  String get allergenEggs => 'Eggs';

  @override
  String get allergenFish => 'Fish';

  @override
  String get allergenShellfish => 'Shellfish';

  @override
  String get allergenTreeNuts => 'Tree nuts';

  @override
  String get allergenPeanuts => 'Peanuts';

  @override
  String get allergenWheat => 'Wheat/gluten';

  @override
  String get allergenSoy => 'Soy';

  @override
  String get allergenSesame => 'Sesame';

  @override
  String get allergenMustard => 'Mustard';

  @override
  String get allergenCelery => 'Celery';

  @override
  String get allergenLupin => 'Lupin';

  @override
  String get allergenMollusks => 'Mollusks';

  @override
  String get allergenSulfites => 'Sulfites';

  @override
  String get allergenCorn => 'Corn';

  @override
  String get allergenNightshades => 'Nightshades';

  @override
  String get nutritionCopyFromAuto => 'Copy from auto-calculate';

  @override
  String get nutritionEstimatedDisclaimer => 'Values are estimated based on USDA data';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get unsavedChangesTitle => 'Discard changes?';

  @override
  String get unsavedChangesMessage => 'You have unsaved changes. Do you want to save them?';

  @override
  String get tagsEmptyTitle => 'No tags yet';

  @override
  String get tagsEmptySubtitle => 'Create tags to organize your recipes by dietary needs, meal type, and more.';

  @override
  String get tagsLoadDefaults => 'Load default tags';

  @override
  String get tagsAddNew => 'Add tag';

  @override
  String get tagsEdit => 'Edit tag';

  @override
  String get tagsDelete => 'Delete tag';

  @override
  String tagsDeleteConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get tagsNameLabel => 'Tag name';

  @override
  String get tagsIconLabel => 'Icon (emoji)';

  @override
  String get tagsColorLabel => 'Color';

  @override
  String get settingsKitchenBuddyEnabled => 'Earn coins and dress up your buddy!';

  @override
  String get settingsRecipeLayoutSubtitle => 'Customize how recipes are displayed';

  @override
  String get shareLink => 'Link';

  @override
  String get shareDocument => 'PDF';

  @override
  String get sharePrint => 'Print';

  @override
  String get shareLinkDescription => 'Share a link that others can use to view this recipe.';

  @override
  String get shareLinkNote => 'Recipients need the Recipe Spellbook app or can view on web.';

  @override
  String get shareCreatingDocument => 'Creating document...';

  @override
  String get editLayoutTitle => 'Edit Layout';

  @override
  String get editLayoutStacked => 'Stacked';

  @override
  String get editLayoutTabbed => 'Tabbed';

  @override
  String get editLayoutStackedDesc => 'All sections in one scrollable view';

  @override
  String get editLayoutTabbedDesc => 'Separate tabs for details, ingredients, instructions';

  @override
  String get tabDetails => 'Details';

  @override
  String get tabIngredients => 'Ingredients';

  @override
  String get tabInstructions => 'Instructions';

  @override
  String get stepImageAdd => 'Add Image';

  @override
  String get stepImageChange => 'Change Image';

  @override
  String get stepImageRemove => 'Remove Image';

  @override
  String get stepTimer => 'Timer';

  @override
  String stepTimerMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recipeAddToCookbook => 'Add to Cookbook';

  @override
  String get recipeMoveToTrash => 'Move to Trash';

  @override
  String get tagsEmpty => 'No tags';

  @override
  String get nutritionPerServingLabel => 'Per serving';

  @override
  String get nutritionTotalLabel => 'Total recipe';

  @override
  String get trendingRecipes => 'Trending recipes';

  @override
  String get addShortcut => 'Add the Recipe Spellbook shortcut';

  @override
  String get addShortcutSubtitle => 'Import recipes with one tap';

  @override
  String get importGuides => 'Read our import guides';

  @override
  String get useOnDesktop => 'Use Recipe Spellbook on desktop';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get inviteFriendsTitle => 'Share Recipe Spellbook';

  @override
  String get inviteFriendsSubtitle => 'Invite your friends and family to start cooking together!';

  @override
  String get shareApp => 'Share App';

  @override
  String get maybeLater => 'Maybe later';

  @override
  String get createAccount => 'Create account';

  @override
  String get upgradeToPremium => 'Upgrade to Premium';

  @override
  String get premiumSubtitle => 'Unlock sync, unlimited recipes & more';

  @override
  String get leaderboards => 'Leaderboards';

  @override
  String get achievements => 'Achievements';

  @override
  String get cookingStats => 'Cooking Stats';

  @override
  String get stepByStepGuides => 'Step-by-step guides';

  @override
  String get importGuidesSubtitle => 'Learn how to import recipes from your favorite apps and websites';

  @override
  String get importFromOtherApps => 'Import from other apps';

  @override
  String get orderOnline => 'Order online';

  @override
  String get helpTitle => 'Help';

  @override
  String get navMenu => 'Menu';

  @override
  String get mealPlanTitle => 'My Meal Plan';

  @override
  String get noRecipesYet => 'No recipes yet';

  @override
  String get breakfast => 'Breakfast';

  @override
  String get lunch => 'Lunch';

  @override
  String get dinner => 'Dinner';

  @override
  String get snack => 'Snack';

  @override
  String get allergenGluten => 'Gluten';

  @override
  String get allergenChocolate => 'Chocolate & cocoa';

  @override
  String get allergenCaffeine => 'Caffeine';

  @override
  String get allergenAlcohol => 'Alcohol';

  @override
  String get allergenCitrus => 'Citrus';

  @override
  String get allergenStoneFruits => 'Stone fruits';

  @override
  String get allergenCoconut => 'Coconut';

  @override
  String get allergenGarlic => 'Garlic';

  @override
  String get allergenOnion => 'Onion';

  @override
  String get allergenMushrooms => 'Mushrooms';

  @override
  String get allergenAvocado => 'Avocado';

  @override
  String get allergenBanana => 'Banana';

  @override
  String get allergenKiwi => 'Kiwi';

  @override
  String get allergenLatexFoods => 'Latex cross-reactive';

  @override
  String get allergenFodmap => 'High FODMAP';

  @override
  String get allergenHistamine => 'High histamine';

  @override
  String get allergenSalicylates => 'Salicylates';

  @override
  String get allergenMsg => 'MSG';

  @override
  String get allergenRedMeat => 'Red meat (Alpha-gal)';

  @override
  String get allergenGelatin => 'Gelatin';

  @override
  String get allergyWarningContains => 'May contain:';

  @override
  String get allergyDismissForRecipe => 'Dismiss for this recipe';

  @override
  String get allergyDismissUndo => 'Undo';

  @override
  String get allergyWarningDismissed => 'Warning dismissed for this recipe';

  @override
  String get scaleCustom => 'Custom';

  @override
  String get scaleCustomTitle => 'Custom Scale';

  @override
  String get scaleCustomHint => 'Enter any number (e.g., 0.75 for 3/4, 2.5 for 2½)';

  @override
  String get scaleApply => 'Apply';

  @override
  String get addStep => 'Add step';

  @override
  String get noInstructionsYet => 'No instructions yet';

  @override
  String get addFirstStep => 'Add first step';

  @override
  String get enterInstruction => 'Enter instruction...';

  @override
  String get addStepImage => 'Add step image';

  @override
  String get removeStep => 'Remove step';

  @override
  String get plannerNoMeals => 'No meals planned';

  @override
  String get plannerAddMealHint => 'Tap + to add a meal for this day';

  @override
  String plannerMealAdded(String recipe, String mealType) {
    return '$recipe added to $mealType';
  }

  @override
  String get plannerShareMealPlan => 'Share meal plan';

  @override
  String get plannerAddWeekToShopping => 'Add week to shopping list';

  @override
  String get plannerClearWeek => 'Clear this week';

  @override
  String get plannerClearWeekConfirm => 'This will remove all meals planned for this week. This cannot be undone.';

  @override
  String get plannerWeekCleared => 'Week cleared';

  @override
  String get plannerGoToToday => 'Go to today';

  @override
  String get plannerAddAnother => 'Add another meal';

  @override
  String get plannerSearchRecipes => 'Search recipes...';

  @override
  String get mealTypeBreakfast => 'Breakfast';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeDinner => 'Dinner';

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
  String get shoppingBySection => 'By section';

  @override
  String get shoppingByRecipe => 'By recipe';

  @override
  String get shoppingUngrouped => 'Ungrouped';

  @override
  String get shoppingOrderOnline => 'Order online';

  @override
  String get shoppingEditItem => 'Edit item';

  @override
  String get shoppingItemName => 'Item name';

  @override
  String get shoppingSelectCategory => 'Select category';

  @override
  String get shoppingAddedManually => 'Added manually';

  @override
  String get shoppingEmptyList => 'Your list is empty';

  @override
  String get shoppingEmptyHint => 'Tap + to add items or add ingredients from your recipes';

  @override
  String get shoppingAddHint => 'Press Enter or tap send to add, then type the next item';

  @override
  String get categoryDeli => 'Deli';

  @override
  String get categoryBreakfast => 'Breakfast & Cereal';

  @override
  String get categoryCanned => 'Canned Goods & Soups';

  @override
  String get categoryCondiments => 'Condiments, Sauces & Spices';

  @override
  String get categoryAlcohol => 'Beer, Wine & Spirits';

  @override
  String get categoryBaby => 'Baby';

  @override
  String get categoryBeauty => 'Beauty & Personal Care';

  @override
  String get categoryHousehold => 'Housewares';

  @override
  String get categoryPet => 'Pet';

  @override
  String importFromPlatform(String platform) {
    return 'Import from $platform';
  }

  @override
  String importFromApp(String app) {
    return 'Import from $app';
  }

  @override
  String get helpAddingRecipes => 'Adding Recipes';

  @override
  String get helpAddingRecipesDesc => 'Tap the + button in any cookbook to add a recipe. You can import from URLs, take photos, or enter manually.';

  @override
  String get helpImporting => 'Importing from Apps';

  @override
  String get helpImportingDesc => 'Share a recipe from Instagram, TikTok, or any website directly to Recipe Spellbook.';

  @override
  String get helpMealPlanning => 'Meal Planning';

  @override
  String get helpMealPlanningDesc => 'Tap the Meal Plan tab to plan your meals for the week. Tap + on any day to add recipes.';

  @override
  String get helpShopping => 'Shopping Lists';

  @override
  String get helpShoppingDesc => 'Add ingredients from recipes to your shopping list. Items are organized by store section.';

  @override
  String get helpSyncing => 'Syncing';

  @override
  String get helpSyncingDesc => 'With Premium, your recipes, cookbooks and photos sync automatically across all your devices.';

  @override
  String get helpContactUs => 'Contact Us';

  @override
  String get helpContactUsDesc => 'Have questions or feedback? Email us at support@recipespellbook.app';

  @override
  String get navCommunity => 'Community';

  @override
  String get navMore => 'More';

  @override
  String get navComingSoon => 'Coming soon';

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
  String get sidebarLibrary => 'Library';

  @override
  String get sidebarPlan => 'Plan';

  @override
  String get sidebarDiscover => 'Discover';

  @override
  String get sidebarAllRecipes => 'All recipes';

  @override
  String get sidebarCollapse => 'Collapse sidebar';

  @override
  String get sidebarExpand => 'Expand sidebar';

  @override
  String get sidebarSwitchCookbook => 'Switch cookbook';

  @override
  String get sidebarManageCookbooks => 'Manage cookbooks';

  @override
  String get sidebarSignInToSync => 'Sign in to sync';

  @override
  String get syncStatusJustNow => 'Synced just now';

  @override
  String syncStatusMinutes(int minutes) {
    return 'Synced $minutes min ago';
  }

  @override
  String syncStatusHours(int hours) {
    return 'Synced $hours h ago';
  }

  @override
  String get syncStatusLocal => 'Saved on this device';

  @override
  String get paletteHint => 'Search recipes and commands…';

  @override
  String get paletteSectionRecent => 'Recent';

  @override
  String get paletteSectionGoTo => 'Go to';

  @override
  String get paletteSectionActions => 'Actions';

  @override
  String get paletteSectionRecipes => 'Recipes';

  @override
  String get paletteImportSubtitle => 'From a link, photo, or file';

  @override
  String get paletteAdvancedSearch => 'Search with filters';

  @override
  String get paletteToggleTheme => 'Toggle light / dark';

  @override
  String get paletteAppearance => 'Appearance';

  @override
  String paletteSearchAll(String query) {
    return 'Search all recipes for “$query”';
  }

  @override
  String get paletteNoMatches => 'No matches';

  @override
  String get paletteNavigateHint => 'Navigate';

  @override
  String get paletteOpenHint => 'Open';

  @override
  String get shortcutsTitle => 'Keyboard shortcuts';

  @override
  String get shortcutsGeneral => 'General';

  @override
  String get shortcutsNavigation => 'Navigation';

  @override
  String get shortcutsRecipes => 'Recipes';

  @override
  String get shortcutsShopping => 'Shopping';

  @override
  String get shortcutsEditor => 'Editor';

  @override
  String get shortcutCommandPalette => 'Command palette';

  @override
  String get shortcutNewRecipe => 'New recipe';

  @override
  String get shortcutToggleSidebar => 'Toggle sidebar';

  @override
  String get shortcutGoBack => 'Go back';

  @override
  String get shortcutDismiss => 'Dismiss';

  @override
  String get shortcutMoveSelection => 'Move selection';

  @override
  String get shortcutOpenRecipe => 'Open recipe';

  @override
  String get shortcutAddToSelection => 'Add to selection';

  @override
  String get shortcutRangeSelect => 'Select a range';

  @override
  String get shortcutClick => 'Click';

  @override
  String get shortcutTrash => 'Move to trash';

  @override
  String get shortcutAddItem => 'Add item';

  @override
  String get shortcutToggleItem => 'Check off item';

  @override
  String get shortcutSaveRecipe => 'Save recipe';

  @override
  String get windowMinimize => 'Minimize';

  @override
  String get windowMaximize => 'Maximize';

  @override
  String get windowRestore => 'Restore';

  @override
  String get windowClose => 'Close';

  @override
  String selectionCount(int count) {
    return '$count selected';
  }

  @override
  String get selectionClear => 'Clear selection';

  @override
  String get selectAction => 'Select';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeNextSevenDays => 'Next 7 days';

  @override
  String get homeOpenList => 'Open list';

  @override
  String get homeAllCaughtUp => 'All caught up';

  @override
  String homeToBuy(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to buy',
      one: '1 item to buy',
    );
    return '$_temp0';
  }

  @override
  String homeAndMore(int count) {
    return '+$count more';
  }

  @override
  String get homeNothingPlanned => 'Nothing planned';

  @override
  String get homePlanAMeal => 'Plan a meal';

  @override
  String get homeJumpBackIn => 'Jump back in';

  @override
  String shoppingAddNamed(String name) {
    return 'Add “$name”';
  }

  @override
  String get shoppingUncheck => 'Put back on the list';

  @override
  String cookbooksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cookbooks',
      one: '1 cookbook',
    );
    return '$_temp0';
  }

  @override
  String get detailChooseRecipe => 'Choose a recipe';

  @override
  String get detailChooseRecipeHint => 'Pick one from the list to read it here.';

  @override
  String get mealPlanButton => 'Meal plan';

  @override
  String get groceriesButton => 'Groceries';

  @override
  String get shareButton => 'Share';

  @override
  String get scaleRecipeButton => 'Scale';

  @override
  String get convertUnitsButton => 'Convert';

  @override
  String get allergyDismissTooltip => 'Dismiss warning';

  @override
  String get allergyDisablePrompt => 'Disable this warning permanently for this recipe?';

  @override
  String get allergyDisabledForRecipe => 'Warning disabled for this recipe';

  @override
  String get allergyRestoreWarnings => 'Restore warnings';

  @override
  String get recipeDuplicated => 'Recipe duplicated';

  @override
  String get recipeDeleted => 'Recipe deleted';

  @override
  String get deleteRecipeTitle => 'Delete recipe';

  @override
  String get deleteRecipeConfirm => 'Are you sure you want to delete this recipe? It will be moved to trash.';

  @override
  String get addToShoppingListTitle => 'Add to Shopping List';

  @override
  String get viewList => 'View list';

  @override
  String get selectItems => 'Select items';

  @override
  String addToListCount(int count) {
    return 'Add $count items';
  }

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get save => 'Save';

  @override
  String get restore => 'Restore';

  @override
  String get unselectAll => 'Unselect All';

  @override
  String get deleteStep => 'Delete step';

  @override
  String get deleteSteps => 'Delete steps';

  @override
  String get deleteStepConfirm => 'Delete this step?';

  @override
  String deleteStepsConfirm(int count) {
    return 'Delete $count steps?';
  }

  @override
  String stepSelected(int count) {
    return '$count selected';
  }

  @override
  String get selectAllSteps => 'Select All';

  @override
  String get gradientBased => 'Gradient-Based';

  @override
  String get gradientBasedDescription => 'Color gradient based on your theme';

  @override
  String get startCooking => 'Start cooking';

  @override
  String get fontSizeLabel => 'Font Size';

  @override
  String get krogerLoginDenied => 'Kroger login was denied.';

  @override
  String get krogerNoAuthCode => 'No authorization code received from Kroger.';

  @override
  String get krogerConnected => 'Kroger connected! You can now send items directly to your cart.';

  @override
  String get krogerConnectFailed => 'Failed to connect Kroger. Please try again.';

  @override
  String get krogerConnecting => 'Connecting to Kroger…';

  @override
  String get krogerExchanging => 'Exchanging authorization...';

  @override
  String get krogerConnectedTitle => 'Connected!';

  @override
  String get krogerConnectionFailed => 'Connection failed';

  @override
  String get goToShoppingList => 'Go to shopping list';

  @override
  String get tryAgain => 'Try again';

  @override
  String get scannerCameraError => 'The camera or the barcode reader could not start.';

  @override
  String get scannerCameraDenied => 'Allow camera access for Recipe Spellbook in your phone\'s settings to scan.';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get skipDuplicates => 'Skip dupes';

  @override
  String get deselectAll => 'Deselect all';

  @override
  String get duplicate => 'Duplicate';

  @override
  String recipesImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 imported';
  }

  @override
  String importCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Import $count $_temp0';
  }

  @override
  String get importSelectRecipes => 'Select recipes to import';

  @override
  String importRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 found';
  }

  @override
  String importDuplicatesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'duplicates',
      one: 'duplicate',
    );
    return '$count $_temp0';
  }

  @override
  String get importCheckingDuplicates => 'checking duplicates...';

  @override
  String importMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'steps',
      one: 'step',
    );
    return '+$count more $_temp0';
  }

  @override
  String get importRenameRecipe => 'Rename recipe';

  @override
  String get importNeedsReview => 'Some of this may not have been read correctly. Check the ingredients and steps after importing.';

  @override
  String importingCount(int current, int total) {
    return 'Importing $current of $total...';
  }

  @override
  String get importStopping => 'Stopping...';

  @override
  String importStoppedCount(int imported, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$imported of $total $_temp0 imported';
  }

  @override
  String importSomeFailed(int imported, int failed) {
    return '$imported imported, $failed failed';
  }

  @override
  String importImagesNotSaved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'images',
      one: 'image',
    );
    return '$count $_temp0 could not be saved';
  }

  @override
  String importEntriesLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'entries without ingredients or steps were',
      one: 'entry without ingredients or steps was',
    );
    return '$count $_temp0 left out';
  }

  @override
  String get importNothingToImport => 'No recipe found. There are no ingredients and no steps to import.';

  @override
  String get importNoRecipeAtLink => 'We couldn\'t find a recipe at that link.';

  @override
  String get importNoRecipeInText => 'We couldn\'t find a recipe in that text. It needs the ingredients or the steps.';

  @override
  String get importNoRecipeInFile => 'No recipe found in that file.';

  @override
  String get importFileUnreadable => 'That file could not be read.';

  @override
  String get importPdfMobileOnly => 'PDFs can only be read in the mobile app. On this device, copy the recipe text and use Paste text.';

  @override
  String get importPdfScanMobileOnly => 'This PDF is a scan (pictures of pages), which only the mobile app can read. On this device, copy the recipe text and use Paste text.';

  @override
  String get importPhotoMobileOnly => 'Photos can only be read in the mobile app.';

  @override
  String get scanProductNoRecipe => 'This product has no ingredients or nutrition facts to save as a recipe.';

  @override
  String get productNotFound => 'Product not found';

  @override
  String barcodeNotFound(String barcode) {
    return 'No product found for barcode:\n$barcode';
  }

  @override
  String get manualEntryHint => 'You can manually enter the product name.';

  @override
  String get productLookupFailed => 'Could not look up product';

  @override
  String get productLookupFailedHint => 'The product database did not answer. Check your connection and try again, or enter the product name yourself.';

  @override
  String get scanAgain => 'Scan again';

  @override
  String get enterManually => 'Enter manually';

  @override
  String get enterProductName => 'Enter product name';

  @override
  String get productName => 'Product name';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get lookingUpProduct => 'Looking up product...';

  @override
  String get pointCameraBarcode => 'Point your camera at a product barcode';

  @override
  String get unknownProduct => 'Unknown product';

  @override
  String get nutritionPer100g => 'Nutrition (per 100g)';

  @override
  String get findRecipesWithThis => 'Find recipes with this';

  @override
  String get scanAnother => 'Scan another';

  @override
  String get exportFormat => 'Export Format';

  @override
  String get gotIt => 'Got it';

  @override
  String get calendar => 'Calendar';

  @override
  String get today => 'Today';

  @override
  String get shareMealPlan => 'Share meal plan';

  @override
  String get addWeekToShoppingList => 'Add week to shopping list';

  @override
  String get clearThisWeek => 'Clear this week?';

  @override
  String get clearWeekWarning => 'This will remove all meals planned for this week. This cannot be undone.';

  @override
  String get goToToday => 'Go to today';

  @override
  String get addAnotherMeal => 'Add another meal';

  @override
  String get meal => 'Meal';

  @override
  String get noMealsPlanned => 'No meals planned';

  @override
  String get tapToAddMeal => 'Tap + to add a meal for this day';

  @override
  String get addMeal => 'Add meal';

  @override
  String addToDay(String dayName) {
    return 'Add to $dayName';
  }

  @override
  String get searchRecipes => 'Search recipes...';

  @override
  String get noRecipesFound => 'No recipes found';

  @override
  String get exitShoppingListGenerator => 'Exit shopping list generator?';

  @override
  String get actionExit => 'Exit';

  @override
  String get shoppingListGenerator => 'Shopping list generator';

  @override
  String reviewAndAdd(int count) {
    return 'Review & Add ($count items)';
  }

  @override
  String addItemsToList(int count) {
    return 'Add $count items to list';
  }

  @override
  String addedItemsToShoppingList(int count) {
    return 'Added $count items to shopping list';
  }

  @override
  String get createNewList => 'Create new list';

  @override
  String get listName => 'List name';

  @override
  String get manage => 'Manage';

  @override
  String get myPantry => 'My pantry';

  @override
  String get itemsAlwaysOnHand => 'Items you always have on hand';

  @override
  String get whatToDelete => 'What would you like to delete?';

  @override
  String get localData => 'Local data';

  @override
  String get localDataDesc => 'Deletes recipes, cookbooks, meal plans, and shopping lists on this device only. Cloud data stays intact and will sync back.';

  @override
  String get allData => 'All data';

  @override
  String get allDataDesc => 'Permanently deletes EVERYTHING: local data, cloud data, and your account. Complete fresh start.';

  @override
  String get allDataWarningTitle => 'This will delete everything';

  @override
  String get allDataWarningCloudData => 'All recipes, cookbooks, and meal plans synced to the cloud';

  @override
  String get allDataWarningLocalData => 'All local data on this device';

  @override
  String get allDataWarningAccount => 'Your account (subscription restores automatically on sign-in)';

  @override
  String get allDataWarningSettings => 'All app settings and preferences';

  @override
  String get allDataIUnderstand => 'I understand this will permanently delete all my data';

  @override
  String get allDataNoUndo => 'I understand this action cannot be undone';

  @override
  String get localNoCloudWarning => 'You don\'t have Cloud Sync, so there is no backup to recover from';

  @override
  String permanentDeleteWarning(String scope) {
    return 'This will permanently delete $scope. This cannot be undone.';
  }

  @override
  String get dataResetComplete => 'Data Reset Complete';

  @override
  String get noThanks => 'No thanks';

  @override
  String importFailed(String error) {
    return 'Import failed: $error';
  }

  @override
  String get yesAddThem => 'Yes, add them';

  @override
  String get nutritionDisplay => 'Nutrition display';

  @override
  String get nutritionDisplaySubtitle => 'Chart style, visible nutrients';

  @override
  String get storeIntegrations => 'Store Integrations';

  @override
  String get instacart => 'Instacart';

  @override
  String get kroger => 'Kroger';

  @override
  String get connected => 'Connected';

  @override
  String get setCustomApiKey => 'Set custom API key';

  @override
  String get useOwnInstacartKey => 'Use your own Instacart Connect key';

  @override
  String get instacartApiKey => 'Instacart API Key';

  @override
  String get resetToDefaultKey => 'Reset to default key';

  @override
  String get removeCustomKey => 'Remove custom key, use built-in';

  @override
  String get signInToKroger => 'Sign in to Kroger';

  @override
  String get connectToAddItems => 'Connect to add items to your cart';

  @override
  String get setPreferredStore => 'Set preferred store';

  @override
  String get searchByZipCode => 'Search by zip code';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get apiKeySaved => 'API key saved';

  @override
  String get findYourKrogerStore => 'Find your Kroger store';

  @override
  String get enterZipCode => 'Enter zip code';

  @override
  String storeSet(String name) {
    return 'Store set: $name';
  }

  @override
  String get menuImportSubtitle => 'Instagram, TikTok, websites...';

  @override
  String get menuSyncToMobile => 'Sync to mobile';

  @override
  String get menuSyncToDesktop => 'Sync to desktop';

  @override
  String get menuTransferToPhone => 'Transfer data to your phone';

  @override
  String get menuTransferToDevice => 'Transfer data to another device';

  @override
  String get menuProfile => 'Profile';

  @override
  String get menuProfileSubtitle => 'View your stats and progress';

  @override
  String get menuAchievementsSubtitle => 'Unlock rewards';

  @override
  String get menuCosmetics => 'Cosmetics';

  @override
  String get menuCosmeticsSubtitle => 'Customize your look';

  @override
  String get menuLeaderboardsSubtitle => 'Compete with others';

  @override
  String get menuBossBattles => 'Boss Battles';

  @override
  String get menuBossBattlesSubtitle => 'Epic cooking challenges';

  @override
  String get menuImportRecipes => 'Import Recipes';

  @override
  String get menuHelpSupport => 'Help';

  @override
  String menuAppVersion(String version) {
    return 'Recipe Spellbook v$version';
  }

  @override
  String get menuShareApp => 'Share Recipe Spellbook';

  @override
  String get menuShareSubtitle => 'Invite your friends and family to start cooking together!';

  @override
  String get menuShareMessage => 'Check out Recipe Spellbook - the best recipe app! https://recipespellbook.app/get';

  @override
  String get signIn => 'Sign in';

  @override
  String get helpFromWebsite => 'From a website';

  @override
  String get helpFromWebsiteDesc => 'Tap + in any cookbook, then paste a recipe URL. Works with most recipe sites including AllRecipes, Food Network, NYT Cooking, and thousands more.';

  @override
  String get helpFromSocial => 'From Instagram or TikTok';

  @override
  String get helpFromSocialDesc => 'Copy the link to a recipe post, then tap + and paste it. Recipe Spellbook will extract the recipe from the page.';

  @override
  String get helpFromPhoto => 'From a photo';

  @override
  String get helpFromPhotoDesc => 'Take a photo of a recipe in a cookbook or magazine. Tap + then choose Image to scan it with OCR.';

  @override
  String get helpFromPdf => 'From a PDF';

  @override
  String get helpFromPdfDesc => 'Tap + then choose File to import a PDF recipe. The text will be extracted automatically.';

  @override
  String get helpFromText => 'From text';

  @override
  String get helpFromTextDesc => 'Copy recipe text from anywhere, tap + then Paste. Recipe Spellbook will detect ingredients and instructions.';

  @override
  String get helpFromPaprika => 'From Paprika';

  @override
  String get helpFromPaprikaDesc => 'In Paprika, go to Export and choose \"HTML\" format. Then tap + in Recipe Spellbook and import the HTML file.';

  @override
  String get helpFromOtherApps => 'From other apps';

  @override
  String get helpFromOtherAppsDesc => 'Most recipe apps can export as HTML or text. Export from your old app, then import the file here using the + button.';

  @override
  String get helpCloudSync => 'Cloud Sync';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountCloudSync => 'Cloud sync';

  @override
  String get accountSyncNow => 'Sync now';

  @override
  String get accountIntegrations => 'Integrations';

  @override
  String get accountDangerZone => 'Danger Zone';

  @override
  String get purchasesRestored => 'Purchases restored successfully!';

  @override
  String get noPurchasesFound => 'No previous purchases found.';

  @override
  String get restoreFailed => 'Restore failed. Please try again.';

  @override
  String get restorePurchasesLong => 'Restore Purchases';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get accessUntil => 'access until';

  @override
  String get renews => 'Renews';

  @override
  String get plan => 'Plan';

  @override
  String get upgradeDescription => 'Unlock cloud sync, smart import, and more.';

  @override
  String get syncDescription => 'Keep your recipes synced across devices.';

  @override
  String get sync => 'Sync';

  @override
  String get signInToSync => 'Sign in to sync recipes';

  @override
  String get signInSyncDesc => 'Back up your recipes, sync across devices, and unlock premium features.';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutQuestion => 'Sign out?';

  @override
  String get signOutDesc => 'Your recipes stay on this device. You can sign back in anytime to re-enable sync.';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountQuestion => 'Delete account?';

  @override
  String get deleteAccountDesc => 'This permanently deletes your account and all synced data from our servers.\n\nRecipes stored locally on this device will NOT be deleted.';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deleteAccountFailed => 'Failed to delete account. Please try again.';

  @override
  String get signInToApp => 'Sign in to Recipe Spellbook';

  @override
  String get signInSyncLong => 'Sync your recipes across devices, unlock cloud backup, and access Pro features.';

  @override
  String get recipesStayOnDevice => 'Your recipes stay on this device even without an account.';

  @override
  String get upgradeToPro => 'Upgrade to Pro';

  @override
  String get affluentLabsPro => 'Affluent Labs Pro';

  @override
  String cancelledAccessUntil(String date) {
    return 'Cancelled: access until $date';
  }

  @override
  String get lifetimeNeverExpires => 'Lifetime: never expires';

  @override
  String renewsDate(String date) {
    return 'Renews $date';
  }

  @override
  String get manageSubscription => 'Manage subscription';

  @override
  String get tierPremium => 'PREMIUM';

  @override
  String get tierStandard => 'Standard';

  @override
  String get tierBasic => 'Basic';

  @override
  String get tierFree => 'FREE';

  @override
  String tierPlan(String tier) {
    return '$tier Plan';
  }

  @override
  String get upgradeArrow => 'Upgrade →';

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncing => 'Syncing...';

  @override
  String lastSynced(String time) {
    return 'Last synced $time';
  }

  @override
  String get notYetSynced => 'Not yet synced';

  @override
  String get cloudSyncSection => 'CLOUD SYNC';

  @override
  String get noRecipesPlannedThisWeek => 'No recipes planned this week';

  @override
  String get todayBadge => 'TODAY';

  @override
  String get noCourseAssigned => 'No course assigned';

  @override
  String get uncategorized => 'Uncategorized';

  @override
  String get allRecipesHaveCourse => 'All recipes have a course!';

  @override
  String get allRecipesCategorized => 'All recipes are categorized!';

  @override
  String get greatJobOrganizing => 'Great job organizing your recipes.';

  @override
  String countOfTotal(int count, int total) {
    return '$count of $total';
  }

  @override
  String get tapToAssignCourse => 'Tap to assign a course';

  @override
  String get tapToAssignCategory => 'Tap to assign a category';

  @override
  String deleteCountRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Delete $count $_temp0?';
  }

  @override
  String countRecipesMovedToTrash(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 moved to trash';
  }

  @override
  String get setCourse => 'Set course';

  @override
  String get setCategory => 'Set category';

  @override
  String courseSetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Course set for $count $_temp0';
  }

  @override
  String categorySetForCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Category set for $count $_temp0';
  }

  @override
  String countRecipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 favorited';
  }

  @override
  String get bulkCourse => 'Course';

  @override
  String get bulkCategory => 'Category';

  @override
  String get bulkFavorite => 'Favorite';

  @override
  String get aiImportTitle => 'Import from AI';

  @override
  String get aiCopyPrompt => 'Copy the prompt';

  @override
  String get aiCopyPromptSubtitle => 'Paste this into ChatGPT, Claude, Gemini, or any AI along with your recipe.';

  @override
  String get aiCopied => 'Copied!';

  @override
  String get aiCopyToClipboard => 'Copy Prompt to Clipboard';

  @override
  String get aiPreviewPrompt => 'Preview prompt';

  @override
  String get aiPasteOutput => 'Paste the AI output';

  @override
  String get aiPasteSubtitle => 'Paste the JSON the AI gave you, or import a .json file.';

  @override
  String get aiPasteFirst => 'Paste or load JSON first.';

  @override
  String aiFailedReadFile(String error) {
    return 'Failed to read file: $error';
  }

  @override
  String get aiUntitledRecipe => 'Untitled recipe';

  @override
  String get aiImporting => 'Importing...';

  @override
  String get aiImportToCookbook => 'Import to cookbook';

  @override
  String get aiImportSuccess => 'Recipe imported successfully!';

  @override
  String aiImportedInto(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes imported into $cookbook.',
      one: 'Recipe imported into $cookbook.',
    );
    return '$_temp0';
  }

  @override
  String get aiNoCookbook => 'There is no cookbook to import into. Add a cookbook first.';

  @override
  String get aiPreviewImport => 'Preview & Import';

  @override
  String get aiPromptCopied => 'Prompt copied! Paste it into any AI with your recipe.';

  @override
  String get aiLoadJsonFile => 'Load .json file';

  @override
  String get aiPaste => 'Paste';

  @override
  String get aiTipsTitle => 'Tips';

  @override
  String get aiTip1 => 'Works with ChatGPT, Claude, Gemini, Copilot, or any AI';

  @override
  String get aiTip2 => 'You can also take a photo of a recipe and paste it with the prompt';

  @override
  String get aiTip3 => 'The AI will convert handwritten, printed, or web recipes';

  @override
  String get aiTip4 => 'If the JSON has errors, try telling the AI to fix it';

  @override
  String aiServingsLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'servings',
      one: 'serving',
    );
    return '$count $_temp0';
  }

  @override
  String aiPrepLabel(String minutes) {
    return '${minutes}m prep';
  }

  @override
  String aiCookLabel(String minutes) {
    return '${minutes}m cook';
  }

  @override
  String aiIngredientsCount(int count) {
    return 'Ingredients ($count)';
  }

  @override
  String aiStepsCount(int count) {
    return 'Steps ($count)';
  }

  @override
  String get restoreAllWarnings => 'Restore all warnings';

  @override
  String get warningsRestoredForRecipe => 'Warnings restored for recipe';

  @override
  String get restoreAllWarningsQuestion => 'Restore all warnings?';

  @override
  String get restoreAll => 'Restore all';

  @override
  String get allWarningsRestored => 'All warnings restored';

  @override
  String dismissedWarnings(int count) {
    return '$count dismissed';
  }

  @override
  String get restoringPurchases => 'Restoring purchases...';

  @override
  String get restorePurchases => 'Restore';

  @override
  String get compareAllPlans => 'Compare all plans';

  @override
  String get oneTimeTab => 'One-Time';

  @override
  String get payOnceKeepForever => 'Pay once, keep forever';

  @override
  String get cloudSyncFreeTrial => 'Try free for 1 week';

  @override
  String get cloudSyncFeature => 'Cloud Sync';

  @override
  String get cloudSyncFamilyFeature => 'Cloud Sync Family';

  @override
  String get unableToLoadProducts => 'Unable to load products. Try again.';

  @override
  String get noOfferingsAvailable => 'No offerings available. Try again later.';

  @override
  String purchaseFailed(String error) {
    return 'Purchase failed: $error';
  }

  @override
  String get hintProductExample => 'e.g., Organic Pasta Sauce';

  @override
  String get previewPhoto => 'Preview photo';

  @override
  String get retake => 'Retake';

  @override
  String get usePhoto => 'Use photo';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get chooseFromGallery => 'Choose from gallery';

  @override
  String get removeImage => 'Remove image';

  @override
  String get tipsPlaceholder => 'Tips, variations, storage instructions...';

  @override
  String get totalCalories => 'Total cal';

  @override
  String get caloriesPerServing => 'Cal/serving';

  @override
  String get totalNutrition => 'Total';

  @override
  String get linkRecipe => 'Link recipe';

  @override
  String get addIngredient => 'Add ingredient';

  @override
  String get searchRecipesToLink => 'Search recipes to link...';

  @override
  String linkToIngredient(String name) {
    return 'Link to \"$name\"';
  }

  @override
  String errorSavingRecipe(String error) {
    return 'Error saving recipe: $error';
  }

  @override
  String deleteSelectedCount(int count) {
    return 'Delete $count';
  }

  @override
  String get takeAPhoto => 'Take a photo';

  @override
  String get defaultLabel => 'Default';

  @override
  String get scaleRecipe => 'Scale recipe';

  @override
  String get scaleHint => 'e.g., 2.5';

  @override
  String get badgePinned => 'Pinned';

  @override
  String get badgeRecentlyViewed => 'Recently Viewed';

  @override
  String get displayOptions => 'Display Options';

  @override
  String get showMealPlan => 'Show meal plan';

  @override
  String get showMealPlanSubtitle => 'Display today\'s scheduled recipes';

  @override
  String get showPinnedRecipes => 'Show Pinned Recipes';

  @override
  String get showPinnedSubtitle => 'Display recipes you\'ve pinned';

  @override
  String get showRecentHistory => 'Show Recent History';

  @override
  String get showRecentSubtitle => 'Display recently viewed recipes';

  @override
  String versionLabel(String version) {
    return 'Version $version';
  }

  @override
  String get measurementsUS => 'cups, tablespoons, ounces, °F';

  @override
  String get measurementsMetric => 'milliliters, grams, °C';

  @override
  String defaultRecipesImported(int count) {
    return '$count default recipes imported!';
  }

  @override
  String get shoppingListGeneratorTitle => 'Shopping List Generator';

  @override
  String get exitShoppingListGeneratorQuestion => 'Exit Shopping List Generator?';

  @override
  String reviewAndAddItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Review & add ($count items)',
      one: 'Review & add (1 item)',
    );
    return '$_temp0';
  }

  @override
  String addedTotalItemsToList(int count) {
    return 'Added $count items to shopping list';
  }

  @override
  String scaleMultiplier(String scale) {
    return '${scale}x';
  }

  @override
  String get printIngredients => 'Ingredients';

  @override
  String get printInstructions => 'Instructions';

  @override
  String get printNotes => 'Notes';

  @override
  String printPrep(int minutes) {
    return 'Prep: $minutes min';
  }

  @override
  String printCook(int minutes) {
    return 'Cook: $minutes min';
  }

  @override
  String get printFooter => 'Printed from Recipe Spellbook';

  @override
  String printPage(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get menuNavigation => 'NAVIGATION';

  @override
  String get menuImport => 'IMPORT';

  @override
  String get menuKitchenBuddyMode => 'KITCHEN BUDDY';

  @override
  String get menuSocial => 'SOCIAL';

  @override
  String get menuApp => 'APP';

  @override
  String get historyCount => 'History count';

  @override
  String get historyCountSubtitle => 'Maximum number of recent recipes to show';

  @override
  String get restoreAllWarningsDesc => 'This will re-enable allergy warnings for all recipes. You will start seeing warnings again when viewing these recipes.';

  @override
  String get signInToContinue => 'Sign in to continue';

  @override
  String get signInForPurchaseDesc => 'An account is required before purchasing so your subscription stays linked across devices.';

  @override
  String get menuAchievements => 'Achievements';

  @override
  String get menuLeaderboards => 'Leaderboards';

  @override
  String get requiresPremium => 'Requires Premium';

  @override
  String deleteCount(int count) {
    return 'Delete $count';
  }

  @override
  String get tapToSelectPhoto => 'Tap to select from gallery or camera';

  @override
  String get rating => 'Rating';

  @override
  String get usUnits => 'cups, tablespoons, ounces, °F';

  @override
  String get metricUnits => 'milliliters, grams, °C';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String deleteRecipesConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Delete $count $_temp0?';
  }

  @override
  String courseSetForRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Course set for $count $_temp0';
  }

  @override
  String get recipeImportedSuccess => 'Recipe imported successfully!';

  @override
  String get promptCopied => 'Prompt copied! Paste it into any AI with your recipe.';

  @override
  String get importFromAI => 'Import from AI';

  @override
  String get paste => 'Paste';

  @override
  String get previewAndImport => 'Preview & import';

  @override
  String get signInDescription => 'Back up your recipes, sync across devices, and unlock premium features.';

  @override
  String get signOutConfirmTitle => 'Sign out?';

  @override
  String get signOutConfirmMessage => 'Your recipes stay on this device. You can sign back in anytime to re-enable sync.';

  @override
  String get deleteAccountConfirmTitle => 'Delete account?';

  @override
  String get deleteAccountConfirmMessage => 'This permanently deletes your account and all synced data from our servers.\n\nRecipes stored locally on this device will NOT be deleted.';

  @override
  String planLabel(String label) {
    return '$label plan';
  }

  @override
  String permanentlyDeleteWarning(String scope) {
    return 'This will permanently delete $scope. This cannot be undone.';
  }

  @override
  String recipesMovedToTrash(int count) {
    return '$count recipe(s) moved to trash';
  }

  @override
  String recipesFavorited(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 added to favorites';
  }

  @override
  String get upgradeRecipeSpellbook => 'Upgrade Recipe Spellbook';

  @override
  String get choosePlanSubtitle => 'Choose the plan that fits your kitchen';

  @override
  String get bestValue => 'BEST VALUE';

  @override
  String get save16Badge => 'SAVE 16%';

  @override
  String get monthly => 'Monthly';

  @override
  String get signInRequiredBeforePurchase => 'Sign-in required before purchase';

  @override
  String get terms => 'Terms';

  @override
  String get privacy => 'Privacy';

  @override
  String get comparePlans => 'Compare Plans';

  @override
  String get featureCloudSyncPersonal => 'Cloud sync (personal)';

  @override
  String get featurePhotosOnSteps => 'Photos on steps';

  @override
  String get featureCloudStorageLimited => 'Cloud storage: Limited';

  @override
  String get featureFamilySharing5 => 'Family sharing (30 members)';

  @override
  String get featureCloudStorage => 'Cloud storage';

  @override
  String get featureSharedLists => 'Shared shopping lists';

  @override
  String get featureSharedCookbooks => 'Shared cookbooks';

  @override
  String get featureSharedMealPlan => 'Shared meal planning';

  @override
  String get featureAutoBackups => 'Automatic backups';

  @override
  String get featureFamilySharing10 => 'Family sharing (10 members)';

  @override
  String get featurePrioritySync => 'Priority sync performance';

  @override
  String get featureFutureAdvanced => 'Future advanced features included';

  @override
  String get tierCloudSync => 'CLOUD SYNC';

  @override
  String get tierCloudSyncPlus => 'Cloud\nSync+';

  @override
  String get comparePrice => 'Price';

  @override
  String get compareDeviceTransfer => 'Device transfer';

  @override
  String get qrCode => 'QR code';

  @override
  String get cloud => 'Cloud';

  @override
  String get comparePhotoStorage => 'Photo storage';

  @override
  String get compareStepPhotos => 'Step photos';

  @override
  String get compareFamilySharing => 'Family sharing';

  @override
  String get compareSharedLists => 'Shared lists';

  @override
  String get compareSharedCookbooks => 'Shared cookbooks';

  @override
  String get compareSharedMealPlan => 'Shared meal plan';

  @override
  String get compareBackups => 'Backups';

  @override
  String get compareCloudStorage => 'Cloud Storage';

  @override
  String get compareCloudStorageBasic => 'Basic';

  @override
  String get compareCloudStorageStandard => 'Standard';

  @override
  String get compareCloudStorageExtended => 'Extended';

  @override
  String get printOf => 'of';

  @override
  String get printRecipe => 'Print';

  @override
  String get stackedLayout => 'Stacked Layout';

  @override
  String get tabbedLayout => 'Tabbed Layout';

  @override
  String get printLabelIngredients => 'Ingredients';

  @override
  String get printLabelInstructions => 'Instructions';

  @override
  String get printLabelNotes => 'Notes';

  @override
  String get printLabelPrep => 'Prep';

  @override
  String get printLabelCook => 'Cook';

  @override
  String get printLabelFooter => 'Printed from Recipe Spellbook';

  @override
  String get printLabelPage => 'Page';

  @override
  String get printLabelOf => 'of';

  @override
  String get smallerText => 'Smaller text';

  @override
  String get largerText => 'Larger text';

  @override
  String get textSize => 'Text size';

  @override
  String get ingredientPreview => 'Ingredient preview';

  @override
  String get resetToDefault => 'Reset to default';

  @override
  String get learnMore => 'Learn more';

  @override
  String get retry => 'Retry';

  @override
  String get upgrade => 'Upgrade';

  @override
  String get cookingMode => 'Cooking mode';

  @override
  String get mealTypeDessert => 'Dessert';

  @override
  String get noContentToSave => 'No content to save';

  @override
  String get recipeSaved => 'Recipe saved!';

  @override
  String get qrScanningMobileOnly => 'QR scanning is only available on mobile devices.';

  @override
  String get communityComingSoon => 'Community features coming in a future update!';

  @override
  String somethingWentWrong(String error) {
    return 'Something went wrong: $error';
  }

  @override
  String starterRecipesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Added $count starter $_temp0! 🎉';
  }

  @override
  String get enterAtLeastOneNutrient => 'Enter at least calories or one macro nutrient';

  @override
  String addedToMealPlan(String mealType, String date) {
    return 'Added to $mealType on $date';
  }

  @override
  String get noItemsFoundInText => 'No items found in text';

  @override
  String get noTextFoundInImage => 'No text found in image';

  @override
  String get addDayToShoppingList => 'Add day to shopping list';

  @override
  String get sendDayToShoppingList => 'Send day to shopping list';

  @override
  String get sectionSchedule => 'Schedule';

  @override
  String get sectionMeal => 'Meal';

  @override
  String get changeTime => 'Change time';

  @override
  String get replaceMeal => 'Replace meal';

  @override
  String get cardColor => 'Card color';

  @override
  String get mealColorAuto => 'Auto';

  @override
  String get removeMeal => 'Remove meal';

  @override
  String removeMealConfirm(String recipeName) {
    return 'Remove $recipeName from this day?';
  }

  @override
  String get actionRemove => 'Remove';

  @override
  String get plannerMealRemoved => 'Meal removed';

  @override
  String plannerMealsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals removed',
      one: '1 meal removed',
    );
    return '$_temp0';
  }

  @override
  String plannerMealsMoved(String date) {
    return 'Moved to $date';
  }

  @override
  String get plannerChangeMealType => 'Change meal type';

  @override
  String get plannerMoveToDate => 'Move to date';

  @override
  String get weekStartsOn => 'Week starts on';

  @override
  String get monday => 'Monday';

  @override
  String get saturday => 'Saturday';

  @override
  String get sunday => 'Sunday';

  @override
  String get ingredientHeader => 'Header';

  @override
  String get ingredientHeaderHint => 'e.g., For the sauce';

  @override
  String get settingsWeekStartDay => 'Week starts on';

  @override
  String get settingsSurpriseMe => 'Show \'Surprise me\' card';

  @override
  String get settingsSurpriseMeSubtitle => 'Show recipe suggestion card on home screen';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsNotifCooking => 'Cooking Reminders';

  @override
  String get settingsNotifCookingSubtitle => 'Meal plan alerts and cooking reminders';

  @override
  String get settingsNotifCommunity => 'Community updates';

  @override
  String get settingsNotifCommunitySubtitle => 'Downloads, ratings, and comments on your recipes';

  @override
  String get settingsNotifAchievements => 'Achievements';

  @override
  String get settingsNotifAchievementsSubtitle => 'Achievement unlocks and milestone alerts';

  @override
  String get settingsNotifBuddy => 'Buddy Reminders';

  @override
  String get settingsNotifBuddySubtitle => 'Kitchen Buddy login streaks and coin bonuses';

  @override
  String get settingsNotifManagePreferences => 'Manage notification preferences';

  @override
  String get settingsNotifNewDownloads => 'Someone saves my recipe';

  @override
  String get settingsNotifNewDownloadsSubtitle => 'From what you published in Community';

  @override
  String get settingsNotifRatingUpdates => 'Rating updates';

  @override
  String get settingsNotifRatingUpdatesSubtitle => 'When your published recipe gets a new rating';

  @override
  String get settingsNotifComments => 'Comments';

  @override
  String get settingsNotifCommentsSubtitle => 'When someone comments on your recipe';

  @override
  String get settingsNotifSyncNote => 'Notification preferences are synced with your account.';

  @override
  String get tuesday => 'Tuesday';

  @override
  String get wednesday => 'Wednesday';

  @override
  String get thursday => 'Thursday';

  @override
  String get friday => 'Friday';

  @override
  String shoppingAddedToList(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return 'Added $count $_temp0 to \"$listName\"';
  }

  @override
  String shoppingAddedAndCombined(int added, int combined, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      added,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return 'Added $added $_temp0 to \"$listName\", $combined combined';
  }

  @override
  String shoppingItemsUpdated(int count, String listName) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 updated on \"$listName\"';
  }

  @override
  String shoppingAddError(String message) {
    return 'Error: $message';
  }

  @override
  String get editCookbook => 'Edit cookbook';

  @override
  String get newCookbook => 'New cookbook';

  @override
  String get tapToAddCoverImage => 'Tap to add cover image';

  @override
  String get cookbookDescriptionLabel => 'Description';

  @override
  String get cookbookDescriptionHint => 'A collection of recipes...';

  @override
  String get cookbookNameRequired => 'Please enter a name';

  @override
  String get addCover => 'Add cover';

  @override
  String recipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0';
  }

  @override
  String cookbookDeleteWithRecipes(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'They',
      one: 'It',
    );
    return 'This cookbook contains $count $_temp0. $_temp1 will be moved to trash.\n\nAre you sure you want to delete \"$name\"?';
  }

  @override
  String cookbookDeleteConfirmNamed(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String get cookbookLeave => 'Leave cookbook';

  @override
  String cookbookLeaveConfirm(String name) {
    return 'Leave \"$name\"? It goes from this device, and the owner keeps every recipe in it. To get it back, ask for a new invite.';
  }

  @override
  String get cookbookLeaveFailed => 'Could not leave the cookbook. Check your connection and try again.';

  @override
  String get shareCookbook => 'Share cookbook';

  @override
  String get cookbookEmpty => 'This cookbook has no recipes to share';

  @override
  String get recipes => 'recipes';

  @override
  String get sendSuggestion => 'Send a Suggestion';

  @override
  String get sendSuggestionSubtitle => 'Help us improve Recipe Spellbook';

  @override
  String get reportBug => 'Report a Bug';

  @override
  String get reportBugSubtitle => 'Something not working right?';

  @override
  String get joinDiscord => 'Join our Discord';

  @override
  String get joinDiscordSubtitle => 'Get help, chat, and share recipes';

  @override
  String get mealTypeAppetizer => 'Appetizer';

  @override
  String get allergenContains => 'Contains';

  @override
  String get settingsIngredientLayout => 'Ingredient layout';

  @override
  String get ingredientLayoutInline => 'Inline: 1 tsp butter';

  @override
  String get ingredientLayoutColumnar => 'Columnar: amounts aligned';

  @override
  String get settingsIngredientLayoutDescription => 'Choose how ingredient amounts and names are displayed in recipes, shopping lists, and print.';

  @override
  String get ingredientLayoutInlineDescription => 'Amount, unit, and name flow together naturally';

  @override
  String get ingredientLayoutColumnarDescription => 'Amounts aligned in a fixed column for easy scanning';

  @override
  String get ingredientLayoutInfoText => 'This setting applies to recipe view, shopping list generator, and printed recipes.';

  @override
  String get searchCookbooks => 'Search cookbooks...';

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutPrivacyPolicy => 'Privacy policy';

  @override
  String get aboutPrivacyPolicySub => 'How we handle your data';

  @override
  String get aboutTermsOfService => 'Terms of service';

  @override
  String get aboutTermsOfServiceSub => 'Usage terms and conditions';

  @override
  String get aboutCommunity => 'Community';

  @override
  String get aboutCommunitySub => 'Join our Discord';

  @override
  String get aboutReportBug => 'Report a problem';

  @override
  String get aboutReportBugSub => 'Help us improve the app';

  @override
  String get aboutRateApp => 'Rate the app';

  @override
  String get aboutRateAppSub => 'Leave a review on the store';

  @override
  String get aboutLicenses => 'Open source licenses';

  @override
  String get aboutLicensesSub => 'Third-party software used';

  @override
  String get sortOrder => 'Sort order';

  @override
  String get ingredientAddHeader => 'Add Header';

  @override
  String get saveAsRecipe => 'Save as recipe';

  @override
  String get exportFullBackup => 'Full backup';

  @override
  String get exportCookbooksRecipes => 'Cookbooks & recipes';

  @override
  String get exportShoppingLists => 'Shopping lists';

  @override
  String get exportMealPlans => 'Meal plans';

  @override
  String get exportTags => 'Tags';

  @override
  String get exportCategories => 'Custom categories';

  @override
  String get exportCourses => 'Custom courses';

  @override
  String get createRecipeManually => 'Or create a recipe manually';

  @override
  String get transferYourRecipes => 'Transfer your recipes';

  @override
  String get transferUpgradeBanner => 'Want automatic sync? Upgrade to Premium for cloud sync across all your devices.';

  @override
  String get transferCodeLength => 'Code must be 6 characters';

  @override
  String get transferItemRecipes => 'All recipes';

  @override
  String get transferItemCookbooks => 'Cookbooks & categories';

  @override
  String get transferItemMealPlans => 'Meal plans';

  @override
  String get transferItemShoppingLists => 'Shopping lists';

  @override
  String get transferItemSettings => 'App settings';

  @override
  String get transferItemAccount => 'Account sign-in (if sender is logged in)';

  @override
  String get codeCopied => 'Code copied!';

  @override
  String get transferTitle => 'Transfer data';

  @override
  String get transferReceiveSubtitle => 'Enter a code or scan QR from the sending device';

  @override
  String get transferPreparing => 'Preparing your data...';

  @override
  String get transferFailed => 'Transfer failed';

  @override
  String get transferScanDesc => 'Scan this QR on your other device, or enter the code below.';

  @override
  String get transferReady => 'Ready to transfer';

  @override
  String get transferCodeExpires => 'This code works for 15 minutes';

  @override
  String transferCodeExpiresAt(String time) {
    return 'This code expires at $time';
  }

  @override
  String transferPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos did not fit into the transfer and stay on this device.',
      one: '1 photo did not fit into the transfer and stays on this device.',
    );
    return '$_temp0 To move everything with every photo, do not use this code. Use Export data in Settings on this device and Import data on the other instead.';
  }

  @override
  String get transferPhotosLeftOutTitle => 'Not every photo fits';

  @override
  String transferPhotosLeftOutAsk(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos do not fit into a transfer and would stay on this device.',
      one: '1 photo does not fit into a transfer and would stay on this device.',
    );
    return '$_temp0 A backup file carries every photo: cancel, then use Export data in Settings on this device and Import data on the other. Use one or the other. A backup imported after a transfer adds every recipe a second time.';
  }

  @override
  String get transferSendWithoutPhotos => 'Send without them';

  @override
  String get transferSignInToSend => 'Sign in to send your recipes to another device. The device that receives them does not need an account.';

  @override
  String get transferComplete => 'Transfer complete!';

  @override
  String transferAlreadyHere(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes were already on this device and were left as they are.',
      one: '1 recipe was already on this device and was left as it is.',
    );
    return '$_temp0';
  }

  @override
  String get transferAccountSynced => 'Account signed in from sender';

  @override
  String get transferScanQr => 'Scan the code';

  @override
  String get transferScanQrDesc => 'Point your camera at the QR on the other device';

  @override
  String get transferEnterCode => 'Enter transfer code';

  @override
  String get transferWhatMoves => 'What gets transferred:';

  @override
  String get transferMergeNote => 'Existing data on this device will be merged. Duplicates are skipped.';

  @override
  String get transferErrorTooLarge => 'Your library is too large to send in one transfer. Use Export data in Settings to make a backup file, and Import data on the other device.';

  @override
  String get transferErrorOffline => 'Could not reach the server. Check your connection and try again.';

  @override
  String get transferErrorServer => 'The server could not complete the transfer. Try again in a moment.';

  @override
  String get transferErrorCodeNotFound => 'Transfer code not found. Check the code and try again.';

  @override
  String get transferErrorCodeExpired => 'This transfer code has expired. Create a new one on the sending device.';

  @override
  String get transferErrorCodeUsed => 'This transfer code has already been used. If the transfer did not finish, create a new code on the sending device. Nothing will be imported twice.';

  @override
  String get transferErrorSyncRunning => 'A sync is in progress. Try again in a moment.';

  @override
  String get transferErrorUnreadable => 'This transfer could not be read. Create a new code on the sending device.';

  @override
  String get transferErrorNotSaved => 'The transfer arrived but could not be saved. Nothing on this device was changed. Try again with the same code.';

  @override
  String get transferPointCamera => 'Point at the QR code on the sending device';

  @override
  String get labelPrepMin => 'Prep (min)';

  @override
  String get labelCookMin => 'Cook (min)';

  @override
  String get labelTotalCal => 'Total cal';

  @override
  String get labelCalPerServing => 'Cal/serving';

  @override
  String get tooltipViewSize => 'View size';

  @override
  String get pantryClearTitle => 'Clear pantry?';

  @override
  String get pantryAddHint => 'Add item to pantry...';

  @override
  String get pantryAddStaples => 'Add all staples';

  @override
  String get pantrySearchHint => 'Search pantry...';

  @override
  String get settingsRecipesShopping => 'Recipes & Shopping';

  @override
  String get settingsAdvanced => 'Advanced Settings';

  @override
  String get settingsAdvancedSubtitle => 'Tags, courses, categories & more';

  @override
  String get settingsRestoreDefaults => 'Restore default recipes';

  @override
  String get settingsRestoreDefaultsSubtitle => 'Re-add the 10 starter recipes';

  @override
  String get settingsRestoreDefaultsConfirm => 'Add 10 starter recipes to your cookbook? Existing recipes won\'t be affected.';

  @override
  String get settingsDeleteData => 'Delete data';

  @override
  String get settingsDeleteDataSubtitle => 'Erase app or cloud data';

  @override
  String get settingsUpgradeSubtitle => 'Cloud sync, photos & more';

  @override
  String get settingsTextSizeSubtitle => 'Adjust text size across the entire app';

  @override
  String get settingsGoogleOrApple => 'Google or Apple';

  @override
  String get alwaysVisible => 'Always visible';

  @override
  String get chartNumbers => 'Numbers';

  @override
  String get chartDonut => 'Donut';

  @override
  String get chartBars => 'Bars';

  @override
  String get unitKcal => 'kcal';

  @override
  String get nutritionCustomScale => 'Custom scale';

  @override
  String get nutritionScaleLabel => 'Scale multiplier';

  @override
  String get nutritionScaleHint => 'e.g. 0.5, 1.5, 3.0';

  @override
  String get nutritionSet => 'Set';

  @override
  String get nutritionApplyRecalculate => 'Apply & recalculate';

  @override
  String get calAbbrev => 'Cal';

  @override
  String get nutritionServingSizeHint => 'e.g., 1 cup, 100g';

  @override
  String get shoppingExportList => 'Export list';

  @override
  String get shoppingExportListSubtitle => 'Share as a text file or backup';

  @override
  String get shoppingImportList => 'Import list';

  @override
  String get shoppingImportListSubtitle => 'Add items from a file, photo, or text';

  @override
  String get shoppingScanBarcodeSubtitle => 'Look up a product to add';

  @override
  String get exportBackupFile => 'Backup file';

  @override
  String get exportBackupFileSubtitle => 'For transferring to another device or app';

  @override
  String get exportFormattedList => 'Formatted list';

  @override
  String get exportFormattedListSubtitle => 'With checkboxes, great for notes apps';

  @override
  String get exportPlainText => 'Plain text';

  @override
  String get exportPlainTextSubtitle => 'Simple list, paste anywhere';

  @override
  String get importFromBackupFile => 'From backup file';

  @override
  String get importFromBackupSubtitle => 'Import a Recipe Spellbook backup';

  @override
  String get importFromTextShoppingSubtitle => 'Paste or type a list of items';

  @override
  String get importFromPhotoOcrSubtitle => 'OCR scan a handwritten or printed list';

  @override
  String get importFromPhotoGallerySubtitle => 'Take a photo or pick from gallery';

  @override
  String get shoppingSendToStore => 'Send to store';

  @override
  String get shoppingSendToCart => 'Send to cart';

  @override
  String get shoppingCopyToClipboard => 'Copy list to clipboard';

  @override
  String get shoppingGoToCart => 'Go to cart';

  @override
  String get shoppingAddItems => 'Add items';

  @override
  String get shoppingAddItemHintLong => 'e.g. 2 cups flour, chicken breast...';

  @override
  String get importReviewItems => 'Review items';

  @override
  String get importNoItemsDetected => 'No items detected';

  @override
  String get mealPlanDate => 'Date';

  @override
  String get mealPlanThisWeekend => 'This weekend';

  @override
  String get menuKitchenBuddy => 'Kitchen Buddy';

  @override
  String get menuTools => 'Tools';

  @override
  String get menuSupport => 'Support';

  @override
  String get menuHowCanWeHelp => 'How can we help?';

  @override
  String get menuGetInTouch => 'Get in touch or browse our guides.';

  @override
  String get menuVisitWebsite => 'Visit our website';

  @override
  String get feedbackTitleLabel => 'Title';

  @override
  String get feedbackDetailsLabel => 'Details';

  @override
  String get feedbackDescriptionLabel => 'Description';

  @override
  String get menuSigningIn => 'Signing in…';

  @override
  String get menuSignInSync => 'Sign in to sync & back up';

  @override
  String get tagsSave => 'Save tags';

  @override
  String get recipeFieldCategories => 'Categories';

  @override
  String get selectCategories => 'Select categories';

  @override
  String get searchOrCreateNew => 'Search or create new...';

  @override
  String get noMatchesFound => 'No matches found';

  @override
  String get taxonomyAddCategoryNew => 'Add as new category';

  @override
  String get ingredientSubstitutionsTitle => 'Ingredient Substitutions';

  @override
  String get ingredientSubstitutionsSearch => 'Search for an ingredient...';

  @override
  String get ingredientSubstitutionsSearchAll => 'Search all substitutions';

  @override
  String get ingredientName => 'Ingredient name';

  @override
  String get ingredientNameHint => 'e.g. turmeric, tahini, miso';

  @override
  String get ingredientBulkHint => 'Enter one ingredient per line:\n\n2 cups flour\n1 tsp salt\n3 eggs';

  @override
  String get viewPlans => 'View Plans';

  @override
  String get renewsLabel => 'Renews';

  @override
  String get upgradeToProUnlock => 'Upgrade to Pro to unlock';

  @override
  String get kitchenBuddyTitle => 'Kitchen Buddy';

  @override
  String get kitchenBuddyCloset => 'Closet';

  @override
  String get kitchenBuddyShop => 'Shop';

  @override
  String get kitchenBuddyAchievements => 'Achievements';

  @override
  String kitchenBuddyStreakDays(int count) {
    return '$count day streak';
  }

  @override
  String get kitchenBuddyClosetEmpty => 'No items yet! Visit the Shop to get started.';

  @override
  String get kitchenBuddyShopOwnEverything => 'You own everything!';

  @override
  String get kitchenBuddyShopCheckBack => 'Check back when new items are added.';

  @override
  String kitchenBuddyConfirmPurchase(String itemName) {
    return 'Buy $itemName?';
  }

  @override
  String kitchenBuddyCostSummary(int price) {
    return 'This will cost 🪙 $price Spice Coins.';
  }

  @override
  String get kitchenBuddyBuy => 'Buy';

  @override
  String kitchenBuddyPurchaseSuccess(String itemName) {
    return 'Purchased $itemName!';
  }

  @override
  String get kitchenBuddyNotEnoughCoins => 'Not enough coins';

  @override
  String kitchenBuddyRequires(String achievementName) {
    return 'Requires: $achievementName';
  }

  @override
  String get kitchenBuddyNamingTitle => 'Name Your Buddy';

  @override
  String get kitchenBuddyIntroTitle => 'Meet your Kitchen Buddy!';

  @override
  String get kitchenBuddyIntroDescription => 'This little chef will be your kitchen companion.\nCook recipes and earn coins to dress them up!';

  @override
  String get kitchenBuddyNameLabel => 'Buddy Name';

  @override
  String get kitchenBuddyNameHint => 'Enter a name...';

  @override
  String get kitchenBuddyCreate => 'Create Buddy';

  @override
  String get settingsNoMatchingSettings => 'No matching settings';

  @override
  String get settingsSearchHint => 'Search settings';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeDefault => 'Default';

  @override
  String get textSizeMedium => 'Medium';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get resetDataClearedDesc => 'All data has been cleared successfully.\n\nWould you like to import the 10 default starter recipes?';

  @override
  String get yesImport => 'Yes, Import';

  @override
  String get importingDefaultRecipes => 'Importing default recipes...';

  @override
  String get checking => 'Checking...';

  @override
  String get connectedTapToManage => 'Connected • Tap to manage';

  @override
  String get notConnected => 'Not connected';

  @override
  String get tapToSignIn => 'Tap to sign in';

  @override
  String get noneSelected => 'None Selected';

  @override
  String get partialBackup => 'Partial Backup';

  @override
  String get settingsShopping => 'Shopping & Planning';

  @override
  String get settingsManage => 'Manage';

  @override
  String get manageTags => 'Manage tags';

  @override
  String tagsApplied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'tags',
      one: 'tag',
    );
    return '$count $_temp0 applied';
  }

  @override
  String tagsEditTitle(String name) {
    return 'Edit \"$name\"';
  }

  @override
  String get tagsEditComingSoon => 'Tag editing coming soon!';

  @override
  String tagsRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0';
  }

  @override
  String get communityMyPublications => 'My publications';

  @override
  String get communitySearchCookbooks => 'Search cookbooks...';

  @override
  String get communitySortRecent => 'Recent';

  @override
  String get communitySortPopular => 'Popular';

  @override
  String get communitySortMostDownloaded => 'Downloaded';

  @override
  String communityNoResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get communityNoCookbooksYet => 'No cookbooks yet';

  @override
  String get communityClearSearch => 'Clear search';

  @override
  String get communityPublish => 'Publish';

  @override
  String communityByPublisher(String name) {
    return 'by $name';
  }

  @override
  String communityRecipeCount(int count) {
    return '$count recipes';
  }

  @override
  String get communityPublishCookbook => 'Publish cookbook';

  @override
  String get communitySignInToPublish => 'Sign in to publish';

  @override
  String get communitySignInToPublishMessage => 'You need an account to share cookbooks with the community.';

  @override
  String get communityGoToSettings => 'Go to Settings';

  @override
  String get communityNoCookbooksToPublish => 'No cookbooks to publish';

  @override
  String get communityPublishInfo => 'Cookbooks need at least 5 recipes to publish. Your recipes will be shared as a snapshot, updates won\'t sync.';

  @override
  String get communitySelectCookbook => 'Select a cookbook to publish';

  @override
  String communityNeedMinRecipes(int count) {
    return 'Need at least 5 recipes to publish (has $count)';
  }

  @override
  String get communityPublishConfirmTitle => 'Publish to Community?';

  @override
  String communityPublishConfirmMessage(String name, int count) {
    return 'This will share \"$name\" ($count recipes) publicly. Anyone can browse and download it.\n\nYou can unpublish it anytime.';
  }

  @override
  String communityPublishSuccess(String name) {
    return '\"$name\" published to the community!';
  }

  @override
  String get communityPublishFailed => 'Publish failed';

  @override
  String communityRecipeCountNeedMore(int count) {
    return '$count recipes (need 5+)';
  }

  @override
  String get communityNoPublicationsYet => 'No publications yet';

  @override
  String get communityNoPublicationsMessage => 'Publish a cookbook to share it with the community.';

  @override
  String get communityUnpublish => 'Unpublish';

  @override
  String get communityUnpublishConfirmTitle => 'Unpublish?';

  @override
  String communityUnpublishConfirmMessage(String title) {
    return 'Remove \"$title\" from the community? People who already downloaded it will keep their copy.';
  }

  @override
  String communityUnpublishSuccess(String title) {
    return '\"$title\" unpublished';
  }

  @override
  String get communityUnpublishFailed => 'Failed to unpublish';

  @override
  String get communityRemovedByModeration => 'Removed by moderation';

  @override
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo) {
    return '$recipeCount recipes, $downloadCount downloads, $timeAgo';
  }

  @override
  String get communityPublicationNotFound => 'Publication not found';

  @override
  String get communityReport => 'Report';

  @override
  String get communityReportTitle => 'Report this cookbook';

  @override
  String get communityReportSpam => 'Spam or low quality';

  @override
  String get communityReportInappropriate => 'Inappropriate content';

  @override
  String get communityReportStolen => 'Stolen / copied recipes';

  @override
  String get communityReportOther => 'Other';

  @override
  String get communityReportSuccess => 'Report submitted. Thank you!';

  @override
  String get communitySignInToReport => 'Sign in to report content';

  @override
  String get communityDownloadFailed => 'Download failed';

  @override
  String communityDownloadSuccess(String title, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Downloaded \"$title\", $count $_temp0 added!';
  }

  @override
  String communityDownloadFailedError(String error) {
    return 'Download failed: $error';
  }

  @override
  String communityDownloadCount(int count) {
    return '$count downloads';
  }

  @override
  String get communityDownloading => 'Downloading...';

  @override
  String get communityDownloadToMyCookbooks => 'Download to My Cookbooks';

  @override
  String communityPrepTime(int minutes) {
    return '${minutes}m prep';
  }

  @override
  String communityCookTime(int minutes) {
    return '${minutes}m cook';
  }

  @override
  String communityServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'servings',
      one: 'serving',
    );
    return '$count $_temp0';
  }

  @override
  String communityIngredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredients',
      one: 'ingredient',
    );
    return '$count $_temp0';
  }

  @override
  String get deleteRecipesTrashMessage => 'Recipes will be moved to trash. You can restore them later.';

  @override
  String get hintTitleExample => 'e.g., Grandma\'s Apple Pie';

  @override
  String get hintDescription => 'A brief description of the recipe';

  @override
  String get hintServingsExample => 'e.g., 4';

  @override
  String get prepMin => 'Prep (min)';

  @override
  String get cookMin => 'Cook (min)';

  @override
  String get hintNotes => 'Tips, variations, storage instructions...';

  @override
  String get pinchToZoomCropped => 'Pinch to zoom. Cropped area will be saved';

  @override
  String get pinchToZoomOrUseAsIs => 'Pinch to zoom and crop. Or use as-is';

  @override
  String get savingLabel => 'Saving...';

  @override
  String get emptyHeader => '(empty header)';

  @override
  String get emptyIngredient => '(empty ingredient)';

  @override
  String get recipeUpdated => 'Recipe updated!';

  @override
  String get nutritionLessInfo => 'Less info';

  @override
  String get nutritionMoreInfo => 'More info';

  @override
  String scaleOriginal(String servings) {
    return 'Original: $servings';
  }

  @override
  String get scaleAdjustQuantities => 'Adjust ingredient quantities';

  @override
  String get scaleOriginalLabel => '1x (original)';

  @override
  String get stepWillBeRemoved => 'This step will be permanently removed.';

  @override
  String stepsWillBeRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'These $count steps',
      one: 'This step',
    );
    return '$_temp0 will be permanently removed.';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get instructionsNoSteps => 'No instructions yet';

  @override
  String get instructionsAddStepsGuide => 'Add steps to guide through the recipe';

  @override
  String get pinchToZoomPreview => 'Pinch to zoom. This is how your photo will look';

  @override
  String ingredientCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ingredients',
      one: '1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String get ingredientPerLineHint => 'Enter one ingredient per line:\n\n2 cups flour\n1 tsp salt\n3 eggs';

  @override
  String get ingredientTip => 'Tip: Enter one ingredient per line. Press Enter after each ingredient.';

  @override
  String get cookbookEditSubtitle => 'Rename, cover photo';

  @override
  String get shareCookbookSubtitle => 'Link, family, or community';

  @override
  String shareNamedCookbook(String name) {
    return 'Share \"$name\"';
  }

  @override
  String shareNamedList(String name) {
    return 'Share \"$name\"';
  }

  @override
  String get shareAsTextDescription => 'Send list items as plain text';

  @override
  String get oneTimeLink => 'One-time link';

  @override
  String get oneTimeLinkDescription => 'Free • 24h expiry • Anyone can download';

  @override
  String get familyShare => 'Family share';

  @override
  String get familyShareDescription => 'Real-time sync with family members';

  @override
  String get postToCommunity => 'Post to Community';

  @override
  String get postToCommunityDescription => 'Publish for anyone to discover & download';

  @override
  String get signInToShare => 'Sign in to create share links';

  @override
  String get generatingLink => 'Generating link...';

  @override
  String get failedToCreateLink => 'Failed to create link';

  @override
  String get linkCreated => 'Link created!';

  @override
  String get expiresIn24Hours => 'Expires in 24 hours';

  @override
  String get linkCopied => 'Link copied!';

  @override
  String unlockFeature(String feature) {
    return 'Unlock $feature';
  }

  @override
  String get notNow => 'Not now';

  @override
  String get upgradeButton => 'Upgrade';

  @override
  String publishMinRecipes(int count) {
    return 'Need at least 10 recipes to publish (has $count)';
  }

  @override
  String get publishConfirmTitle => 'Post to Community?';

  @override
  String publishConfirmMessage(String name, int count) {
    return '\"$name\" ($count recipes) will be publicly visible. Anyone can browse and download it.\n\nYou can remove it anytime from Community → My publications.';
  }

  @override
  String get publishButton => 'Publish';

  @override
  String get selectCourse => 'Select course';

  @override
  String get selectCategory => 'Select category';

  @override
  String get taxonomyNone => 'None';

  @override
  String createTaxonomy(String name) {
    return 'Create \"$name\"';
  }

  @override
  String get addAsNewCourse => 'Add as new course';

  @override
  String get addAsNewCategory => 'Add as new category';

  @override
  String doneWithCount(int count) {
    return 'Done ($count)';
  }

  @override
  String get quickAccessEmptyAll => 'No quick access recipes yet';

  @override
  String get quickAccessEmptyMealPlan => 'No meals planned';

  @override
  String get quickAccessEmptyPinned => 'No pinned recipes';

  @override
  String get quickAccessEmptyRecent => 'No recent recipes';

  @override
  String get importingRecipe => 'Importing recipe…';

  @override
  String errorWithMessage(String message) {
    return 'Error: $message';
  }

  @override
  String get minutesPrepSuffix => 'm prep';

  @override
  String get minutesCookSuffix => 'm cook';

  @override
  String couldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String get familyCodeCopied => 'Invite code copied!';

  @override
  String get familyCopyLink => 'Copy link';

  @override
  String get familyCreate => 'Start a family';

  @override
  String get familyCreateFailed => 'Failed to create family';

  @override
  String get familyCreateTitle => 'Name your family';

  @override
  String get familyCreated => 'Family created!';

  @override
  String get familyDelete => 'Delete family';

  @override
  String get familyDeleteConfirm => 'Are you sure you want to delete this family? All members will be removed.';

  @override
  String get familyDeleted => 'Family deleted';

  @override
  String get familyEnterInviteCode => 'Enter invite code';

  @override
  String get familyInvite => 'Invite people';

  @override
  String get familyJoinAction => 'Join';

  @override
  String get familyJoinFailed => 'Failed to join family';

  @override
  String get familyJoinTitle => 'Join Family';

  @override
  String get familyJoinWithCode => 'Join with Code';

  @override
  String familyJoined(String familyName) {
    return 'Joined $familyName!';
  }

  @override
  String get familyLeave => 'Leave family';

  @override
  String get familyLeaveAction => 'Leave';

  @override
  String get familyLeaveConfirm => 'Are you sure you want to leave this family?';

  @override
  String get familyLeft => 'Left family';

  @override
  String get familyLinkCopied => 'Invite link copied!';

  @override
  String get familyManage => 'Manage your family';

  @override
  String familyMemberRemoved(String displayName) {
    return '$displayName removed';
  }

  @override
  String get familyMembers => 'Members';

  @override
  String familyMembersCount(int current, int max) {
    String _temp0 = intl.Intl.pluralLogic(
      max,
      locale: localeName,
      other: 'members',
      one: 'member',
    );
    return '$current of $max $_temp0';
  }

  @override
  String get familyNameHint => 'Family name';

  @override
  String get familyNewCodeGenerated => 'New invite code generated';

  @override
  String get familyOwner => 'OWNER';

  @override
  String get familyRegenerateCode => 'New code';

  @override
  String get familyRemoveMember => 'Remove member';

  @override
  String familyRemoveMemberConfirm(String displayName) {
    return 'Remove $displayName from the family?';
  }

  @override
  String get familyRename => 'Rename family';

  @override
  String familyShareMessage(String inviteCode, String shareLink) {
    return 'Join my family on Recipe Spellbook! Code: $inviteCode or use this link: $shareLink';
  }

  @override
  String get familyShareSubject => 'Join my Recipe Spellbook family';

  @override
  String get familyShareUpgradeMessage => 'Upgrade to share cookbooks with family members in real-time.';

  @override
  String get familySharing => 'Family';

  @override
  String get familySharingDescription => 'Share cookbooks, shopping lists, and meal plans with your family.';

  @override
  String get familySharingSubtitle => 'Share cookbooks, lists & meal plans';

  @override
  String ingredientSubstitutesFor(String ingredientName) {
    return 'Substitutes for $ingredientName';
  }

  @override
  String get ingredientSubstitutionsNoResults => 'No substitutions found';

  @override
  String ingredientSubstitutionsNotFound(String ingredientName) {
    return 'No substitutions found for $ingredientName';
  }

  @override
  String get ingredientSubstitutionsTryDifferent => 'Try a different ingredient';

  @override
  String get integrationsChecking => 'Checking...';

  @override
  String get integrationsConnectedManage => 'Connected - Tap to manage';

  @override
  String get integrationsNotConnected => 'Not connected';

  @override
  String get integrationsTapToSignIn => 'Tap to sign in';

  @override
  String get nutritionCalculateFromEdit => 'Calculate from the edit screen';

  @override
  String get nutritionCaloriesAlwaysShow => 'Always show calories';

  @override
  String get nutritionChartStyle => 'Chart style';

  @override
  String get nutritionResetDefaults => 'Reset';

  @override
  String get nutritionSettingsLink => 'Nutrition settings';

  @override
  String get nutritionTapToCalculate => 'Tap to calculate nutrition';

  @override
  String get nutritionVisibleNutrients => 'Visible Nutrients';

  @override
  String pantryAddedStaples(int count) {
    return 'Added $count staples to pantry';
  }

  @override
  String get pantryClearAll => 'Clear All';

  @override
  String get pantryClearMessage => 'Remove all items from your pantry?';

  @override
  String get pantryCommonStaples => 'Common Staples';

  @override
  String get pantryEmpty => 'Your pantry is empty';

  @override
  String get pantryEmptySubtitle => 'Add items you always have on hand';

  @override
  String get pantryInfoMessage => 'Items in your pantry will be excluded from shopping lists when adding recipe ingredients.';

  @override
  String pantryItemCount(int count) {
    return '$count items';
  }

  @override
  String get mealPlanAddTitle => 'Add to meal plan';

  @override
  String get mealPlanMealLabel => 'Meal';

  @override
  String get mealPlanAdding => 'Adding...';

  @override
  String mealPlanDateFormat(String weekday, String month, int day) {
    return '$weekday, $month $day';
  }

  @override
  String get splashRecipe => 'Recipe';

  @override
  String get splashSpellbook => 'Spellbook';

  @override
  String get splashTagline => 'Your culinary adventure awaits';

  @override
  String get servingSizeHint => 'e.g., 1 cup, 100g';

  @override
  String get mainNutrients => 'Main nutrients';

  @override
  String get additionalNutrients => 'Additional nutrients';

  @override
  String get onboardingWelcomeTo => 'Welcome to';

  @override
  String get onboardingAppName => 'Recipe Spellbook!';

  @override
  String get onboardingDescription => '10 handpicked recipes from around the world to get you started.';

  @override
  String get onboardingDeleteLater => 'You can always delete them later.';

  @override
  String get onboardingAdding => 'Adding...';

  @override
  String get onboardingAddStarter => 'Add starter recipes';

  @override
  String get onboardingBlankCookbook => 'Start with a blank cookbook';

  @override
  String get onboardingBlankConfirmTitle => 'Start with nothing?';

  @override
  String get onboardingBlankConfirmBody => 'You can always add the starter recipes later from Settings.';

  @override
  String get onboardingBlankConfirmYes => 'Yes, start empty';

  @override
  String get onboardingSpellbookAwaits => 'Your spellbook awaits';

  @override
  String get onboardingYourSpellbookAwaits => 'Your spellbook awaits...';

  @override
  String get onboardingSummoning => 'Summoning...';

  @override
  String get onboardingBlankSpellbook => 'Start with a blank spellbook';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get communitySearchHint => 'Search recipes and cookbooks';

  @override
  String get badgeNewThisWeek => 'New this week';

  @override
  String bylineByAuthor(String author) {
    return 'by $author';
  }

  @override
  String countServings(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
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
      other: '$countString saves',
      one: '1 save',
    );
    return '$_temp0';
  }

  @override
  String countPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String durationPrep(String duration) {
    return '$duration prep';
  }

  @override
  String durationCook(String duration) {
    return '$duration cook';
  }

  @override
  String get filterHasPhotosOnly => 'Has photos only';

  @override
  String get filterHasPhotosOnlySub => 'Hide recipes without an image';

  @override
  String filterApply(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'results',
      one: 'result',
    );
    return 'Show $count $_temp0';
  }

  @override
  String get filterNoMatches => 'No matches';

  @override
  String get previewSavedRecipe => 'Saved';

  @override
  String cookbookDownloadAll(int count) {
    return 'Download all $count recipes';
  }

  @override
  String get cookbookChooseRecipes => 'Choose recipes';

  @override
  String get cookbookInside => 'INSIDE THIS COOKBOOK';

  @override
  String cookbookSize(String size) {
    return '$size MB';
  }

  @override
  String get publicationStateLive => 'Live';

  @override
  String get publicationStatePending => 'In review';

  @override
  String publicationUpdatedAgo(String relativeTime) {
    return 'Updated $relativeTime';
  }

  @override
  String get publicationPushUpdate => 'Push update';

  @override
  String get publicationChanged => 'Changed';

  @override
  String publicationsChangedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cookbooks changed since they were published',
      one: '1 cookbook changed since it was published',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllChanged => 'Update all changed';

  @override
  String publicationsUpdateAllConfirmTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Update $count cookbooks?',
      one: 'Update 1 cookbook?',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllTitle => 'Updating your published cookbooks';

  @override
  String publicationsUpdateAllChecking(int current, int total) {
    return 'Checking for changes ($current/$total)';
  }

  @override
  String publicationsUpdateAllCurrent(int current, int total) {
    return 'Cookbook $current of $total';
  }

  @override
  String get publicationsUpdateAllStop => 'Stop';

  @override
  String get publicationsUpdateAllStopping => 'Stopping...';

  @override
  String get publicationsUpdateAllDone => 'Update finished';

  @override
  String get publicationsUpdateAllStopped => 'Update stopped';

  @override
  String publicationsUpdateAllUpdated(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count updated',
      one: '1 updated',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllUnchanged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count already up to date',
      one: '1 already up to date',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNoSource(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count are not linked to a cookbook on this device. Update them one by one with Push update.',
      one: '1 is not linked to a cookbook on this device. Update it on its own with Push update.',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count could not be updated:',
      one: '1 could not be updated:',
    );
    return '$_temp0';
  }

  @override
  String publicationsUpdateAllNotRun(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more were not updated. Run Update all changed again to finish.',
      one: '1 more was not updated. Run Update all changed again to finish.',
    );
    return '$_temp0';
  }

  @override
  String get publicationsUpdateAllRateLimited => 'Community is limiting uploads right now. Try the rest again later.';

  @override
  String get publicationsUpdateAllNameNotSaved => 'The recipes were updated, but the new name was not saved.';

  @override
  String get publicationsUpdateAllNothing => 'Nothing needed an update.';

  @override
  String get publicationNotRated => 'Not rated';

  @override
  String get publicationStatRecipes => 'recipes';

  @override
  String get publicationStatSaves => 'saves';

  @override
  String get publicationStatRating => 'rating';

  @override
  String unpublishConfirmTitle(String name) {
    return 'Unpublish $name?';
  }

  @override
  String get unpublishCancel => 'Keep published';

  @override
  String get communityKindRecipe => 'Recipe';

  @override
  String get communityKindCookbook => 'Cookbook';

  @override
  String get preparationTitle => 'Preparation';

  @override
  String get settingsBrowseCommunity => 'Browse Community';

  @override
  String get settingsBrowseCommunitySubtitle => 'Discover public cookbooks';

  @override
  String get settingsCommunity => 'Community';

  @override
  String get settingsFamily => 'Family';

  @override
  String get settingsIntegrations => 'Integrations';

  @override
  String get settingsMyPublications => 'My publications';

  @override
  String get settingsMyPublicationsSubtitle => 'Manage your published cookbooks';

  @override
  String get settingsShoppingPlanning => 'Shopping and planning';

  @override
  String shoppingAddCountItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return 'Add $count $_temp0';
  }

  @override
  String get shoppingAddIngredient => 'Add ingredient';

  @override
  String shoppingAddedItemName(String name) {
    return 'Added \"$name\"';
  }

  @override
  String shoppingAddedNotFound(int added, int failed) {
    return '$added added, $failed not found';
  }

  @override
  String shoppingAddingTo(String provider) {
    return 'Adding to $provider…';
  }

  @override
  String get shoppingCamera => 'camera';

  @override
  String shoppingCheckedItemsCount(int count) {
    return 'Checked items ($count)';
  }

  @override
  String shoppingCouldNotAccessSource(String source) {
    return 'Could not access $source';
  }

  @override
  String shoppingCountAdded(int count) {
    return '$count added';
  }

  @override
  String shoppingCreatingListOn(String provider) {
    return 'Creating list on $provider…';
  }

  @override
  String shoppingCurrentOfTotal(int current, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$current of $total $_temp0';
  }

  @override
  String shoppingDeleteListConfirm(String name) {
    return 'Are you sure you want to delete \"$name\"?';
  }

  @override
  String shoppingErrorReadingImage(String error) {
    return 'Error reading image: $error';
  }

  @override
  String shoppingExportFailed(String error) {
    return 'Export failed: $error';
  }

  @override
  String shoppingExportTitle(String name) {
    return 'Export \"$name\"';
  }

  @override
  String get shoppingFamilyShare => 'Family Share';

  @override
  String get shoppingFamilyShareSubtitle => 'Share list with family or one-time link';

  @override
  String get shoppingFromPhoto => 'From photo';

  @override
  String get shoppingFromText => 'From text';

  @override
  String get shoppingGallery => 'gallery';

  @override
  String get shoppingImportItems => 'Import items';

  @override
  String get shoppingImportShoppingList => 'Import shopping list';

  @override
  String get shoppingImportTextHint => '2 cups flour\nchicken breast\n1 lb ground beef\nmilk\n...';

  @override
  String get shoppingImportedList => 'Imported list';

  @override
  String get shoppingIngredientHint => 'e.g., chicken breast, olive oil';

  @override
  String get shoppingIngredientName => 'Ingredient name';

  @override
  String shoppingIngredientsAvailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ingredients',
      one: 'ingredient',
    );
    return '$count $_temp0 available';
  }

  @override
  String shoppingItemsAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 added';
  }

  @override
  String get shoppingItemsAddedSuccess => 'Items added!';

  @override
  String shoppingItemsCopiedToClipboard(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 copied to clipboard';
  }

  @override
  String shoppingItemsInCart(int count, String provider) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 in your $provider cart';
  }

  @override
  String shoppingItemsOnInstacartList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'items',
      one: 'item',
    );
    return '$count $_temp0 on your Instacart list';
  }

  @override
  String get shoppingJustAdded => 'Just added';

  @override
  String shoppingListCopiedOpening(String name) {
    return 'List copied! Opening $name...';
  }

  @override
  String get shoppingListReady => 'Shopping list ready!';

  @override
  String shoppingNotFoundItems(String items) {
    return 'Not found: $items';
  }

  @override
  String get shoppingOneItemPerLine => 'One item per line';

  @override
  String get shoppingPartiallyAdded => 'Partially added';

  @override
  String get shoppingProviderConnected => 'Connected';

  @override
  String get shoppingRemoveFromList => 'Remove from list';

  @override
  String get shoppingStartTyping => 'Start typing to see suggestions';

  @override
  String get shoppingTapToAddToCart => 'Tap to add items directly to your cart';

  @override
  String get shoppingTapToCreateShoppableList => 'Tap to create a shoppable list';

  @override
  String get swipeToSwitch => 'Swipe to switch sections';

  @override
  String get syncFailed => 'Sync failed';

  @override
  String get syncPhotosStuck => 'Photos not uploading';

  @override
  String get syncPhotosStuckDetail => 'Your recipes are synced, but some photos can\'t upload right now. They keep trying on their own.';

  @override
  String get syncHealthSharedPush => 'Your edits to shared cookbooks have not gone out yet. The next sync sends them.';

  @override
  String get syncHealthSharedPull => 'Shared cookbooks and lists could not be updated. The next sync tries again.';

  @override
  String get syncHealthPantry => 'The pantry did not sync. The next sync tries again.';

  @override
  String syncSuccess(int pushed, int pulled) {
    return 'Synced: $pushed pushed, $pulled pulled';
  }

  @override
  String get textSizePreview => 'Preview';

  @override
  String get transferDeviceDesktop => 'desktop';

  @override
  String get transferDeviceMobileApp => 'mobile app';

  @override
  String get transferDeviceThisDevice => 'this device';

  @override
  String transferExplanation(String currentDevice, String targetDevice) {
    return 'Move all your recipes, cookbooks, and meal plans from $currentDevice to your $targetDevice. This is a one-time copy, not a sync.';
  }

  @override
  String transferImportedSuccess(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items imported successfully.',
      one: '1 item imported successfully.',
      zero: 'Nothing new was imported.',
    );
    return '$_temp0';
  }

  @override
  String get transferOr => 'OR';

  @override
  String transferReceiveOn(String device) {
    return 'Receive on $device';
  }

  @override
  String transferSendFrom(String device) {
    return 'Send from $device';
  }

  @override
  String transferSendSubtitle(String device) {
    return 'Generate a code for your $device to receive';
  }

  @override
  String get importGuidesTitle => 'Import guides';

  @override
  String get importGuidesOpenInBrowser => 'Open guides in browser';

  @override
  String get importGuideHeroTitle => 'Bring your recipes from anywhere';

  @override
  String get importGuideHeroSubtitle => 'Tap any guide below for step-by-step instructions with screenshots.';

  @override
  String get importGuideQuickTipLabel => 'Quick tip';

  @override
  String get importGuideQuickTipText => 'The fastest way? Copy any recipe link and share it to Recipe Spellbook. It works from almost any app.';

  @override
  String get importGuideWebButton => 'Web';

  @override
  String get importGuideFollowInBrowser => 'Follow along in browser';

  @override
  String get importGuideTagPopular => 'Popular';

  @override
  String get importGuideTagEasiest => 'Easiest';

  @override
  String get importGuideDifficultyEasy => 'Easy';

  @override
  String get importGuideDifficultyMedium => 'Medium';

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
      other: 'steps',
      one: 'step',
    );
    return '$count $_temp0';
  }

  @override
  String get importGuideCategorySocial => 'Social Media';

  @override
  String get importGuideCategoryWebsites => 'Websites';

  @override
  String get importGuideCategoryPhotos => 'Photos & Files';

  @override
  String get importGuideCategoryOtherApps => 'Recipe apps';

  @override
  String get importGuideCategoryAi => 'AI Import';

  @override
  String get importGuideTagNew => 'New';

  @override
  String get importGuideScreenshotNeeded => 'Screenshot needed';

  @override
  String get importGuideGifNeeded => 'GIF needed';

  @override
  String get importGuideVideoNeeded => 'Video needed';

  @override
  String get importGuideInstagramTitle => 'Instagram';

  @override
  String get importGuideInstagramSubtitle => 'Import from Reels, posts, and stories';

  @override
  String get importGuideInstagramStep1Title => 'Find a recipe post or Reel';

  @override
  String get importGuideInstagramStep1Desc => 'Open Instagram and find a recipe you want to save. This works with feed posts, Reels, and carousels.';

  @override
  String get importGuideInstagramStep2Title => 'Tap the share button';

  @override
  String get importGuideInstagramStep2Desc => 'Tap the paper plane icon (share) below the post.';

  @override
  String get importGuideInstagramStep3Title => 'Share to Recipe Spellbook';

  @override
  String get importGuideInstagramStep3Desc => 'Scroll the app row and tap Recipe Spellbook. If you don\'t see it, tap \"More\" and find it in the list.';

  @override
  String get importGuideInstagramStep3Tip => 'You can also copy the link, tap + in the app and paste it.';

  @override
  String get importGuideInstagramStep4Title => 'Find Recipe Spellbook';

  @override
  String get importGuideInstagramStep4Desc => 'Tap More to see all your apps, then find and tap Recipe Spellbook.';

  @override
  String get importGuideInstagramStep5Title => 'Preview & import';

  @override
  String get importGuideInstagramStep5Desc => 'Review the recipe details and tap Import to save it to your cookbook.';

  @override
  String get importGuideTiktokTitle => 'TikTok';

  @override
  String get importGuideTiktokSubtitle => 'Save recipes from cooking videos';

  @override
  String get importGuideTiktokStep1Title => 'Find a recipe TikTok';

  @override
  String get importGuideTiktokStep1Desc => 'Open TikTok and find a cooking video you want to save.';

  @override
  String get importGuideTiktokStep2Title => 'Tap the share arrow';

  @override
  String get importGuideTiktokStep2Desc => 'Tap the arrow icon on the right side of the video.';

  @override
  String get importGuideTiktokStep3Title => 'Choose \"Copy link\" or share directly';

  @override
  String get importGuideTiktokStep3Desc => 'Either tap \"Copy link\" and paste in Recipe Spellbook, or find Recipe Spellbook in the share options.';

  @override
  String get importGuideTiktokStep3Tip => '\"Copy link\" is often the most reliable method for TikTok.';

  @override
  String get importGuideTiktokStep4Title => 'Find Recipe Spellbook';

  @override
  String get importGuideTiktokStep4Desc => 'Tap More to see all your apps, then find and tap Recipe Spellbook.';

  @override
  String get importGuideTiktokStep5Title => 'Preview & import';

  @override
  String get importGuideTiktokStep5Desc => 'Review the recipe details and tap Import to save it to your cookbook.';

  @override
  String get importGuideYoutubeTitle => 'YouTube';

  @override
  String get importGuideYoutubeSubtitle => 'Import from cooking channels & Shorts';

  @override
  String get importGuideYoutubeStep1Title => 'Find a recipe video';

  @override
  String get importGuideYoutubeStep1Desc => 'Open YouTube and find a cooking video. Works with regular videos, Shorts, and livestream replays.';

  @override
  String get importGuideYoutubeStep2Title => 'Tap Share';

  @override
  String get importGuideYoutubeStep2Desc => 'Tap the Share button below the video title.';

  @override
  String get importGuideYoutubeStep3Title => 'Copy link or share to app';

  @override
  String get importGuideYoutubeStep3Desc => 'Tap \"Copy link\" or find Recipe Spellbook in the share sheet.';

  @override
  String get importGuideYoutubeStep3Tip => 'Many YouTube creators put the full recipe in the video description, which makes extraction more accurate.';

  @override
  String get importGuideYoutubeStep4Title => 'Preview & import';

  @override
  String get importGuideYoutubeStep4Desc => 'Review the extracted recipe and tap Import to save it to your cookbook.';

  @override
  String get importGuidePinterestTitle => 'Pinterest';

  @override
  String get importGuidePinterestSubtitle => 'Save pinned recipes to your cookbook';

  @override
  String get importGuidePinterestStep1Title => 'Open a recipe pin';

  @override
  String get importGuidePinterestStep1Desc => 'Tap a recipe pin to open it. Most pins link to the original recipe website.';

  @override
  String get importGuidePinterestStep2Title => 'Tap the source link';

  @override
  String get importGuidePinterestStep2Desc => 'Tap the link at the top or bottom of the pin to visit the original recipe page.';

  @override
  String get importGuidePinterestStep2Tip => 'If the pin doesn\'t have a source link, try the share method below instead.';

  @override
  String get importGuidePinterestStep3Title => 'Share to Recipe Spellbook';

  @override
  String get importGuidePinterestStep3Desc => 'Tap the share button and select Recipe Spellbook from the app list.';

  @override
  String get importGuidePinterestStep4Title => 'Preview & import';

  @override
  String get importGuidePinterestStep4Desc => 'Review the recipe details and tap Import to save it to your cookbook.';

  @override
  String get importGuideWebsiteTitle => 'Websites';

  @override
  String get importGuideWebsiteSubtitle => 'AllRecipes, Food Network, BBC, blogs & more';

  @override
  String get importGuideWebsiteStep1Title => 'Open the recipe page';

  @override
  String get importGuideWebsiteStep1Desc => 'Navigate to any recipe on sites like AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking, or any food blog.';

  @override
  String get importGuideWebsiteStep2Title => 'Copy the URL';

  @override
  String get importGuideWebsiteStep2Desc => 'Tap the address bar and copy the full URL to the recipe.';

  @override
  String get importGuideWebsiteStep3Title => 'Tap the Share button';

  @override
  String get importGuideWebsiteStep3Desc => 'Tap the browser\'s share or More button to see sharing options.';

  @override
  String get importGuideWebsiteStep4Title => 'Choose Recipe Spellbook';

  @override
  String get importGuideWebsiteStep4Desc => 'Find and tap Recipe Spellbook in the app list.';

  @override
  String get importGuideWebsiteStep5Title => 'Preview & import';

  @override
  String get importGuideWebsiteStep5Desc => 'Review the extracted recipe and tap Import to save it to your cookbook.';

  @override
  String get importGuideWebsiteStep5Tip => 'Works with 10,000+ recipe sites. If extraction fails, try the \"From text\" method.';

  @override
  String get importGuidePhotoTitle => 'Photos and printed pages';

  @override
  String get importGuidePhotoSubtitle => 'Scan recipes from books, magazines, or handwritten cards';

  @override
  String get importGuidePhotoStep1Title => 'Photograph the recipe';

  @override
  String get importGuidePhotoStep1Desc => 'Take a clear, well-lit photo of a recipe from a cookbook, magazine page, or handwritten recipe card. Make sure all text is readable.';

  @override
  String get importGuidePhotoStep1Tip => 'For best results: use good lighting, hold steady, and make sure the entire recipe is in frame. Avoid shadows.';

  @override
  String get importGuidePhotoStep2Title => 'Tap +, then \"Scan a page or photo\"';

  @override
  String get importGuidePhotoStep2Desc => 'Open Recipe Spellbook, tap + and choose \"Scan a page or photo\".';

  @override
  String get importGuidePhotoStep3Title => 'Select your image';

  @override
  String get importGuidePhotoStep3Desc => 'Pick the recipe image from your gallery.';

  @override
  String get importGuidePhotoStep4Title => 'Review & fix any errors';

  @override
  String get importGuidePhotoStep4Desc => 'Check the extracted recipe. OCR occasionally misreads characters: \"1/2\" might become \"1l2\". Fix any errors and save.';

  @override
  String get importGuidePhotoStep4Tip => 'Handwritten recipes work too, but printed text gives the best results.';

  @override
  String get importGuidePdfTitle => 'PDF files';

  @override
  String get importGuidePdfSubtitle => 'Import from PDF cookbooks or downloads';

  @override
  String get importGuidePdfStep1Title => 'Have a recipe PDF ready';

  @override
  String get importGuidePdfStep1Desc => 'This works with downloaded recipe PDFs, ebook cookbooks, scanned documents, or PDFs shared via email.';

  @override
  String get importGuidePdfStep2Title => 'Tap +, then \"Import a file\"';

  @override
  String get importGuidePdfStep2Desc => 'Open Recipe Spellbook, tap + and choose \"Import a file\".';

  @override
  String get importGuidePdfStep3Title => 'Pick the recipes';

  @override
  String get importGuidePdfStep3Desc => 'Every recipe found in the PDF is listed. Untick the ones you do not want.';

  @override
  String get importGuidePdfStep4Title => 'Review & save';

  @override
  String get importGuidePdfStep4Desc => 'The recipe is extracted from the PDF. Review the ingredients and steps, then save to your cookbook.';

  @override
  String get importGuideTextTitle => 'Text from anywhere';

  @override
  String get importGuideTextSubtitle => 'Paste a recipe from messages, email, or notes';

  @override
  String get importGuideTextStep1Title => 'Copy recipe text';

  @override
  String get importGuideTextStep1Desc => 'Copy the recipe text from a text message, email, notes app, WhatsApp, or anywhere else.';

  @override
  String get importGuideTextStep2Title => 'Tap +, then \"Paste recipe text\"';

  @override
  String get importGuideTextStep2Desc => 'Open Recipe Spellbook, tap + and choose \"Paste recipe text\".';

  @override
  String get importGuideTextStep3Title => 'Paste your recipe';

  @override
  String get importGuideTextStep3Desc => 'Paste the copied text into the text field. The app sorts it into title, ingredients and steps.';

  @override
  String get importGuideTextStep3Tip => 'This works without any formatting. Headings such as Ingredients and Instructions make it more accurate.';

  @override
  String get importGuideTextStep4Title => 'Review & save';

  @override
  String get importGuideTextStep4Desc => 'Check the parsed recipe, make any adjustments, and save.';

  @override
  String get importGuideAiTitle => 'AI (ChatGPT, Claude, etc.)';

  @override
  String get importGuideAiSubtitle => 'Generate recipes with AI and import them instantly';

  @override
  String get importGuideAiStep1Title => 'Open AI import';

  @override
  String get importGuideAiStep1Desc => 'Tap + to add a recipe, then choose \"AI (ChatGPT, Claude, etc.)\".';

  @override
  String get importGuideAiStep2Title => 'Copy the prompt';

  @override
  String get importGuideAiStep2Desc => 'Tap the copy prompt button. Then open your favorite AI, ChatGPT, Claude, Gemini, or any other, and paste the prompt.';

  @override
  String get importGuideAiStep3Title => 'Copy the AI\'s response';

  @override
  String get importGuideAiStep3Desc => 'The AI will generate a recipe in JSON format. Copy the entire response.';

  @override
  String get importGuideAiStep4Title => 'Paste into Recipe Spellbook';

  @override
  String get importGuideAiStep4Desc => 'Go back to Recipe Spellbook, tap the paste button, then tap Preview to see the parsed recipe.';

  @override
  String get importGuideAiStep5Title => 'Preview & import';

  @override
  String get importGuideAiStep5Desc => 'Check that everything looks correct, then tap Import to save the recipe to your cookbook.';

  @override
  String get importGuideOtherAppsTitle => 'Another recipe app';

  @override
  String get importGuideOtherAppsSubtitle => 'Any app that can export its recipes';

  @override
  String get importGuideOtherAppsStep1Title => 'Export from your current app';

  @override
  String get importGuideOtherAppsStep1Desc => 'Most recipe apps support exporting to JSON, HTML, or text. Check their Settings > Export or Backup section.';

  @override
  String get importGuideOtherAppsStep1Tip => 'JSON keeps the most. HTML, PDF, Word and plain text work too. If your app has no export, copy the text of a recipe and use \"Paste recipe text\".';

  @override
  String get importGuideOtherAppsStep2Title => 'Get the file on your device';

  @override
  String get importGuideOtherAppsStep2Desc => 'Save or transfer the exported file to your phone using email, cloud storage, or a file transfer method.';

  @override
  String get importGuideOtherAppsStep3Title => 'Import the file';

  @override
  String get importGuideOtherAppsStep3Desc => 'In Recipe Spellbook, tap +, choose \"Import a file\" and pick the exported file.';

  @override
  String get importGuideOtherAppsStep4Title => 'Check your recipes';

  @override
  String get importGuideOtherAppsStep4Desc => 'The recipes go into the cookbook you have open. You can move them to other cookbooks later.';

  @override
  String get importGuideDeviceTransferTitle => 'Another phone or tablet';

  @override
  String get importGuideDeviceTransferSubtitle => 'Copy your recipes to a new device with a code';

  @override
  String get importGuideDeviceTransferStep1Title => 'Open Transfer on the OLD device';

  @override
  String get importGuideDeviceTransferStep1Desc => 'On the old device, sign in, then open Settings, Transfer data, and choose \"This device has my recipes\".';

  @override
  String get importGuideDeviceTransferStep2Title => 'Get the transfer code';

  @override
  String get importGuideDeviceTransferStep2Desc => 'A 6-character code appears. It works for 15 minutes.';

  @override
  String get importGuideDeviceTransferStep3Title => 'Enter code on NEW device';

  @override
  String get importGuideDeviceTransferStep3Desc => 'On the new device, open Settings, Transfer data, choose \"This is the new device\" and enter the code. No account is needed there.';

  @override
  String get importGuideDeviceTransferStep4Title => 'Recipes transferred!';

  @override
  String get importGuideDeviceTransferStep4Desc => 'All your recipes, cookbooks, shopping lists, and meal plans are transferred to the new device.';

  @override
  String get importGuideDeviceTransferStep4Tip => 'Have a paid account? Just sign in on the new device and everything syncs automatically.';

  @override
  String get faqTitle => 'FAQs';

  @override
  String get faqHeroTitle => 'Frequently asked questions';

  @override
  String get faqHeroSubtitle => 'Find answers and step-by-step guides for common features.';

  @override
  String get faqHowToGuides => 'How-to guides';

  @override
  String get faqCommonQuestions => 'Common questions';

  @override
  String get faqSeeHowTo => 'See how-to guide';

  @override
  String faqStepsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'steps',
      one: 'step',
    );
    return '$count $_temp0';
  }

  @override
  String get faqAddHeadersTitle => 'How to add headers';

  @override
  String get faqAddHeadersSubtitle => 'Organize your recipe ingredients and steps into sections';

  @override
  String get faqAddHeadersStep1Title => 'Open the recipe editor';

  @override
  String get faqAddHeadersStep1Desc => 'Open a recipe and tap the edit icon.';

  @override
  String get faqAddHeadersStep2Title => 'Add a header';

  @override
  String get faqAddHeadersStep2Desc => 'Tap the \'Add header\' button to insert a section header.';

  @override
  String get faqAddHeadersStep3Title => 'Open the header menu';

  @override
  String get faqAddHeadersStep3Desc => 'Tap the three dots (⋮) next to the header for more options.';

  @override
  String get faqAddHeadersStep4Title => 'Reorder your headers';

  @override
  String get faqAddHeadersStep4Desc => 'Tap Sort order to rearrange. Drag the ≡ handle to move headers up or down.';

  @override
  String get faqAddHeadersStep4Tip => 'You can drag headers by holding the ≡ (two lines) handle on the left side.';

  @override
  String get faqAddHeadersStep5Title => 'Save your changes';

  @override
  String get faqAddHeadersStep5Desc => 'Tap the save button to keep your new headers.';

  @override
  String get faqAddHeadersStep6Title => 'Done!';

  @override
  String get faqAddHeadersStep6Desc => 'Your recipe now has organized sections with headers.';

  @override
  String get faqAddSublinkedTitle => 'How to add sublinked recipes';

  @override
  String get faqAddSublinkedSubtitle => 'Link related recipes together for quick access';

  @override
  String get faqAddSublinkedStep1Title => 'Open the recipe editor';

  @override
  String get faqAddSublinkedStep1Desc => 'Open a recipe and tap the edit icon.';

  @override
  String get faqAddSublinkedStep2Title => 'Open the menu';

  @override
  String get faqAddSublinkedStep2Desc => 'Tap the three dots (⋮) in the edit screen.';

  @override
  String get faqAddSublinkedStep3Title => 'Tap Link recipe';

  @override
  String get faqAddSublinkedStep3Desc => 'Select \'Link recipe\' from the menu.';

  @override
  String get faqAddSublinkedStep4Title => 'Choose a recipe to link';

  @override
  String get faqAddSublinkedStep4Desc => 'Tap the link icon next to the recipe you want to connect (e.g., Pizza Dough).';

  @override
  String get faqAddSublinkedStep5Title => 'Save your changes';

  @override
  String get faqAddSublinkedStep5Desc => 'Tap the save icon to keep the linked recipe.';

  @override
  String get faqAddSublinkedStep6Title => 'Done!';

  @override
  String get faqAddSublinkedStep6Desc => 'The linked recipe now appears in your recipe, ready to tap and view.';

  @override
  String get faqWhatAreHeadersTitle => 'What are headers?';

  @override
  String get faqWhatAreHeadersSubtitle => 'Organize recipes into sections';

  @override
  String get faqWhatAreHeadersAnswer => 'Headers let you divide your recipe ingredients and steps into sections. For example, you could have separate sections for \'Sauce\', \'Dough\', and \'Topping\' in a pizza recipe. They make long recipes much easier to follow.';

  @override
  String get faqWhatAreSublinkedTitle => 'What are sublinked recipes?';

  @override
  String get faqWhatAreSublinkedSubtitle => 'Connect related recipes together';

  @override
  String get faqWhatAreSublinkedAnswer => 'Sublinked recipes let you connect related recipes together. For example, a Margherita Pizza recipe can link to your Pizza Dough recipe. When viewing the main recipe, you can tap the linked recipe to jump straight to it, no searching needed.';

  @override
  String get faqMacroCalcTitle => 'How to use the macro calculator';

  @override
  String get faqMacroCalcSubtitle => 'Auto-calculate calories and macros for any recipe';

  @override
  String get faqMacroCalcStep1Title => 'Open a recipe';

  @override
  String get faqMacroCalcStep1Desc => 'Open any recipe to view its details.';

  @override
  String get faqMacroCalcStep2Title => 'Find the Nutrition section';

  @override
  String get faqMacroCalcStep2Desc => 'Scroll to the bottom of the recipe. If no nutrition data exists yet, you\'ll see an empty state. Tap it to start the calculator.';

  @override
  String get faqMacroCalcStep3Title => 'View the calculator';

  @override
  String get faqMacroCalcStep3Desc => 'The calculator automatically matches your ingredients to the USDA food database and shows the match rate, calories, and macro breakdown.';

  @override
  String get faqMacroCalcStep4Title => 'Enter manually';

  @override
  String get faqMacroCalcStep4Desc => 'Tap \'Enter manually\' to edit nutrition values by hand if you prefer to input your own data instead of using the auto-calculated results.';

  @override
  String get faqMacroCalcStep5Title => 'Review ingredient matches';

  @override
  String get faqMacroCalcStep5Desc => 'Scroll down to see each ingredient matched to a USDA food item. Sublinked recipes (like Pizza Dough) use their own stored nutrition instead.';

  @override
  String get faqMacroCalcStep5Tip => 'Not sure what a sublinked recipe is? Check out the \'What are sublinked recipes?\' section in the FAQ!';

  @override
  String get faqMacroCalcStep6Title => 'Browse the USDA database';

  @override
  String get faqMacroCalcStep6Desc => 'Tap any ingredient to search the USDA database for a better match. You can pick from thousands of verified food items.';

  @override
  String get faqMacroCalcStep7Title => 'Linked recipe nutrition';

  @override
  String get faqMacroCalcStep7Desc => 'Ingredients linked to other recipes show the linked recipe\'s nutrition data. You can adjust the scale to use a fraction of the linked recipe.';

  @override
  String get faqMacroCalcStep8Title => 'Save your results';

  @override
  String get faqMacroCalcStep8Desc => 'Tap Save to store the nutrition data. The macros will now appear on your recipe with charts and detailed breakdowns per serving.';

  @override
  String get faqMacroCalcStep9Title => 'Customize the display';

  @override
  String get faqMacroCalcStep9Desc => 'Go to Settings > Nutrition display to choose which nutrients to show and how the charts are displayed.';

  @override
  String get faqWhatIsMacroCalcTitle => 'What is the macro calculator?';

  @override
  String get faqWhatIsMacroCalcSubtitle => 'Automatic nutrition estimation for recipes';

  @override
  String get faqWhatIsMacroCalcAnswer => 'The macro calculator automatically estimates the nutritional content of your recipes by matching each ingredient to the USDA food database. It calculates calories, protein, carbs, fat, fiber, sugar, sodium, and more, all per serving. You can find it in the Nutrition section of any recipe.';

  @override
  String get faqImportFailedTitle => 'Why did my import fail?';

  @override
  String get faqImportFailedSubtitle => 'Common reasons and fixes';

  @override
  String get faqImportFailedAnswer => 'Imports can fail for a few reasons:\n\n• The website may block automated access. Try copying the recipe text and using text import instead.\n• The link may have expired or be private. Make sure it’s a public link.\n• Some sites use formats that are harder to parse. Try the AI import as an alternative.\n• Check your internet connection and try again.';

  @override
  String get faqDeviceTransferTitle => 'Can I import from other devices?';

  @override
  String get faqDeviceTransferSubtitle => 'Transfer recipes between phones and tablets';

  @override
  String get faqDeviceTransferAnswer => 'Yes! Use the Device Transfer feature in Settings > Data > Device Transfer. Generate a code on your old device and enter it on your new one. All your recipes, cookbooks, and images will be transferred.';

  @override
  String get themeFrost => 'Frost';

  @override
  String get themeEmber => 'Ember';

  @override
  String get themeSpring => 'Spring';

  @override
  String get themeAlchemist => 'Alchemist';

  @override
  String get themeMatcha => 'Matcha';

  @override
  String get themeCustom => 'Custom';

  @override
  String get communitySortTopRated => 'Top rated';

  @override
  String get communityHasImages => 'Has images';

  @override
  String get communityListView => 'List view';

  @override
  String get communityGridView => 'Grid view';

  @override
  String get communityDownloadOptions => 'Download options';

  @override
  String communityDownloadWithImages(String size) {
    return 'With images ($size)';
  }

  @override
  String communityDownloadImagesIncluded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'photos',
      one: 'photo',
    );
    return '$count $_temp0 included';
  }

  @override
  String get communityDownloadTextOnly => 'Text only';

  @override
  String get communityDownloadTextOnlySubtitle => 'Just recipes, no images';

  @override
  String get communityTapToPreview => 'Tap any recipe to preview';

  @override
  String communityImageCountLabel(int count) {
    return '$count photos';
  }

  @override
  String get communityYourRating => 'Your rating';

  @override
  String get communityRateThis => 'Rate this';

  @override
  String communityDownloadingImages(int current, int total) {
    return 'Downloading images... ($current/$total)';
  }

  @override
  String get communityViewFullRecipe => 'View full recipe';

  @override
  String communityMoreIngredients(int count) {
    return '+ $count more';
  }

  @override
  String communityStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
    );
    return '$_temp0';
  }

  @override
  String get communityNotes => 'Notes';

  @override
  String get communityStatPrep => 'Prep';

  @override
  String get communityStatCook => 'Cook';

  @override
  String get communityStatTotal => 'Total';

  @override
  String get communityStatServings => 'Servings';

  @override
  String communityStepDuration(int minutes) {
    return '$minutes min';
  }

  @override
  String get communityEditPublication => 'Edit publication';

  @override
  String get communityEditDescription => 'Description';

  @override
  String get communityEditDescriptionHint => 'Add a description...';

  @override
  String get communityEditTags => 'Tags';

  @override
  String get communityEditSuccess => 'Publication updated';

  @override
  String get communityEditFailed => 'Failed to update publication';

  @override
  String get communityNoRatingsYet => 'No ratings yet';

  @override
  String get communityStatusPublished => 'Published';

  @override
  String get communityStatusUnderReview => 'Under review';

  @override
  String get communityStatusRemoved => 'Removed';

  @override
  String get communityUnderReview => 'This cookbook is under review by our moderation team.';

  @override
  String get communityPublishPreparing => 'Preparing...';

  @override
  String communityPublishUploading(int current, int total) {
    return 'Uploading images ($current/$total)...';
  }

  @override
  String get communityPublishPublishing => 'Publishing...';

  @override
  String get communityPublishBackground => 'You can browse while publishing continues.\nKeep the app open, switching apps may cause uploads to fail.';

  @override
  String get communityPublishDone => 'Published!';

  @override
  String communityPublishImagesSkipped(int count) {
    return '$count images could not be uploaded (upload failed or rejected)';
  }

  @override
  String communityPublishRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'images',
      one: 'image',
    );
    return '$count $_temp0 failed to upload';
  }

  @override
  String get communityConfigurePublication => 'Configure Publication';

  @override
  String get communityPublishTitle => 'Title';

  @override
  String get communityPublishTitleHint => 'Cookbook title';

  @override
  String get communityPublishDescription => 'Description';

  @override
  String get communityPublishDescriptionHint => 'Describe your cookbook...';

  @override
  String get communityPublishTags => 'Tags';

  @override
  String get communityPublishIncludeImages => 'Include images';

  @override
  String get communityPublishIncludeImagesSubtitle => 'Upload recipe photos with the cookbook';

  @override
  String get communityPublishSummary => 'Summary';

  @override
  String communityPublishRecipesSummary(int count) {
    return '$count recipes will be published';
  }

  @override
  String get communityPublishImagesWillUpload => 'Images will be uploaded';

  @override
  String get communityPublishTextOnlyNoImages => 'Text only, no images';

  @override
  String get communityPublishTryAgain => 'Try again';

  @override
  String communityPublishUploadInProgress(int current, int total) {
    return 'Upload in progress ($current/$total). Wait for it to finish before publishing again.';
  }

  @override
  String get surpriseMeTitle => 'Surprise Me!';

  @override
  String get surpriseMeSubtitle => 'What should I cook?';

  @override
  String get hintNutritionCalculator => 'Did you know? Tap the nutrition icon to auto-calculate nutrition for any recipe.';

  @override
  String get hintCookingScreen => 'Try cooking mode! Tap \'Cook\' on any recipe for hands-free step-by-step instructions.';

  @override
  String get hintIngredientHeaders => 'Tip: Type a line ending with \':\' in ingredients to create a section header.';

  @override
  String get hintImportMethods => 'Import recipes from URLs, photos, PDFs, or even Instagram and TikTok!';

  @override
  String get hintMealPlanAutoFill => 'Drag recipes into your meal plan, or tap a day to pick from your collection.';

  @override
  String get hintRecipeScaling => 'Tap the servings number on any recipe to scale ingredients up or down.';

  @override
  String get hintShoppingListGen => 'Add recipe ingredients to your shopping list with one tap.';

  @override
  String get hintRecipeNotes => 'Add personal notes to any recipe - tips, modifications, or memories.';

  @override
  String get hintCookbookOrganization => 'Create multiple cookbooks to organize your recipes by theme or occasion.';

  @override
  String get hintTagSystem => 'Tag recipes for easy filtering - create custom tags like \'Quick\', \'Favorite\', etc.';

  @override
  String get allergyMyAllergies => 'My allergies';

  @override
  String get allergyDisabledTab => 'Turned off';

  @override
  String get allergyNoDisabledTitle => 'No warnings turned off';

  @override
  String get allergyNoDisabledSubtitle => 'When you dismiss allergy warnings on recipes, they will appear here so you can restore them later.';

  @override
  String get allergyDisabledInfo => 'These recipes have had their allergy warnings disabled. Tap to restore warnings.';

  @override
  String trashRestoredMessage(String title) {
    return '\"$title\" restored';
  }

  @override
  String get nutrientCalories => 'Calories';

  @override
  String get nutrientTotalFat => 'Total fat';

  @override
  String get nutrientSaturatedFat => 'Saturated fat';

  @override
  String get nutrientTransFat => 'Trans fat';

  @override
  String get nutrientMonounsaturatedFat => 'Monounsaturated fat';

  @override
  String get nutrientPolyunsaturatedFat => 'Polyunsaturated fat';

  @override
  String get nutrientCarbohydrates => 'Carbohydrates';

  @override
  String get nutrientFiber => 'Fiber';

  @override
  String get nutrientSugars => 'Sugars';

  @override
  String get nutrientProtein => 'Protein';

  @override
  String get nutrientCholesterol => 'Cholesterol';

  @override
  String get nutrientSodium => 'Sodium';

  @override
  String get nutrientPotassium => 'Potassium';

  @override
  String get nutrientCalcium => 'Calcium';

  @override
  String get nutrientIron => 'Iron';

  @override
  String get nutrientMagnesium => 'Magnesium';

  @override
  String get nutrientPhosphorus => 'Phosphorus';

  @override
  String get nutrientZinc => 'Zinc';

  @override
  String get nutrientCopper => 'Copper';

  @override
  String get nutrientManganese => 'Manganese';

  @override
  String get nutrientSelenium => 'Selenium';

  @override
  String get nutrientVitaminA => 'Vitamin A';

  @override
  String get nutrientVitaminC => 'Vitamin C';

  @override
  String get nutrientVitaminD => 'Vitamin D';

  @override
  String get nutrientVitaminE => 'Vitamin E';

  @override
  String get nutrientVitaminK => 'Vitamin K';

  @override
  String get nutrientThiaminB1 => 'Thiamin (B1)';

  @override
  String get nutrientRiboflavinB2 => 'Riboflavin (B2)';

  @override
  String get nutrientNiacinB3 => 'Niacin (B3)';

  @override
  String get nutrientPantothenicAcidB5 => 'Pantothenic acid (B5)';

  @override
  String get nutrientVitaminB6 => 'Vitamin B6';

  @override
  String get nutrientVitaminB12 => 'Vitamin B12';

  @override
  String get nutrientFolate => 'Folate';

  @override
  String get nutrientCholine => 'Choline';

  @override
  String get nutrientCategoryMacronutrients => 'Macronutrients';

  @override
  String get nutrientCategoryMinerals => 'Minerals';

  @override
  String get nutrientCategoryVitamins => 'Vitamins';

  @override
  String get nutrientCarbs => 'Carbs';

  @override
  String get nutrientFat => 'Fat';

  @override
  String nutritionKcalPerServing(int count) {
    return '$count kcal per serving';
  }

  @override
  String nutritionKcalTotal(int count) {
    return '$count kcal total';
  }

  @override
  String get shareShoppingList => 'Share shopping list';

  @override
  String get shareOneTimeLink => 'One-Time Link';

  @override
  String get shareOneTimeLinkSubtitle => 'Free • 24h expiry • View/download only';

  @override
  String get shareGenerateLink => 'Generate link';

  @override
  String get shareFamilyShare => 'Family Share';

  @override
  String get shareFamilySyncSubtitle => 'Real-time sync • Per-member permissions';

  @override
  String get shareFamilyCreateJoin => 'Create or join a family to share';

  @override
  String get shareFamilyUpgradeMessage => 'Upgrade to Cloud Sync to share cookbooks and lists with your family in real-time.';

  @override
  String get shareFamilySignIn => 'Sign in to use family sharing';

  @override
  String get shareFamilySetupInSettings => 'Create or join a family in Settings → Family Sharing';

  @override
  String get shareSharedWith => 'Shared with';

  @override
  String get shareRevoked => 'Share revoked';

  @override
  String get shareSignInRequired => 'Sign in to create share links';

  @override
  String get shareCreateFailed => 'Failed to create link';

  @override
  String get shareNoFamilyMembers => 'No other family members to share with';

  @override
  String get shareAddFamilyMembers => 'Add family members';

  @override
  String get shareWith => 'Share with';

  @override
  String shareSharedWithMember(String name) {
    return 'Shared with $name';
  }

  @override
  String get shareShareFailed => 'Failed to share';

  @override
  String get shareLinkCopied => 'Link copied!';

  @override
  String shareLinkExpiresIn(int hours) {
    return 'Expires in ${hours}h';
  }

  @override
  String get shareRevoke => 'Revoke';

  @override
  String get shareUpgrade => 'Upgrade';

  @override
  String get sharePermReadOnly => 'Read Only';

  @override
  String get sharePermAddOnly => 'Add Only';

  @override
  String get sharePermFullEdit => 'Full Edit';

  @override
  String get sharePermFullAccess => 'Full Access';

  @override
  String get sharePermViewRecipes => 'Can view recipes';

  @override
  String get sharePermAddRecipes => 'Can add new recipes';

  @override
  String get sharePermEditRecipes => 'Can edit any recipe';

  @override
  String get sharePermViewItems => 'Can view items';

  @override
  String get sharePermAddItems => 'Can add items, edit own';

  @override
  String get sharePermEditItems => 'Can edit & delete items';

  @override
  String get shareUnknownMember => 'Unknown';

  @override
  String get subscriptionTitle => 'Subscription';

  @override
  String get subscriptionUpgradeToPro => 'Upgrade to Pro';

  @override
  String get subscriptionUnlockFeatures => 'Unlock cloud sync, smart import, and more.';

  @override
  String get subscriptionViewPlans => 'View Plans';

  @override
  String get subscriptionRestored => 'Purchases restored successfully!';

  @override
  String get subscriptionNoPurchases => 'No previous purchases found.';

  @override
  String subscriptionRestoreFailed(String error) {
    return 'Restore failed: $error';
  }

  @override
  String get subscriptionRestorePurchases => 'Restore purchases';

  @override
  String subscriptionCancelledUntil(String date) {
    return 'Cancelled: access until $date';
  }

  @override
  String get subscriptionRenews => 'Renews';

  @override
  String get subscriptionPlan => 'Plan';

  @override
  String get subscriptionLifetime => 'Lifetime: never expires';

  @override
  String get subscriptionManage => 'Manage subscription';

  @override
  String get subscriptionUnknownDate => 'Unknown';

  @override
  String get subscriptionUpgradeToUnlock => 'Upgrade to Pro to unlock';

  @override
  String get subscriptionProBadge => 'PRO';

  @override
  String get customThemeTitle => 'Custom theme';

  @override
  String get customThemeColors => 'Colors';

  @override
  String get customThemeBackground => 'Background';

  @override
  String get customThemeBackgroundDesc => 'App background, scaffold';

  @override
  String get customThemePrimary => 'Primary';

  @override
  String get customThemePrimaryDesc => 'Buttons, highlights, app bar';

  @override
  String get customThemeAccent => 'Accent';

  @override
  String get customThemeAccentDesc => 'FAB, switches, secondary highlights';

  @override
  String get customThemeStartFromPreset => 'Start from a preset';

  @override
  String get customThemeLightMode => 'Light';

  @override
  String get customThemeDarkMode => 'Dark';

  @override
  String customThemeLinkedOverlay(String mode) {
    return 'Colors are auto-generated from your $mode theme';
  }

  @override
  String get customThemeUnlockButton => 'Customize colors';

  @override
  String customThemeLinkButton(String mode) {
    return 'Link to $mode';
  }

  @override
  String get customThemeLivePreview => 'Live preview';

  @override
  String get settingsUserFallback => 'User';

  @override
  String get settingsManageSection => 'Manage';

  @override
  String get settingsExportNone => 'None selected';

  @override
  String get settingsExportPartial => 'Partial backup';

  @override
  String get settingsSystemLanguage => 'System';

  @override
  String get tierFamily => 'FAMILY';

  @override
  String get tierCreator => 'CREATOR';

  @override
  String get tierFreeName => 'Free';

  @override
  String get tierPremiumName => 'Premium';

  @override
  String get tierCloudSyncName => 'Cloud Sync';

  @override
  String get tierCloudSyncFamilyName => 'Cloud Sync Family';

  @override
  String get tierCreatorName => 'Creator';

  @override
  String get nutritionEstimated => 'Estimated values';

  @override
  String get nutritionTipMatch => 'Tap any ingredient to change its USDA food match';

  @override
  String get nutritionTipManual => 'Enter exact nutrition values if you know them';

  @override
  String get nutritionTipSpecific => 'Choose specific types (e.g., \"all-purpose flour\" not just \"flour\")';

  @override
  String get nutritionTipSaved => 'Your corrections are saved for future recipes';

  @override
  String get nutritionGotIt => 'Got it';

  @override
  String get nutritionScaleMultiplier => 'Scale multiplier';

  @override
  String get nutritionScaleHelper => '1.0 = full recipe';

  @override
  String nutritionOpenRecipe(String title) {
    return 'Open $title';
  }

  @override
  String get nutrientCal => 'Cal';

  @override
  String get nutrientSugar => 'Sugar';

  @override
  String get appearanceCustomThemeRequiresPremium => 'Custom theme requires Premium';

  @override
  String get appearancePremiumBadge => 'Premium';

  @override
  String get substitutionsAll => 'All';

  @override
  String substitutionsCount(int count, String category) {
    return '$count substitutes • $category';
  }

  @override
  String get colorPickerTitle => 'Pick a color';

  @override
  String get colorPickerHex => 'Hex';

  @override
  String get colorPickerSelect => 'Select';

  @override
  String get scanSelectPages => 'Select multiple pages';

  @override
  String get scanNoTextPdf => 'No text found in PDF. Try using a clearer scan or the Text paste option instead.';

  @override
  String scanLittleTextPdf(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'characters',
      one: 'character',
    );
    return 'Very little text detected in PDF ($count $_temp0). The scan may be too blurry. Try a higher quality PDF, or use the Text paste option instead.';
  }

  @override
  String get scanNoRecipePdf => 'No recipe found in PDF. Check that the pages show the ingredients or the steps, or use the Text paste option instead.';

  @override
  String get scanNoTextImage => 'No text found in image. Try taking the photo in better lighting, or use the Text paste option instead.';

  @override
  String scanLittleTextImage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'characters',
      one: 'character',
    );
    return 'Very little text detected ($count $_temp0). Try a clearer photo with better lighting, or use the Text paste option instead.';
  }

  @override
  String get scanNoRecipeImage => 'No recipe found in image. Check that the photo shows the ingredients or the steps, or use the Text paste option instead.';

  @override
  String scanProgress(int current, int total) {
    return 'Scanning page $current of $total...';
  }

  @override
  String get communityTagHint => 'Add custom tag...';

  @override
  String get tagPickerOrganize => 'Tags help you organize your recipes';

  @override
  String get tagPickerLoadDefaults => 'Load default tags';

  @override
  String get tagPickerExampleHint => 'e.g., Date Night';

  @override
  String drawerProTier(String tier) {
    return 'Pro, $tier';
  }

  @override
  String get accountStoreFallback => 'Store';

  @override
  String get communityUnpublishDialogTitle => 'Unpublish this cookbook?';

  @override
  String get communityUnpublishDialogMessage => 'It will be removed from the community. Your recipes are unaffected.';

  @override
  String get communityPublishAnotherCookbook => '+ Publish another cookbook';

  @override
  String get communityShareMoreWithCommunity => 'Share more with the community';

  @override
  String get communityUploading => 'Uploading...';

  @override
  String get communityStatRecipes => 'recipes';

  @override
  String get communityStatDownloads => 'downloads';

  @override
  String get communityStatRating => 'rating';

  @override
  String get communityRemovedByModerator => 'This cookbook was removed by a moderator.';

  @override
  String get communityBrowseRecipes => 'Recipes';

  @override
  String get communityBrowseCookbooks => 'Cookbooks';

  @override
  String get communityNoRecipesYet => 'No community recipes yet';

  @override
  String get communityTryDifferentSearch => 'Try a different search term or clear your filters';

  @override
  String get communityBeFirstToShare => 'Be the first to share a cookbook with the community!';

  @override
  String get communityPublishToShare => 'Publish a cookbook to share your recipes with everyone!';

  @override
  String communityFromCookbook(String name) {
    return 'from $name';
  }

  @override
  String communityIngredientsCount(int count) {
    return '$count ingredients';
  }

  @override
  String communitySaveRecipeTo(String title) {
    return 'Save \"$title\" to...';
  }

  @override
  String get communityNewCookbook => 'New cookbook';

  @override
  String get communityExistingCookbook => 'Existing cookbook';

  @override
  String get communityAddToExistingCookbook => 'Add to one of your cookbooks';

  @override
  String get communityChooseCookbook => 'Choose cookbook';

  @override
  String get communityNoCookbooksYetSaveNew => 'No cookbooks yet. Recipes will be saved to a new cookbook.';

  @override
  String get communityCreateCookbookFirstToSave => 'Create a cookbook first to save recipes';

  @override
  String get communitySaveTo => 'Save to:';

  @override
  String communitySaveRecipeCount(int count) {
    return 'Save $count recipes';
  }

  @override
  String get communityFailedToSaveRating => 'Failed to save rating. Please try again.';

  @override
  String get communityDownloadingCookbook => 'Downloading cookbook...';

  @override
  String get communitySavingRecipes => 'Saving recipes...';

  @override
  String communityPartialDownloadSuccess(int count, String title) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 saved from \"$title\"';
  }

  @override
  String get communityCannotReportOwn => 'You cannot report your own publication';

  @override
  String get communityEditCookbook => 'Edit cookbook';

  @override
  String get communityEditTitle => 'Title';

  @override
  String get communityEditDescriptionLabel => 'Description';

  @override
  String get communityEditTagsLabel => 'Tags';

  @override
  String get communityCookbookUpdated => 'Cookbook updated';

  @override
  String get communityFailedToUpdate => 'Failed to update';

  @override
  String get communitySaveChanges => 'Save changes';

  @override
  String get communityEditTooltip => 'Edit';

  @override
  String get communitySelectAllRecipes => 'Select all';

  @override
  String get communityDeselectAllRecipes => 'Deselect all';

  @override
  String communitySelectedOfTotal(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String communityDownloadRecipes(int count) {
    return 'Download $count Recipes';
  }

  @override
  String get communityNotCurrentlyRated => 'Not currently rated';

  @override
  String get communityCannotRateOwnCookbook => 'You cannot rate your own cookbook';

  @override
  String get communitySelectIndividualRecipes => 'Select Individual Recipes';

  @override
  String communityWithImages(String size) {
    return '$size with images';
  }

  @override
  String get communitySaveRecipe => 'Save recipe';

  @override
  String get communityNoCookbooksYetCreate => 'No cookbooks yet';

  @override
  String get communityCreateCookbookFirst => 'Create a cookbook first';

  @override
  String get communitySavingRecipe => 'Saving recipe...';

  @override
  String communityRecipeSaved(String title) {
    return '\"$title\" saved!';
  }

  @override
  String communityFailedToSave(String error) {
    return 'Failed to save: $error';
  }

  @override
  String get communitySaveToMyCookbooks => 'Save to My Cookbooks';

  @override
  String get communityViewCookbook => 'View cookbook';

  @override
  String get communityPublishInProgress => 'Publishing in progress, cancel the upload first';

  @override
  String get communityUnknownError => 'Unknown error';

  @override
  String get communityUploadCancelled => 'Upload cancelled';

  @override
  String get communityCancelUpload => 'Cancel upload';

  @override
  String get communityCancelling => 'Cancelling...';

  @override
  String get communityPublishingFailed => 'Publishing failed';

  @override
  String communityTagsSummary(int count) {
    return '$count tags';
  }

  @override
  String get creatorNotFound => 'Creator not found';

  @override
  String creatorMemberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get creatorStatRecipes => 'Recipes';

  @override
  String get creatorStatCookbooks => 'Cookbooks';

  @override
  String get creatorStatDownloads => 'Downloads';

  @override
  String get creatorStatAvgRating => 'Avg Rating';

  @override
  String get creatorPublishedCookbooks => 'Published Cookbooks';

  @override
  String get creatorNoCookbooksYet => 'No published cookbooks yet';

  @override
  String creatorRecipesCount(int count) {
    return '$count recipes';
  }

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get unfollow => 'Unfollow';

  @override
  String get followers => 'Followers';

  @override
  String get followingLabel => 'Following';

  @override
  String get cannotFollowSelf => 'You cannot follow yourself';

  @override
  String get paywallUpgradeTitle => 'Upgrade Recipe Spellbook';

  @override
  String get paywallSubtitle => 'Your recipes on every device.\nForever.';

  @override
  String get paywallPremiumTitle => 'Premium';

  @override
  String get paywallFamilyTitle => 'Family';

  @override
  String get paywallPremiumFeature1 => 'Cloud sync across all devices';

  @override
  String get paywallPremiumFeature2 => 'Step-by-step photos';

  @override
  String get paywallPremiumFeature3 => 'Automatic backups';

  @override
  String get paywallFamilyFeature1 => 'Everything in Premium';

  @override
  String get paywallFamilyFeature2 => 'Up to 30 family members sync together';

  @override
  String get paywallFamilyFeature3 => 'Shared cookbooks & shopping lists';

  @override
  String paywallGetPlan(String planName, String planPrice) {
    return 'Get $planName: $planPrice';
  }

  @override
  String get paywallRestorePurchases => 'Restore purchases';

  @override
  String get paywallCompleteYourPurchase => 'Complete your purchase';

  @override
  String get paywallCompleteMessage => 'After completing your purchase, tap \"Refresh\" below to activate it.';

  @override
  String get paywallRefresh => 'Refresh';

  @override
  String get paywallYoureAllSet => 'You\'re all set!';

  @override
  String get paywallPurchaseNotDetected => 'Purchase not detected yet. Try refreshing again.';

  @override
  String get paywallWebComingSoon => 'Web purchases coming soon';

  @override
  String get paywallWebMessage => 'In the meantime, upgrade on Android or iOS and it syncs everywhere.';

  @override
  String get paywallFreeLabel => 'Free';

  @override
  String get paywallPremiumLabel => 'Premium';

  @override
  String get paywallFamilyLabel => 'Family';

  @override
  String get paywallUnlimitedRecipes => 'Unlimited recipes';

  @override
  String get paywallCloudSync => 'Cloud sync';

  @override
  String get paywallFamilySharing => 'Family sharing';

  @override
  String get adminModerationPanel => 'Moderation panel';

  @override
  String get adminPendingReview => 'Pending review';

  @override
  String get adminPendingFlags => 'Pending flags';

  @override
  String get adminPendingReports => 'Pending reports';

  @override
  String get adminUserReports => 'User reports';

  @override
  String get adminAllClear => 'All clear!';

  @override
  String get adminNoPendingItems => 'No pending items to review.';

  @override
  String get adminFailedToApprove => 'Failed to approve';

  @override
  String get adminFailedToRemove => 'Failed to remove';

  @override
  String get adminFlagApproved => 'Flag approved (publication removed)';

  @override
  String get adminFailedToApproveFlag => 'Failed to approve flag';

  @override
  String get adminFlagRejected => 'Flag rejected (publication kept)';

  @override
  String get adminFailedToRejectFlag => 'Failed to reject flag';

  @override
  String get adminContentRemovedResolved => 'Content removed & report resolved';

  @override
  String get adminReportDismissed => 'Report dismissed';

  @override
  String get adminFailedToResolveReport => 'Failed to resolve report';

  @override
  String adminByPublisher(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'By $name, $count $_temp0';
  }

  @override
  String get adminApprove => 'Approve';

  @override
  String get adminRemove => 'Remove';

  @override
  String adminReportedBy(String name) {
    return 'Reported by: $name';
  }

  @override
  String adminReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get adminRemoveContent => 'Remove content';

  @override
  String get adminDismissReport => 'Dismiss report';

  @override
  String get adminDismissFlag => 'Dismiss flag';

  @override
  String get accountProfileUpdated => 'Profile updated';

  @override
  String get accountProfileUpdateFailed => 'Failed to update profile';

  @override
  String get accountProfilePictureUpdated => 'Profile picture updated';

  @override
  String get accountProfilePictureUpdateFailed => 'Failed to update profile picture';

  @override
  String get accountFailedToUploadImage => 'Failed to upload image';

  @override
  String get accountDisplayNameHint => 'Display name';

  @override
  String get menuDrawerYourStuff => 'Your Stuff';

  @override
  String get menuDrawerOrganize => 'Organize your recipe collections';

  @override
  String get menuDrawerImportSubtitle => 'From any URL, photo or file';

  @override
  String get menuDrawerTransferSubtitle => 'Move recipes between devices';

  @override
  String get menuDrawerApp => 'App';

  @override
  String get menuDrawerSettingsSubtitle => 'Theme, language & preferences';

  @override
  String get moreAddRecipes => 'Add recipes';

  @override
  String get moreSharing => 'Sharing & family';

  @override
  String get moreScanProduct => 'Scan a product barcode';

  @override
  String get moreScanProductSubtitle => 'Look up a packaged product';

  @override
  String menuDrawerCouldNotOpenUrl(String url) {
    return 'Could not open $url';
  }

  @override
  String menuDrawerCouldNotOpenLink(String error) {
    return 'Could not open link: $error';
  }

  @override
  String get menuDrawerCouldNotOpenEmail => 'Could not open email client';

  @override
  String menuDrawerCouldNotOpenEmailError(String error) {
    return 'Could not open email: $error';
  }

  @override
  String get menuDrawerGuest => 'Guest';

  @override
  String get menuDrawerCommunity => 'COMMUNITY';

  @override
  String get menuDrawerPublishToBuildStats => 'Publish a cookbook to start building your stats here';

  @override
  String get menuDrawerRecipesUploaded => 'recipes\nuploaded';

  @override
  String get menuDrawerDownloads => 'downloads';

  @override
  String get menuDrawerRating => 'rating';

  @override
  String get recipeListCopyToCookbook => 'Copy to cookbook';

  @override
  String get recipeListMoveToCookbook => 'Move to cookbook';

  @override
  String recipeListCopyingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Copying $count $_temp0...';
  }

  @override
  String recipeListMovingRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Moving $count $_temp0...';
  }

  @override
  String get recipeListCreateAnotherFirst => 'Create another cookbook first';

  @override
  String get recipeListSortNewest => 'Newest';

  @override
  String get recipeListSortOldest => 'Oldest';

  @override
  String get recipeListSortRating => 'Rating';

  @override
  String get recipeListSortQuickest => 'Quickest';

  @override
  String get recipeListSizeSmall => 'Small';

  @override
  String get recipeListSizeMedium => 'Medium';

  @override
  String get recipeListSizeLarge => 'Large';

  @override
  String get recipeListPinned => 'Pinned';

  @override
  String get recipeListDeselectAll => 'Deselect all';

  @override
  String get recipeListSelectAll => 'Select all';

  @override
  String get plannerPreviousWeek => 'Previous week';

  @override
  String get plannerNextWeek => 'Next week';

  @override
  String get plannerMoreOptions => 'More options';

  @override
  String get homeScreenSwitchCookbook => 'Switch Cookbook';

  @override
  String get homeScreenNewCookbook => 'New Cookbook';

  @override
  String get shareViewerSharedRecipe => 'Shared recipe';

  @override
  String get shareViewerGoHome => 'Go home';

  @override
  String shareViewerSharedBy(String name) {
    return 'Shared by $name';
  }

  @override
  String shareViewerExpires(String date) {
    return 'Expires: $date';
  }

  @override
  String get importIssues => 'Import Issues';

  @override
  String trashPermanentlyDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Permanently delete $count $_temp0? This cannot be undone.';
  }

  @override
  String trashDeletingRecipes(int count) {
    return 'Deleting $count recipes...';
  }

  @override
  String get trashDeletingAllRecipes => 'Deleting recipes...';

  @override
  String cookbooksError(String error) {
    return 'Error: $error';
  }

  @override
  String get cookbooksShareFromApp => 'Shared from Recipe Spellbook';

  @override
  String get cookbooksPublishFailed => 'Publish failed';

  @override
  String get displayName => 'Display name';

  @override
  String get editDisplayName => 'Edit display name';

  @override
  String get displayNameHelper => 'Used on your profile and in the community.';

  @override
  String get saveName => 'Save name';

  @override
  String get nameContainsUnsupported => 'Name contains unsupported characters';

  @override
  String get nameTooShort => 'Name must be at least 2 characters';

  @override
  String get communitySection => 'Community';

  @override
  String get subscriptionSection => 'Plan';

  @override
  String get integrationsSection => 'INTEGRATIONS';

  @override
  String get dangerZoneSection => 'DANGER ZONE';

  @override
  String get unlockPremium => 'Unlock Premium';

  @override
  String get oneTimePurchaseDesc => 'One-time purchase, yours forever, no subscription';

  @override
  String get viewPlansPrice => 'View Plans: \$6.99';

  @override
  String get premiumActive => 'Premium: Active';

  @override
  String get familyActive => 'Family: Active';

  @override
  String get cloudSyncEnabled => 'Cloud sync enabled';

  @override
  String get sharedWithMembers => 'Shared with up to 30 members';

  @override
  String get yourForever => 'yours forever';

  @override
  String get publishCookbookToStart => 'Publish a cookbook to start building your stats here';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get chooseFromLibrary => 'Choose from library';

  @override
  String get deleteAccountTitle => 'Permanently delete your account?';

  @override
  String get deleteAccountWarning => 'This will delete:\n· All your saved recipes\n· All your cookbooks\n· Your community publications\n· All account data\n\nThis cannot be undone.';

  @override
  String get typeDeleteToConfirmAccount => 'Type DELETE to confirm:';

  @override
  String get deleteForever => 'Delete forever';

  @override
  String nameCooldownMessage(String date) {
    return 'You can change your name again on $date';
  }

  @override
  String get reportAccount => 'Report this account';

  @override
  String get reportAccountTitle => 'Why are you reporting this account?';

  @override
  String get reportSpam => 'Spam or fake account';

  @override
  String get reportInappropriate => 'Inappropriate content';

  @override
  String get reportStolen => 'Stolen recipes / copyright';

  @override
  String get reportHarassment => 'Harassment';

  @override
  String get reportOther => 'Other';

  @override
  String get submitReport => 'Submit Report';

  @override
  String get reportSubmitted => 'Thanks for your report. We\'ll review it shortly.';

  @override
  String get alreadyReportedRecently => 'You already reported this account recently';

  @override
  String get cannotReportSelf => 'You cannot report yourself';

  @override
  String get pendingAccountReports => 'Account reports';

  @override
  String get accountReportsResolved => 'Account report resolved';

  @override
  String get accountReportDismissed => 'Account report dismissed';

  @override
  String get communityTrending => 'TRENDING';

  @override
  String get communitySearchTags => 'Search tags';

  @override
  String communityNoTagsFound(String query) {
    return 'No tags found for \"$query\"';
  }

  @override
  String get communityConfirm => 'Confirm';

  @override
  String get cravingCardTitle => 'What are you craving?';

  @override
  String get cravingCardSubtitle => 'Find recipes that match your mood';

  @override
  String get cravingStep1Title => 'What are you feeling?';

  @override
  String get cravingStep2Title => 'Anything more specific?';

  @override
  String get cravingStep3Title => 'Where should we look?';

  @override
  String get cravingResultsTitle => 'Here\'s what we found';

  @override
  String get cravingPickOneOrMore => 'Pick one or more';

  @override
  String get cravingMoodHint => 'We\'ll find something you\'ll love';

  @override
  String cravingCountSelected(int count) {
    return '$count selected';
  }

  @override
  String get cravingCategoryHint => 'Optional, skip if you\'re open to anything';

  @override
  String get cravingCategoryNarrowHint => 'Narrow it down or skip ahead';

  @override
  String get cravingMoodSweet => 'Sweet';

  @override
  String get cravingMoodSavory => 'Savory';

  @override
  String get cravingMoodLight => 'Light';

  @override
  String get cravingMoodFilling => 'Filling';

  @override
  String get cravingMoodQuick => 'Quick';

  @override
  String get cravingMoodSpecial => 'Something special';

  @override
  String get cravingCatDessert => 'Dessert';

  @override
  String get cravingCatPastry => 'Pastry';

  @override
  String get cravingCatBakedGoods => 'Baked goods';

  @override
  String get cravingCatBreakfast => 'Breakfast';

  @override
  String get cravingCatDinner => 'Dinner';

  @override
  String get cravingCatLunch => 'Lunch';

  @override
  String get cravingCatAppetizer => 'Appetizer';

  @override
  String get cravingCatSoup => 'Soup';

  @override
  String get cravingCatSauce => 'Sauce';

  @override
  String get cravingCatSalad => 'Salad';

  @override
  String get cravingCatSnack => 'Snack';

  @override
  String get cravingCatMainDish => 'Main dish';

  @override
  String get cravingCatPasta => 'Pasta';

  @override
  String get cravingCatRice => 'Rice dishes';

  @override
  String get cravingCatCasserole => 'Casserole';

  @override
  String get cravingCatUnder20 => 'Under 20 min';

  @override
  String get cravingCatUnder30 => 'Under 30 min';

  @override
  String get cravingCat5Ings => '5 ingredients or less';

  @override
  String get cravingCatImpressive => 'Impressive';

  @override
  String get cravingCatCrowdPleaser => 'Crowd pleaser';

  @override
  String get cravingCatFavorites => 'Favorites';

  @override
  String get cravingSourceMyRecipesTitle => 'My saved recipes';

  @override
  String get cravingSourceMyRecipesSubtitle => 'From your personal library';

  @override
  String get cravingSourceCommunityTitle => 'Discover something new';

  @override
  String get cravingSourceCommunitySubtitle => 'From the community';

  @override
  String get cravingSourceBothTitle => 'Both: surprise me';

  @override
  String get cravingSourceBothSubtitle => 'Mix of yours and community';

  @override
  String get cravingReshuffle => 'Reshuffle';

  @override
  String cravingFoundRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Found $count $_temp0 matching your vibe';
  }

  @override
  String get cravingNothingFound => 'Nothing found for these filters';

  @override
  String get cravingTryBroader => 'Try broader options or reshuffle';

  @override
  String get cravingAdjustFilters => 'Adjust filters';

  @override
  String get cravingCookThis => 'Cook this recipe';

  @override
  String get cravingViewRecipe => 'View recipe';

  @override
  String get cravingNext => 'Next';

  @override
  String get cravingBack => 'Back';

  @override
  String get cravingSkipStep => 'Skip this step →';

  @override
  String get cravingFindRecipes => 'Find recipes';

  @override
  String get mergeCookbooksMenu => 'Merge cookbooks';

  @override
  String get mergeCookbooksTitle => 'Merge cookbooks';

  @override
  String get mergeCookbooksNameLabel => 'New cookbook name';

  @override
  String get mergeCookbooksDefaultName => 'Merged cookbook';

  @override
  String get mergeCookbooksNeedTwo => 'You need at least 2 cookbooks to merge';

  @override
  String get mergeCookbooksNoRecipes => 'No recipes to merge';

  @override
  String mergeCookbooksMerging(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Merging $count $_temp0...';
  }

  @override
  String mergeCookbooksCreated(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Created \"$name\" with $count $_temp0';
  }

  @override
  String mergeCookbooksFailed(String error) {
    return 'Merge failed: $error';
  }

  @override
  String mergeCookbooksButton(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'cookbooks',
      one: 'cookbook',
    );
    return 'Merge $count $_temp0';
  }

  @override
  String get mergeCookbooksCancel => 'Cancel';

  @override
  String get combinedIngredients => 'Combined ingredients';

  @override
  String get communitySubRecipe => 'Sub-recipe';

  @override
  String get copyToCookbook => 'Copy to cookbook';

  @override
  String get moveToCookbook => 'Move to cookbook';

  @override
  String get hintCookbookSwitcher => 'Tap the cookbook name at the top to switch between your cookbooks!';

  @override
  String get paywallPlanPremium => 'Premium';

  @override
  String get paywallPricePremium => '\$6.99';

  @override
  String get paywallSublinePremium => 'one-time, yours forever';

  @override
  String get paywallFeatureCloudSync => 'Cloud sync across devices';

  @override
  String get paywallFeatureStepPhotos => 'Step-by-step photos';

  @override
  String get paywallFeatureAutoBackups => 'Automatic backups';

  @override
  String get paywallPlanFamily => 'Family';

  @override
  String get paywallSublineFamily => 'one-time, share with 30 people';

  @override
  String get paywallFeatureEverythingPremium => 'Everything in Premium';

  @override
  String get paywallFeatureFamilySync => 'Up to 30 family members sync together';

  @override
  String get paywallFeatureSharedCookbooks => 'Shared cookbooks & shopping lists';

  @override
  String get paywallPriceAnchor => 'Most recipe apps charge \$5-10/month. This isn\'t that.';

  @override
  String get paywallTrustLine => 'Pay once, yours forever.';

  @override
  String get paywallPrivacyPolicy => 'Privacy policy';

  @override
  String get paywallTerms => 'Terms';

  @override
  String get paywallPurchaseSuccess => 'Purchase successful!';

  @override
  String get paywallCheckoutOpened => 'Complete your purchase in the browser window that just opened.';

  @override
  String get paywallWebComingSoonDesc => 'In-app purchases for web are coming soon. Please use the mobile app to subscribe.';

  @override
  String get paywallCompareFree => 'Free';

  @override
  String get paywallCompareUnlimitedRecipes => 'Unlimited recipes';

  @override
  String get paywallCompareCloudSync => 'Cloud sync';

  @override
  String get paywallCompareFamilySharing => 'Family sharing';

  @override
  String linkCurrentlyLinked(int count) {
    return '$count currently linked';
  }

  @override
  String get linkSearchRecipes => 'Search recipes...';

  @override
  String linkAvailable(int count) {
    return '$count available';
  }

  @override
  String linkNoMatch(String query) {
    return 'No match for \"$query\"';
  }

  @override
  String get linkNoRecipesAvailable => 'No recipes available';

  @override
  String linkFoundInOtherCookbooks(int count) {
    return '$count found in other cookbooks';
  }

  @override
  String get linkCopyToCookbookNote => 'Recipes from other cookbooks will be copied to this cookbook when linked.';

  @override
  String get linkWillBeCopied => 'Will be copied to this cookbook';

  @override
  String get bulkCopyLabel => 'Copy';

  @override
  String get bulkDeleteLabel => 'Delete';

  @override
  String get bulkMoveLabel => 'Move';

  @override
  String get bulkPinned => 'Pinned';

  @override
  String get recipeListCreateCookbookFirst => 'Create another cookbook first';

  @override
  String recipeListRecipesCopied(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 copied';
  }

  @override
  String recipeListRecipesMoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 moved';
  }

  @override
  String selectAllBar(int selectedCount, int totalCount) {
    return '$selectedCount of $totalCount selected';
  }

  @override
  String get sortAToZ => 'A to Z';

  @override
  String get sortZToA => 'Z to A';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortOldest => 'Oldest';

  @override
  String get sortRating => 'Rating';

  @override
  String get sortQuickest => 'Quickest';

  @override
  String get sortFavorites => 'Favorites';

  @override
  String get viewSizeSmall => 'Small';

  @override
  String get viewSizeMedium => 'Medium';

  @override
  String get viewSizeLarge => 'Large';

  @override
  String trashSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String trashBulkRestored(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 restored';
  }

  @override
  String trashBulkDeleteConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Permanently delete $count $_temp0? This cannot be undone.';
  }

  @override
  String trashDeletingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return 'Deleting $count $_temp0...';
  }

  @override
  String trashBulkDeleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0 deleted';
  }

  @override
  String get shareViewerExpired => 'This share link has expired';

  @override
  String get shareViewerExpiredLabel => 'Expired';

  @override
  String get shareViewerFailed => 'Failed to load shared recipes';

  @override
  String get shareViewerNoConnection => 'No internet connection';

  @override
  String shareViewerHoursRemaining(int hours) {
    return '${hours}h remaining';
  }

  @override
  String shareViewerMinutesRemaining(int minutes) {
    return '${minutes}m remaining';
  }

  @override
  String shareViewerRecipeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$count $_temp0';
  }

  @override
  String get shareViewerUntitled => 'Untitled recipe';

  @override
  String get subRecipeSheetCopyTitle => 'Copy with sub-recipes?';

  @override
  String get subRecipeSheetMoveTitle => 'Move with sub-recipes?';

  @override
  String get subRecipeSheetDeleteTitle => 'Delete recipe and sub-recipes?';

  @override
  String get subRecipeSheetPublishTitle => 'Publish with sub-recipes?';

  @override
  String get subRecipeSheetDownloadTitle => 'Download with sub-recipes?';

  @override
  String subRecipeSheetSubtitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This recipe links $count sub-recipes',
      one: 'This recipe links 1 sub-recipe',
    );
    return '$_temp0. Uncheck any you don\'t want to include.';
  }

  @override
  String subRecipeUsedInOthers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other recipes',
      one: '1 other recipe',
    );
    return 'Used in $_temp0';
  }

  @override
  String get subRecipeUsedNowhere => 'Not used in any other recipes';

  @override
  String autoLinkedSubRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'auto-linked $count sub-recipes',
      one: 'auto-linked 1 sub-recipe',
    );
    return '$_temp0';
  }

  @override
  String get importNearDuplicateExisting => 'Similar exists';

  @override
  String get importNearDuplicateInternal => 'Similar in batch';

  @override
  String get backupReminderTitle => 'Cloud sync isn\'t on';

  @override
  String backupReminderDaysAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Last backup was $count days ago',
      one: 'Last backup was 1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get backupReminderNever => 'Sign in to keep your recipes synced, or back up manually.';

  @override
  String get backupReminderAction => 'Sign in';

  @override
  String get backupReminderSnooze => 'Remind me later';

  @override
  String get communityDownloadIncludeSubRecipesTitle => 'Include linked sub-recipes?';

  @override
  String communityDownloadIncludeSubRecipesBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The recipes you selected reference $count sub-recipes. Include them so the links don\'t break?',
      one: 'The recipes you selected reference 1 sub-recipe. Include it so the link doesn\'t break?',
    );
    return '$_temp0';
  }

  @override
  String get communityDownloadIncludeSubRecipes => 'Include sub-recipes';

  @override
  String get communityDownloadSkipSubRecipes => 'Skip them';

  @override
  String get actionMove => 'Move';

  @override
  String get communityDownload => 'Download';

  @override
  String get exportFullZip => 'Full backup (ZIP)';

  @override
  String get exportFullZipSubtitle => 'All data + images in a portable archive';

  @override
  String get importFromFileSubtitle => 'Supports .json and .zip backup files';

  @override
  String get importErrorNoPicker => 'The file picker could not be opened. Try again.';

  @override
  String get importErrorUnreadable => 'This backup file could not be read. It may be damaged or incomplete.';

  @override
  String get importErrorNotABackup => 'This file is not a Recipe Spellbook backup.';

  @override
  String get importErrorMissingData => 'This zip file is not a Recipe Spellbook backup. It has no data.json in it.';

  @override
  String get importErrorRestoreFailed => 'This backup could not be restored. Nothing was imported.';

  @override
  String get exportAdvanced => 'Advanced options';

  @override
  String get exportCurrentCookbookSubtitle => 'JSON file of current cookbook only';

  @override
  String get exportJsonCustom => 'Custom JSON export';

  @override
  String get editAsText => 'Edit as text';

  @override
  String get editAsList => 'Edit as list';

  @override
  String get stepsBulkEditHint => 'Separate each step with a blank line';

  @override
  String get stepsBulkEditImagesWarning => 'Some step photos may be lost if you change the number of steps.';

  @override
  String get publishToCommunity => 'Publish to community';

  @override
  String get publishSingleRecipeTitle => 'Publish recipe';

  @override
  String get publishSingleRecipeBody => 'Share this recipe to the community feed. Updates won\'t sync, so re-publish to push changes.';

  @override
  String get publishSingleRecipeAction => 'Publish';

  @override
  String get publishSingleRecipeSuccess => 'Published!';

  @override
  String get creatorsYouFollow => 'Creators you follow';

  @override
  String get noCreatorsYouFollow => 'Follow creators to see their latest publications here.';

  @override
  String get shoppingAlsoAddToMealPlan => 'Also add to meal plan';

  @override
  String shoppingMealPlanAddedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count recipes to meal plan',
      one: 'Added 1 recipe to meal plan',
    );
    return '$_temp0';
  }

  @override
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount) {
    String _temp0 = intl.Intl.pluralLogic(
      recipeCount,
      locale: localeName,
      other: '$recipeCount recipes',
      one: '1 recipe',
    );
    String _temp1 = intl.Intl.pluralLogic(
      ingredientCount,
      locale: localeName,
      other: '$ingredientCount ingredients selected',
      one: '1 ingredient selected',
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
      other: '$recipeCount recipes',
      one: '1 recipe',
    );
    return '$_temp0 from $_temp1';
  }

  @override
  String shoppingAddItemsToList(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count items to list',
      one: 'Add 1 item to list',
    );
    return '$_temp0';
  }

  @override
  String get shoppingAddingToList => 'Adding…';

  @override
  String get shoppingMarkBought => 'Mark as bought';

  @override
  String get shoppingDeleteChecked => 'Delete checked';

  @override
  String get shareLinkEditDesc => 'Anyone with the link can join and edit this list';

  @override
  String get shareLinkCheckDesc => 'Anyone with the link can join and check off items';

  @override
  String get shareLinkViewDesc => 'Anyone with the link can view this list';

  @override
  String get communityICookedThis => 'I cooked this';

  @override
  String get communityICookedThisActive => 'Cooked';

  @override
  String get communitySignInToMarkCooked => 'Sign in to mark recipes you cooked and add to their count.';

  @override
  String get communityRepublishRecipes => 'Update published version';

  @override
  String get communityRepublishRecipesBody => 'Replaces the published recipe content with your current version. Ratings and downloads are kept.';

  @override
  String get communityRepublishRecipesAction => 'Update';

  @override
  String get communityRepublishSuccess => 'Published version updated';

  @override
  String get shoppingItemRemoved => 'Item removed';

  @override
  String shoppingItemsRemoved(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items removed',
      one: '1 item removed',
    );
    return '$_temp0';
  }

  @override
  String get publicationUnpublished => 'Unpublished';

  @override
  String get cookModeVoiceTitle => 'Voice control';

  @override
  String get cookModeVoiceListening => 'Listening… say next, back, pause, or set timer';

  @override
  String get cookModeVoiceUnavailable => 'Voice control unavailable on this device';

  @override
  String get communityRepublishSourceMissing => 'Couldn\'t find the original recipe on this device. Publish it again from the recipe to share an updated version.';

  @override
  String get importNothingSaved => 'Import failed: nothing was saved. Please try again.';

  @override
  String get unsavedChangesBody => 'You have unsaved changes. Leave without saving?';

  @override
  String get unsavedKeepEditing => 'Keep editing';

  @override
  String get unsavedDiscard => 'Discard';

  @override
  String get ingredientMakeHeader => 'Make section header';

  @override
  String get ingredientMakeIngredient => 'Make ingredient';

  @override
  String get shoppingMoveToList => 'Move to list';

  @override
  String get shoppingNoOtherLists => 'No other lists to move to';

  @override
  String shoppingMovedToList(String name) {
    return 'Moved to $name';
  }

  @override
  String get exportSaveToDevice => 'Save to device';

  @override
  String get exportSaveToDeviceSubtitle => 'Save the backup zip to your files or Downloads';

  @override
  String get exportShareZip => 'Share backup';

  @override
  String get exportShareZipSubtitle => 'Send the backup to another app or device';

  @override
  String get exportSaved => 'Backup saved';

  @override
  String get exportZipIncludeShopping => 'Include shopping lists';

  @override
  String get exportZipIncludeShoppingSubtitle => 'Add your shopping lists to the full backup';

  @override
  String get communityPublishCookbookOption => 'Publish a cookbook';

  @override
  String get communityPublishCookbookOptionSub => 'Share a whole cookbook (5+ recipes)';

  @override
  String get communityPublishSingleRecipeOption => 'Publish a single recipe';

  @override
  String get communityPublishSingleRecipeOptionSub => 'Share one recipe, no cookbook needed';

  @override
  String get communityPickRecipeToPublish => 'Choose a recipe to publish';

  @override
  String get communitySearchYourRecipes => 'Search your recipes…';

  @override
  String get chartCompactDonut => 'Compact';

  @override
  String get nutritionPaletteTitle => 'Color palette';

  @override
  String get paletteClassic => 'Classic';

  @override
  String get paletteWarm => 'Warm';

  @override
  String get paletteCool => 'Cool';

  @override
  String get paletteMono => 'Mono';

  @override
  String get plannerMonth => 'Month';

  @override
  String get plannerWeek => 'Week';

  @override
  String get plannerDay => 'Day';

  @override
  String get addItem => 'Add item';

  @override
  String get quickAddHint => 'Add an item…';

  @override
  String get recentlyAdded => 'Just added';

  @override
  String get recipeEditIngredientsSteps => 'Ingredients & instructions';

  @override
  String get plannerPrevMonth => 'Previous month';

  @override
  String get plannerNextMonth => 'Next month';

  @override
  String get plannerPrevDay => 'Previous day';

  @override
  String get plannerNextDay => 'Next day';

  @override
  String get joinLinkMenuLabel => 'Join with invite link';

  @override
  String get joinLinkMenuSubtitle => 'Shared list, cookbook or family';

  @override
  String get joinLinkTitle => 'Join with an invite link';

  @override
  String get joinLinkTitleList => 'Join a shared list';

  @override
  String get joinLinkTitleCookbook => 'Join a shared cookbook';

  @override
  String get joinLinkTitleFamily => 'Join a family';

  @override
  String get joinLinkListSubtitle => 'Paste an invite link someone sent you';

  @override
  String get joinLinkBody => 'Paste the invite link or code someone sent you. It works for shared shopping lists, cookbooks and family invites.';

  @override
  String get joinLinkHint => 'Paste an invite link or code';

  @override
  String get joinLinkFromClipboard => 'Filled in from your clipboard';

  @override
  String get joinLinkInvalid => 'That doesn\'t look like an invite link or code';

  @override
  String get joinLinkOffline => 'Couldn\'t check that code. Check your connection and try again.';

  @override
  String get inviteTryAnother => 'Try another link';

  @override
  String get inviteErrorNetwork => 'No connection. Check your internet and try again.';

  @override
  String get inviteErrorSessionExpired => 'Your session has expired. Sign in again to continue.';

  @override
  String get shareViewerTitleList => 'Shared shopping list';

  @override
  String get shareViewerTitleCookbook => 'Shared cookbook';

  @override
  String get shareViewerTitleLink => 'Shared link';

  @override
  String get shareViewerLoadFailed => 'Couldn\'t load this link';

  @override
  String get shareViewerExpiredHint => 'Ask the person who shared it for a new link, or paste another one.';

  @override
  String get shareViewerJoinList => 'Join this list';

  @override
  String get shareViewerAddToLists => 'Add to my lists';

  @override
  String shareViewerJoinCookbook(String name) {
    return 'Join \"$name\"';
  }

  @override
  String get shareViewerSignInToJoinList => 'Sign in to join this shopping list. You\'ll be added as soon as you\'re signed in.';

  @override
  String get shareViewerSignInToJoinCookbook => 'Sign in to collaborate on this cookbook. You\'ll be added as soon as you\'re signed in.';

  @override
  String get shareViewerJoinedList => 'Joined! It\'s in your Shopping tab.';

  @override
  String get shareViewerJoinedCookbook => 'Joined! It\'s in your cookbooks.';

  @override
  String get shareViewerOwnItem => 'This is yours. You already have it.';

  @override
  String get shareViewerJoinNeedsSubscription => 'Collaborating on cookbooks needs a subscription.';

  @override
  String get shareViewerOwnerLapsed => 'The owner\'s subscription is no longer active, so this cookbook can\'t be shared right now.';

  @override
  String get shareViewerNotCollab => 'This link is a one-time copy, not a live invite.';

  @override
  String get shareViewerJoinFailed => 'Couldn\'t join. Please try again.';

  @override
  String get familyJoinWithCodeOrLink => 'Join with code or link';

  @override
  String get familySignInToUse => 'Sign in to create or join a family.';

  @override
  String get familyInviteMember => 'Invite family member';

  @override
  String familyInviteSheetTitle(String familyName) {
    return 'Invite to $familyName';
  }

  @override
  String get familyInviteSheetBody => 'Have them scan this code with their phone camera, or send them the link. They can also paste the link or code in Family → Join with code or link.';

  @override
  String get familyInviteCode => 'Invite code';

  @override
  String get familyInviteLink => 'Invite link';

  @override
  String familySeatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count spots left',
      one: '1 spot left',
    );
    return '$_temp0';
  }

  @override
  String get familyFullTitle => 'Your family is full';

  @override
  String familyFullOwnerBody(int max) {
    return 'All $max spots are taken. Remove a member or upgrade your plan to invite someone new.';
  }

  @override
  String familyFullMemberBody(int max) {
    return 'All $max spots are taken. Ask the family owner to make room.';
  }

  @override
  String get familyAloneHint => 'No one else has joined yet. Invite someone to start sharing.';

  @override
  String get familyYou => 'You';

  @override
  String get familyPantrySwitch => 'Share my pantry with the family';

  @override
  String get familyPantryHint => 'Everyone who turns this on uses one pantry: what one of you adds or uses up, the others see.';

  @override
  String familyPantrySharedBy(String names) {
    return 'Sharing the pantry: $names';
  }

  @override
  String get familyPantryNobody => 'Nobody shares their pantry yet.';

  @override
  String get familyPantryOn => 'Your pantry is now the family pantry.';

  @override
  String get familyPantryOff => 'Your pantry is your own again, with a copy of what was in the family pantry.';

  @override
  String get familyPantryFailed => 'Pantry sharing could not be changed. Please try again.';

  @override
  String get pantryFamilyShared => 'This is your family\'s pantry: changes here show for everyone sharing it.';

  @override
  String get familyErrorSubscription => 'A Premium plan is required to create a family.';

  @override
  String get familyErrorFull => 'This family is full.';

  @override
  String get familyErrorAlreadyInFamily => 'You\'re already in a family. Leave it first to join another.';

  @override
  String get familyErrorInvalidCode => 'That invite code isn\'t valid. Check it or ask for a new link.';

  @override
  String get familyJoinScreenTitle => 'Family invite';

  @override
  String familyJoinPrompt(String familyName) {
    return 'Join $familyName?';
  }

  @override
  String familyJoinInvitedBy(String name) {
    return '$name invited you to share cookbooks, shopping lists and meal plans.';
  }

  @override
  String familyJoinGenericPrompt(String code) {
    return 'Join the family with invite code $code?';
  }

  @override
  String get familyJoinSignIn => 'Sign in to join this family. You\'ll join as soon as you\'re signed in.';

  @override
  String get familyJoinConfirm => 'Join family';

  @override
  String familyJoinAlreadyMember(String familyName) {
    return 'You\'re already in $familyName.';
  }

  @override
  String familyJoinInOtherFamily(String familyName) {
    return 'You\'re already in $familyName. Leave that family first to join this one.';
  }

  @override
  String familyJoinFullBody(String familyName, int max) {
    return '$familyName is full ($max of $max members). Ask the owner to remove someone or upgrade their plan.';
  }

  @override
  String get familyJoinOpenFamily => 'Open family';

  @override
  String get familyJoinInvalid => 'This family invite isn\'t valid anymore';

  @override
  String get familyJoinInvalidHint => 'The invite code may have been changed. Ask for a new link, or paste another one.';

  @override
  String get importLinksNotSaved => 'links between recipes could not be saved';

  @override
  String importStoppedSomeFailed(int imported, int total, int failed) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'recipes',
      one: 'recipe',
    );
    return '$imported of $total $_temp0 imported, $failed failed';
  }

  @override
  String get importDuplicateCheckFailed => 'duplicates could not be checked';

  @override
  String scanProductFrom(String brand) {
    return 'Scanned product from $brand';
  }

  @override
  String get scanProductNoName => 'This product has no name to add to the shopping list.';

  @override
  String communityUsedInRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Used in $count recipes',
      one: 'Used in 1 recipe',
    );
    return '$_temp0';
  }

  @override
  String communityPhotosNotDownloaded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be downloaded',
      one: '1 photo could not be downloaded',
    );
    return '$_temp0';
  }

  @override
  String communityRecipesSelected(int selected, int total) {
    return '$selected of $total selected';
  }

  @override
  String get communityPublishUnderReview => 'Your publication is under review. It will be visible once it is approved.';

  @override
  String communityTagsSelected(int count, int max) {
    return '$count/$max tags selected';
  }

  @override
  String communityPublishPhotosRejected(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos were not accepted by moderation and were left out of:',
      one: '1 photo was not accepted by moderation and was left out of:',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishPhotosFailedTitle => 'Some photos did not upload';

  @override
  String get communityPublishPhotosFailedBody => 'Nothing was published. These recipes have photos that could not be uploaded:';

  @override
  String get communityRetryFailedPhotos => 'Retry failed photos';

  @override
  String communityPublishRateLimitWait(int seconds) {
    String _temp0 = intl.Intl.pluralLogic(
      seconds,
      locale: localeName,
      other: 'Upload limit reached. Continuing in $seconds seconds',
      one: 'Upload limit reached. Continuing in 1 second',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishServerBusy => 'Another upload is still being processed. Try again in a few minutes.';

  @override
  String get communityPublishDailyLimit => 'This would go over today\'s photo upload limit. Try again tomorrow, or publish without photos.';

  @override
  String get communityFeedLoadMoreFailed => 'Could not load more';

  @override
  String get notifDownloadsOffer => 'Notify me about downloads';

  @override
  String get notifDownloadsOn => 'You\'ll get a notification when someone downloads it.';

  @override
  String get notifPermissionDenied => 'Notifications are off for Recipe Spellbook. Turn them on in your device settings.';

  @override
  String get notifPushUnavailable => 'This device could not be registered for notifications. Try again later.';

  @override
  String get signInFailed => 'Sign-in failed. Please try again.';

  @override
  String get signInTransferExpired => 'The sign-in from your other device has expired. Sign in again on this device.';

  @override
  String get paywallPurchasePending => 'Your purchase is being processed. Premium unlocks as soon as the store confirms it.';

  @override
  String get syncNotInPlan => 'Cloud Sync is not included in your plan';

  @override
  String transferRowsLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items could not be saved on this device.',
      one: '1 item could not be saved on this device.',
    );
    return '$_temp0 To try once more, enter the same code again within a day.';
  }

  @override
  String backupPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Backup saved, but $count photos are not in it.',
      one: 'Backup saved, but 1 photo is not in it.',
    );
    return '$_temp0 Photos kept only in the cloud need an internet connection. Connect and make the backup again to include them.';
  }

  @override
  String get deleteAllDataAccountFailed => 'Your account could not be deleted, so nothing was deleted. Check your internet connection and try again.';

  @override
  String get addRecipeSheetTitle => 'Add a recipe';

  @override
  String get addRecipeSheetSubtitle => 'Paste a link from Instagram, TikTok, a website, anywhere.';

  @override
  String addRecipeSheetPlatformLink(String platform) {
    return '$platform link';
  }

  @override
  String get addRecipeSheetLinkHint => 'Paste a recipe link…';

  @override
  String get addRecipeSheetPasteFromClipboard => 'Paste link from clipboard';

  @override
  String get addRecipeSheetImportFromLink => 'Import recipe from link';

  @override
  String addRecipeSheetImportFrom(String platform) {
    return 'Import from $platform';
  }

  @override
  String get addRecipeSheetImportRecipe => 'Import recipe';

  @override
  String get addRecipeSheetOtherWay => 'or another way';

  @override
  String get addRecipeSheetPhoto => 'Photo';

  @override
  String get addRecipeSheetPasteText => 'Paste text';

  @override
  String get addRecipeSheetAi => 'AI';

  @override
  String get addRecipeSheetScan => 'Scan';

  @override
  String get addRecipeSheetHowToImport => 'How to import';

  @override
  String get addRecipeSheetTypeItIn => 'Type it in';

  @override
  String addRecipeSheetGrabbing(String platform) {
    return 'Grabbing the recipe from $platform…';
  }

  @override
  String get addRecipeNothingToPaste => 'Nothing to paste, copy a recipe link first.';

  @override
  String get addRecipePasteLinkFirst => 'Paste a recipe link first.';

  @override
  String get addRecipeNotALink => 'That doesn’t look like a recipe link. Paste a link starting with https://, or use “Paste text” below.';

  @override
  String get addRecipeNoRecipeInJson => 'We couldn’t read a recipe from that JSON. For AI-generated recipes, use the “AI” option below.';

  @override
  String get addRecipeInvalidJson => 'That looks like recipe data, but it isn’t valid JSON. Copy the whole thing and try again.';

  @override
  String get addRecipeNoRecipeInText => 'We couldn’t find a recipe in that text. For long recipes, use “Paste text” below.';

  @override
  String get addRecipeLinkUnreachable => 'Couldn’t reach that link. Check your connection and try again.';

  @override
  String get addRecipeLinkNeedsLogin => 'That page needs a login, so we can’t read it. Try a public link.';

  @override
  String get addRecipeLinkNotFound => 'That link couldn’t be found. Double-check the URL.';

  @override
  String get addRecipeLinkUnreadable => 'We couldn’t read a recipe from that link. Try a different link, or paste the recipe text below.';

  @override
  String addRecipeAddedToShopping(String item) {
    return 'Added to shopping list: $item';
  }

  @override
  String addRecipeAddToShoppingFailed(String error) {
    return 'Failed to add to shopping list: $error';
  }

  @override
  String get paywallHeadline => 'Sync recipes, cookbooks and more\nwith your family';

  @override
  String get recipeEnhanceWithAi => 'Enhance with AI';

  @override
  String featureGateRequiresTier(String tier) {
    return 'Requires $tier or higher';
  }

  @override
  String featureGateUpgradeBody(String tier, String feature) {
    return 'This feature requires $tier or higher. Upgrade to access $feature and more.';
  }

  @override
  String get gatedFeatureCreatorPage => 'Creator page';

  @override
  String get gatedFeatureCustomDomain => 'Custom domain';

  @override
  String get storageLimitReachedTitle => 'Storage limit reached';

  @override
  String storageLimitReachedBody(String used, String limit) {
    return 'You\'ve used $used MB of your $limit limit. Delete some photos or upgrade for more storage.';
  }

  @override
  String get familySheetPermCanEdit => 'Can edit';

  @override
  String get familySheetPermCanEditDesc => 'Add & edit recipes';

  @override
  String get familySheetPermViewOnly => 'View only';

  @override
  String get familySheetPermViewOnlyDesc => 'Can\'t make changes';

  @override
  String get familySheetPermEditItems => 'Edit items';

  @override
  String get familySheetPermEditItemsDesc => 'Add, remove & check off';

  @override
  String get familySheetPermCheckItems => 'Check items';

  @override
  String get familySheetPermCheckItemsDesc => 'Tick items off only';

  @override
  String get familySheetCollaborateLive => 'Collaborate live';

  @override
  String get familySheetInviteViewCookbook => 'Invite people to view this cookbook';

  @override
  String get familySheetInviteEditCookbook => 'Invite people to view or edit this cookbook';

  @override
  String get familySheetCookbookNeedsPlan => 'Live cookbook collaboration needs a subscription. Sharing shopping lists is free.';

  @override
  String get familySheetPeopleWithAccess => 'People with access';

  @override
  String get familySheetInviteWithLink => 'Invite with a link';

  @override
  String get familySheetCreateInviteLink => 'Create invite link';

  @override
  String get familySheetSendCopy => 'Send a copy';

  @override
  String get familySheetSendCopySubtitle => 'A one-time snapshot they can import (expires in 24h)';

  @override
  String get familySheetInviteCopied => 'Invite link copied. Send it to anyone.';

  @override
  String get familySheetAnyoneCanJoin => 'Anyone with this link can join';

  @override
  String get enhanceCopied => 'Copied! Paste it into ChatGPT, Claude, or any AI.';

  @override
  String get enhanceRecipeUpdated => 'Recipe updated.';

  @override
  String enhanceUpdateFailed(String error) {
    return 'Couldn\'t update the recipe: $error';
  }

  @override
  String get enhanceBackToEdit => 'Back to edit';

  @override
  String get enhanceLoadFailed => 'Couldn\'t load this recipe.';

  @override
  String get enhanceIntroTitle => 'Clean up this recipe with any AI';

  @override
  String get enhanceIntroBody => 'It adds section headers, writes the exact amounts into each step, and tidies the formatting, without changing your ingredients or method. Your photos, rating, and notes are kept.';

  @override
  String get enhanceStep1Title => 'Copy your recipe + the instructions';

  @override
  String get enhanceCopyButton => 'Copy recipe + prompt';

  @override
  String get enhanceStep2Title => 'Paste it into ChatGPT, Claude, or any AI';

  @override
  String get enhanceStep2Body => 'The AI returns updated recipe JSON. Copy that JSON.';

  @override
  String get enhanceStep3Title => 'Paste the AI\'s JSON back here';

  @override
  String get enhancePreviewChanges => 'Preview changes';

  @override
  String get enhanceAccept => 'Accept & update recipe';

  @override
  String enhanceSectionsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count sections',
      one: '+1 section',
    );
    return '$_temp0';
  }

  @override
  String enhanceIngredientCount(int before, int after) {
    return 'Ingredients $before → $after';
  }

  @override
  String enhanceStepCount(int before, int after) {
    return 'Steps $before → $after';
  }

  @override
  String get enhanceCourseAdded => 'Course added';

  @override
  String get enhanceCategoryAdded => 'Category added';

  @override
  String get enhanceFormattingRefined => 'Formatting refined';

  @override
  String get enhanceWhatChanged => 'What changed';

  @override
  String get enhanceIngredientCountWarning => 'Heads up: the ingredient count changed. Double-check nothing was dropped before accepting.';

  @override
  String get enhanceResult => 'Result';

  @override
  String get enhanceCompare => 'Compare';

  @override
  String get enhanceAdded => 'Added';

  @override
  String get enhanceRemoved => 'Removed';

  @override
  String aiRecipesFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes found',
      one: '1 recipe found',
    );
    return '$_temp0';
  }

  @override
  String get aiCopyPromptHelp => 'Copy this prompt, paste it into any AI (ChatGPT, Claude, Gemini) along with your recipe, then paste the response below.';

  @override
  String get aiWeirdFormatTip => 'Have recipes in a weird format? Paste them into any free AI (ChatGPT, Claude, etc.) with this prompt and it\'ll convert them for you. Works with spreadsheets, emails, screenshots, and more!';

  @override
  String get aiPasteResponseTitle => 'Paste AI response';

  @override
  String get aiTipsBody => 'Works with any AI. You can also take a photo of a recipe and paste it with the prompt. If the JSON has errors, ask the AI to fix it.';

  @override
  String get nutriSheetReviewTitle => 'Nutrition review';

  @override
  String get nutriSheetReviewHint => 'Tap ingredients below to change their USDA match or enter values manually.';

  @override
  String nutriSheetManuallyEdited(int count) {
    return '$count manually edited';
  }

  @override
  String nutritionCalCount(int count) {
    return '$count cal';
  }

  @override
  String get nutritionCalUnit => 'cal';

  @override
  String get nutriSheetTapIngredientHint => 'Tap any ingredient to change its USDA match or enter nutrition manually.';

  @override
  String nutriSheetResultsFound(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count results found',
      one: '1 result found',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalPerServing(int count) {
    return '$count cal per serving';
  }

  @override
  String get nutriSheetLinkedRecipe => 'Linked recipe';

  @override
  String nutriSheetRecipesLinked(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes linked',
      one: '1 recipe linked',
    );
    return '$_temp0';
  }

  @override
  String nutriSheetCalTotal(int count) {
    return '$count cal total';
  }

  @override
  String get nutriSheetNoData => 'No nutrition data';

  @override
  String nutriSheetFromRecipe(String recipe) {
    return 'Nutrition from $recipe';
  }

  @override
  String get nutriSheetFromLinkedRecipe => 'Nutrition from linked recipe';

  @override
  String get nutriSheetNoDataOpenRecipe => 'No nutrition data. Open the recipe to calculate it first.';

  @override
  String get nutriSheetRecipeScale => 'Recipe scale';

  @override
  String get nutriSheetRecipeScaleHint => 'How much of the linked recipe does this ingredient use?';

  @override
  String get nutritionFactsTitle => 'Nutrition facts';

  @override
  String get recipeEditDetailedNutrition => 'Detailed nutrition';

  @override
  String get listGenExitBody => 'Are you sure you wish to exit the shopping list generator? Unsaved changes will be lost.';

  @override
  String get listGenChooseLinked => 'Choose linked recipes';

  @override
  String get listGenChooseLinkedBody => 'Some ingredients link to multiple recipes. Select which ones to include.';

  @override
  String get listGenSelectIngredients => 'Select ingredients';

  @override
  String get listGenReviewAdd => 'Review & add';

  @override
  String listGenInRecipe(String recipe) {
    return 'in $recipe';
  }

  @override
  String listGenLinksTo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Links to $count recipes. Select which to include:',
      one: 'Links to 1 recipe. Select which to include:',
    );
    return '$_temp0';
  }

  @override
  String listGenSelectedOf(int selected, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: 'ingredients',
      one: 'ingredient',
    );
    return '$selected/$total $_temp0';
  }

  @override
  String get listGenLinkedBadge => 'linked';

  @override
  String get listGenPantryBadge => 'pantry';

  @override
  String listGenSeeBelow(String title) {
    return 'See \"$title\" below';
  }

  @override
  String get shoppingSharingStopped => 'Sharing stopped';

  @override
  String get shoppingStopSharingOnly => 'Stop sharing only';

  @override
  String get shoppingShopOnInstacart => 'Shop on Instacart';

  @override
  String shoppingNamedItemRemoved(String name) {
    return '$name removed';
  }

  @override
  String get exportLinkedTitle => 'Export linked recipes?';

  @override
  String exportLinkedBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This recipe has $count linked recipes:',
      one: 'This recipe has 1 linked recipe:',
    );
    return '$_temp0';
  }

  @override
  String get exportLinkedQuestion => 'Would you like to include them in the export so the links are preserved when imported?';

  @override
  String exportOnlyRecipe(String title) {
    return 'Only $title';
  }

  @override
  String get exportLinkedAll => 'Export all';

  @override
  String get pdfLinkedRecipes => 'Linked recipes';

  @override
  String taxonomyCourseExists(String name) {
    return 'Course \"$name\" already exists';
  }

  @override
  String taxonomyCategoryExists(String name) {
    return 'Category \"$name\" already exists';
  }

  @override
  String taxonomyCreateError(String error) {
    return 'Error creating: $error';
  }

  @override
  String get shareViewerLiveCollab => 'live collaboration';

  @override
  String get shareViewerAddedToLists => 'Added to your lists';

  @override
  String get cookbookPeopleTitle => 'People in this cookbook';

  @override
  String cravingMoreSteps(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+ $count more steps',
      one: '+ 1 more step',
    );
    return '$_temp0';
  }

  @override
  String authSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get authSignedOut => 'Signed out';

  @override
  String get accountStatFollowers => 'followers';

  @override
  String get accountStatFollowing => 'following';

  @override
  String get settingsSwitchedToImported => 'Switched to imported cookbook';

  @override
  String get resetFailedNothingDeleted => 'Reset failed: no data was deleted.';

  @override
  String selectedOfTotal(int selected, int total) {
    return '$selected of $total';
  }

  @override
  String get platformStripSemantics => 'Works with Instagram, TikTok, YouTube, Pinterest and any recipe website';

  @override
  String get previewRecipeTitle => 'Grandma\'s Famous Chocolate Cake';

  @override
  String get previewRecipeIngredients => '2 cups flour, 1 cup sugar, 3 eggs';

  @override
  String get previewIngredientFlour => '• 2 cups all-purpose flour';

  @override
  String get previewIngredientVanilla => '• 1 tsp vanilla extract';

  @override
  String get themePreviewRecipe => 'Butter Chicken';

  @override
  String get themePreviewPrimary => 'Primary';

  @override
  String get themePreviewSecondary => 'Secondary';

  @override
  String get nutriSheetEditedStatus => 'Manually edited';

  @override
  String get nutriSheetZeroWater => 'Water, no calories';

  @override
  String get nutriSheetZeroBones => 'Bones for stock, not eaten';

  @override
  String get nutriSheetZeroNotEaten => 'Not eaten, no calories';

  @override
  String get nutriSheetZeroToTaste => 'To taste, too little to count';

  @override
  String get nutriSheetZeroPinch => 'A pinch, too little to count';

  @override
  String nutriSheetLinkedNoNutrition(String title) {
    return '$title: no nutrition data';
  }

  @override
  String get productReportMismatch => 'Doesn\'t match the label? View or fix';

  @override
  String get clipScreenTitle => 'Recipe from your browser';

  @override
  String get clipChooseCookbookTitle => 'Save to which cookbook?';

  @override
  String get clipChooseCookbookMessage => 'Pick the cookbook for the recipe from your browser.';

  @override
  String get clipNoCookbook => 'There is no cookbook to save the recipe in. Create one, then save the recipe again.';

  @override
  String get webClipperGuideTitle => 'Web Clipper';

  @override
  String get webClipperGuideSubtitle => 'Save recipes from Chrome, Edge, Brave or Firefox in one click';

  @override
  String get webClipperStep1Title => 'Add the extension';

  @override
  String get webClipperStep1Desc => 'Install the Recipe Spellbook Web Clipper in Chrome, Edge, Brave or Firefox on your computer.';

  @override
  String get webClipperStep2Title => 'Open a recipe';

  @override
  String get webClipperStep2Desc => 'Go to any recipe page in that browser.';

  @override
  String get webClipperStep3Title => 'Click Save';

  @override
  String get webClipperStep3Desc => 'Click the Recipe Spellbook button in the toolbar, then Save. Or right-click the page and choose “Save to Recipe Spellbook”.';

  @override
  String get webClipperStep4Title => 'Check and save';

  @override
  String get webClipperStep4Desc => 'Let the browser open Recipe Spellbook, pick a cookbook and save the recipe from the preview.';

  @override
  String get webClipperTip => 'Works with the Recipe Spellbook app for Windows and Mac. The extension reads a page only when you click it and sends nothing to any server.';

  @override
  String get webClipperGetExtension => 'Get the extension';

  @override
  String get videoImportFromDescription => 'From the video description';

  @override
  String get videoImportFromCaptions => 'From the captions';

  @override
  String get videoImportCheckText => 'Read from the video’s text. Check the ingredients and steps before you save.';

  @override
  String get videoImportNoRecipeTitle => 'No written recipe found';

  @override
  String get videoImportNoRecipeBody => 'The video’s description doesn’t list the ingredients. The AI import can read the video’s text and turn it into a recipe.';

  @override
  String get videoImportUseAi => 'Use AI import';

  @override
  String get videoImportNoRecipe => 'No recipe found in this video’s description or captions.';

  @override
  String get videoImportUnavailable => 'This video is private, removed or not available.';

  @override
  String videoImportRateLimited(String platform) {
    return '$platform is limiting requests right now. Try again in a few minutes.';
  }

  @override
  String videoImportOffline(String platform) {
    return 'Couldn’t reach $platform. Check your internet connection and try again.';
  }

  @override
  String videoImportTimedOut(String platform) {
    return '$platform took too long to answer. Try again.';
  }

  @override
  String videoImportBlocked(String platform) {
    return '$platform didn’t let the app read this video. Copy the description, then use Paste text.';
  }

  @override
  String get videoImportInstagramBlocked => 'Instagram didn’t share this post’s caption. Open the post, copy the caption, then use Paste text.';

  @override
  String get videoImportUnreadable => 'Couldn’t read this video’s page. Try again later, or copy the description and use Paste text.';

  @override
  String get aiVideoTextIncluded => 'The video’s text is copied together with the prompt. Paste both into your AI chat, then paste its answer below.';

  @override
  String get plannedServingsHeading => 'How many people';

  @override
  String plannedServingsPeople(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get plannedServingsRecipeDefault => 'Recipe\'s servings';

  @override
  String plannedServingsAsWritten(String servings) {
    return 'As written: $servings';
  }

  @override
  String plannedServingsBadge(int count) {
    return 'For $count';
  }

  @override
  String get plannedServingsSaveUsual => 'Save as our usual';

  @override
  String get plannedServingsUsual => 'Our usual';

  @override
  String get plannedServingsFewer => 'Fewer people';

  @override
  String get plannedServingsMore => 'More people';

  @override
  String get settingsHouseholdServings => 'Household size';

  @override
  String get settingsHouseholdServingsUnset => 'Each recipe\'s own servings';

  @override
  String get settingsHouseholdServingsHint => 'New meals in the planner start at this many people, and their shopping lists scale to match.';

  @override
  String get cookbookUpdateAvailable => 'Update available';

  @override
  String get cookbookUpdateBannerBody => 'The creator changed this cookbook since you downloaded it.';

  @override
  String get cookbookUpdateReview => 'Review';

  @override
  String cookbookUpdateSheetTitle(String name) {
    return 'Update \"$name\"';
  }

  @override
  String get cookbookUpdateChecking => 'Checking what changed…';

  @override
  String get cookbookUpdateLoadFailed => 'Could not load the update. Check your connection and try again.';

  @override
  String get cookbookUpdateUpToDate => 'This cookbook is already up to date.';

  @override
  String cookbookUpdateNewRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new recipes',
      one: '1 new recipe',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateChangedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changed recipes',
      one: '1 changed recipe',
    );
    return '$_temp0';
  }

  @override
  String cookbookUpdateRemovedRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes removed by the creator',
      one: '1 recipe removed by the creator',
    );
    return '$_temp0';
  }

  @override
  String get cookbookUpdateNewDetails => 'New title or description from the creator';

  @override
  String get cookbookUpdateWillUpdate => 'Updates to the new version';

  @override
  String get cookbookUpdateYoursDiffers => 'Your copy has changes of its own';

  @override
  String get cookbookUpdateKeepMine => 'Keep mine';

  @override
  String get cookbookUpdateUseNew => 'Use the new version';

  @override
  String get cookbookUpdateRemovedHint => 'Tick the ones to move to the trash. The rest stay in your cookbook.';

  @override
  String get cookbookUpdateApply => 'Update cookbook';

  @override
  String get cookbookUpdateSkip => 'Skip this update';

  @override
  String get cookbookUpdateApplying => 'Updating the cookbook…';

  @override
  String cookbookUpdateDone(String name) {
    return '\"$name\" is up to date';
  }

  @override
  String get cookbookUpdateFailed => 'The update could not be saved. Nothing in your cookbook was changed.';

  @override
  String get widgetTodaysMealsTitle => 'Today\'s meals';

  @override
  String get widgetTodaysMealsEmpty => 'Nothing planned today';

  @override
  String get widgetTodaysMealsDescription => 'Today\'s planned meals. Tap one to open its recipe.';

  @override
  String get widgetShoppingListTitle => 'Shopping list';

  @override
  String get widgetShoppingListEmpty => 'Your list is empty';

  @override
  String get widgetShoppingListDescription => 'What is left to buy on your shopping list.';

  @override
  String get pantryCookTitle => 'What can I make?';

  @override
  String get pantryCookHomeEmpty => 'Add what\'s in your pantry and see which recipes you can cook';

  @override
  String get pantryCookHomeSetUp => 'Add items';

  @override
  String get pantryCookHomeOpen => 'See recipes';

  @override
  String pantryCookHomeReady(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ready now',
      one: '1 ready now',
      zero: 'None ready yet',
    );
    return '$_temp0';
  }

  @override
  String pantryCookHomeFew(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missing 1 or 2 things',
      one: '1 missing 1 or 2 things',
    );
    return '$_temp0';
  }

  @override
  String pantryCookItemsInPantry(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items in your pantry',
      one: '1 item in your pantry',
      zero: 'Your pantry is empty',
    );
    return '$_temp0';
  }

  @override
  String pantryCookRecipesUsing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes use them',
      one: '1 recipe uses them',
      zero: 'No recipes use them yet',
    );
    return '$_temp0';
  }

  @override
  String get pantryCookEditPantry => 'Edit pantry';

  @override
  String get pantryCookEmptyTitle => 'What\'s in your pantry?';

  @override
  String get pantryCookEmptyBody => 'Add what you have on hand and see which of your recipes you can cook right now, and what is missing for the rest.';

  @override
  String get pantryCookFilterAll => 'All';

  @override
  String get pantryCookFilterReady => 'Ready now';

  @override
  String get pantryCookFilterFew => 'Missing 1 to 2';

  @override
  String get pantryCookAllCourses => 'All courses';

  @override
  String get pantryCookAllCookbooks => 'All cookbooks';

  @override
  String pantryCookCookbookCount(int count, int total) {
    return '$count of $total';
  }

  @override
  String get pantryCookNoResults => 'Nothing uses your pantry yet';

  @override
  String get pantryCookNoResultsHint => 'Add a few more things you have to see recipes here.';

  @override
  String get pantryCookNoFilterResults => 'No recipes match these filters';

  @override
  String pantryCookCovered(int covered, int total) {
    return '$covered of $total in your pantry';
  }

  @override
  String get pantryCookMissingLabel => 'Missing:';

  @override
  String pantryCookHaveIt(String item) {
    return 'Have $item? Tap to add it to your pantry';
  }

  @override
  String pantryCookMoreMissing(int count) {
    return '+$count more';
  }

  @override
  String get pantryCookAddMissing => 'Add missing';

  @override
  String get pantryCookAddMissingTooltip => 'Add missing to shopping list';

  @override
  String pantryCookAddedToPantry(String item) {
    return 'Added $item to your pantry';
  }

  @override
  String get pantryCookRecentlyBought => 'Recently bought';

  @override
  String get pantryCookAddAll => 'Add all';

  @override
  String get pantryCookAlwaysHave => 'Always have';

  @override
  String get pantryCookAlwaysHaveHint => 'Left out of every recipe, so they never show as missing.';

  @override
  String get pantryCookAddBasicHint => 'Add a basic';

  @override
  String get pantryCookPaletteSubtitle => 'Recipes you can cook with what you have';

  @override
  String get pantryCookSeeRecipes => 'See what you can make';

  @override
  String get dinnerTitle => 'What\'s for dinner?';

  @override
  String get dinnerShowOthers => 'Show others';

  @override
  String get dinnerPlannerSuggestions => 'Suggestions';

  @override
  String get dinnerReasonAllInPantry => 'All in your pantry';

  @override
  String dinnerReasonFavouriteWeeks(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'A favorite you haven\'t made in $weeks weeks',
      one: 'A favorite you haven\'t made in 1 week',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonFavourite => 'One of your favorites';

  @override
  String dinnerReasonMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Just $count things to buy',
      one: 'Just 1 thing to buy',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonQuick(int minutes) {
    return 'Quick: $minutes min';
  }

  @override
  String dinnerReasonLastMade(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Last made $weeks weeks ago',
      one: 'Last made 1 week ago',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonNotOpened(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Not opened in $weeks weeks',
      one: 'Not opened in 1 week',
    );
    return '$_temp0';
  }

  @override
  String dinnerReasonRated(int stars) {
    String _temp0 = intl.Intl.pluralLogic(
      stars,
      locale: localeName,
      other: 'Rated $stars stars',
      one: 'Rated 1 star',
    );
    return '$_temp0';
  }

  @override
  String get dinnerReasonNew => 'Not tried yet';

  @override
  String get dinnerReasonFromLibrary => 'From your cookbooks';

  @override
  String get pantryNowTitle => 'On hand now';

  @override
  String get pantryNowHint => 'What you have right now. After you shop, clear these and add what you bought.';

  @override
  String get pantryClearNow => 'Clear all';

  @override
  String get pantryClearNowTitle => 'Clear everything on hand?';

  @override
  String pantryClearNowMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This removes $count items. Your Always have list stays.',
      one: 'This removes 1 item. Your Always have list stays.',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count days ago',
      one: 'Added yesterday',
      zero: 'Added today',
    );
    return '$_temp0';
  }

  @override
  String pantryAddedWeeksAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count weeks ago',
      one: 'Added 1 week ago',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenAgo(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Frozen $count days ago',
      one: 'Frozen yesterday',
      zero: 'Frozen today',
    );
    return '$_temp0';
  }

  @override
  String pantryFrozenWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Frozen $count weeks ago',
      one: 'Frozen 1 week ago',
    );
    return '$_temp0';
  }

  @override
  String get pantryMoveToFreezer => 'Put in the freezer';

  @override
  String get pantryTakeOutOfFreezer => 'Take out of the freezer';

  @override
  String get pantryMakeAlwaysHave => 'Move to Always have';

  @override
  String pantryMovedToAlwaysHave(String item) {
    return 'Moved $item to Always have';
  }

  @override
  String get pantryFreezerSection => 'Freezer';

  @override
  String get pantryStillHaveTitle => 'Still have these?';

  @override
  String get pantryStillHaveHint => 'These have probably been used up or gone off. Keep what you still have.';

  @override
  String get pantryKeep => 'Keep';

  @override
  String get pantryRemoveThese => 'Remove these';

  @override
  String pantryItemsToCheck(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items to check',
      one: '1 item to check',
    );
    return '$_temp0';
  }

  @override
  String get pantryCommonButton => 'Add common ingredients';

  @override
  String get pantryCommonTitle => 'Common ingredients';

  @override
  String get pantryCommonHint => 'Tick what you keep in your kitchen, then add them all at once.';

  @override
  String get pantryCommonAlwaysHint => 'Always have: never counted as missing. Best for flour, spices and oils.';

  @override
  String get pantryCommonNowHint => 'On hand now: counted until you use them up. Best for fresh food.';

  @override
  String get pantryCommonSelectAll => 'Select all';

  @override
  String get pantryCommonSelectNone => 'Select none';

  @override
  String pantryCommonAddCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Add $count ingredients',
      one: 'Add 1 ingredient',
      zero: 'Add',
    );
    return '$_temp0';
  }

  @override
  String pantryCommonAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Added $count ingredients',
      one: 'Added 1 ingredient',
    );
    return '$_temp0';
  }

  @override
  String get pantryPackBaking => 'Flour and baking';

  @override
  String get pantryPackSpices => 'Spices and seasonings';

  @override
  String get pantryPackHerbs => 'Dried herbs';

  @override
  String get pantryPackOils => 'Oils and vinegars';

  @override
  String get pantryPackSauces => 'Sauces and condiments';

  @override
  String get pantryPackGrains => 'Rice, grains and pasta';

  @override
  String get pantryPackCanned => 'Cans and broths';

  @override
  String get pantryPackFridge => 'Fridge basics';

  @override
  String get pantryPackFresh => 'Fresh basics';

  @override
  String get pantryMoveToNow => 'Move to On hand now';

  @override
  String get moreKitchen => 'Kitchen';

  @override
  String get moreMyPantrySubtitle => 'What you have on hand and always keep';

  @override
  String get faqPantryTitle => 'How to use your pantry';

  @override
  String get faqPantrySubtitle => 'Keep track of what you have and see what you can cook';

  @override
  String get faqPantryStep1Title => 'Open your pantry';

  @override
  String get faqPantryStep1Desc => 'Tap More at the bottom of the screen, then My Pantry. What can I make? is right above it, and on the Home screen too.';

  @override
  String get faqPantryStep2Title => 'Add what you have';

  @override
  String get faqPantryStep2Desc => 'Type what you have and tap the tick. Add several at once with commas, like eggs, milk, butter.';

  @override
  String get faqPantryStep3Title => 'Add common ingredients';

  @override
  String get faqPantryStep3Desc => 'Tap Add common ingredients and tick what you keep, or tap Select all for a whole group. Pick Always have for things you rarely run out of, like flour and spices, or On hand now for fresh food.';

  @override
  String get faqPantryStep4Title => 'On hand now and Always have';

  @override
  String get faqPantryStep4Desc => 'On hand now is what you have this week, with the day you added it. Tap the pin to move an item to Always have, or the snowflake when it goes in the freezer.';

  @override
  String get faqPantryStep4Tip => 'Always have items never count as missing, so recipes that use them can still be ready to cook.';

  @override
  String get faqPantryStep5Title => 'After you shop';

  @override
  String get faqPantryStep5Desc => 'Tap Clear all and answer Yes, then add what you bought. Your Always have list stays as it is.';

  @override
  String get faqPantryStep6Title => 'Still have these?';

  @override
  String get faqPantryStep6Desc => 'After a while the app asks about fresh food: about 3 days for meat, a week for most vegetables. Tap Keep if you still have it, or remove it. Frozen food lasts about 6 months.';

  @override
  String get faqPantryStep7Title => 'See what you can make';

  @override
  String get faqPantryStep7Desc => 'What can I make? shows your recipes with the ones you can cook right now first. Tap Add missing to put what you need on your shopping list.';

  @override
  String get faqPantryQTitle => 'What is the difference between On hand now and Always have?';

  @override
  String get faqPantryQSubtitle => 'The two lists in your pantry';

  @override
  String get faqPantryQAnswer => 'On hand now is food you use up, like milk, eggs and meat. The app asks about it after a while, and you can clear it all after a shopping trip. Always have is for things you rarely run out of, like salt, flour, spices and oil. They are never counted as missing and never cleared.';

  @override
  String get pantryHowItWorks => 'How it works';

  @override
  String get shoppingPutAway => 'Put away';

  @override
  String shoppingPutAwayDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Put $count items in your pantry',
      one: 'Put 1 item in your pantry',
    );
    return '$_temp0';
  }

  @override
  String get shoppingPutAwayClear => 'Remove from list';

  @override
  String get shoppingPutAwayNothing => 'Nothing ticked goes in a pantry';

  @override
  String get guidesTipTitle => 'New here?';

  @override
  String get guidesTipBody => 'Short guides with pictures show how everything works.';

  @override
  String get guidesTipOpen => 'See the guides';

  @override
  String get faqPlanTitle => 'How to plan your week and shop';

  @override
  String get faqPlanSubtitle => 'Plan meals, make the shopping list, put the food away';

  @override
  String get faqPlanStep1Title => 'Open the Planner';

  @override
  String get faqPlanStep1Desc => 'Tap Planner at the bottom. Pick a day at the top, then tap Add meal.';

  @override
  String get faqPlanStep2Title => 'Choose the meal and the people';

  @override
  String get faqPlanStep2Desc => 'Pick Breakfast, Lunch or Dinner and set how many people you are cooking for, then tap a recipe. The shopping list follows the number of people.';

  @override
  String get faqPlanStep3Title => 'Your week at a glance';

  @override
  String get faqPlanStep3Desc => 'Planned meals show on their day with the number of servings. Tap one to open the recipe.';

  @override
  String get faqPlanStep4Title => 'Make the shopping list';

  @override
  String get faqPlanStep4Desc => 'Tap Groceries. Everything the recipes need is listed, and what is already in your pantry is left unticked. Tap Review & add.';

  @override
  String get faqPlanStep4Tip => 'Keep your pantry up to date and the shopping list gets shorter on its own.';

  @override
  String get faqPlanStep5Title => 'Shop';

  @override
  String get faqPlanStep5Desc => 'The list is sorted by aisle. Tap the circle next to an item when it is in your cart.';

  @override
  String get faqPlanStep6Title => 'Put it away';

  @override
  String get faqPlanStep6Desc => 'Back home, tap Put away above the ticked items. The food goes into your pantry, dated today.';

  @override
  String get faqPlanStep7Title => 'Clear the list';

  @override
  String get faqPlanStep7Desc => 'Tap Remove from list on the message to clear the ticked items, or Delete checked later.';

  @override
  String get faqCommTitle => 'How to get cookbooks from the community';

  @override
  String get faqCommSubtitle => 'Download free cookbooks and share your own';

  @override
  String get faqCommStep1Title => 'Open Community';

  @override
  String get faqCommStep1Desc => 'Tap Community at the bottom, then Cookbooks to see whole cookbooks instead of single recipes.';

  @override
  String get faqCommStep2Title => 'Download a cookbook';

  @override
  String get faqCommStep2Desc => 'Open a cookbook and tap Download all. Tap Select individual recipes if you only want some.';

  @override
  String get faqCommStep2Tip => 'When the author improves a cookbook you downloaded, the app offers the new version and keeps your own changes.';

  @override
  String get faqCommStep3Title => 'Choose where it goes';

  @override
  String get faqCommStep3Desc => 'Tap the arrow next to Download all to save it as a new cookbook or add it to an existing cookbook.';

  @override
  String get faqCommStep4Title => 'Look before you download';

  @override
  String get faqCommStep4Desc => 'Tap a recipe for a quick look, or View full recipe to see all of it.';

  @override
  String get faqCommStep5Title => 'Share your own';

  @override
  String get faqCommStep5Desc => 'Tap Publish to share one of your cookbooks or recipes with everyone. You need to be signed in.';

  @override
  String get bulkNutritionAction => 'Calculate nutrition';

  @override
  String get bulkNutritionCookbookSubtitle => 'Fill in nutrition for the recipes in this cookbook';

  @override
  String get bulkNutritionAllCookbooks => 'All your cookbooks';

  @override
  String get bulkNutritionLibraryTitle => 'Calculate nutrition for all recipes';

  @override
  String get bulkNutritionLibrarySubtitle => 'Fill in nutrition across all your cookbooks';

  @override
  String bulkNutritionMissing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes have no nutrition yet',
      one: '1 recipe has no nutrition yet',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExisting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes already have nutrition',
      one: '1 recipe already has nutrition',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionEntered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of them were entered by hand or came with the recipe',
      one: '1 of them was entered by hand or came with the recipe',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoRecipes => 'There are no recipes to calculate.';

  @override
  String get bulkNutritionOnlyMissing => 'Only recipes without nutrition';

  @override
  String get bulkNutritionOnlyMissingHint => 'Nutrition that is already there stays as it is.';

  @override
  String get bulkNutritionAll => 'All recipes';

  @override
  String get bulkNutritionAllHint => 'Calculates every recipe again and replaces its nutrition, also values entered by hand.';

  @override
  String bulkNutritionProgress(int current, int total) {
    return 'Calculating recipe $current of $total';
  }

  @override
  String get bulkNutritionStop => 'Stop';

  @override
  String get bulkNutritionStopped => 'Stopped. The recipes calculated so far are saved.';

  @override
  String bulkNutritionCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes calculated',
      one: '1 recipe calculated',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionSkippedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes skipped',
      one: '1 recipe skipped',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionExternalCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Includes $count sub-recipes from other cookbooks',
      one: 'Includes 1 sub-recipe from another cookbook',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionLowMatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes matched less than 70% of their ingredients',
      one: '1 recipe matched less than 70% of its ingredients',
    );
    return '$_temp0';
  }

  @override
  String bulkNutritionNotCalculatedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes could not be calculated',
      one: '1 recipe could not be calculated',
    );
    return '$_temp0';
  }

  @override
  String get bulkNutritionNoIngredients => 'No ingredients';

  @override
  String get bulkNutritionNoMatch => 'No ingredient was recognized';

  @override
  String get pressBackAgainToExit => 'Press back again to exit';

  @override
  String get mealPlanNextWeekend => 'Next weekend';

  @override
  String shoppingAlreadyPlanned(String when) {
    return 'Already in your meal plan: $when';
  }

  @override
  String get communityPreviewViewFullRecipe => 'View full recipe';

  @override
  String plannerDateRange(String start, String end) {
    return '$start to $end';
  }

  @override
  String clearWeekRangeWarning(String start, String end) {
    return 'This will remove all meals planned from $start to $end. This cannot be undone.';
  }

  @override
  String shoppingDeleteSharedListConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'This list is shared with $count people. Deleting it stops syncing for everyone.',
      one: 'This list is shared with 1 person. Deleting it stops syncing for everyone.',
    );
    return '$_temp0';
  }

  @override
  String pantryCookFromPantry(String items) {
    return 'From your pantry: $items';
  }

  @override
  String pantryCookLineFrom(String ingredient, String items) {
    return '$ingredient: $items';
  }

  @override
  String get cookingStopTimer => 'Stop timer';

  @override
  String cookingStartTimerFor(String duration) {
    return 'Start a $duration timer';
  }

  @override
  String durationSeconds(int count) {
    return '$count sec';
  }

  @override
  String get notifChannelCookingTimers => 'Cooking timers';

  @override
  String get notifChannelCookingTimersDesc => 'When a timer in cooking mode finishes';

  @override
  String get communityFollowFailed => 'Could not change who you follow. Check your connection and try again.';

  @override
  String get communityPublishPhotosUnsupported => 'Some photos are in a format this device cannot read (such as HEIC), so they were left out of:';

  @override
  String get communityPublishIncludeNotes => 'Include my notes';

  @override
  String get communityPublishIncludeNotesSubtitle => 'Publish the notes you wrote on each recipe. Your own star ratings are never published.';

  @override
  String get publicationsUpdateAllConfirmBody => 'Each one gets the recipes from its cookbook on this device. Photos go only to the ones published with photos, and your notes only where you chose to include them. Ratings and downloads are kept.';

  @override
  String get communityRepublishDetailsNotSaved => 'The recipes were updated, but the new title, description or tags were not saved. Try again from My publications.';

  @override
  String get communityRepublishDetailsUnavailable => 'The publication\'s title, description and tags could not be loaded, so they stay as they are. The recipes are still updated.';

  @override
  String get communitySaveRecipeFailed => 'Could not save the recipe. Check your connection and try again.';

  @override
  String get communityRecipeNoLongerAvailable => 'This recipe is no longer available in the Community.';

  @override
  String get communityLoadFailed => 'Could not load this. Check your connection and try again.';

  @override
  String get cookbookUpdateSourceGone => 'This cookbook is no longer available in the Community, so there is nothing to update from. Your copy stays as it is.';

  @override
  String get communityDownloadSelectionChanged => 'The creator just changed this cookbook. Check your selection and try again.';

  @override
  String get communityReportFailed => 'Could not send the report. Check your connection and try again.';

  @override
  String shareLinkPhotosLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The link leaves out $count photos that took too long to upload.',
      one: 'The link leaves out 1 photo that took too long to upload.',
    );
    return '$_temp0';
  }

  @override
  String get shareLinkFailedTitle => 'Could not create the link';

  @override
  String get shareLinkFailedBody => 'Check your connection and try again, or share the recipe as text instead.';

  @override
  String get shareLinkShareAsText => 'Share as text';

  @override
  String get shareCookbookTooLarge => 'This cookbook is too big for a one-time link. Share its recipes one at a time, or post the cookbook to the Community.';

  @override
  String get nutriSheetAmountNotWeighed => 'check the amount';

  @override
  String get nutriSheetLookupFailed => 'Could not be looked up';

  @override
  String get fileImportEmpty => 'This file is empty.';

  @override
  String get fileImportUnsupported => 'This file type is not supported.';

  @override
  String get fileImportNotText => 'This file is damaged or is not a text file.';

  @override
  String get fileImportRichText => 'There is no text in this document. Save the recipe as plain text and retry.';

  @override
  String get fileImportUnknownXml => 'This XML file is not a recipe export the app can read.';

  @override
  String get fileImportDamagedZip => 'This ZIP file is damaged or incomplete. Export it again and retry.';

  @override
  String get fileImportOwnBackup => 'This is a Recipe Spellbook backup. Restore it from Settings, Import data.';

  @override
  String fileImportDamaged(String app) {
    return 'This $app file is damaged or incomplete. Export it again and retry.';
  }

  @override
  String fileImportNoRecipes(String app) {
    return 'This file does not contain any $app recipes.';
  }

  @override
  String get fileImportTooLarge => 'This file unpacks to more than the app can read at once. Export fewer recipes at a time and retry.';

  @override
  String importPdfRecipeNumbered(String name, int number) {
    return '$name, recipe $number';
  }

  @override
  String get aiImportPasteFirst => 'Paste or load the AI response first.';

  @override
  String aiImportedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes imported successfully!',
      one: '$count recipe imported successfully!',
    );
    return '$_temp0';
  }

  @override
  String aiImportErrInRecipe(int number, String problem) {
    return 'Recipe $number: $problem';
  }

  @override
  String get aiImportErrNoRecipes => 'No recipes found. The answer needs at least one recipe.';

  @override
  String get aiImportErrInvalidJson => 'This is not valid recipe JSON. Check that the whole answer was copied.';

  @override
  String get aiImportErrCutOff => 'A bracket is opened and never closed. The answer may have been cut off.';

  @override
  String aiImportErrOutsideBrackets(String field) {
    return '\"$field\" stands outside the brackets of a recipe. A bracket or a quote may be missing, or it is a remark to take out.';
  }

  @override
  String aiImportErrBlockUnreadable(int block, int count) {
    return 'Block $block of $count could not be read. A bracket or a quote may be missing.';
  }

  @override
  String get aiImportErrMissingTitle => 'The \"title\" field is missing.';

  @override
  String get aiImportErrMissingIngredients => 'The \"ingredients\" list is missing.';

  @override
  String get aiImportErrNoIngredients => 'The \"ingredients\" list is empty. A recipe needs at least one ingredient.';

  @override
  String aiImportErrIngredientInvalid(int number) {
    return 'Ingredient $number is not a valid object.';
  }

  @override
  String aiImportErrIngredientNoName(int number) {
    return 'Ingredient $number has no \"name\".';
  }

  @override
  String get aiImportErrMissingSteps => 'The \"steps\" list is missing.';

  @override
  String get aiImportErrNoSteps => 'The \"steps\" list is empty. A recipe needs at least one step.';

  @override
  String aiImportErrStepInvalid(int number) {
    return 'Step $number is not a valid object.';
  }

  @override
  String aiImportErrStepNoInstruction(int number) {
    return 'Step $number has no \"instruction\".';
  }

  @override
  String get barcodeDataSource => 'Data from Open Food Facts (community-sourced)';

  @override
  String barcodeDataUpdated(String date) {
    return 'updated $date';
  }

  @override
  String get barcodeRecordIncomplete => 'This record looks incomplete. Some details may be missing or out of date.';

  @override
  String get importGuidePopularTag => 'POPULAR';

  @override
  String get importGuideOpenInApp => 'Open in Recipe Spellbook';

  @override
  String get importGuideReviewImport => 'Review & import';

  @override
  String get importGuideExportRecipes => 'Export recipes';

  @override
  String importGuideOpenApp(String app) {
    return 'Open $app';
  }

  @override
  String importGuideExportAs(String format) {
    return 'Export as $format';
  }

  @override
  String importGuideGoToSite(String site) {
    return 'Go to $site';
  }

  @override
  String importGuidePickFile(String file) {
    return 'Open Recipe Spellbook, tap +, choose \"Import a file\", and select the $file file.';
  }

  @override
  String importGuideOpenSettings(String app) {
    return 'Open $app and go to Settings.';
  }

  @override
  String importGuideLogIn(String app) {
    return 'Log in to your $app instance on a computer.';
  }

  @override
  String get importGuidePaprikaSubtitle => 'Import all recipes from Paprika 3 with photos';

  @override
  String get importGuidePaprikaStep1 => 'Open Paprika 3 on your device. Go to Settings or the File menu.';

  @override
  String get importGuidePaprikaStep2Title => 'Export all recipes';

  @override
  String get importGuidePaprikaStep2 => 'Tap \"Export\" and choose \"Paprika Export Format\" (.paprikarecipes). This creates a file with all your recipes and photos.';

  @override
  String get importGuidePaprikaStep2Tip => 'On iOS/Android: Settings > Export. On Desktop: File > Export.';

  @override
  String get importGuidePaprikaStep4 => 'Preview your recipes, deselect any you don\'t want, then tap Import. Photos will be included automatically.';

  @override
  String get importGuideMelaSubtitle => 'Import recipes from Mela recipe manager';

  @override
  String get importGuideMelaStep2 => 'Tap \"Export\" and choose to export all recipes. This creates a .melarecipes file.';

  @override
  String get importGuideMelaStep2Tip => 'You can also share individual recipes as .melarecipe files.';

  @override
  String get importGuideMelaStep4 => 'Preview and import your recipes. Categories will be converted to tags.';

  @override
  String get importGuideCroutonSubtitle => 'Import recipes from Crouton app';

  @override
  String get importGuideCroutonStep2Title => 'Export data';

  @override
  String get importGuideCroutonStep2 => 'Tap \"Export\" to create a .crumb file with all your recipes.';

  @override
  String get importGuideCroutonStep4 => 'Preview your recipes and import them. Ingredient sections are preserved.';

  @override
  String get importGuideRecipeKeeperSubtitle => 'Import from Recipe Keeper (ZIP or HTML)';

  @override
  String get importGuideRecipeKeeperStep1 => 'Open Recipe Keeper and go to Settings > Export.';

  @override
  String get importGuideRecipeKeeperStep2 => 'Choose \"Export as ZIP\" or \"Export as HTML\". The ZIP format includes photos.';

  @override
  String get importGuideRecipeKeeperStep2Tip => 'ZIP export is recommended. It includes all your recipe photos.';

  @override
  String get importGuideRecipeKeeperStep3 => 'Open Recipe Spellbook, tap +, choose \"Import a file\", and select the ZIP / HTML file.';

  @override
  String get importGuideRecipeKeeperStep4 => 'All recipes will be detected automatically. Review and import with photos.';

  @override
  String get importGuideCopyMeThatSubtitle => 'Import from CopyMeThat HTML export';

  @override
  String get importGuideCopyMeThatStep1 => 'Log in to CopyMeThat.com on your computer.';

  @override
  String get importGuideCopyMeThatStep2 => 'Go to Settings > Export and download the HTML file with all your recipes.';

  @override
  String get importGuideCopyMeThatStep4 => 'All recipes from the HTML file will be parsed and ready to import.';

  @override
  String get importGuideMealieSubtitle => 'Import from Mealie self-hosted recipe manager';

  @override
  String get importGuideMealieStep2 => 'Go to Admin > Backups and create a new backup. Download the JSON export.';

  @override
  String get importGuideMealieStep2Tip => 'You can also export individual recipes as JSON from the recipe page.';

  @override
  String get importGuideMealieStep4 => 'Mealie recipe data is well-structured. All fields will be imported accurately.';

  @override
  String get importGuideTandoorSubtitle => 'Import from Tandoor Recipes';

  @override
  String get importGuideTandoorStep2 => 'Go to Admin > Export. Select your recipes and download as JSON.';

  @override
  String get importGuideTandoorStep4 => 'Keywords and ingredient details are preserved. Review and import.';

  @override
  String get importGuideCookmateSubtitle => 'Import from Cookmate .mcb export';

  @override
  String get importGuideCookmateStep1 => 'Open Cookmate (previously \"My CookBook\") and go to Settings.';

  @override
  String get importGuideCookmateStep2 => 'Tap Export and choose the .mcb format. This includes recipes and photos.';

  @override
  String get importGuideCookmateStep4 => 'All recipes with categories and photos will be imported.';

  @override
  String get importGuidePlanToEatSubtitle => 'Import from Plan to Eat CSV export';

  @override
  String get importGuidePlanToEatStep1 => 'Log in to your Plan to Eat account on a computer.';

  @override
  String get importGuidePlanToEatStep2 => 'Go to Settings > Export Data and download your recipes as a CSV file.';

  @override
  String get importGuidePlanToEatStep4 => 'All columns are parsed: title, ingredients, directions, tags, times, and more.';

  @override
  String get importGuideMasterCookSubtitle => 'Import MasterCook .mxp files';

  @override
  String get importGuideMasterCookStep1 => 'Open MasterCook and select the recipes you want to export.';

  @override
  String get importGuideMasterCookStep2 => 'Go to File > Export and choose the .mxp format.';

  @override
  String get importGuideMasterCookStep4 => 'Fixed-width formatting is parsed automatically. Review and import your recipes.';

  @override
  String get importGuideMealMasterSubtitle => 'Import Meal-Master .mmf files';

  @override
  String get importGuideMealMasterStep1Title => 'Locate your files';

  @override
  String get importGuideMealMasterStep1 => 'Find your Meal-Master .mmf or .mk files on your computer.';

  @override
  String get importGuideMealMasterStep2Tip => 'Meal-Master files can contain hundreds of recipes in a single file.';

  @override
  String get importGuideMealMasterStep3 => 'All recipes are parsed from the file. Two-column ingredient layouts are supported.';

  @override
  String get importGuideCooklangSubtitle => 'Import Cooklang .cook recipe files';

  @override
  String get importGuideCooklangStep1Title => 'Find your .cook files';

  @override
  String get importGuideCooklangStep1 => 'Locate your Cooklang recipe files. They\'re plain text files with .cook extension.';

  @override
  String get importGuideCooklangStep2Tip => 'Cooklang markup (@ingredients, #cookware, ~timers) is automatically parsed.';

  @override
  String get importGuideCooklangStep3 => 'Ingredients are extracted from the markup and steps are formatted as readable text.';

  @override
  String get importGuideLivingCookbookSubtitle => 'Import Living Cookbook .fdx files';

  @override
  String get importGuideLivingCookbookStep1 => 'Open Living Cookbook and go to File > Export.';

  @override
  String get importGuideLivingCookbookStep2 => 'Choose the FDX (Food Data Exchange) format and export your recipes.';

  @override
  String get importGuideLivingCookbookStep4 => 'XML data is parsed into structured recipes with ingredients and procedures.';

  @override
  String get importGuideSamsungFoodSubtitle => 'Import from Samsung Food JSON export';

  @override
  String get importGuideSamsungFoodStep1Title => 'Request your data';

  @override
  String get importGuideSamsungFoodStep1 => 'Open Samsung Food app or website and go to Settings > Privacy > Download My Data.';

  @override
  String get importGuideSamsungFoodStep2Title => 'Download the export';

  @override
  String get importGuideSamsungFoodStep2 => 'You\'ll receive a download link (may take some time). Download the JSON file.';

  @override
  String get importGuideSamsungFoodStep2Tip => 'If you previously used Whisk, the format is the same.';

  @override
  String get importGuideSamsungFoodStep4 => 'Samsung Food recipe data will be parsed and ready to import.';

  @override
  String get communityPublishDailyLimitReached => 'You\'ve reached today\'s photo upload limit. Try again tomorrow.';

  @override
  String communityPublishPhotosDropped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'The server did not keep $count photos, so they were left out. They are sent again with the next update.',
      one: 'The server did not keep 1 photo, so it was left out. It is sent again with the next update.',
    );
    return '$_temp0';
  }

  @override
  String get backupRestoreNoFile => 'No file selected.';

  @override
  String get backupRestoreTooLarge => 'This backup unpacks to more than the app can handle, so nothing was imported. It may be damaged.';

  @override
  String get backupRestoreNothing => 'Nothing to import.';

  @override
  String backupRestoreImported(String items) {
    return 'Imported: $items';
  }

  @override
  String backupRestoreCookbooks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cookbooks',
      one: '1 cookbook',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreRecipes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes',
      one: '1 recipe',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreShoppingLists(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count shopping lists',
      one: '1 shopping list',
    );
    return '$_temp0';
  }

  @override
  String backupRestoreMealPlans(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count planned meals',
      one: '1 planned meal',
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
      other: '($count duplicates skipped)',
      one: '(1 duplicate skipped)',
    );
    return '$_temp0';
  }

  @override
  String importPreviewOwnExport(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Recipe Spellbook export ($count recipes)',
      one: 'Recipe Spellbook export (1 recipe)',
    );
    return '$_temp0';
  }

  @override
  String get barcodeNovaUnprocessed => 'Unprocessed';

  @override
  String get barcodeNovaProcessedIngredients => 'Processed ingredients';

  @override
  String get barcodeNovaProcessedFood => 'Processed food';

  @override
  String get barcodeNovaUltraProcessed => 'Ultra-processed';

  @override
  String get barcodeScoreUnknown => 'Unknown';

  @override
  String get barcodeNutriScoreExcellent => 'Excellent';

  @override
  String get barcodeNutriScoreGood => 'Good';

  @override
  String get barcodeNutriScoreAverage => 'Average';

  @override
  String get barcodeNutriScorePoor => 'Poor';

  @override
  String get barcodeNutriScoreBad => 'Bad';

  @override
  String get barcodeAdditives => 'Additives';

  @override
  String barcodeAdditivesFound(int count) {
    return '$count found';
  }

  @override
  String barcodeAdditivesCaution(int count) {
    return '$count caution';
  }

  @override
  String barcodeAdditivesModerate(int count) {
    return '$count moderate';
  }

  @override
  String get barcodeAdditiveNotInDatabase => 'Not in database';

  @override
  String get shoppingSharedCanTick => 'Shared list: you can tick items off, but not add or remove them';

  @override
  String get shoppingSharedViewOnly => 'Shared list: view only';

  @override
  String shoppingImportedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Imported $count items',
      one: 'Imported 1 item',
    );
    return '$_temp0';
  }

  @override
  String get shoppingImportWrongFile => 'This file is not a Recipe Spellbook shopping list export.';

  @override
  String get groceryInstacartStores => 'Costco, Publix, Safeway, Aldi, Sprouts and 1,500+ more stores';

  @override
  String get groceryKrogerStores => 'Kroger, Fred Meyer, Ralphs, Harris Teeter and more';

  @override
  String get webImportBlocked => 'The site blocked our request. Copy the recipe text and paste it instead.';

  @override
  String get webImportRateLimited => 'The site is turning away requests for now. Try again in a minute.';

  @override
  String webImportSiteError(int code) {
    return 'The site is having problems right now (HTTP $code). Try again later.';
  }

  @override
  String webImportHttpError(int code) {
    return 'The page could not be loaded (HTTP $code).';
  }

  @override
  String webImportNotAWebPage(String kind) {
    String _temp0 = intl.Intl.selectLogic(
      kind,
      {
        'pdf': 'No recipe found: that link is a PDF, not a web page.',
        'image': 'No recipe found: that link is an image, not a web page.',
        'video': 'No recipe found: that link is a video, not a web page.',
        'audio': 'No recipe found: that link is an audio file, not a web page.',
        'zip': 'No recipe found: that link is a ZIP file, not a web page.',
        'other': 'No recipe found: that link is a file, not a web page.',
      },
    );
    return '$_temp0';
  }

  @override
  String get webImportPageTooLarge => 'No recipe found: that page is too large to read.';

  @override
  String webImportUnreadableEncoding(String charset) {
    return 'That page uses a text encoding ($charset) this app cannot read.';
  }

  @override
  String get webImportNoRecipeInVideo => 'No recipe found in that video\'s description.';

  @override
  String get webImportTimedOut => 'The website took too long to respond. Try again later.';

  @override
  String pantryCookOptionalMissing(String items) {
    return 'Optional: $items';
  }

  @override
  String pantryCookRecipesInCookbookUsing(int count, String cookbook) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes in $cookbook use them',
      one: '1 recipe in $cookbook uses them',
      zero: 'No recipes in $cookbook use them yet',
    );
    return '$_temp0';
  }

  @override
  String get settingsHomeScreen => 'Home screen';

  @override
  String get settingsHomeScreenSubtitle => 'Choose what shows on Home';

  @override
  String get homeSettingsIntro => 'Turn off what you do not use to keep Home tidy. The greeting, the search bar and the add button always stay.';

  @override
  String get homeSettingsGroupPlanning => 'Planning';

  @override
  String get homeSettingsGroupTips => 'Tips and reminders';

  @override
  String get homeSectionLibraryChips => 'Library shortcuts';

  @override
  String get homeSectionLibraryChipsDesc => 'All recipes, Favorites and Cookbooks under the search bar';

  @override
  String get homeSectionNextSevenDaysDesc => 'The meals you planned for the week ahead';

  @override
  String get homeSectionShoppingList => 'Shopping list';

  @override
  String get homeSectionShoppingListDesc => 'How much is still to buy';

  @override
  String get homeSectionWhatCanIMakeDesc => 'How many recipes your pantry covers';

  @override
  String get homeSectionDinnerDesc => 'A few dinner ideas, each with a reason';

  @override
  String get homeSectionJumpBackInDesc => 'Today\'s meals, pinned and recently viewed recipes';

  @override
  String get homeSectionFavoritesDesc => 'Your favorite recipes in a row';

  @override
  String get homeSectionBrowse => 'Courses and categories';

  @override
  String get homeSectionBrowseDesc => 'Browse the cookbook by course and category';

  @override
  String get homeSectionCookbooksDesc => 'Your cookbook shelf, to switch with a tap';

  @override
  String get homeSectionCravingDesc => 'Suggests a recipe for your mood';

  @override
  String get homeSectionGuides => 'Guides tip';

  @override
  String get homeSectionGuidesDesc => 'New here? A card with the how-to guides, until you close it';

  @override
  String get homeSectionBackup => 'Backup reminder';

  @override
  String get homeSectionBackupDesc => 'A reminder when cloud sync is off and recipes are not backed up';

  @override
  String get homeSectionCookbookUpdates => 'Cookbook updates';

  @override
  String get homeSectionCookbookUpdatesDesc => 'A notice when a cookbook from Community has an update';

  @override
  String get homeJumpBackInMeals => 'Today\'s planned meals';

  @override
  String get homeJumpBackInPinned => 'Pinned recipes';

  @override
  String get homeJumpBackInRecent => 'Recently viewed recipes';

  @override
  String get homeJumpBackInRecentCount => 'How many recently viewed to show';

  @override
  String get homeEditHomeScreen => 'Edit Home screen';

  @override
  String get homeAllSectionsHidden => 'Every section of Home is turned off.';

  @override
  String get cookbookPdfAction => 'Print or save as PDF';

  @override
  String get cookbookPdfSubtitle => 'A cover, contents and every recipe, ready to print or share';

  @override
  String get cookbookPdfIncludePhotos => 'Include photos';

  @override
  String get cookbookPdfPhotosHint => 'Without photos the file is smaller and uses less ink.';

  @override
  String get cookbookPdfPageSize => 'Page size';

  @override
  String get cookbookPdfLetter => 'Letter';

  @override
  String get cookbookPdfA4 => 'A4';

  @override
  String get cookbookPdfMake => 'Make PDF';

  @override
  String get cookbookPdfPreparing => 'Getting the recipes ready';

  @override
  String cookbookPdfProgress(int current, int total) {
    return 'Adding recipe $current of $total';
  }

  @override
  String get cookbookPdfFinishing => 'Putting the pages together';

  @override
  String get cookbookPdfReady => 'Your PDF is ready';

  @override
  String cookbookPdfPages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pages',
      one: '1 page',
    );
    return '$_temp0';
  }

  @override
  String cookbookPdfLeftOut(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes could not be added.',
      one: '1 recipe could not be added.',
    );
    return '$_temp0';
  }

  @override
  String get cookbookPdfFailed => 'The PDF could not be made. Please try again.';

  @override
  String get cookbookPdfNoRecipes => 'This cookbook has no recipes yet.';

  @override
  String get cookbookPdfContents => 'Contents';

  @override
  String get cookbookPdfOtherRecipes => 'Other recipes';

  @override
  String printLabelServes(String servings) {
    return 'Serves $servings';
  }

  @override
  String get prepRemindersName => 'Prep reminders';

  @override
  String get prepRemindersDesc => 'The evening before a planned meal: what to take out of the freezer, soak or marinate';

  @override
  String get prepReminderTitle => 'Prep for tomorrow';

  @override
  String prepReminderThaw(String items, String recipe) {
    return 'Take the $items out of the freezer for $recipe.';
  }

  @override
  String prepReminderSoak(String items, String recipe) {
    return 'Soak the $items for $recipe.';
  }

  @override
  String prepReminderMarinate(String items, String recipe) {
    return 'Marinate the $items for $recipe.';
  }

  @override
  String prepReminderAhead(String recipe) {
    return '$recipe needs time ahead. Check the recipe tonight.';
  }

  @override
  String prepReminderItems(String items, String last) {
    return '$items and $last';
  }

  @override
  String prepReminderMore(int count) {
    return '+$count more';
  }

  @override
  String get prepReminderTime => 'Reminder time';

  @override
  String get plannerPrepAhead => 'Prep the day before';

  @override
  String get translateRecipe => 'Translate recipe';

  @override
  String translateToLanguage(String language) {
    return 'Translate to $language';
  }

  @override
  String get translatingRecipe => 'Translating...';

  @override
  String translatedToLanguage(String language) {
    return 'Translated to $language';
  }

  @override
  String get showOriginal => 'Show original';

  @override
  String get chooseLanguage => 'Choose language';

  @override
  String get saveTranslation => 'Save translation';

  @override
  String get saveTranslationConfirmTitle => 'Save translation?';

  @override
  String saveTranslationConfirmMessage(String language) {
    return 'The recipe in your library changes to the $language translation. The original text is kept, and you can go back to it.';
  }

  @override
  String get translationSaved => 'Translation saved to recipe';

  @override
  String get translationFailed => 'Could not translate recipe. Check your connection and try again.';

  @override
  String recipeTimePrep(String time) {
    return '$time prep';
  }

  @override
  String recipeTimeCook(String time) {
    return '$time cook';
  }

  @override
  String get cookingNextStep => 'Next step';

  @override
  String cookingUpNext(String step) {
    return 'Next: $step';
  }

  @override
  String get homeChangeMeal => 'Change meal';

  @override
  String get homeStartCooking => 'Start cooking';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get browseShowEmpty => 'Show empty ones';

  @override
  String get browseHideEmpty => 'Hide empty ones';

  @override
  String get uncategorizedHint => 'Tap a suggestion to file a recipe.';

  @override
  String cookbookOpenNow(String count) {
    return '$count, open now';
  }

  @override
  String get searchInPantry => 'In my pantry';

  @override
  String get addSheetPhoto => 'Scan a page or photo';

  @override
  String get addSheetPhotoSub => 'Printed or handwritten';

  @override
  String get addSheetText => 'Paste recipe text';

  @override
  String get addSheetTextSub => 'From notes, email or a chat';

  @override
  String get addSheetFile => 'Import a file';

  @override
  String get addSheetFileSub => 'From another recipe app or a backup';

  @override
  String get addSheetWrite => 'Write it yourself';

  @override
  String get addSheetPaste => 'Paste';

  @override
  String get editChangePhoto => 'Change photo';

  @override
  String get editChangeCover => 'Change cover';

  @override
  String get addBarIngredient => 'Ingredient';

  @override
  String get addBarStep => 'Step';

  @override
  String get stepPhoto => 'Photo';

  @override
  String get editAllAsText => 'Edit everything as text';

  @override
  String countFollowers(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString followers',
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
      other: 'rated $rating by $countString people',
      one: 'rated $rating by 1 person',
    );
    return '$_temp0';
  }

  @override
  String communityRatedShort(String rating) {
    return 'Rated $rating';
  }

  @override
  String communityPublishedTotal(int count, String saves) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString published, $saves in total',
      one: '1 published, $saves in total',
    );
    return '$_temp0';
  }

  @override
  String get communityPublishLatest => 'Publish your latest changes';

  @override
  String get communityChooseSome => 'Choose some';

  @override
  String communitySaveAll(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save all $count recipes',
      one: 'Save this recipe',
    );
    return '$_temp0';
  }

  @override
  String get communitySaveToMine => 'Save to my recipes';

  @override
  String communityPublishStep(int current, int total) {
    return 'Step $current of $total.';
  }

  @override
  String get communityPublishPick => 'Pick a cookbook to share.';

  @override
  String get communityPublishCheck => 'Check how it will look.';

  @override
  String communityReadyToPublish(String recipes) {
    return '$recipes, ready to publish';
  }

  @override
  String get communityNeedsMore => 'Needs more recipes';

  @override
  String communityNeedsMoreHint(int count) {
    return 'A cookbook needs at least $count.';
  }

  @override
  String communityAddMore(int count) {
    return 'Add $count more';
  }

  @override
  String get communityPublishSnapshot => 'People get a copy as it is today. You can publish changes later.';

  @override
  String get settingsGroupLook => 'Look and text';

  @override
  String get settingsGroupLookSub => 'Theme, text size, language';

  @override
  String get settingsGroupRecipesSub => 'Units, ingredients, nutrition';

  @override
  String get settingsGroupPlanningSub => 'Aisles, pantry, reminders';

  @override
  String get settingsGroupLabels => 'Tags and categories';

  @override
  String get settingsGroupLabelsSub => 'How recipes are sorted';

  @override
  String get settingsGroupData => 'Backup and data';

  @override
  String get settingsGroupDataSub => 'Export, transfer, trash';

  @override
  String get settingsAllergiesNone => 'None set';

  @override
  String get convertUnitsSub => 'When a recipe uses the other system';

  @override
  String get importUpdateTitle => 'Import and update existing';

  @override
  String get importUpdateSub => 'Updates matching cookbooks and recipes, and adds new ones';

  @override
  String get getPremium => 'Get Premium';

  @override
  String get premiumOnceNote => 'One payment, no subscription';

  @override
  String get premiumPitch => 'Premium syncs your recipes to every device and shares them with your family.';

  @override
  String get trashIntro => 'Recipes are deleted for good when their time runs out.';

  @override
  String get allergyIntro => 'Pick what to avoid. Recipes that contain it show a warning.';

  @override
  String get allergyCheckLabel => 'Warnings read ingredient names and can miss things. Always check the label.';

  @override
  String get themeOthers => 'Other themes';

  @override
  String get themeMakeOwn => 'Make your own theme';

  @override
  String get themeMatchDevice => 'Match device';

  @override
  String get moreBringIn => 'Bring recipes in';

  @override
  String get moreSharingHelp => 'Sharing and help';

  @override
  String get substitutionsShort => 'Substitutions';

  @override
  String get aboutWhatsNew => 'What’s new';

  @override
  String get autoConvertTitle => 'Convert units for me';

  @override
  String get restoreAPurchase => 'Restore a purchase';

  @override
  String get accountFollowersRow => 'Followers';

  @override
  String get premiumHeadline => 'Your recipes, on every device';

  @override
  String premiumPayOnce(String price) {
    return 'Pay $price once. No subscription.';
  }

  @override
  String get premiumFreeStays => 'Unlimited recipes stay free either way.';

  @override
  String get familyHeadline => 'One kitchen, everyone\'s phone';

  @override
  String get familyPitch => 'Up to 30 people. Everything stays in step.';

  @override
  String get familyPitchCookbooks => 'Shared cookbooks';

  @override
  String get familyPitchList => 'One shopping list';

  @override
  String get familyPitchPlan => 'The same meal plan';

  @override
  String get familyHaveCode => 'I have a code';

  @override
  String get familyStart => 'Start a family';

  @override
  String get familyOwnerWord => 'Owner';

  @override
  String get helpSearchHint => 'What do you need help with?';

  @override
  String get helpGetInTouch => 'Get in touch';

  @override
  String get helpEmailUs => 'Email us';

  @override
  String get helpReportProblem => 'Report a problem';

  @override
  String get helpSuggest => 'Suggest something';

  @override
  String get helpSeeAll => 'See all questions';

  @override
  String get helpImportSocial => 'Import from Instagram or TikTok';

  @override
  String get helpMoveDevice => 'Move recipes to a new phone';

  @override
  String get transferMoveTitle => 'Move to another device';

  @override
  String get transferOnceNote => 'Copies your recipes, cookbooks and meal plans once.';

  @override
  String get transferThisHas => 'This device has my recipes';

  @override
  String get transferThisHasSub => 'Shows a code for the other one';

  @override
  String get transferThisNew => 'This is the new device';

  @override
  String get transferThisNewSub => 'Enter the code or scan it';

  @override
  String get transferThisNewSubTyped => 'Enter the code from the other one';

  @override
  String get transferStepNote => 'Want them to stay in step? That is Premium sync.';

  @override
  String get guidesFastest => 'The fastest way';

  @override
  String get guidesFastestBody => 'Open the recipe anywhere, tap Share, then pick Recipe Spellbook.';

  @override
  String get guidesSocial => 'Social apps';

  @override
  String get guidesElse => 'Everything else';

  @override
  String get isbnScanBack => 'Scan the back cover';

  @override
  String get isbnFitFrame => 'Fit the barcode inside the frame';

  @override
  String get isbnTypeInstead => 'Type the number instead';

  @override
  String get flashLabel => 'Flash';

  @override
  String get nutritionExample => 'Example, per serving';

  @override
  String get nutritionChartRow => 'Chart';

  @override
  String get nutritionColorsRow => 'Colors';

  @override
  String get nutritionShownRow => 'Nutrients shown';

  @override
  String get nutritionFillTitle => 'Fill in missing nutrition';

  @override
  String get nutritionFillSub => 'For every recipe';

  @override
  String substitutionsMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count more',
      one: '1 more',
    );
    return '$_temp0';
  }

  @override
  String pantryCookNeed(String items) {
    return 'Need $items';
  }

  @override
  String pantryCookNeedMore(String items, int count) {
    return '$items and $count more';
  }

  @override
  String get pantryCookHaveThis => 'I have this';

  @override
  String get pantryCookDetails => 'See what it needs';

  @override
  String get plannerSetTime => 'Set a time';

  @override
  String get settingsLightOrDark => 'Light or dark';

  @override
  String get recipeTitleMissing => 'Give the recipe a title first';

  @override
  String get servingsFewer => 'Fewer servings';

  @override
  String get servingsMore => 'More servings';

  @override
  String cookLogSummary(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cooked $count times, last on $date',
      one: 'Cooked once, on $date',
    );
    return '$_temp0';
  }

  @override
  String get cookLogTitle => 'Cooking log';

  @override
  String get cookLogNote => 'Note (optional)';

  @override
  String get cookLogNoteHint => 'Less salt next time';

  @override
  String get cookLogFinished => 'Enjoy your meal';

  @override
  String get cookLogFinishedBody => 'This is now in your cooking log. Anything to remember for next time?';

  @override
  String get cookLogAdded => 'Added to your cooking log';

  @override
  String get cookLogDeleteConfirm => 'Delete this entry from the cooking log?';

  @override
  String cookLogDate(String date) {
    return 'Cooked on $date';
  }

  @override
  String get morePhotosTitle => 'More photos';

  @override
  String morePhotosCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String photoPosition(int current, int total) {
    return 'Photo $current of $total';
  }

  @override
  String get videoLinkLabel => 'Video link';

  @override
  String get videoLinkInvalid => 'This is not a web link';

  @override
  String videoWatch(String site) {
    return 'Watch the video on $site';
  }

  @override
  String get videoOpenFailed => 'The video could not be opened';

  @override
  String get cookingReturn => 'Back to cooking';

  @override
  String cookingSwitchTo(String recipe) {
    return 'Switch to $recipe';
  }

  @override
  String get exactAlarmTitle => 'Let timers ring on time';

  @override
  String get exactAlarmBody => 'When your phone sleeps, Android can hold back a timer by several minutes. Allow alarms and reminders for Recipe Spellbook on the next screen to be told on time.';

  @override
  String get exactAlarmAllow => 'Open settings';

  @override
  String get cookModeVoiceHint => 'Listening. Say next, back, stop, or timer 5 minutes';

  @override
  String get communitySignInToBlock => 'Sign in to block someone';

  @override
  String get communityBlock => 'Block';

  @override
  String communityBlockPerson(String name) {
    return 'Block $name';
  }

  @override
  String communityBlockTitle(String name) {
    return 'Block $name?';
  }

  @override
  String get communityBlockBody => 'Their cookbooks and recipes disappear from your Community, and you stop following each other. Recipes you already saved stay in your library. You can unblock them any time in your account.';

  @override
  String communityBlocked(String name) {
    return '$name is blocked';
  }

  @override
  String communityBlockedHereOnly(String name) {
    return '$name is hidden on this device. We could not save it to your account yet, so your other devices may still show what they share.';
  }

  @override
  String get communityUnblock => 'Unblock';

  @override
  String communityUnblocked(String name) {
    return '$name is no longer blocked';
  }

  @override
  String get communityUnblockFailed => 'Could not unblock. Check your connection and try again.';

  @override
  String communityYouBlocked(String name) {
    return 'You blocked $name';
  }

  @override
  String get communityYouBlockedBody => 'Unblock them to see what they share again.';

  @override
  String get communityReportRecipeTitle => 'Report this recipe';

  @override
  String get communityReportSentTitle => 'Report sent';

  @override
  String communityReportSentBody(String name) {
    return 'Thank you. We will look at it soon. You can also block $name, so you no longer see what they share.';
  }

  @override
  String get communityReportNote => 'Note (optional)';

  @override
  String get communityReportNoteHint => 'Tell us what is wrong, so we find it faster.';

  @override
  String get communityReportSend => 'Send report';

  @override
  String get blockedPeople => 'Blocked people';

  @override
  String get blockedPeopleIntro => 'You do not see what these people share in the Community.';

  @override
  String get blockedPeopleEmpty => 'You have not blocked anyone. You can block someone from their page or from the menu of anything they shared in the Community.';

  @override
  String get blockedOnThisDevice => 'On this device only for now';

  @override
  String get adminOpenAndReview => 'Open and review';

  @override
  String get adminBan => 'Ban';

  @override
  String get adminWarn => 'Warn';

  @override
  String adminBanTitle(String name) {
    return 'Ban $name?';
  }

  @override
  String get adminBanBody => 'They are signed out everywhere and cannot sign in again. What they published is hidden from the Community. You can undo this under Handled account reports.';

  @override
  String adminWarnTitle(String name) {
    return 'Warn $name?';
  }

  @override
  String get adminWarnBody => 'The report is closed with a warning on record. Their account and what they published stay as they are.';

  @override
  String adminBanned(String name) {
    return '$name is banned';
  }

  @override
  String adminWarned(String name) {
    return 'Warning recorded for $name';
  }

  @override
  String get adminUnban => 'Lift ban';

  @override
  String adminUnbanned(String name) {
    return '$name can sign in again';
  }

  @override
  String get adminUnbanFailed => 'Could not lift the ban. The server may not support this yet.';

  @override
  String get adminHandledReports => 'Handled account reports';

  @override
  String adminRemoveTitle(String title) {
    return 'Remove \"$title\"?';
  }

  @override
  String get adminRemoveBody => 'It disappears from the Community for everyone. Copies people already saved stay with them.';

  @override
  String adminApprovedItem(String title) {
    return '\"$title\" is published';
  }

  @override
  String adminRemovedItem(String title) {
    return '\"$title\" was removed';
  }

  @override
  String get adminLoadPartFailed => 'Some of this could not be loaded. Refresh to try again.';

  @override
  String get adminReasonNone => 'No reason given';

  @override
  String get adminReasonBadText => 'Words that may not be allowed';

  @override
  String get adminReasonUserReport => 'Reported by someone';

  @override
  String get adminReasonUnscanned => 'The photos were not checked automatically. Look at them before you decide.';

  @override
  String get communityUpdateUnderReview => 'Saved. Your change is under review and shows once it is approved.';

  @override
  String publicationsUpdateAllUnderReview(int count, String titles) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countString are under review: $titles',
      one: '1 is under review: $titles',
    );
    return '$_temp0';
  }

  @override
  String get shareLiveExplained => 'People who join see your changes as you make them. The link works until you turn it off.';

  @override
  String get shareCopyExplained => 'A copy as it is right now. Anyone with the link can open and save it for 24 hours. Later changes are not in it.';

  @override
  String get shareNotesHint => 'Off: your own notes stay with you. Your rating is never shared.';

  @override
  String get shareTurnOff => 'Turn off';

  @override
  String get shareLiveLinkOff => 'The link is off. People who already joined stay.';

  @override
  String get shareCopyLinkOff => 'The link no longer works';

  @override
  String get shareTurnOffFailed => 'Could not turn the link off. It still works. Check your connection and try again.';

  @override
  String get shareStop => 'Stop sharing';

  @override
  String shareStopTitle(String name) {
    return 'Stop sharing \"$name\"?';
  }

  @override
  String get shareStopBody => 'The invite link stops working and everyone else loses access. Nothing is deleted from your own devices.';

  @override
  String get shareStopFailed => 'Could not stop sharing completely. Someone may still have access. Check your connection and try again.';

  @override
  String shareRemovePersonTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get shareRemovePersonBody => 'They lose access. The invite link stops working too, so they cannot come back with it. Create a new link to invite others.';

  @override
  String sharePersonRemoved(String name) {
    return '$name no longer has access';
  }

  @override
  String get shareRemoveFailed => 'Could not remove them completely. Check your connection and try again.';

  @override
  String get sharePermissionFailed => 'Could not change the permission. Try again.';

  @override
  String get shareLoadFailed => 'Could not load who has access. Check your connection.';

  @override
  String shareHoursLeft(int count) {
    final intl.NumberFormat countNumberFormat = intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Works for $countString more hours',
      one: 'Works for 1 more hour',
    );
    return '$_temp0';
  }

  @override
  String get myShareLinks => 'My shared links';

  @override
  String get myShareLinksEmpty => 'No links are out right now. Links you share show here, so you can turn them off.';

  @override
  String get myShareLinksLive => 'Live links';

  @override
  String get myShareLinksCopies => 'One-time links';

  @override
  String get familyLoadFailed => 'Could not load your family. Check your connection and try again.';

  @override
  String get familyActionFailed => 'That did not work and nothing changed. Check your connection and try again.';

  @override
  String familyRemoveEnds(String name) {
    return '$name loses the cookbooks and lists the family shares with them, and the family loses theirs. They leave the family pantry too. The family code changes, so they need a new invite to come back.';
  }

  @override
  String get familyLeaveEnds => 'You lose the cookbooks and lists the family shares with you, and they lose yours. You also leave the family pantry. Your own recipes stay with you. To come back you need an invite.';

  @override
  String get familyDeleteEnds => 'Everyone is removed. The cookbooks and lists you share with each other and the family pantry are no longer shared, and the family code stops working. Everyone keeps their own recipes. This cannot be undone.';

  @override
  String get premiumGet => 'Get Premium';

  @override
  String get priceBeforePay => 'You see the price before you pay.';

  @override
  String get priceLoadAgain => 'Load the price again';

  @override
  String get purchaseNotAllowed => 'Purchases are turned off on this device or for this store account. Check the store settings.';

  @override
  String get purchaseUnavailable => 'The store cannot sell Premium right now. Try again later.';

  @override
  String get purchaseOtherAccount => 'This purchase belongs to another Recipe Spellbook account. Sign in with that one to use it.';

  @override
  String get purchaseBusy => 'Another purchase is still going on. Give it a moment.';

  @override
  String get purchaseDidNotGoThrough => 'The purchase did not go through. Try again in a moment.';

  @override
  String get filterWithIngredients => 'Has these ingredients';

  @override
  String get filterWithoutIngredients => 'Does not have';

  @override
  String get filterAddIngredient => 'Add an ingredient';

  @override
  String get filterMaxTime => 'Ready within';

  @override
  String get filterMinRating => 'Rated at least';

  @override
  String filterStars(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stars or more',
      one: '1 star or more',
    );
    return '$_temp0';
  }

  @override
  String get filterFavoritesOnly => 'Favorites only';

  @override
  String get filterAllergyFree => 'Free of my allergies';

  @override
  String get filterSaved => 'Saved filters';

  @override
  String get filterSave => 'Save this filter';

  @override
  String get filterName => 'Filter name';

  @override
  String filterDeleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get plannerCopyDay => 'Copy this day';

  @override
  String get plannerCopyWeek => 'Copy this week';

  @override
  String get plannerCopyTo => 'Copy to';

  @override
  String get plannerCopyWeekTo => 'Pick any day of the week to copy to';

  @override
  String plannerMealsAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals added',
      one: '1 meal added',
    );
    return '$_temp0';
  }

  @override
  String get plannerMealsAlreadyThere => 'These meals are already planned there';

  @override
  String get plannerSaveMenu => 'Save this week as a menu';

  @override
  String get plannerMenus => 'My menus';

  @override
  String get plannerMenusEmpty => 'No menus yet. Save a week you like and plan it again any time.';

  @override
  String get plannerMenuName => 'Menu name';

  @override
  String plannerMenuSaved(String name) {
    return '\"$name\" saved to your menus';
  }

  @override
  String plannerMenuDeleted(String name) {
    return '\"$name\" deleted';
  }

  @override
  String get plannerMenuStart => 'First day of the menu';

  @override
  String plannerMealCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count meals',
      one: '1 meal',
      zero: 'No meals',
    );
    return '$_temp0';
  }

  @override
  String get plannerRepeatWeekly => 'Repeat every week';

  @override
  String get plannerRepeatHowLong => 'For how many more weeks?';

  @override
  String plannerWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count weeks',
      one: '1 week',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutrition => 'Nutrition';

  @override
  String get plannerNutritionPerPerson => 'For one person';

  @override
  String plannerNutritionMissing(int missing, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      missing,
      locale: localeName,
      other: '$missing of $total meals have no nutrition and are not counted',
      one: '1 of $total meals has no nutrition and is not counted',
    );
    return '$_temp0';
  }

  @override
  String get plannerNutritionNone => 'None of the planned recipes have nutrition yet. You can add it on a recipe\'s page.';

  @override
  String get plannerNutritionWeekTotal => 'Whole week';

  @override
  String get plannerSendToCalendar => 'Send to calendar';

  @override
  String get plannerSendToCalendarHint => 'Makes a calendar file (.ics) that any calendar app can open. Sending it again updates the same events.';

  @override
  String get plannerThisDay => 'This day';

  @override
  String get plannerChooseDates => 'Choose dates';

  @override
  String get plannerCalendarSaved => 'Calendar file saved';

  @override
  String get plannerNoMealsInDates => 'No meals planned on these dates';

  @override
  String get sharedChooseCookbookMessage => 'Pick the cookbook for what you shared.';

  @override
  String get clipPastePrompt => 'This recipe is long, so your browser copied it. Tap Paste recipe to bring it in.';

  @override
  String get clipPasteAction => 'Paste recipe';

  @override
  String get clipReadPageInstead => 'Read the page instead';

  @override
  String get clipPasteOther => 'The clipboard holds something else now. Save the recipe from your browser again, or read the page instead.';

  @override
  String get translateSentToGoogle => 'The text of the recipe is sent to Google to translate it.';

  @override
  String get translateIncludeNotes => 'Include my notes';

  @override
  String get savedTranslationNote => 'This text is a saved translation.';

  @override
  String get backToOriginal => 'Back to original';

  @override
  String get backToOriginalMessage => 'The recipe gets back the text it had before the translation. Changes made to the text since then are lost.';

  @override
  String get backToOriginalDone => 'The original text is back';

  @override
  String get bringRecipesTitle => 'Bring my recipes from another app';

  @override
  String get bringRecipesQuestion => 'Where are your recipes now?';

  @override
  String get bringRecipesHaveFile => 'I already have the file';

  @override
  String get bringRecipesOtherDevice => 'Recipe Spellbook on another device';

  @override
  String get bringRecipesChooseFile => 'Choose the file';

  @override
  String get guideCopyLinkTitle => 'Copy the link';

  @override
  String get guideCopyLinkDesc => 'Open the recipe in your browser and copy the address of the page.';

  @override
  String get guidePasteLinkTitle => 'Paste it here';

  @override
  String get guidePasteLinkDesc => 'In Recipe Spellbook, click + and then Paste.';

  @override
  String get guidesFastestBodyDesktop => 'Copy the address of the recipe page, click +, then Paste.';

  @override
  String get allergyNothingFound => 'None of your allergens found. Always check the labels.';

  @override
  String get allergyNotChecked => 'Allergies could not be checked for this recipe. Read the ingredients and labels yourself.';

  @override
  String get allergyPartlyChecked => 'Some ingredients could not be checked.';

  @override
  String barcodeAllergyContains(String allergens) {
    return 'Contains $allergens';
  }

  @override
  String barcodeAllergyTraces(String allergens) {
    return 'May contain traces of $allergens';
  }

  @override
  String get barcodeAllergyNone => 'None of your allergens are listed. Check the label to be sure.';

  @override
  String get barcodeAllergyUnknown => 'No allergen information for this product. Check the label.';

  @override
  String get shoppingFavoriteAdd => 'Add to favorites';

  @override
  String get shoppingFavoriteRemove => 'Remove from favorites';

  @override
  String get shoppingFavoritesEmpty => 'Star an item on your list, and it will be here to add in one tap.';

  @override
  String get shoppingRepeat => 'Repeat';

  @override
  String get shoppingRepeatNever => 'Never';

  @override
  String shoppingRepeatEvery(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Every $count days',
      one: 'Every day',
    );
    return '$_temp0';
  }

  @override
  String shoppingRepeatAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count repeating items added',
      one: '1 repeating item added',
    );
    return '$_temp0';
  }

  @override
  String get shoppingItemNote => 'Note';

  @override
  String get sessionEndedMessage => 'Please sign in again to keep syncing.';

  @override
  String get signOutEverywhere => 'Sign out everywhere';

  @override
  String get signOutEverywhereBody => 'This signs out every other phone, tablet and computer that uses your account. This device stays signed in.';

  @override
  String get signOutEverywhereDone => 'All your other devices are signed out.';

  @override
  String get signOutEverywhereFailed => 'That did not work. Check your connection and try again.';

  @override
  String get accountSwitchTitle => 'Whose recipes are these?';

  @override
  String accountSwitchBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'There are $count recipes from another account on this device.',
      one: 'There is 1 recipe from another account on this device.',
    );
    return '$_temp0';
  }

  @override
  String get accountSwitchAdd => 'Add these recipes to this account';

  @override
  String get accountSwitchAddDetail => 'They become part of your own recipes and sync with your other devices.';

  @override
  String get accountSwitchSeparate => 'Keep them separate';

  @override
  String get accountSwitchSeparateDetail => 'You get a library of your own here. Nothing is deleted: the other recipes come back when their account signs in again.';

  @override
  String get syncStatusTitle => 'Sync status';

  @override
  String get syncStatusDetail => 'See what is saved in the cloud and what is not';

  @override
  String get syncStatusLast => 'Last synced';

  @override
  String get syncStatusNever => 'Not yet';

  @override
  String get syncStatusAllGood => 'Everything is saved in the cloud.';

  @override
  String get syncStatusOff => 'Cloud Sync is off. Your recipes are only on this device.';

  @override
  String syncStatusPhotosWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos are not in the cloud yet',
      one: '1 photo is not in the cloud yet',
    );
    return '$_temp0';
  }

  @override
  String get syncRefusedTitle => 'Could not be synced';

  @override
  String get syncRefusedIntro => 'These are only on this device for now. Everything else keeps syncing.';

  @override
  String syncRefusedTooLong(String field) {
    return 'Too long: $field. Shorten it and it will sync.';
  }

  @override
  String syncRefusedField(String field) {
    return 'Something is not right here: $field. Check it and save the recipe again.';
  }

  @override
  String get syncRefusedTooLarge => 'This recipe is too large to sync. Shorten it or split it in two.';

  @override
  String get syncRefusedOther => 'The server did not accept this recipe. Open it, check it and save it again.';

  @override
  String syncRefusedRows(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count other items, like shopping items or planned meals, were not accepted',
      one: '1 other item, like a shopping item or a planned meal, was not accepted',
    );
    return '$_temp0';
  }

  @override
  String get autoBackupTitle => 'Automatic backups';

  @override
  String get autoBackupDetail => 'A full copy of your recipes and photos, saved by itself';

  @override
  String get autoBackupHowOften => 'How often';

  @override
  String get autoBackupDaily => 'Every day';

  @override
  String get autoBackupWeekly => 'Every week';

  @override
  String get autoBackupKeep => 'Backups to keep';

  @override
  String get autoBackupFolder => 'Folder';

  @override
  String get autoBackupInApp => 'Inside the app';

  @override
  String get autoBackupInAppHint => 'Backups inside the app are lost when you uninstall it. Now and then, share one to keep it somewhere else.';

  @override
  String get autoBackupChooseFolder => 'Choose a folder';

  @override
  String get autoBackupUseApp => 'Keep them inside the app';

  @override
  String get autoBackupLast => 'Last backup';

  @override
  String get autoBackupNow => 'Back up now';

  @override
  String get autoBackupRunning => 'Backing up...';

  @override
  String get autoBackupDone => 'Backup saved.';

  @override
  String get autoBackupFailed => 'The backup could not be saved. Your older backups are still there.';

  @override
  String get autoBackupNoSpace => 'There is not enough space for a backup. Free some up and try again.';

  @override
  String get autoBackupNoFolder => 'The app cannot save to this folder. Choose another one.';

  @override
  String get autoBackupList => 'Saved backups';

  @override
  String get autoBackupRestoreTitle => 'Restore this backup?';

  @override
  String get autoBackupRestoreBody => 'Recipes that are missing here are added. Recipes that are newer here stay as they are. Nothing is deleted.';

  @override
  String get safetyCopiesTitle => 'Safety copies';

  @override
  String get safetyCopiesDetail => 'Go back to how things were before an update, a restore or a reset';

  @override
  String get safetyCopiesEmpty => 'No safety copies yet. The app makes one by itself before an update, a restore or a reset, and keeps the last three.';

  @override
  String get safetyCopyUpgrade => 'Before an app update';

  @override
  String get safetyCopyRestore => 'Before a restore';

  @override
  String get safetyCopyReset => 'Before local data was deleted';

  @override
  String get safetyCopyGoBack => 'Before going back to a copy';

  @override
  String get safetyCopyUse => 'Go back';

  @override
  String get safetyCopyUseTitle => 'Go back to this copy?';

  @override
  String safetyCopyUseBody(String date) {
    return 'Your recipes go back to how they were on $date. How they are now is kept as a copy too, so you can undo this.';
  }

  @override
  String get safetyCopyUsed => 'Done. Your recipes are back.';

  @override
  String get safetyCopyFailed => 'This copy could not be used. Nothing was changed.';

  @override
  String get trashRecipesHeading => 'Recipes';

  @override
  String trashCookbookDelete(String name) {
    return 'Delete \"$name\" and all recipes in it for good? This cannot be undone.';
  }

  @override
  String get resetSaving => 'Saving everything to the cloud first...';

  @override
  String get resetNotSaved => 'Not everything could be saved to the cloud. What is only on this device would be lost.';

  @override
  String restorePhotosFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos could not be restored.',
      one: '1 photo could not be restored.',
    );
    return '$_temp0';
  }

  @override
  String get restoreDiskFull => 'There is not enough space on this device, so nothing was imported. Free some up and try again.';

  @override
  String get restoreAlreadyHere => 'Everything in this backup is already here.';

  @override
  String get errorTryAgainHint => 'Please try again.';

  @override
  String get errorDeviceFull => 'There is not enough space on this device. Free some up and try again.';

  @override
  String get communityPublishTooLarge => 'This cookbook has too many photos to publish. Leave some out and try again.';

  @override
  String importRecipesUnreadable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes in this file could not be read and are not in the list.',
      one: '1 recipe in this file could not be read and is not in the list.',
    );
    return '$_temp0';
  }

  @override
  String get aiUntickHint => 'Untick any you don\'t want to import.';

  @override
  String aiKeepCount(int count, int total) {
    return '$count of $total will be imported.';
  }

  @override
  String get aiNothingSelected => 'Nothing selected';

  @override
  String get aiHidePrompt => 'Hide prompt';

  @override
  String get aiViewPrompt => 'View prompt';

  @override
  String aiIncludeRecipe(String title) {
    return 'Import $title';
  }

  @override
  String aiLeaveOutRecipe(String title) {
    return 'Leave out $title';
  }

  @override
  String unitsDefaultIs(String system) {
    return 'Default: $system';
  }

  @override
  String get unitsDefaultOriginal => 'Default: always as written';

  @override
  String get unitsChangeDefault => 'Change the default in settings';

  @override
  String exampleValue(String example) {
    return 'e.g. $example';
  }

  @override
  String recipesMovedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Moved $count recipes to \"$name\"',
      one: 'Moved to \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String recipesCopiedTo(int count, String name) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Copied $count recipes to \"$name\"',
      one: 'Copied to \"$name\"',
    );
    return '$_temp0';
  }

  @override
  String get quickAccessSortPriority => 'Priority';

  @override
  String get listGenPickAll => 'Choose a recipe for every ingredient';

  @override
  String listGenTooManyRecipes(int count) {
    return 'Only the first $count recipes are used. Some linked recipes may be missing.';
  }

  @override
  String get listGenLinksTooDeep => 'These recipes are linked many levels deep. Some of them may be missing.';

  @override
  String get storeListTitle => 'Recipe Spellbook shopping list';

  @override
  String storeCreatingList(String store) {
    return 'Creating the list on $store...';
  }

  @override
  String nutriWarnFiber(int grams) {
    return 'Fiber ($grams g) seems very high. Most recipes have 5 to 30 g in total.';
  }

  @override
  String nutriWarnSugar(int sugar, int carbs) {
    return 'Sugar ($sugar g) is more than all carbs ($carbs g). Check the ingredient matches.';
  }

  @override
  String nutriWarnProtein(int grams) {
    return 'Protein ($grams g) is unusually high. Check the ingredient matches.';
  }

  @override
  String nutriWarnCalories(int calories) {
    return 'The calories do not fit the protein, carbs and fat. Expected about $calories kcal.';
  }

  @override
  String nutriWarnFat(int grams) {
    return 'Fat ($grams g) seems high. Check the butter and oil amounts.';
  }

  @override
  String importedFromSource(String source) {
    return 'Imported from $source';
  }

  @override
  String get importedFromWeb => 'Imported from the web';

  @override
  String get platformWeb => 'the web';

  @override
  String get backupCollecting => 'Collecting data...';

  @override
  String backupDownloadingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Downloading $count photos...',
      one: 'Downloading $count photo...',
    );
    return '$_temp0';
  }

  @override
  String get backupWriting => 'Writing data...';

  @override
  String get backupCompressing => 'Compressing...';

  @override
  String backupWritingPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Writing the backup with $count photos...',
      one: 'Writing the backup with $count photo...',
    );
    return '$_temp0';
  }

  @override
  String get exportSaveRecipes => 'Save recipes';

  @override
  String get exportSaveBackup => 'Save full backup';

  @override
  String get exportSubject => 'Recipe Spellbook export';

  @override
  String get backupSubject => 'Recipe Spellbook full backup';

  @override
  String get importedCookbookName => 'Imported cookbook';

  @override
  String nameImported(String name) {
    return '$name (imported)';
  }

  @override
  String nameCopy(String name) {
    return '$name (Copy)';
  }

  @override
  String get communityAnonymousChef => 'Anonymous chef';

  @override
  String get untitled => 'Untitled';

  @override
  String recipeRestingNote(String time) {
    return 'Resting or chilling: $time';
  }

  @override
  String get shareSomeone => 'Someone';

  @override
  String get cookbookMember => 'Member';

  @override
  String guidePictureLabel(String title) {
    return 'Screenshot: $title';
  }
}
