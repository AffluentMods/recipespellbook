import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('ru'),
    Locale('zh')
  ];

  /// No description provided for @plannerPrevWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get plannerPrevWeek;

  /// No description provided for @convertToSection.
  ///
  /// In en, this message translates to:
  /// **'Convert to section'**
  String get convertToSection;

  /// No description provided for @convertToStep.
  ///
  /// In en, this message translates to:
  /// **'Convert to step'**
  String get convertToStep;

  /// No description provided for @addSection.
  ///
  /// In en, this message translates to:
  /// **'Add section'**
  String get addSection;

  /// No description provided for @sectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get sectionLabel;

  /// No description provided for @stepsSectionsCount.
  ///
  /// In en, this message translates to:
  /// **'{steps, plural, =1{1 step} other{{steps} steps}}, {sections, plural, =1{1 section} other{{sections} sections}}'**
  String stepsSectionsCount(int steps, int sections);

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks'**
  String get navCookbooks;

  /// No description provided for @navPlanner.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get navPlanner;

  /// No description provided for @navShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get navShopping;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @homeGreeting.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get homeGreeting;

  /// No description provided for @homeQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get homeQuickAccess;

  /// No description provided for @homeMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Meals'**
  String get homeMealPlan;

  /// No description provided for @homePinnedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Pinned Recipes'**
  String get homePinnedRecipes;

  /// No description provided for @homeRecentRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get homeRecentRecipes;

  /// No description provided for @homeNoMealsPlanned.
  ///
  /// In en, this message translates to:
  /// **'No meals planned for today'**
  String get homeNoMealsPlanned;

  /// No description provided for @homeNoPinnedRecipes.
  ///
  /// In en, this message translates to:
  /// **'No pinned recipes yet'**
  String get homeNoPinnedRecipes;

  /// No description provided for @homeNoRecentRecipes.
  ///
  /// In en, this message translates to:
  /// **'No recent recipes'**
  String get homeNoRecentRecipes;

  /// No description provided for @recipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get recipesTitle;

  /// No description provided for @recipesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get recipesEmpty;

  /// No description provided for @recipesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first recipe to get started'**
  String get recipesEmptySubtitle;

  /// No description provided for @recipeAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Recipe'**
  String get recipeAdd;

  /// No description provided for @recipeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Recipe'**
  String get recipeEdit;

  /// No description provided for @recipeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Recipe'**
  String get recipeDelete;

  /// No description provided for @recipeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recipe?'**
  String get recipeDeleteConfirm;

  /// No description provided for @recipeFavorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get recipeFavorite;

  /// No description provided for @recipeUnfavorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get recipeUnfavorite;

  /// No description provided for @recipePin.
  ///
  /// In en, this message translates to:
  /// **'Pin recipe'**
  String get recipePin;

  /// No description provided for @recipeUnpin.
  ///
  /// In en, this message translates to:
  /// **'Unpin recipe'**
  String get recipeUnpin;

  /// No description provided for @recipeShare.
  ///
  /// In en, this message translates to:
  /// **'Share recipe'**
  String get recipeShare;

  /// No description provided for @recipePrint.
  ///
  /// In en, this message translates to:
  /// **'Print recipe'**
  String get recipePrint;

  /// No description provided for @recipeDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate recipe'**
  String get recipeDuplicate;

  /// No description provided for @recipeAddToMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to meal plan'**
  String get recipeAddToMealPlan;

  /// No description provided for @recipeAddToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add to shopping list'**
  String get recipeAddToShoppingList;

  /// No description provided for @recipeStartCooking.
  ///
  /// In en, this message translates to:
  /// **'Start Cooking'**
  String get recipeStartCooking;

  /// No description provided for @recipeFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recipeFieldTitle;

  /// No description provided for @recipeFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get recipeFieldDescription;

  /// No description provided for @recipeFieldIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeFieldIngredients;

  /// No description provided for @recipeFieldInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get recipeFieldInstructions;

  /// No description provided for @recipeFieldNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get recipeFieldNotes;

  /// No description provided for @notesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesTitle;

  /// No description provided for @recipeFieldServings.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get recipeFieldServings;

  /// No description provided for @recipeFieldPrepTime.
  ///
  /// In en, this message translates to:
  /// **'Prep Time'**
  String get recipeFieldPrepTime;

  /// No description provided for @recipeFieldCookTime.
  ///
  /// In en, this message translates to:
  /// **'Cook Time'**
  String get recipeFieldCookTime;

  /// No description provided for @recipeFieldTotalTime.
  ///
  /// In en, this message translates to:
  /// **'Total Time'**
  String get recipeFieldTotalTime;

  /// No description provided for @recipeFieldSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get recipeFieldSource;

  /// No description provided for @recipeFieldCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get recipeFieldCourse;

  /// No description provided for @recipeFieldCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get recipeFieldCategory;

  /// No description provided for @recipeFieldTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get recipeFieldTags;

  /// No description provided for @recipeFieldRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get recipeFieldRating;

  /// No description provided for @ratingCommon.
  ///
  /// In en, this message translates to:
  /// **'Common'**
  String get ratingCommon;

  /// No description provided for @ratingUncommon.
  ///
  /// In en, this message translates to:
  /// **'Uncommon'**
  String get ratingUncommon;

  /// No description provided for @ratingRare.
  ///
  /// In en, this message translates to:
  /// **'Rare'**
  String get ratingRare;

  /// No description provided for @ratingEpic.
  ///
  /// In en, this message translates to:
  /// **'Epic'**
  String get ratingEpic;

  /// No description provided for @ratingLegendary.
  ///
  /// In en, this message translates to:
  /// **'Legendary'**
  String get ratingLegendary;

  /// No description provided for @ratingUnrated.
  ///
  /// In en, this message translates to:
  /// **'Unrated'**
  String get ratingUnrated;

  /// No description provided for @minutesAbbrev.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get minutesAbbrev;

  /// No description provided for @hoursAbbrev.
  ///
  /// In en, this message translates to:
  /// **'hr'**
  String get hoursAbbrev;

  /// No description provided for @servingsUnit.
  ///
  /// In en, this message translates to:
  /// **'servings'**
  String get servingsUnit;

  /// No description provided for @ingredientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get ingredientsTitle;

  /// No description provided for @ingredientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No ingredients added'**
  String get ingredientsEmpty;

  /// No description provided for @ingredientAdd.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get ingredientAdd;

  /// No description provided for @ingredientPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2 cups flour'**
  String get ingredientPlaceholder;

  /// No description provided for @instructionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get instructionsTitle;

  /// No description provided for @instructionsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No instructions added'**
  String get instructionsEmpty;

  /// No description provided for @instructionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get instructionAdd;

  /// No description provided for @instructionPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Describe this step...'**
  String get instructionPlaceholder;

  /// No description provided for @stepNumber.
  ///
  /// In en, this message translates to:
  /// **'Step {number}'**
  String stepNumber(int number);

  /// No description provided for @cookbooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks'**
  String get cookbooksTitle;

  /// No description provided for @cookbooksEmpty.
  ///
  /// In en, this message translates to:
  /// **'No cookbooks yet'**
  String get cookbooksEmpty;

  /// No description provided for @cookbookAdd.
  ///
  /// In en, this message translates to:
  /// **'New Cookbook'**
  String get cookbookAdd;

  /// No description provided for @isbnScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a cookbook by barcode'**
  String get isbnScreenTitle;

  /// No description provided for @isbnAddFromBarcode.
  ///
  /// In en, this message translates to:
  /// **'Add a printed cookbook'**
  String get isbnAddFromBarcode;

  /// No description provided for @isbnAddFromBarcodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add a printed cookbook from its ISBN'**
  String get isbnAddFromBarcodeSubtitle;

  /// No description provided for @isbnCreateBlank.
  ///
  /// In en, this message translates to:
  /// **'Create a new cookbook'**
  String get isbnCreateBlank;

  /// No description provided for @isbnCreateBlankSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start an empty collection'**
  String get isbnCreateBlankSubtitle;

  /// No description provided for @isbnPointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the barcode on the back cover'**
  String get isbnPointCamera;

  /// No description provided for @isbnTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'ISBN'**
  String get isbnTypeLabel;

  /// No description provided for @isbnTypeHint.
  ///
  /// In en, this message translates to:
  /// **'978-0-00-000000-0'**
  String get isbnTypeHint;

  /// No description provided for @isbnTypeHelp.
  ///
  /// In en, this message translates to:
  /// **'Or type the ISBN printed above the barcode'**
  String get isbnTypeHelp;

  /// No description provided for @isbnLookUp.
  ///
  /// In en, this message translates to:
  /// **'Look up'**
  String get isbnLookUp;

  /// No description provided for @isbnInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like a valid ISBN. Check the 10 or 13 digits and try again.'**
  String get isbnInvalid;

  /// No description provided for @isbnLookingUp.
  ///
  /// In en, this message translates to:
  /// **'Looking up the book…'**
  String get isbnLookingUp;

  /// No description provided for @isbnNotFound.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this book in the catalogues. Fill in the details and we\'ll add it anyway.'**
  String get isbnNotFound;

  /// No description provided for @isbnTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get isbnTitleLabel;

  /// No description provided for @isbnAuthorLabel.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get isbnAuthorLabel;

  /// No description provided for @isbnAddToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Add to my cookbooks'**
  String get isbnAddToLibrary;

  /// No description provided for @isbnScanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan another book'**
  String get isbnScanAnother;

  /// No description provided for @isbnAlreadyAdded.
  ///
  /// In en, this message translates to:
  /// **'This book is already in your cookbooks.'**
  String get isbnAlreadyAdded;

  /// No description provided for @isbnOpenCookbook.
  ///
  /// In en, this message translates to:
  /// **'Open cookbook'**
  String get isbnOpenCookbook;

  /// No description provided for @isbnAddedTitle.
  ///
  /// In en, this message translates to:
  /// **'Added to your cookbooks'**
  String get isbnAddedTitle;

  /// No description provided for @isbnAddedBody.
  ///
  /// In en, this message translates to:
  /// **'Now add the recipes you cook from it.'**
  String get isbnAddedBody;

  /// No description provided for @isbnAddRecipes.
  ///
  /// In en, this message translates to:
  /// **'Add recipes from this book'**
  String get isbnAddRecipes;

  /// No description provided for @isbnPages.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{page} other{pages}}'**
  String isbnPages(int count);

  /// No description provided for @isbnScanBookDetected.
  ///
  /// In en, this message translates to:
  /// **'That\'s a book barcode. Opening the cookbook scanner.'**
  String get isbnScanBookDetected;

  /// No description provided for @isbnCameraUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Camera unavailable. You can still type the ISBN below.'**
  String get isbnCameraUnavailable;

  /// No description provided for @bookScanAction.
  ///
  /// In en, this message translates to:
  /// **'Scan pages'**
  String get bookScanAction;

  /// No description provided for @bookScanFromBook.
  ///
  /// In en, this message translates to:
  /// **'Scan pages from this book'**
  String get bookScanFromBook;

  /// No description provided for @bookScanIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Scan pages from this book'**
  String get bookScanIntroTitle;

  /// No description provided for @bookScanIntroBody.
  ///
  /// In en, this message translates to:
  /// **'Photograph the recipe pages one after another. They are read on this device and each recipe is filed under {book}.'**
  String bookScanIntroBody(String book);

  /// No description provided for @bookScanTipLightTitle.
  ///
  /// In en, this message translates to:
  /// **'Flat page, good light'**
  String get bookScanTipLightTitle;

  /// No description provided for @bookScanTipLightBody.
  ///
  /// In en, this message translates to:
  /// **'Shadows and curled pages are harder to read.'**
  String get bookScanTipLightBody;

  /// No description provided for @bookScanTipOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'One page after another'**
  String get bookScanTipOrderTitle;

  /// No description provided for @bookScanTipOrderBody.
  ///
  /// In en, this message translates to:
  /// **'A recipe that runs onto the next page is joined up for you.'**
  String get bookScanTipOrderBody;

  /// No description provided for @bookScanTipPagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Page numbers are kept'**
  String get bookScanTipPagesTitle;

  /// No description provided for @bookScanTipPagesBody.
  ///
  /// In en, this message translates to:
  /// **'Each recipe is saved with the page it came from.'**
  String get bookScanTipPagesBody;

  /// No description provided for @bookScanStart.
  ///
  /// In en, this message translates to:
  /// **'Start scanning'**
  String get bookScanStart;

  /// No description provided for @bookScanChoosePhotos.
  ///
  /// In en, this message translates to:
  /// **'Choose photos instead'**
  String get bookScanChoosePhotos;

  /// No description provided for @bookScanChoosePhotosShort.
  ///
  /// In en, this message translates to:
  /// **'Choose photos'**
  String get bookScanChoosePhotosShort;

  /// No description provided for @bookScanTile.
  ///
  /// In en, this message translates to:
  /// **'Book pages'**
  String get bookScanTile;

  /// No description provided for @bookScanMoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Turn printed cookbook pages into recipes'**
  String get bookScanMoreSubtitle;

  /// No description provided for @bookScanPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Pages are read on this device. Nothing is uploaded.'**
  String get bookScanPrivacy;

  /// No description provided for @bookScanPrivacySynced.
  ///
  /// In en, this message translates to:
  /// **'Pages are read on this device. The recipes you add are synced with their pictures.'**
  String get bookScanPrivacySynced;

  /// No description provided for @bookScanCameraDenied.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off for Recipe Spellbook. Turn it on in Settings, or choose photos you already took.'**
  String get bookScanCameraDenied;

  /// No description provided for @bookScanScannerFailed.
  ///
  /// In en, this message translates to:
  /// **'The scanner could not be opened. You can still choose photos you already took.'**
  String get bookScanScannerFailed;

  /// No description provided for @bookScanLostPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{An earlier scan was interrupted. Its page is still on this device.} other{An earlier scan was interrupted. Its {count} pages are still on this device.}}'**
  String bookScanLostPages(int count);

  /// No description provided for @bookScanReadLostPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Read 1 page} other{Read {count} pages}}'**
  String bookScanReadLostPages(int count);

  /// No description provided for @bookScanReadOnly.
  ///
  /// In en, this message translates to:
  /// **'You can only view this cookbook, so recipes cannot be added to it.'**
  String get bookScanReadOnly;

  /// No description provided for @bookScanReadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Reading your pages'**
  String get bookScanReadingTitle;

  /// No description provided for @bookScanReadingProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String bookScanReadingProgress(int current, int total);

  /// No description provided for @bookScanFindingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Finding the recipes'**
  String get bookScanFindingRecipes;

  /// No description provided for @bookScanFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes found} =1{Found 1 recipe} other{Found {count} recipes}}'**
  String bookScanFound(int count);

  /// No description provided for @bookScanPageCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String bookScanPageCount(int count);

  /// Shown on screen; the space is non-breaking so the number stays with its label.
  ///
  /// In en, this message translates to:
  /// **'p. {page}'**
  String bookScanPage(String page);

  /// No description provided for @bookScanPages.
  ///
  /// In en, this message translates to:
  /// **'pp. {pages}'**
  String bookScanPages(String pages);

  /// No description provided for @bookScanSource.
  ///
  /// In en, this message translates to:
  /// **'{book}, p. {page}'**
  String bookScanSource(String book, String page);

  /// No description provided for @bookScanSourcePages.
  ///
  /// In en, this message translates to:
  /// **'{book}, pp. {pages}'**
  String bookScanSourcePages(String book, String pages);

  /// No description provided for @bookScanNoPageNumbers.
  ///
  /// In en, this message translates to:
  /// **'No page numbers found'**
  String get bookScanNoPageNumbers;

  /// No description provided for @bookScanSetPageNumbers.
  ///
  /// In en, this message translates to:
  /// **'Set page numbers'**
  String get bookScanSetPageNumbers;

  /// No description provided for @bookScanChangePageNumbers.
  ///
  /// In en, this message translates to:
  /// **'Page numbers'**
  String get bookScanChangePageNumbers;

  /// No description provided for @bookScanPageNumbersTitle.
  ///
  /// In en, this message translates to:
  /// **'Page numbers'**
  String get bookScanPageNumbersTitle;

  /// No description provided for @bookScanFirstPageLabel.
  ///
  /// In en, this message translates to:
  /// **'First page'**
  String get bookScanFirstPageLabel;

  /// No description provided for @bookScanFirstPageHelp.
  ///
  /// In en, this message translates to:
  /// **'The number printed on the first page you scanned. The rest follow in order.'**
  String get bookScanFirstPageHelp;

  /// No description provided for @bookScanIngredientCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No ingredients} =1{1 ingredient} other{{count} ingredients}}'**
  String bookScanIngredientCount(int count);

  /// No description provided for @bookScanStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No steps} =1{1 step} other{{count} steps}}'**
  String bookScanStepCount(int count);

  /// No description provided for @bookScanIssueTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs a title'**
  String get bookScanIssueTitle;

  /// No description provided for @bookScanIssueIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients found'**
  String get bookScanIssueIngredients;

  /// No description provided for @bookScanIssueSteps.
  ///
  /// In en, this message translates to:
  /// **'No steps found'**
  String get bookScanIssueSteps;

  /// No description provided for @bookScanDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Already in this book'**
  String get bookScanDuplicate;

  /// No description provided for @bookScanUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled recipe'**
  String get bookScanUntitled;

  /// No description provided for @bookScanMergeNext.
  ///
  /// In en, this message translates to:
  /// **'Merge with next'**
  String get bookScanMergeNext;

  /// No description provided for @bookScanSplit.
  ///
  /// In en, this message translates to:
  /// **'Split in two'**
  String get bookScanSplit;

  /// No description provided for @bookScanDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Recipe discarded'**
  String get bookScanDiscarded;

  /// No description provided for @bookScanMerged.
  ///
  /// In en, this message translates to:
  /// **'Recipes merged'**
  String get bookScanMerged;

  /// No description provided for @bookScanSplitHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap the line where the second recipe starts.'**
  String get bookScanSplitHelp;

  /// No description provided for @bookScanSplitEditedNote.
  ///
  /// In en, this message translates to:
  /// **'Both halves are read again from the page, so your edits to this recipe will be replaced.'**
  String get bookScanSplitEditedNote;

  /// No description provided for @bookScanSplitFailed.
  ///
  /// In en, this message translates to:
  /// **'That line cannot start a second recipe.'**
  String get bookScanSplitFailed;

  /// No description provided for @bookScanAddAll.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 recipe} other{Add {count} recipes}}'**
  String bookScanAddAll(int count);

  /// No description provided for @bookScanAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding {current} of {total}'**
  String bookScanAdding(int current, int total);

  /// No description provided for @bookScanAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 recipe to {book}} other{Added {count} recipes to {book}}}'**
  String bookScanAdded(int count, String book);

  /// No description provided for @bookScanAddFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe could not be added} other{{count} recipes could not be added}}'**
  String bookScanAddFailed(int count);

  /// No description provided for @bookScanChooseCookbookTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a cookbook'**
  String get bookScanChooseCookbookTitle;

  /// No description provided for @bookScanChooseCookbook.
  ///
  /// In en, this message translates to:
  /// **'Choose the cookbook the scanned recipes should go to.'**
  String get bookScanChooseCookbook;

  /// No description provided for @bookScanNoCookbook.
  ///
  /// In en, this message translates to:
  /// **'There is no cookbook that recipes can be added to.'**
  String get bookScanNoCookbook;

  /// No description provided for @bookScanCookbookGoneChoose.
  ///
  /// In en, this message translates to:
  /// **'{book} is no longer on this device. Choose the cookbook these recipes should go to.'**
  String bookScanCookbookGoneChoose(String book);

  /// No description provided for @bookScanCookbookGone.
  ///
  /// In en, this message translates to:
  /// **'{book} is no longer on this device, and there is no other cookbook to add these recipes to.'**
  String bookScanCookbookGone(String book);

  /// No description provided for @bookScanMore.
  ///
  /// In en, this message translates to:
  /// **'Scan more pages'**
  String get bookScanMore;

  /// No description provided for @bookScanEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No recipes found'**
  String get bookScanEmptyTitle;

  /// No description provided for @bookScanEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'The pages were read, but none of them looked like a recipe. Try again with the whole page in the photo.'**
  String get bookScanEmptyBody;

  /// No description provided for @bookScanNothingReadTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing could be read'**
  String get bookScanNothingReadTitle;

  /// No description provided for @bookScanNothingReadBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The page could not be read. Try again in good light, with the whole page in the photo.} other{None of the {count} pages could be read. Try again in good light, with the whole page in the photo.}}'**
  String bookScanNothingReadBody(int count);

  /// No description provided for @bookScanNothingLeftTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing left to add'**
  String get bookScanNothingLeftTitle;

  /// No description provided for @bookScanNothingLeftBody.
  ///
  /// In en, this message translates to:
  /// **'Every recipe that was found has been added or discarded. Scan more pages, or go back.'**
  String get bookScanNothingLeftBody;

  /// No description provided for @bookScanTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get bookScanTryAgain;

  /// No description provided for @bookScanUnreadPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page could not be read. Scan it again to add what is missing.} other{{count} pages could not be read. Scan them again to add what is missing.}}'**
  String bookScanUnreadPages(int count);

  /// photos is the place of each unread page in the scan: 3, or 3, 7, 9.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Photo {photos} could not be read. Scan that page again to add what is missing.} other{Photos {photos} could not be read. Scan those pages again to add what is missing.}}'**
  String bookScanUnreadPhotos(int count, String photos);

  /// No description provided for @bookScanDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this scan?'**
  String get bookScanDiscardTitle;

  /// No description provided for @bookScanDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The recipe that was found will not be added.} other{The {count} recipes that were found will not be added.}}'**
  String bookScanDiscardBody(int count);

  /// No description provided for @bookScanKeepReviewing.
  ///
  /// In en, this message translates to:
  /// **'Keep reviewing'**
  String get bookScanKeepReviewing;

  /// No description provided for @bookScanEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get bookScanEditTitle;

  /// No description provided for @bookScanFieldPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get bookScanFieldPage;

  /// No description provided for @bookScanFieldSteps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get bookScanFieldSteps;

  /// No description provided for @bookScanIngredientsHelp.
  ///
  /// In en, this message translates to:
  /// **'One per line. End a line with a colon to make it a heading.'**
  String get bookScanIngredientsHelp;

  /// No description provided for @bookScanStepsHelp.
  ///
  /// In en, this message translates to:
  /// **'One step per line.'**
  String get bookScanStepsHelp;

  /// No description provided for @bookScanViewPage.
  ///
  /// In en, this message translates to:
  /// **'View the page'**
  String get bookScanViewPage;

  /// No description provided for @bookScanPageOf.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String bookScanPageOf(int current, int total);

  /// No description provided for @bookScanOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get bookScanOptions;

  /// No description provided for @recipeSourceOpen.
  ///
  /// In en, this message translates to:
  /// **'Open the source'**
  String get recipeSourceOpen;

  /// No description provided for @cookbookEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Cookbook'**
  String get cookbookEdit;

  /// No description provided for @cookbookDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Cookbook'**
  String get cookbookDelete;

  /// No description provided for @cookbookDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this cookbook and all its recipes?'**
  String get cookbookDeleteConfirm;

  /// No description provided for @cookbookRecipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes} =1{1 recipe} other{{count} recipes}}'**
  String cookbookRecipeCount(int count);

  /// No description provided for @shoppingDeli.
  ///
  /// In en, this message translates to:
  /// **'Deli'**
  String get shoppingDeli;

  /// No description provided for @shoppingCannedGoods.
  ///
  /// In en, this message translates to:
  /// **'Canned Goods & Soups'**
  String get shoppingCannedGoods;

  /// No description provided for @shoppingCondiments.
  ///
  /// In en, this message translates to:
  /// **'Condiments & Sauces'**
  String get shoppingCondiments;

  /// No description provided for @shoppingGrainsAndPasta.
  ///
  /// In en, this message translates to:
  /// **'Grains, Pasta & Rice'**
  String get shoppingGrainsAndPasta;

  /// No description provided for @shoppingCookingAndBaking.
  ///
  /// In en, this message translates to:
  /// **'Cooking & Baking'**
  String get shoppingCookingAndBaking;

  /// No description provided for @shoppingBreakfastCereal.
  ///
  /// In en, this message translates to:
  /// **'Breakfast & Cereal'**
  String get shoppingBreakfastCereal;

  /// No description provided for @shoppingBeerWineSpirits.
  ///
  /// In en, this message translates to:
  /// **'Beer, Wine & Spirits'**
  String get shoppingBeerWineSpirits;

  /// No description provided for @shoppingBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get shoppingBaby;

  /// No description provided for @shoppingPet.
  ///
  /// In en, this message translates to:
  /// **'Pet'**
  String get shoppingPet;

  /// No description provided for @shoppingHousehold.
  ///
  /// In en, this message translates to:
  /// **'Household'**
  String get shoppingHousehold;

  /// No description provided for @shoppingPersonalCare.
  ///
  /// In en, this message translates to:
  /// **'Personal Care'**
  String get shoppingPersonalCare;

  /// No description provided for @plannerTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal Planner'**
  String get plannerTitle;

  /// No description provided for @plannerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meals planned'**
  String get plannerEmpty;

  /// No description provided for @plannerEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a meal for this day'**
  String get plannerEmptySubtitle;

  /// No description provided for @plannerAddMeal.
  ///
  /// In en, this message translates to:
  /// **'Add Meal'**
  String get plannerAddMeal;

  /// No description provided for @plannerToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get plannerToday;

  /// No description provided for @plannerThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get plannerThisWeek;

  /// No description provided for @plannerBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get plannerBreakfast;

  /// No description provided for @plannerLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get plannerLunch;

  /// No description provided for @plannerDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get plannerDinner;

  /// No description provided for @plannerSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get plannerSnack;

  /// No description provided for @shoppingTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get shoppingTitle;

  /// No description provided for @addFirstItem.
  ///
  /// In en, this message translates to:
  /// **'Add your first item'**
  String get addFirstItem;

  /// No description provided for @addAMeal.
  ///
  /// In en, this message translates to:
  /// **'Add a meal'**
  String get addAMeal;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @shoppingEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get shoppingEmpty;

  /// No description provided for @shoppingEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add items or import from recipes'**
  String get shoppingEmptySubtitle;

  /// No description provided for @shoppingAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item...'**
  String get shoppingAddItem;

  /// No description provided for @shoppingCheckedItems.
  ///
  /// In en, this message translates to:
  /// **'Checked Items'**
  String get shoppingCheckedItems;

  /// No description provided for @shoppingClearChecked.
  ///
  /// In en, this message translates to:
  /// **'Clear checked items'**
  String get shoppingClearChecked;

  /// No description provided for @shoppingClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all items'**
  String get shoppingClearAll;

  /// No description provided for @shoppingCategories.
  ///
  /// In en, this message translates to:
  /// **'Shopping Categories'**
  String get shoppingCategories;

  /// No description provided for @shoppingUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get shoppingUncategorized;

  /// No description provided for @shoppingItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String shoppingItemCount(int count);

  /// No description provided for @shoppingSharedLabel.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get shoppingSharedLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get settingsTheme;

  /// No description provided for @settingsThemeMode.
  ///
  /// In en, this message translates to:
  /// **'Theme Mode'**
  String get settingsThemeMode;

  /// No description provided for @settingsThemeModeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeModeSystem;

  /// No description provided for @settingsThemeModeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeModeLight;

  /// No description provided for @settingsThemeModeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeModeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsMeasurements.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get settingsMeasurements;

  /// No description provided for @settingsMeasurementsUS.
  ///
  /// In en, this message translates to:
  /// **'US (cups, oz)'**
  String get settingsMeasurementsUS;

  /// No description provided for @settingsMeasurementsMetric.
  ///
  /// In en, this message translates to:
  /// **'Metric (ml, g)'**
  String get settingsMeasurementsMetric;

  /// No description provided for @settingsKitchenBuddy.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Buddy'**
  String get settingsKitchenBuddy;

  /// No description provided for @settingsKitchenBuddySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A cute chef companion you dress up with coins'**
  String get settingsKitchenBuddySubtitle;

  /// No description provided for @settingsRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get settingsRecipes;

  /// No description provided for @settingsManageCourses.
  ///
  /// In en, this message translates to:
  /// **'Manage courses'**
  String get settingsManageCourses;

  /// No description provided for @settingsManageCategories.
  ///
  /// In en, this message translates to:
  /// **'Manage categories'**
  String get settingsManageCategories;

  /// No description provided for @settingsManageTags.
  ///
  /// In en, this message translates to:
  /// **'Manage tags'**
  String get settingsManageTags;

  /// No description provided for @settingsData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get settingsData;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get settingsExport;

  /// No description provided for @settingsExportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Backup your recipes'**
  String get settingsExportSubtitle;

  /// No description provided for @settingsImport.
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get settingsImport;

  /// No description provided for @settingsImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Restore from backup'**
  String get settingsImportSubtitle;

  /// No description provided for @settingsImportFromApps.
  ///
  /// In en, this message translates to:
  /// **'Import from Other Apps'**
  String get settingsImportFromApps;

  /// No description provided for @settingsImportFromAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paprika, Crouton, Mela & more'**
  String get settingsImportFromAppsSubtitle;

  /// No description provided for @settingsAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get settingsPrivacy;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Service'**
  String get settingsTerms;

  /// No description provided for @settingsFeedback.
  ///
  /// In en, this message translates to:
  /// **'Send Feedback'**
  String get settingsFeedback;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importTitle;

  /// No description provided for @importCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get importCreate;

  /// No description provided for @importCreateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Write your own recipe'**
  String get importCreateSubtitle;

  /// No description provided for @importSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From URL, image, or file'**
  String get importSubtitle;

  /// No description provided for @importChooseMethod.
  ///
  /// In en, this message translates to:
  /// **'How would you like to add your recipe?'**
  String get importChooseMethod;

  /// No description provided for @importProgress.
  ///
  /// In en, this message translates to:
  /// **'Importing recipe...'**
  String get importProgress;

  /// No description provided for @importFromURL.
  ///
  /// In en, this message translates to:
  /// **'From URL'**
  String get importFromURL;

  /// No description provided for @importFromImage.
  ///
  /// In en, this message translates to:
  /// **'From Image'**
  String get importFromImage;

  /// No description provided for @importFromFile.
  ///
  /// In en, this message translates to:
  /// **'Import from file'**
  String get importFromFile;

  /// No description provided for @importFromText.
  ///
  /// In en, this message translates to:
  /// **'Import from Text'**
  String get importFromText;

  /// No description provided for @importProcessing.
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get importProcessing;

  /// No description provided for @importSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recipe imported successfully'**
  String get importSuccess;

  /// No description provided for @importError.
  ///
  /// In en, this message translates to:
  /// **'Failed to import recipe'**
  String get importError;

  /// No description provided for @importBulkTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Recipes'**
  String get importBulkTitle;

  /// No description provided for @importBulkFound.
  ///
  /// In en, this message translates to:
  /// **'Found {count} recipes'**
  String importBulkFound(int count);

  /// No description provided for @importBulkImportAll.
  ///
  /// In en, this message translates to:
  /// **'Import All'**
  String get importBulkImportAll;

  /// No description provided for @importBulkImportFirst.
  ///
  /// In en, this message translates to:
  /// **'Import First'**
  String get importBulkImportFirst;

  /// No description provided for @searchTitle.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Search recipes...'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No recipes found'**
  String get searchNoResults;

  /// No description provided for @searchFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get searchFilters;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get actionEdit;

  /// No description provided for @actionAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get actionAdd;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get actionConfirm;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get actionRetry;

  /// No description provided for @actionCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get actionCopy;

  /// No description provided for @actionPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get actionPaste;

  /// No description provided for @actionOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get actionOk;

  /// No description provided for @actionShare.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get actionShare;

  /// No description provided for @actionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get actionClear;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection.'**
  String get errorNetwork;

  /// No description provided for @errorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get errorNotFound;

  /// No description provided for @errorInvalidURL.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL'**
  String get errorInvalidURL;

  /// No description provided for @successSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved successfully'**
  String get successSaved;

  /// No description provided for @successDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted successfully'**
  String get successDeleted;

  /// No description provided for @successCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get successCopied;

  /// No description provided for @confirmDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Delete'**
  String get confirmDeleteTitle;

  /// No description provided for @confirmDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get confirmDeleteMessage;

  /// No description provided for @emptyStateTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyStateTitle;

  /// No description provided for @emptyStateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get started by adding your first item'**
  String get emptyStateSubtitle;

  /// No description provided for @dateToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// No description provided for @dateYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// No description provided for @dateTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// No description provided for @timeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{minute} other{minutes}}'**
  String timeMinutes(int count);

  /// No description provided for @timeHours.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{hour} other{hours}}'**
  String timeHours(int count);

  /// No description provided for @trashTitle.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get trashTitle;

  /// No description provided for @trashEmpty.
  ///
  /// In en, this message translates to:
  /// **'Trash is empty'**
  String get trashEmpty;

  /// No description provided for @trashEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted recipes will appear here for 30 days'**
  String get trashEmptySubtitle;

  /// No description provided for @trashRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get trashRestore;

  /// No description provided for @trashRestored.
  ///
  /// In en, this message translates to:
  /// **'restored'**
  String get trashRestored;

  /// No description provided for @trashDeletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get trashDeletePermanently;

  /// No description provided for @trashEmptyTrash.
  ///
  /// In en, this message translates to:
  /// **'Empty trash'**
  String get trashEmptyTrash;

  /// No description provided for @trashEmptyConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all recipes in the trash. This action cannot be undone.'**
  String get trashEmptyConfirm;

  /// No description provided for @trashEmptied.
  ///
  /// In en, this message translates to:
  /// **'Trash emptied'**
  String get trashEmptied;

  /// No description provided for @trashDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get trashDeleted;

  /// No description provided for @trashDeletedToday.
  ///
  /// In en, this message translates to:
  /// **'Deleted today'**
  String get trashDeletedToday;

  /// No description provided for @trashDeletedYesterday.
  ///
  /// In en, this message translates to:
  /// **'Deleted yesterday'**
  String get trashDeletedYesterday;

  /// No description provided for @trashDeletedDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'Deleted {days} days ago'**
  String trashDeletedDaysAgo(int days);

  /// No description provided for @trashExpiresToday.
  ///
  /// In en, this message translates to:
  /// **'Expires today'**
  String get trashExpiresToday;

  /// No description provided for @trashDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{days} {days, plural, =1{day} other{days}} left'**
  String trashDaysLeft(int days);

  /// No description provided for @cookingModeTitle.
  ///
  /// In en, this message translates to:
  /// **'Cooking Mode'**
  String get cookingModeTitle;

  /// No description provided for @cookingSetTimer.
  ///
  /// In en, this message translates to:
  /// **'Set Timer'**
  String get cookingSetTimer;

  /// No description provided for @cookingTimerDone.
  ///
  /// In en, this message translates to:
  /// **'Timer Done!'**
  String get cookingTimerDone;

  /// No description provided for @cookingTimerFinished.
  ///
  /// In en, this message translates to:
  /// **'Your timer has finished.'**
  String get cookingTimerFinished;

  /// No description provided for @cookingExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Exit Cooking Mode?'**
  String get cookingExitTitle;

  /// No description provided for @cookingExitMessage.
  ///
  /// In en, this message translates to:
  /// **'Your progress will be lost.'**
  String get cookingExitMessage;

  /// No description provided for @cookingExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get cookingExit;

  /// No description provided for @cookingFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get cookingFinish;

  /// No description provided for @taxonomyAddCourse.
  ///
  /// In en, this message translates to:
  /// **'Add Course'**
  String get taxonomyAddCourse;

  /// No description provided for @taxonomyEditCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit Course'**
  String get taxonomyEditCourse;

  /// No description provided for @taxonomyDeleteCourse.
  ///
  /// In en, this message translates to:
  /// **'Delete Course?'**
  String get taxonomyDeleteCourse;

  /// No description provided for @taxonomyAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get taxonomyAddCategory;

  /// No description provided for @taxonomyEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get taxonomyEditCategory;

  /// No description provided for @taxonomyDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category?'**
  String get taxonomyDeleteCategory;

  /// No description provided for @taxonomyBuiltIn.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get taxonomyBuiltIn;

  /// No description provided for @taxonomyCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get taxonomyCustom;

  /// No description provided for @taxonomyRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore Defaults'**
  String get taxonomyRestoreDefaults;

  /// No description provided for @taxonomyDefaultsRestored.
  ///
  /// In en, this message translates to:
  /// **'Custom items deleted, defaults restored'**
  String get taxonomyDefaultsRestored;

  /// No description provided for @taxonomyCourseName.
  ///
  /// In en, this message translates to:
  /// **'Course Name'**
  String get taxonomyCourseName;

  /// No description provided for @taxonomyCourseNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Brunch, Appetizer'**
  String get taxonomyCourseNameHint;

  /// No description provided for @taxonomyCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Category Name'**
  String get taxonomyCategoryName;

  /// No description provided for @taxonomyCategoryNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Gluten-Free, Low-Carb'**
  String get taxonomyCategoryNameHint;

  /// No description provided for @taxonomyEmojiHint.
  ///
  /// In en, this message translates to:
  /// **'Tap the emoji field to change it'**
  String get taxonomyEmojiHint;

  /// No description provided for @taxonomyDeleteCourseMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Recipes using this course will become uncategorized.'**
  String taxonomyDeleteCourseMessage(String name);

  /// No description provided for @taxonomyDeleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Recipes using this category will become uncategorized.'**
  String taxonomyDeleteCategoryMessage(String name);

  /// No description provided for @settingsQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick Access'**
  String get settingsQuickAccess;

  /// No description provided for @settingsPlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Image Placeholders'**
  String get settingsPlaceholders;

  /// No description provided for @actionView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get actionView;

  /// No description provided for @browseViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All Recipes'**
  String get browseViewAll;

  /// No description provided for @browseRecipesTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} recipes total'**
  String browseRecipesTotal(int count);

  /// No description provided for @browseCourses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get browseCourses;

  /// No description provided for @browseCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get browseCategories;

  /// No description provided for @browseNoCourse.
  ///
  /// In en, this message translates to:
  /// **'No Course'**
  String get browseNoCourse;

  /// No description provided for @browseUncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get browseUncategorized;

  /// No description provided for @favoritesTitle.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get favoritesTitle;

  /// No description provided for @favoritesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No favorite recipes yet'**
  String get favoritesEmpty;

  /// No description provided for @favoritesEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap the star on any recipe to add it here'**
  String get favoritesEmptySubtitle;

  /// No description provided for @favoritesRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed from favorites'**
  String get favoritesRemoved;

  /// No description provided for @recentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get recentTitle;

  /// No description provided for @recentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recently viewed recipes'**
  String get recentEmpty;

  /// No description provided for @recentEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes you view will appear here'**
  String get recentEmptySubtitle;

  /// No description provided for @recentJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get recentJustNow;

  /// No description provided for @recentMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String recentMinutesAgo(int count);

  /// No description provided for @recentHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} hours ago'**
  String recentHoursAgo(int count);

  /// No description provided for @recentYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get recentYesterday;

  /// No description provided for @recentDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} days ago'**
  String recentDaysAgo(int count);

  /// No description provided for @importFromUrl.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get importFromUrl;

  /// No description provided for @importUrlHint.
  ///
  /// In en, this message translates to:
  /// **'Recipe URL'**
  String get importUrlHint;

  /// No description provided for @importUrlPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'https://example.com/recipe'**
  String get importUrlPlaceholder;

  /// No description provided for @importFetch.
  ///
  /// In en, this message translates to:
  /// **'Fetch Recipe'**
  String get importFetch;

  /// No description provided for @importFetching.
  ///
  /// In en, this message translates to:
  /// **'Fetching...'**
  String get importFetching;

  /// No description provided for @importPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get importPreview;

  /// No description provided for @importRecipeFound.
  ///
  /// In en, this message translates to:
  /// **'Recipe found!'**
  String get importRecipeFound;

  /// No description provided for @importReviewSave.
  ///
  /// In en, this message translates to:
  /// **'Review & Save'**
  String get importReviewSave;

  /// No description provided for @importEditBeforeSave.
  ///
  /// In en, this message translates to:
  /// **'You can edit the recipe before saving'**
  String get importEditBeforeSave;

  /// No description provided for @importSupportedSites.
  ///
  /// In en, this message translates to:
  /// **'Supported Sites'**
  String get importSupportedSites;

  /// No description provided for @importSupportedSitesInfo.
  ///
  /// In en, this message translates to:
  /// **'Works with most recipe sites including AllRecipes, Food Network, Tasty, BBC Good Food, Epicurious, Serious Eats, Bon Appétit, and many more!'**
  String get importSupportedSitesInfo;

  /// No description provided for @importFromScan.
  ///
  /// In en, this message translates to:
  /// **'Scan Recipe'**
  String get importFromScan;

  /// No description provided for @importFromPdf.
  ///
  /// In en, this message translates to:
  /// **'Import from PDF'**
  String get importFromPdf;

  /// No description provided for @cookbookNew.
  ///
  /// In en, this message translates to:
  /// **'New Cookbook'**
  String get cookbookNew;

  /// No description provided for @cookbookNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Cookbook Name'**
  String get cookbookNameLabel;

  /// No description provided for @cookbookNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Family Favorites'**
  String get cookbookNameHint;

  /// No description provided for @cookbookDescLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cookbookDescLabel;

  /// No description provided for @cookbookDescHint.
  ///
  /// In en, this message translates to:
  /// **'A collection of recipes...'**
  String get cookbookDescHint;

  /// No description provided for @cookbookAddCover.
  ///
  /// In en, this message translates to:
  /// **'Add Cover'**
  String get cookbookAddCover;

  /// No description provided for @cookbookTapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap to add cover image'**
  String get cookbookTapToAdd;

  /// No description provided for @cookbookDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Cookbook?'**
  String get cookbookDeleteTitle;

  /// No description provided for @cookbookDeleteMessage.
  ///
  /// In en, this message translates to:
  /// **'This cookbook contains {count} {count, plural, =1{recipe} other{recipes}}. {count, plural, =1{It} other{They}} will be moved to trash.'**
  String cookbookDeleteMessage(int count);

  /// No description provided for @cookbookCannotDelete.
  ///
  /// In en, this message translates to:
  /// **'Cannot delete your only cookbook'**
  String get cookbookCannotDelete;

  /// No description provided for @fontSizeTitle.
  ///
  /// In en, this message translates to:
  /// **'Text Size'**
  String get fontSizeTitle;

  /// No description provided for @fontSizeReset.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get fontSizeReset;

  /// No description provided for @fontSizeSmaller.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get fontSizeSmaller;

  /// No description provided for @fontSizeLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get fontSizeLarger;

  /// No description provided for @defaultCookbookName.
  ///
  /// In en, this message translates to:
  /// **'My Recipes'**
  String get defaultCookbookName;

  /// No description provided for @defaultCookbookDescription.
  ///
  /// In en, this message translates to:
  /// **'Your personal recipe collection'**
  String get defaultCookbookDescription;

  /// No description provided for @defaultShoppingListName.
  ///
  /// In en, this message translates to:
  /// **'Shopping List'**
  String get defaultShoppingListName;

  /// No description provided for @courseBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get courseBreakfast;

  /// No description provided for @courseLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get courseLunch;

  /// No description provided for @courseDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get courseDinner;

  /// No description provided for @courseAppetizer.
  ///
  /// In en, this message translates to:
  /// **'Appetizer'**
  String get courseAppetizer;

  /// No description provided for @courseSoup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get courseSoup;

  /// No description provided for @courseSalad.
  ///
  /// In en, this message translates to:
  /// **'Salad'**
  String get courseSalad;

  /// No description provided for @courseMain.
  ///
  /// In en, this message translates to:
  /// **'Main Course'**
  String get courseMain;

  /// No description provided for @courseSide.
  ///
  /// In en, this message translates to:
  /// **'Side Dish'**
  String get courseSide;

  /// No description provided for @courseDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get courseDessert;

  /// No description provided for @courseSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get courseSnack;

  /// No description provided for @courseBeverage.
  ///
  /// In en, this message translates to:
  /// **'Beverage'**
  String get courseBeverage;

  /// No description provided for @categoryQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick & Easy'**
  String get categoryQuick;

  /// No description provided for @categoryHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get categoryHealthy;

  /// No description provided for @categoryComfort.
  ///
  /// In en, this message translates to:
  /// **'Comfort Food'**
  String get categoryComfort;

  /// No description provided for @categoryVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get categoryVegetarian;

  /// No description provided for @categoryVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get categoryVegan;

  /// No description provided for @categoryGlutenFree.
  ///
  /// In en, this message translates to:
  /// **'Gluten-Free'**
  String get categoryGlutenFree;

  /// No description provided for @categoryDairyFree.
  ///
  /// In en, this message translates to:
  /// **'Dairy-Free'**
  String get categoryDairyFree;

  /// No description provided for @categoryLowCarb.
  ///
  /// In en, this message translates to:
  /// **'Low Carb'**
  String get categoryLowCarb;

  /// No description provided for @categorySpicy.
  ///
  /// In en, this message translates to:
  /// **'Spicy'**
  String get categorySpicy;

  /// No description provided for @categoryFamilyFriendly.
  ///
  /// In en, this message translates to:
  /// **'Family Friendly'**
  String get categoryFamilyFriendly;

  /// No description provided for @categoryParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get categoryParty;

  /// No description provided for @categoryHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get categoryHoliday;

  /// No description provided for @categoryBbq.
  ///
  /// In en, this message translates to:
  /// **'BBQ & Grill'**
  String get categoryBbq;

  /// No description provided for @categoryBaking.
  ///
  /// In en, this message translates to:
  /// **'Baking'**
  String get categoryBaking;

  /// No description provided for @shoppingProduce.
  ///
  /// In en, this message translates to:
  /// **'Produce'**
  String get shoppingProduce;

  /// No description provided for @shoppingDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy & Eggs'**
  String get shoppingDairy;

  /// No description provided for @shoppingMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat & Poultry'**
  String get shoppingMeat;

  /// No description provided for @shoppingSeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get shoppingSeafood;

  /// No description provided for @shoppingBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get shoppingBakery;

  /// No description provided for @shoppingFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get shoppingFrozen;

  /// No description provided for @shoppingPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get shoppingPantry;

  /// No description provided for @shoppingSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices & Seasonings'**
  String get shoppingSpices;

  /// No description provided for @shoppingBeverages.
  ///
  /// In en, this message translates to:
  /// **'Beverages'**
  String get shoppingBeverages;

  /// No description provided for @shoppingSnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get shoppingSnacks;

  /// No description provided for @shoppingInternational.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get shoppingInternational;

  /// No description provided for @shoppingOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get shoppingOther;

  /// No description provided for @unitCup.
  ///
  /// In en, this message translates to:
  /// **'cup'**
  String get unitCup;

  /// No description provided for @unitCups.
  ///
  /// In en, this message translates to:
  /// **'cups'**
  String get unitCups;

  /// No description provided for @unitTablespoon.
  ///
  /// In en, this message translates to:
  /// **'tablespoon'**
  String get unitTablespoon;

  /// No description provided for @unitTablespoonAbbrev.
  ///
  /// In en, this message translates to:
  /// **'tbsp'**
  String get unitTablespoonAbbrev;

  /// No description provided for @unitTeaspoon.
  ///
  /// In en, this message translates to:
  /// **'teaspoon'**
  String get unitTeaspoon;

  /// No description provided for @unitTeaspoonAbbrev.
  ///
  /// In en, this message translates to:
  /// **'tsp'**
  String get unitTeaspoonAbbrev;

  /// No description provided for @unitFluidOunce.
  ///
  /// In en, this message translates to:
  /// **'fluid ounce'**
  String get unitFluidOunce;

  /// No description provided for @unitFluidOunceAbbrev.
  ///
  /// In en, this message translates to:
  /// **'fl oz'**
  String get unitFluidOunceAbbrev;

  /// No description provided for @unitPint.
  ///
  /// In en, this message translates to:
  /// **'pint'**
  String get unitPint;

  /// No description provided for @unitQuart.
  ///
  /// In en, this message translates to:
  /// **'quart'**
  String get unitQuart;

  /// No description provided for @unitGallon.
  ///
  /// In en, this message translates to:
  /// **'gallon'**
  String get unitGallon;

  /// No description provided for @unitMilliliter.
  ///
  /// In en, this message translates to:
  /// **'milliliter'**
  String get unitMilliliter;

  /// No description provided for @unitMilliliterAbbrev.
  ///
  /// In en, this message translates to:
  /// **'ml'**
  String get unitMilliliterAbbrev;

  /// No description provided for @unitLiter.
  ///
  /// In en, this message translates to:
  /// **'liter'**
  String get unitLiter;

  /// No description provided for @unitLiterAbbrev.
  ///
  /// In en, this message translates to:
  /// **'L'**
  String get unitLiterAbbrev;

  /// No description provided for @unitOunce.
  ///
  /// In en, this message translates to:
  /// **'ounce'**
  String get unitOunce;

  /// No description provided for @unitOunceAbbrev.
  ///
  /// In en, this message translates to:
  /// **'oz'**
  String get unitOunceAbbrev;

  /// No description provided for @unitPound.
  ///
  /// In en, this message translates to:
  /// **'pound'**
  String get unitPound;

  /// No description provided for @unitPoundAbbrev.
  ///
  /// In en, this message translates to:
  /// **'lb'**
  String get unitPoundAbbrev;

  /// No description provided for @unitGram.
  ///
  /// In en, this message translates to:
  /// **'gram'**
  String get unitGram;

  /// No description provided for @unitGramAbbrev.
  ///
  /// In en, this message translates to:
  /// **'g'**
  String get unitGramAbbrev;

  /// No description provided for @unitKilogram.
  ///
  /// In en, this message translates to:
  /// **'kilogram'**
  String get unitKilogram;

  /// No description provided for @unitKilogramAbbrev.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get unitKilogramAbbrev;

  /// No description provided for @unitPinch.
  ///
  /// In en, this message translates to:
  /// **'pinch'**
  String get unitPinch;

  /// No description provided for @unitDash.
  ///
  /// In en, this message translates to:
  /// **'dash'**
  String get unitDash;

  /// No description provided for @unitClove.
  ///
  /// In en, this message translates to:
  /// **'clove'**
  String get unitClove;

  /// No description provided for @unitCloves.
  ///
  /// In en, this message translates to:
  /// **'cloves'**
  String get unitCloves;

  /// No description provided for @unitHead.
  ///
  /// In en, this message translates to:
  /// **'head'**
  String get unitHead;

  /// No description provided for @unitBunch.
  ///
  /// In en, this message translates to:
  /// **'bunch'**
  String get unitBunch;

  /// No description provided for @unitCan.
  ///
  /// In en, this message translates to:
  /// **'can'**
  String get unitCan;

  /// No description provided for @unitPackage.
  ///
  /// In en, this message translates to:
  /// **'package'**
  String get unitPackage;

  /// No description provided for @unitSlice.
  ///
  /// In en, this message translates to:
  /// **'slice'**
  String get unitSlice;

  /// No description provided for @unitSlices.
  ///
  /// In en, this message translates to:
  /// **'slices'**
  String get unitSlices;

  /// No description provided for @unitPiece.
  ///
  /// In en, this message translates to:
  /// **'piece'**
  String get unitPiece;

  /// No description provided for @unitPieces.
  ///
  /// In en, this message translates to:
  /// **'pieces'**
  String get unitPieces;

  /// No description provided for @unitWhole.
  ///
  /// In en, this message translates to:
  /// **'whole'**
  String get unitWhole;

  /// No description provided for @unitLarge.
  ///
  /// In en, this message translates to:
  /// **'large'**
  String get unitLarge;

  /// No description provided for @unitMedium.
  ///
  /// In en, this message translates to:
  /// **'medium'**
  String get unitMedium;

  /// No description provided for @unitSmall.
  ///
  /// In en, this message translates to:
  /// **'small'**
  String get unitSmall;

  /// No description provided for @unitFahrenheit.
  ///
  /// In en, this message translates to:
  /// **'°F'**
  String get unitFahrenheit;

  /// No description provided for @unitCelsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get unitCelsius;

  /// No description provided for @unitInch.
  ///
  /// In en, this message translates to:
  /// **'inch'**
  String get unitInch;

  /// No description provided for @unitInches.
  ///
  /// In en, this message translates to:
  /// **'inches'**
  String get unitInches;

  /// No description provided for @unitInchAbbrev.
  ///
  /// In en, this message translates to:
  /// **'in'**
  String get unitInchAbbrev;

  /// No description provided for @unitCentimeter.
  ///
  /// In en, this message translates to:
  /// **'centimeter'**
  String get unitCentimeter;

  /// No description provided for @unitCentimeterAbbrev.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get unitCentimeterAbbrev;

  /// No description provided for @unitMillimeter.
  ///
  /// In en, this message translates to:
  /// **'millimeter'**
  String get unitMillimeter;

  /// No description provided for @unitMillimeterAbbrev.
  ///
  /// In en, this message translates to:
  /// **'mm'**
  String get unitMillimeterAbbrev;

  /// No description provided for @convertUnitsTitle.
  ///
  /// In en, this message translates to:
  /// **'Convert Units'**
  String get convertUnitsTitle;

  /// No description provided for @convertMetricToImperial.
  ///
  /// In en, this message translates to:
  /// **'Metric → Imperial'**
  String get convertMetricToImperial;

  /// No description provided for @convertMetricToImperialDesc.
  ///
  /// In en, this message translates to:
  /// **'ml → fl oz, g → oz, kg → lb'**
  String get convertMetricToImperialDesc;

  /// No description provided for @convertImperialToMetric.
  ///
  /// In en, this message translates to:
  /// **'Imperial → Metric'**
  String get convertImperialToMetric;

  /// No description provided for @convertImperialToMetricDesc.
  ///
  /// In en, this message translates to:
  /// **'cups → ml, oz → g, tsp → ml'**
  String get convertImperialToMetricDesc;

  /// No description provided for @convertResetToOriginal.
  ///
  /// In en, this message translates to:
  /// **'Reset to Original'**
  String get convertResetToOriginal;

  /// No description provided for @settingsRecipeLayout.
  ///
  /// In en, this message translates to:
  /// **'Recipe Layout'**
  String get settingsRecipeLayout;

  /// No description provided for @settingsRecipeLayoutDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how ingredients and instructions are displayed'**
  String get settingsRecipeLayoutDescription;

  /// No description provided for @settingsRecipeDisplay.
  ///
  /// In en, this message translates to:
  /// **'Recipe Display'**
  String get settingsRecipeDisplay;

  /// No description provided for @layoutStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get layoutStacked;

  /// No description provided for @layoutStackedDescription.
  ///
  /// In en, this message translates to:
  /// **'Show all content in a scrollable list'**
  String get layoutStackedDescription;

  /// No description provided for @layoutTabbed.
  ///
  /// In en, this message translates to:
  /// **'Tabbed'**
  String get layoutTabbed;

  /// No description provided for @layoutTabbedDescription.
  ///
  /// In en, this message translates to:
  /// **'Swipe between ingredients and instructions'**
  String get layoutTabbedDescription;

  /// No description provided for @recipeSwipeHint.
  ///
  /// In en, this message translates to:
  /// **'Swipe to switch sections'**
  String get recipeSwipeHint;

  /// No description provided for @recipeIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeIngredients;

  /// No description provided for @recipeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get recipeInstructions;

  /// No description provided for @dateNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get dateNextWeek;

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute ago} other{{count} minutes ago}}'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour ago} other{{count} hours ago}}'**
  String timeHoursAgo(int count);

  /// No description provided for @timeDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day ago} other{{count} days ago}}'**
  String timeDaysAgo(int count);

  /// No description provided for @timeWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week ago} other{{count} weeks ago}}'**
  String timeWeeksAgo(int count);

  /// No description provided for @timeMonthsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month ago} other{{count} months ago}}'**
  String timeMonthsAgo(int count);

  /// No description provided for @timeYearsAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 year ago} other{{count} years ago}}'**
  String timeYearsAgo(int count);

  /// No description provided for @timeInMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, =1{1 minute} other{{count} minutes}}'**
  String timeInMinutes(int count);

  /// No description provided for @timeInHours.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, =1{1 hour} other{{count} hours}}'**
  String timeInHours(int count);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String durationMinutes(int count);

  /// No description provided for @durationHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hr} other{{count} hrs}}'**
  String durationHours(int count);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} hr {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @countRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes} =1{1 recipe} other{{count} recipes}}'**
  String countRecipes(int count);

  /// No description provided for @countIngredients.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No ingredients} =1{1 ingredient} other{{count} ingredients}}'**
  String countIngredients(int count);

  /// No description provided for @countSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No steps} =1{1 step} other{{count} steps}}'**
  String countSteps(int count);

  /// No description provided for @countItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String countItems(int count);

  /// No description provided for @countSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String countSelected(int count);

  /// No description provided for @errorGenericTitle.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorGenericTitle;

  /// No description provided for @errorGenericMessage.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGenericMessage;

  /// No description provided for @errorNetworkTitle.
  ///
  /// In en, this message translates to:
  /// **'Connection Error'**
  String get errorNetworkTitle;

  /// No description provided for @errorNetworkMessage.
  ///
  /// In en, this message translates to:
  /// **'Please check your internet connection and try again.'**
  String get errorNetworkMessage;

  /// No description provided for @errorNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Not Found'**
  String get errorNotFoundTitle;

  /// No description provided for @errorNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested content could not be found.'**
  String get errorNotFoundMessage;

  /// No description provided for @errorInvalidUrlTitle.
  ///
  /// In en, this message translates to:
  /// **'Invalid URL'**
  String get errorInvalidUrlTitle;

  /// No description provided for @errorInvalidUrlMessage.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL starting with http:// or https://'**
  String get errorInvalidUrlMessage;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get errorPermissionDenied;

  /// No description provided for @errorStorageFull.
  ///
  /// In en, this message translates to:
  /// **'Storage is full'**
  String get errorStorageFull;

  /// No description provided for @errorFileNotFound.
  ///
  /// In en, this message translates to:
  /// **'File not found'**
  String get errorFileNotFound;

  /// No description provided for @errorUnsupportedFormat.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file format'**
  String get errorUnsupportedFormat;

  /// No description provided for @errorParsingFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse content'**
  String get errorParsingFailed;

  /// No description provided for @errorSaveFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to save'**
  String get errorSaveFailed;

  /// No description provided for @errorLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get errorLoadFailed;

  /// No description provided for @errorDeleteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete'**
  String get errorDeleteFailed;

  /// No description provided for @errorImportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import'**
  String get errorImportFailed;

  /// No description provided for @errorExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to export'**
  String get errorExportFailed;

  /// No description provided for @errorCameraAccess.
  ///
  /// In en, this message translates to:
  /// **'Cannot access camera'**
  String get errorCameraAccess;

  /// No description provided for @errorGalleryAccess.
  ///
  /// In en, this message translates to:
  /// **'Cannot access photo library'**
  String get errorGalleryAccess;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'Request timed out'**
  String get errorTimeout;

  /// No description provided for @errorServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again later.'**
  String get errorServerError;

  /// No description provided for @errorNoRecipeFound.
  ///
  /// In en, this message translates to:
  /// **'No recipe data found on this page'**
  String get errorNoRecipeFound;

  /// No description provided for @errorInvalidRecipe.
  ///
  /// In en, this message translates to:
  /// **'Invalid recipe data'**
  String get errorInvalidRecipe;

  /// No description provided for @errorDuplicateRecipe.
  ///
  /// In en, this message translates to:
  /// **'This recipe already exists'**
  String get errorDuplicateRecipe;

  /// No description provided for @validationRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get validationRequired;

  /// No description provided for @validationTooShort.
  ///
  /// In en, this message translates to:
  /// **'Must be at least {min} characters'**
  String validationTooShort(int min);

  /// No description provided for @validationTooLong.
  ///
  /// In en, this message translates to:
  /// **'Must be less than {max} characters'**
  String validationTooLong(int max);

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validationInvalidEmail;

  /// No description provided for @validationInvalidUrl.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid URL'**
  String get validationInvalidUrl;

  /// No description provided for @validationInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid number'**
  String get validationInvalidNumber;

  /// No description provided for @validationMinValue.
  ///
  /// In en, this message translates to:
  /// **'Must be at least {min}'**
  String validationMinValue(int min);

  /// No description provided for @validationMaxValue.
  ///
  /// In en, this message translates to:
  /// **'Must be at most {max}'**
  String validationMaxValue(int max);

  /// No description provided for @photoTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take Photo'**
  String get photoTakePhoto;

  /// No description provided for @photoChooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get photoChooseFromGallery;

  /// No description provided for @photoRemoveImage.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get photoRemoveImage;

  /// No description provided for @shareAsText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get shareAsText;

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get shareAsImage;

  /// No description provided for @shareAsFile.
  ///
  /// In en, this message translates to:
  /// **'File (.json)'**
  String get shareAsFile;

  /// No description provided for @shareQrCode.
  ///
  /// In en, this message translates to:
  /// **'Recipe QR Code'**
  String get shareQrCode;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageSpanish.
  ///
  /// In en, this message translates to:
  /// **'Español'**
  String get languageSpanish;

  /// No description provided for @languageGerman.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get languageGerman;

  /// No description provided for @scalingOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original'**
  String get scalingOriginal;

  /// No description provided for @scalingHalf.
  ///
  /// In en, this message translates to:
  /// **'Half'**
  String get scalingHalf;

  /// No description provided for @scalingDouble.
  ///
  /// In en, this message translates to:
  /// **'Double'**
  String get scalingDouble;

  /// No description provided for @scalingTriple.
  ///
  /// In en, this message translates to:
  /// **'Triple'**
  String get scalingTriple;

  /// No description provided for @scalingCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get scalingCustom;

  /// No description provided for @scalingServings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serving} other{{count} servings}}'**
  String scalingServings(int count);

  /// No description provided for @importRecipe.
  ///
  /// In en, this message translates to:
  /// **'Import a recipe'**
  String get importRecipe;

  /// No description provided for @importFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get importFile;

  /// No description provided for @importImage.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get importImage;

  /// No description provided for @importPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get importPaste;

  /// No description provided for @importPasteUrl.
  ///
  /// In en, this message translates to:
  /// **'Paste recipe URL'**
  String get importPasteUrl;

  /// No description provided for @importOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get importOr;

  /// No description provided for @importSupportsFormats.
  ///
  /// In en, this message translates to:
  /// **'Supports Paprika, Mela, JSON, ZIP exports'**
  String get importSupportsFormats;

  /// No description provided for @importFromSocialMedia.
  ///
  /// In en, this message translates to:
  /// **'Import your recipes from any social media platform or website.'**
  String get importFromSocialMedia;

  /// No description provided for @tagsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get tagsTitle;

  /// No description provided for @tagsSelect.
  ///
  /// In en, this message translates to:
  /// **'Select Tags'**
  String get tagsSelect;

  /// No description provided for @tagsNoTags.
  ///
  /// In en, this message translates to:
  /// **'No tags yet'**
  String get tagsNoTags;

  /// No description provided for @tagsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Tag'**
  String get tagsCreate;

  /// No description provided for @tagsCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Create new tag'**
  String get tagsCreateNew;

  /// No description provided for @tagsEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter tag name'**
  String get tagsEnterName;

  /// No description provided for @tagsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search tags...'**
  String get tagsSearch;

  /// No description provided for @tagsSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested Tags'**
  String get tagsSuggested;

  /// No description provided for @tagsRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently Used'**
  String get tagsRecent;

  /// No description provided for @tagsAll.
  ///
  /// In en, this message translates to:
  /// **'All Tags'**
  String get tagsAll;

  /// No description provided for @tagVegetarian.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get tagVegetarian;

  /// No description provided for @tagVegan.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get tagVegan;

  /// No description provided for @tagGlutenFree.
  ///
  /// In en, this message translates to:
  /// **'Gluten-Free'**
  String get tagGlutenFree;

  /// No description provided for @tagDairyFree.
  ///
  /// In en, this message translates to:
  /// **'Dairy-Free'**
  String get tagDairyFree;

  /// No description provided for @tagNutFree.
  ///
  /// In en, this message translates to:
  /// **'Nut-Free'**
  String get tagNutFree;

  /// No description provided for @tagLowCarb.
  ///
  /// In en, this message translates to:
  /// **'Low Carb'**
  String get tagLowCarb;

  /// No description provided for @tagKeto.
  ///
  /// In en, this message translates to:
  /// **'Keto'**
  String get tagKeto;

  /// No description provided for @tagPaleo.
  ///
  /// In en, this message translates to:
  /// **'Paleo'**
  String get tagPaleo;

  /// No description provided for @tagWhole30.
  ///
  /// In en, this message translates to:
  /// **'Whole30'**
  String get tagWhole30;

  /// No description provided for @tagQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get tagQuick;

  /// No description provided for @tagEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get tagEasy;

  /// No description provided for @tagHealthy.
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get tagHealthy;

  /// No description provided for @tagComfortFood.
  ///
  /// In en, this message translates to:
  /// **'Comfort Food'**
  String get tagComfortFood;

  /// No description provided for @tagFamilyFriendly.
  ///
  /// In en, this message translates to:
  /// **'Family Friendly'**
  String get tagFamilyFriendly;

  /// No description provided for @tagKidFriendly.
  ///
  /// In en, this message translates to:
  /// **'Kid Friendly'**
  String get tagKidFriendly;

  /// No description provided for @tagMealPrep.
  ///
  /// In en, this message translates to:
  /// **'Meal Prep'**
  String get tagMealPrep;

  /// No description provided for @tagOnePot.
  ///
  /// In en, this message translates to:
  /// **'One Pot'**
  String get tagOnePot;

  /// No description provided for @tagInstantPot.
  ///
  /// In en, this message translates to:
  /// **'Instant Pot'**
  String get tagInstantPot;

  /// No description provided for @tagSlowCooker.
  ///
  /// In en, this message translates to:
  /// **'Slow Cooker'**
  String get tagSlowCooker;

  /// No description provided for @tagAirFryer.
  ///
  /// In en, this message translates to:
  /// **'Air Fryer'**
  String get tagAirFryer;

  /// No description provided for @tagGrill.
  ///
  /// In en, this message translates to:
  /// **'Grill'**
  String get tagGrill;

  /// No description provided for @tagBBQ.
  ///
  /// In en, this message translates to:
  /// **'BBQ'**
  String get tagBBQ;

  /// No description provided for @tagHoliday.
  ///
  /// In en, this message translates to:
  /// **'Holiday'**
  String get tagHoliday;

  /// No description provided for @tagParty.
  ///
  /// In en, this message translates to:
  /// **'Party'**
  String get tagParty;

  /// No description provided for @tagBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get tagBudget;

  /// No description provided for @tagSpicy.
  ///
  /// In en, this message translates to:
  /// **'Spicy'**
  String get tagSpicy;

  /// No description provided for @tagSweet.
  ///
  /// In en, this message translates to:
  /// **'Sweet'**
  String get tagSweet;

  /// No description provided for @tagSavory.
  ///
  /// In en, this message translates to:
  /// **'Savory'**
  String get tagSavory;

  /// No description provided for @tagLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get tagLight;

  /// No description provided for @tagHearty.
  ///
  /// In en, this message translates to:
  /// **'Hearty'**
  String get tagHearty;

  /// No description provided for @tagSummer.
  ///
  /// In en, this message translates to:
  /// **'Summer'**
  String get tagSummer;

  /// No description provided for @tagWinter.
  ///
  /// In en, this message translates to:
  /// **'Winter'**
  String get tagWinter;

  /// No description provided for @tagFall.
  ///
  /// In en, this message translates to:
  /// **'Fall'**
  String get tagFall;

  /// No description provided for @tagSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get tagSpring;

  /// No description provided for @settingsImagePlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Image Placeholders'**
  String get settingsImagePlaceholders;

  /// No description provided for @settingsImagePlaceholdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what shows when images are missing'**
  String get settingsImagePlaceholdersSubtitle;

  /// No description provided for @settingsQuickAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure what appears in Quick Access'**
  String get settingsQuickAccessSubtitle;

  /// No description provided for @settingsManageCoursesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, or remove courses'**
  String get settingsManageCoursesSubtitle;

  /// No description provided for @settingsManageCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, or remove categories'**
  String get settingsManageCategoriesSubtitle;

  /// No description provided for @settingsShoppingCategories.
  ///
  /// In en, this message translates to:
  /// **'Shopping categories'**
  String get settingsShoppingCategories;

  /// No description provided for @settingsShoppingCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize items by aisle'**
  String get settingsShoppingCategoriesSubtitle;

  /// No description provided for @shoppingIngredientMappings.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Mappings'**
  String get shoppingIngredientMappings;

  /// No description provided for @shoppingPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority: {priority}'**
  String shoppingPriority(int priority);

  /// No description provided for @shoppingAddCategory.
  ///
  /// In en, this message translates to:
  /// **'Add Category'**
  String get shoppingAddCategory;

  /// No description provided for @shoppingEditCategory.
  ///
  /// In en, this message translates to:
  /// **'Edit Category'**
  String get shoppingEditCategory;

  /// No description provided for @shoppingDeleteCategory.
  ///
  /// In en, this message translates to:
  /// **'Delete Category?'**
  String get shoppingDeleteCategory;

  /// No description provided for @shoppingDeleteCategoryMessage.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? Items in this category will become uncategorized.'**
  String shoppingDeleteCategoryMessage(String name);

  /// No description provided for @shoppingCategoryName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get shoppingCategoryName;

  /// No description provided for @shoppingSearchIngredients.
  ///
  /// In en, this message translates to:
  /// **'Search ingredients...'**
  String get shoppingSearchIngredients;

  /// No description provided for @shoppingMappingsInfo.
  ///
  /// In en, this message translates to:
  /// **'Tap the category to change where an ingredient goes. ({count} {count, plural, =1{mapping} other{mappings}})'**
  String shoppingMappingsInfo(int count);

  /// No description provided for @shoppingCategoryFor.
  ///
  /// In en, this message translates to:
  /// **'Category for \"{ingredient}\"'**
  String shoppingCategoryFor(String ingredient);

  /// No description provided for @shoppingMovedTo.
  ///
  /// In en, this message translates to:
  /// **'\"{ingredient}\" moved to {category}'**
  String shoppingMovedTo(String ingredient, String category);

  /// No description provided for @shoppingResetToDefault.
  ///
  /// In en, this message translates to:
  /// **'\"{ingredient}\" reset to default'**
  String shoppingResetToDefault(String ingredient);

  /// No description provided for @actionReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get actionReset;

  /// No description provided for @shoppingMappingMoved.
  ///
  /// In en, this message translates to:
  /// **'\"{ingredient}\" moved to {category}'**
  String shoppingMappingMoved(String ingredient, String category);

  /// No description provided for @shoppingMappingReset.
  ///
  /// In en, this message translates to:
  /// **'\"{ingredient}\" reset to default'**
  String shoppingMappingReset(String ingredient);

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add Photo'**
  String get addPhoto;

  /// No description provided for @addPhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap to select from gallery or camera'**
  String get addPhotoSubtitle;

  /// No description provided for @viewAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'View All Recipes'**
  String get viewAllRecipes;

  /// No description provided for @recipesTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} total'**
  String recipesTotal(int count);

  /// No description provided for @coursesTitle.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get coursesTitle;

  /// No description provided for @categoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesTitle;

  /// No description provided for @courseBrunch.
  ///
  /// In en, this message translates to:
  /// **'Brunch'**
  String get courseBrunch;

  /// No description provided for @courseMainDish.
  ///
  /// In en, this message translates to:
  /// **'Main Dish'**
  String get courseMainDish;

  /// No description provided for @courseSideDish.
  ///
  /// In en, this message translates to:
  /// **'Side Dish'**
  String get courseSideDish;

  /// No description provided for @courseSauce.
  ///
  /// In en, this message translates to:
  /// **'Sauce'**
  String get courseSauce;

  /// No description provided for @courseBread.
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get courseBread;

  /// No description provided for @categoryBean.
  ///
  /// In en, this message translates to:
  /// **'Bean'**
  String get categoryBean;

  /// No description provided for @categoryBread.
  ///
  /// In en, this message translates to:
  /// **'Bread'**
  String get categoryBread;

  /// No description provided for @categoryBurritoTaco.
  ///
  /// In en, this message translates to:
  /// **'Burrito/Taco'**
  String get categoryBurritoTaco;

  /// No description provided for @categoryCasserole.
  ///
  /// In en, this message translates to:
  /// **'Casserole'**
  String get categoryCasserole;

  /// No description provided for @categoryChickenSteakMeat.
  ///
  /// In en, this message translates to:
  /// **'Chicken/Steak/Meat'**
  String get categoryChickenSteakMeat;

  /// No description provided for @categoryDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get categoryDessert;

  /// No description provided for @categoryFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get categoryFish;

  /// No description provided for @categoryFruit.
  ///
  /// In en, this message translates to:
  /// **'Fruit'**
  String get categoryFruit;

  /// No description provided for @categoryPasta.
  ///
  /// In en, this message translates to:
  /// **'Pasta'**
  String get categoryPasta;

  /// No description provided for @categoryPizza.
  ///
  /// In en, this message translates to:
  /// **'Pizza'**
  String get categoryPizza;

  /// No description provided for @categoryPork.
  ///
  /// In en, this message translates to:
  /// **'Pork'**
  String get categoryPork;

  /// No description provided for @categoryRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get categoryRice;

  /// No description provided for @categorySandwich.
  ///
  /// In en, this message translates to:
  /// **'Sandwich'**
  String get categorySandwich;

  /// No description provided for @categorySeafood.
  ///
  /// In en, this message translates to:
  /// **'Seafood'**
  String get categorySeafood;

  /// No description provided for @categorySoup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get categorySoup;

  /// No description provided for @categoryVegetable.
  ///
  /// In en, this message translates to:
  /// **'Vegetable'**
  String get categoryVegetable;

  /// No description provided for @or.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get or;

  /// No description provided for @and.
  ///
  /// In en, this message translates to:
  /// **'and'**
  String get and;

  /// No description provided for @wordOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get wordOf;

  /// No description provided for @items.
  ///
  /// In en, this message translates to:
  /// **'items'**
  String get items;

  /// No description provided for @more.
  ///
  /// In en, this message translates to:
  /// **'more'**
  String get more;

  /// No description provided for @moreLabel.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreLabel;

  /// No description provided for @less.
  ///
  /// In en, this message translates to:
  /// **'less'**
  String get less;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @none.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @defaultValue.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultValue;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @photoChooseGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from Gallery'**
  String get photoChooseGallery;

  /// No description provided for @importFirstRecipe.
  ///
  /// In en, this message translates to:
  /// **'Import First'**
  String get importFirstRecipe;

  /// No description provided for @importAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'Import All'**
  String get importAllRecipes;

  /// No description provided for @parseRecipe.
  ///
  /// In en, this message translates to:
  /// **'Parse Recipe'**
  String get parseRecipe;

  /// No description provided for @shareRecipe.
  ///
  /// In en, this message translates to:
  /// **'Share Recipe'**
  String get shareRecipe;

  /// No description provided for @shareExport.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get shareExport;

  /// No description provided for @shareServings.
  ///
  /// In en, this message translates to:
  /// **'Servings: {count}'**
  String shareServings(int count);

  /// No description provided for @sharePrep.
  ///
  /// In en, this message translates to:
  /// **'Prep: {minutes} min'**
  String sharePrep(int minutes);

  /// No description provided for @shareCook.
  ///
  /// In en, this message translates to:
  /// **'Cook: {minutes} min'**
  String shareCook(int minutes);

  /// No description provided for @shareFromApp.
  ///
  /// In en, this message translates to:
  /// **'Shared from Recipe Spellbook'**
  String get shareFromApp;

  /// No description provided for @shareCreatingCard.
  ///
  /// In en, this message translates to:
  /// **'Creating recipe card...'**
  String get shareCreatingCard;

  /// No description provided for @shareCheckRecipe.
  ///
  /// In en, this message translates to:
  /// **'Check out this recipe: {title}'**
  String shareCheckRecipe(String title);

  /// No description provided for @shareErrorImage.
  ///
  /// In en, this message translates to:
  /// **'Error creating image: {error}'**
  String shareErrorImage(String error);

  /// No description provided for @editItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get editItem;

  /// No description provided for @selectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get selectAll;

  /// No description provided for @selectNone.
  ///
  /// In en, this message translates to:
  /// **'Select None'**
  String get selectNone;

  /// No description provided for @viewPlanner.
  ///
  /// In en, this message translates to:
  /// **'View Planner'**
  String get viewPlanner;

  /// No description provided for @planNow.
  ///
  /// In en, this message translates to:
  /// **'Plan Now'**
  String get planNow;

  /// No description provided for @loadingText.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loadingText;

  /// No description provided for @errorText.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get errorText;

  /// No description provided for @errorLoadingMeals.
  ///
  /// In en, this message translates to:
  /// **'Error loading meals'**
  String get errorLoadingMeals;

  /// No description provided for @readingImage.
  ///
  /// In en, this message translates to:
  /// **'Reading image...'**
  String get readingImage;

  /// No description provided for @parsingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Parsing recipe...'**
  String get parsingRecipe;

  /// No description provided for @noTextInImage.
  ///
  /// In en, this message translates to:
  /// **'No text found in image'**
  String get noTextInImage;

  /// No description provided for @failedProcessImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to process image: {error}'**
  String failedProcessImage(String error);

  /// No description provided for @cookingModeExit.
  ///
  /// In en, this message translates to:
  /// **'Exit Cooking Mode'**
  String get cookingModeExit;

  /// No description provided for @cookingModeStep.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String cookingModeStep(int current, int total);

  /// No description provided for @cookingModePrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get cookingModePrevious;

  /// No description provided for @cookingModeNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get cookingModeNext;

  /// No description provided for @cookingModeFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get cookingModeFinish;

  /// No description provided for @cookingModeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Recipe Completed!'**
  String get cookingModeCompleted;

  /// No description provided for @cookingModeGreatJob.
  ///
  /// In en, this message translates to:
  /// **'Great job! Enjoy your meal.'**
  String get cookingModeGreatJob;

  /// No description provided for @mealPlanBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealPlanBreakfast;

  /// No description provided for @mealPlanLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealPlanLunch;

  /// No description provided for @mealPlanDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealPlanDinner;

  /// No description provided for @mealPlanSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealPlanSnack;

  /// No description provided for @mealPlanAddMeal.
  ///
  /// In en, this message translates to:
  /// **'Add Meal'**
  String get mealPlanAddMeal;

  /// No description provided for @mealPlanRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove from Plan'**
  String get mealPlanRemove;

  /// No description provided for @mealPlanNoMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals planned'**
  String get mealPlanNoMeals;

  /// No description provided for @mealPlanTapToAdd.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a meal'**
  String get mealPlanTapToAdd;

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This Week'**
  String get thisWeek;

  /// No description provided for @itemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get itemName;

  /// No description provided for @addToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add to Shopping List'**
  String get addToShoppingList;

  /// No description provided for @addToList.
  ///
  /// In en, this message translates to:
  /// **'Add to list'**
  String get addToList;

  /// No description provided for @addedItemsToList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 item to your shopping list} other{Added {count} items to your shopping list}}'**
  String addedItemsToList(int count);

  /// No description provided for @scanToImport.
  ///
  /// In en, this message translates to:
  /// **'Scan to import recipe'**
  String get scanToImport;

  /// No description provided for @xOfY.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total}'**
  String xOfY(int current, int total);

  /// No description provided for @addItems.
  ///
  /// In en, this message translates to:
  /// **'Add {count} Items'**
  String addItems(int count);

  /// No description provided for @failedToParse.
  ///
  /// In en, this message translates to:
  /// **'Failed to parse: {error}'**
  String failedToParse(String error);

  /// No description provided for @failedToImport.
  ///
  /// In en, this message translates to:
  /// **'Failed to import: {error}'**
  String failedToImport(String error);

  /// No description provided for @groupBy.
  ///
  /// In en, this message translates to:
  /// **'Group by'**
  String get groupBy;

  /// No description provided for @cookbookHint.
  ///
  /// In en, this message translates to:
  /// **'Tap to select • Long press to edit'**
  String get cookbookHint;

  /// No description provided for @rename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// No description provided for @renameCookbook.
  ///
  /// In en, this message translates to:
  /// **'Rename Cookbook'**
  String get renameCookbook;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @imagePlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Image Placeholders'**
  String get imagePlaceholders;

  /// No description provided for @imagePlaceholdersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose what shows when images are missing'**
  String get imagePlaceholdersSubtitle;

  /// No description provided for @homeScreenSection.
  ///
  /// In en, this message translates to:
  /// **'Home Screen'**
  String get homeScreenSection;

  /// No description provided for @quickAccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Configure what appears in Quick Access'**
  String get quickAccessSubtitle;

  /// No description provided for @manageCoursesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, or remove courses'**
  String get manageCoursesSubtitle;

  /// No description provided for @manageCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add, edit, or remove categories'**
  String get manageCategoriesSubtitle;

  /// No description provided for @shoppingCategoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize items by aisle'**
  String get shoppingCategoriesSubtitle;

  /// No description provided for @syncSection.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get syncSection;

  /// No description provided for @cloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSync;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @resetApp.
  ///
  /// In en, this message translates to:
  /// **'Reset App'**
  String get resetApp;

  /// No description provided for @resetAppSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Delete all data permanently'**
  String get resetAppSubtitle;

  /// No description provided for @trashSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Deleted recipes (30-day retention)'**
  String get trashSubtitle;

  /// No description provided for @importRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Recipe'**
  String get importRecipeTitle;

  /// No description provided for @importSocialMedia.
  ///
  /// In en, this message translates to:
  /// **'Import your recipes from any social media platform or website.'**
  String get importSocialMedia;

  /// No description provided for @pasteRecipeUrl.
  ///
  /// In en, this message translates to:
  /// **'Paste recipe URL'**
  String get pasteRecipeUrl;

  /// No description provided for @orDivider.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get orDivider;

  /// No description provided for @fileOption.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fileOption;

  /// No description provided for @imageOption.
  ///
  /// In en, this message translates to:
  /// **'Image'**
  String get imageOption;

  /// No description provided for @pasteOption.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteOption;

  /// No description provided for @supportedFormats.
  ///
  /// In en, this message translates to:
  /// **'Supports Paprika, Mela, JSON, ZIP exports'**
  String get supportedFormats;

  /// No description provided for @pasteRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste Recipe'**
  String get pasteRecipeTitle;

  /// No description provided for @pasteRecipeHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your recipe here...'**
  String get pasteRecipeHint;

  /// No description provided for @quickAccessHelpIntro.
  ///
  /// In en, this message translates to:
  /// **'These badges indicate why recipes appear here:'**
  String get quickAccessHelpIntro;

  /// No description provided for @quickAccessHelpMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for today'**
  String get quickAccessHelpMealPlan;

  /// No description provided for @quickAccessHelpPinned.
  ///
  /// In en, this message translates to:
  /// **'You\'ve pinned this recipe'**
  String get quickAccessHelpPinned;

  /// No description provided for @quickAccessHelpRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get quickAccessHelpRecent;

  /// No description provided for @openCalendar.
  ///
  /// In en, this message translates to:
  /// **'Open calendar'**
  String get openCalendar;

  /// No description provided for @editNotes.
  ///
  /// In en, this message translates to:
  /// **'Edit notes'**
  String get editNotes;

  /// No description provided for @addNotesHint.
  ///
  /// In en, this message translates to:
  /// **'Add notes...'**
  String get addNotesHint;

  /// No description provided for @moveToAnotherDay.
  ///
  /// In en, this message translates to:
  /// **'Move to another day'**
  String get moveToAnotherDay;

  /// No description provided for @addToPlan.
  ///
  /// In en, this message translates to:
  /// **'Add to Plan'**
  String get addToPlan;

  /// No description provided for @importBulkQuestion.
  ///
  /// In en, this message translates to:
  /// **'Would you like to import all {count} recipes or select individually?'**
  String importBulkQuestion(int count);

  /// No description provided for @importingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Importing recipes...'**
  String get importingRecipes;

  /// No description provided for @importedRecipesCount.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} recipes'**
  String importedRecipesCount(int count);

  /// No description provided for @extractingArchive.
  ///
  /// In en, this message translates to:
  /// **'Extracting archive...'**
  String get extractingArchive;

  /// No description provided for @themeSpellbook.
  ///
  /// In en, this message translates to:
  /// **'Spellbook'**
  String get themeSpellbook;

  /// No description provided for @themeForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get themeForest;

  /// No description provided for @themeOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get themeOcean;

  /// No description provided for @themeSunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get themeSunset;

  /// No description provided for @themeMidnight.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get themeMidnight;

  /// No description provided for @themeRose.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get themeRose;

  /// No description provided for @colorTheme.
  ///
  /// In en, this message translates to:
  /// **'Color Theme'**
  String get colorTheme;

  /// No description provided for @colorThemeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your app\'s color palette'**
  String get colorThemeSubtitle;

  /// No description provided for @preview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// No description provided for @previewPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get previewPrimary;

  /// No description provided for @previewSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get previewSecondary;

  /// No description provided for @previewTertiary.
  ///
  /// In en, this message translates to:
  /// **'Tertiary'**
  String get previewTertiary;

  /// No description provided for @previewError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get previewError;

  /// No description provided for @placeholderDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose what to display when recipes or cookbooks don\'t have images.'**
  String get placeholderDescription;

  /// No description provided for @recipePlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Recipe Placeholders'**
  String get recipePlaceholders;

  /// No description provided for @cookbookPlaceholders.
  ///
  /// In en, this message translates to:
  /// **'Cookbook Placeholders'**
  String get cookbookPlaceholders;

  /// No description provided for @defaultImages.
  ///
  /// In en, this message translates to:
  /// **'Default Images'**
  String get defaultImages;

  /// No description provided for @defaultImagesDescription.
  ///
  /// In en, this message translates to:
  /// **'Default app artwork for recipes and cookbooks'**
  String get defaultImagesDescription;

  /// No description provided for @themeBased.
  ///
  /// In en, this message translates to:
  /// **'Theme-based'**
  String get themeBased;

  /// No description provided for @themeBasedDescription.
  ///
  /// In en, this message translates to:
  /// **'Gradient with logo based on your color theme'**
  String get themeBasedDescription;

  /// No description provided for @groupBySection.
  ///
  /// In en, this message translates to:
  /// **'By Section'**
  String get groupBySection;

  /// No description provided for @groupByRecipe.
  ///
  /// In en, this message translates to:
  /// **'By Recipe'**
  String get groupByRecipe;

  /// No description provided for @groupByUngrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get groupByUngrouped;

  /// No description provided for @copyAsText.
  ///
  /// In en, this message translates to:
  /// **'Copy as Text'**
  String get copyAsText;

  /// No description provided for @printList.
  ///
  /// In en, this message translates to:
  /// **'Print List'**
  String get printList;

  /// No description provided for @manageLists.
  ///
  /// In en, this message translates to:
  /// **'Manage Lists'**
  String get manageLists;

  /// No description provided for @newList.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newList;

  /// No description provided for @newShoppingList.
  ///
  /// In en, this message translates to:
  /// **'New Shopping List'**
  String get newShoppingList;

  /// No description provided for @listNameHint.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNameHint;

  /// No description provided for @recipeLayoutSetting.
  ///
  /// In en, this message translates to:
  /// **'Recipe Layout'**
  String get recipeLayoutSetting;

  /// No description provided for @recipeLayoutSettingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how recipe details are displayed'**
  String get recipeLayoutSettingSubtitle;

  /// No description provided for @layoutTabbedOption.
  ///
  /// In en, this message translates to:
  /// **'Tabbed View'**
  String get layoutTabbedOption;

  /// No description provided for @layoutStackedOption.
  ///
  /// In en, this message translates to:
  /// **'Stacked View'**
  String get layoutStackedOption;

  /// No description provided for @nutrientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get nutrientsTitle;

  /// No description provided for @nutrientsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nutritional information per serving'**
  String get nutrientsSubtitle;

  /// No description provided for @addNutrients.
  ///
  /// In en, this message translates to:
  /// **'Add Nutrition Info'**
  String get addNutrients;

  /// No description provided for @calculateNutrients.
  ///
  /// In en, this message translates to:
  /// **'Calculate from Ingredients'**
  String get calculateNutrients;

  /// No description provided for @nutrientsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Nutritional values are estimates. Accuracy depends on ingredient measurements. Using a food scale with gram measurements provides the best accuracy.'**
  String get nutrientsDisclaimer;

  /// No description provided for @calories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get calories;

  /// No description provided for @protein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get protein;

  /// No description provided for @carbohydrates.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get carbohydrates;

  /// No description provided for @fat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get fat;

  /// No description provided for @fiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get fiber;

  /// No description provided for @sugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get sugar;

  /// No description provided for @sodium.
  ///
  /// In en, this message translates to:
  /// **'Sodium'**
  String get sodium;

  /// No description provided for @cholesterol.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get cholesterol;

  /// No description provided for @saturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Saturated Fat'**
  String get saturatedFat;

  /// No description provided for @transFat.
  ///
  /// In en, this message translates to:
  /// **'Trans Fat'**
  String get transFat;

  /// No description provided for @servingSize.
  ///
  /// In en, this message translates to:
  /// **'Serving Size'**
  String get servingSize;

  /// No description provided for @perServing.
  ///
  /// In en, this message translates to:
  /// **'Per Serving'**
  String get perServing;

  /// No description provided for @calculatingNutrients.
  ///
  /// In en, this message translates to:
  /// **'Calculating nutrition...'**
  String get calculatingNutrients;

  /// No description provided for @nutrientsCalculated.
  ///
  /// In en, this message translates to:
  /// **'Nutrition calculated'**
  String get nutrientsCalculated;

  /// No description provided for @nutrientsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate nutrition: {error}'**
  String nutrientsFailed(String error);

  /// No description provided for @premiumFeature.
  ///
  /// In en, this message translates to:
  /// **'Premium Feature'**
  String get premiumFeature;

  /// No description provided for @exportCurrentCookbook.
  ///
  /// In en, this message translates to:
  /// **'Export Current Cookbook'**
  String get exportCurrentCookbook;

  /// No description provided for @exporting.
  ///
  /// In en, this message translates to:
  /// **'Exporting...'**
  String get exporting;

  /// No description provided for @exportAllCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Export All Cookbooks'**
  String get exportAllCookbooks;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importing;

  /// No description provided for @importFromJson.
  ///
  /// In en, this message translates to:
  /// **'Import from JSON'**
  String get importFromJson;

  /// No description provided for @importFromJsonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Select a backup file'**
  String get importFromJsonSubtitle;

  /// No description provided for @aboutDescription.
  ///
  /// In en, this message translates to:
  /// **'Your magical recipe companion for organizing, planning, and cooking delicious meals.'**
  String get aboutDescription;

  /// No description provided for @madeWithLove.
  ///
  /// In en, this message translates to:
  /// **'Made with ❤️ for home cooks everywhere'**
  String get madeWithLove;

  /// No description provided for @resetAppWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete all your recipes, meal plans, shopping lists, and settings. This cannot be undone.'**
  String get resetAppWarning;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @finalConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Final Confirmation'**
  String get finalConfirmation;

  /// No description provided for @typeDeleteToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm'**
  String get typeDeleteToConfirm;

  /// No description provided for @typeDeleteHint.
  ///
  /// In en, this message translates to:
  /// **'DELETE'**
  String get typeDeleteHint;

  /// No description provided for @resetScopeLocal.
  ///
  /// In en, this message translates to:
  /// **'local data'**
  String get resetScopeLocal;

  /// No description provided for @resetScopeCloud.
  ///
  /// In en, this message translates to:
  /// **'cloud data'**
  String get resetScopeCloud;

  /// No description provided for @resetScopeAll.
  ///
  /// In en, this message translates to:
  /// **'all data, cloud sync, and your account'**
  String get resetScopeAll;

  /// No description provided for @resetEverything.
  ///
  /// In en, this message translates to:
  /// **'Reset Everything'**
  String get resetEverything;

  /// No description provided for @resettingApp.
  ///
  /// In en, this message translates to:
  /// **'Resetting app...'**
  String get resettingApp;

  /// No description provided for @appResetSuccess.
  ///
  /// In en, this message translates to:
  /// **'App reset successfully'**
  String get appResetSuccess;

  /// No description provided for @resetFailed.
  ///
  /// In en, this message translates to:
  /// **'Reset failed'**
  String get resetFailed;

  /// No description provided for @successAdded.
  ///
  /// In en, this message translates to:
  /// **'Added successfully'**
  String get successAdded;

  /// No description provided for @selectToday.
  ///
  /// In en, this message translates to:
  /// **'Select Today'**
  String get selectToday;

  /// No description provided for @selectTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Select Tomorrow'**
  String get selectTomorrow;

  /// No description provided for @addedManually.
  ///
  /// In en, this message translates to:
  /// **'Added Manually'**
  String get addedManually;

  /// No description provided for @unknownRecipe.
  ///
  /// In en, this message translates to:
  /// **'Unknown Recipe'**
  String get unknownRecipe;

  /// No description provided for @shoppingListEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your shopping list is empty'**
  String get shoppingListEmpty;

  /// No description provided for @shoppingListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add items or import from recipes'**
  String get shoppingListEmptyHint;

  /// No description provided for @settingsKitchenBuddyActive.
  ///
  /// In en, this message translates to:
  /// **'Your Kitchen Buddy is ready to cook!'**
  String get settingsKitchenBuddyActive;

  /// No description provided for @shoppingCheckAll.
  ///
  /// In en, this message translates to:
  /// **'Check All'**
  String get shoppingCheckAll;

  /// No description provided for @shoppingUncheckAll.
  ///
  /// In en, this message translates to:
  /// **'Uncheck All'**
  String get shoppingUncheckAll;

  /// No description provided for @shoppingManageLists.
  ///
  /// In en, this message translates to:
  /// **'Manage Lists'**
  String get shoppingManageLists;

  /// No description provided for @shoppingNewList.
  ///
  /// In en, this message translates to:
  /// **'New Shopping List'**
  String get shoppingNewList;

  /// No description provided for @shoppingListName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get shoppingListName;

  /// No description provided for @shoppingLists.
  ///
  /// In en, this message translates to:
  /// **'Shopping Lists'**
  String get shoppingLists;

  /// No description provided for @shoppingRenameList.
  ///
  /// In en, this message translates to:
  /// **'Rename List'**
  String get shoppingRenameList;

  /// No description provided for @shoppingDeleteList.
  ///
  /// In en, this message translates to:
  /// **'Delete List?'**
  String get shoppingDeleteList;

  /// No description provided for @categoryProduce.
  ///
  /// In en, this message translates to:
  /// **'Produce'**
  String get categoryProduce;

  /// No description provided for @categoryDairy.
  ///
  /// In en, this message translates to:
  /// **'Dairy'**
  String get categoryDairy;

  /// No description provided for @categoryMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get categoryMeat;

  /// No description provided for @categoryBakery.
  ///
  /// In en, this message translates to:
  /// **'Bakery'**
  String get categoryBakery;

  /// No description provided for @categoryFrozen.
  ///
  /// In en, this message translates to:
  /// **'Frozen'**
  String get categoryFrozen;

  /// No description provided for @categoryBeverages.
  ///
  /// In en, this message translates to:
  /// **'Beverages'**
  String get categoryBeverages;

  /// No description provided for @categoryPantry.
  ///
  /// In en, this message translates to:
  /// **'Pantry'**
  String get categoryPantry;

  /// No description provided for @categorySpices.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get categorySpices;

  /// No description provided for @categoryInternational.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get categoryInternational;

  /// No description provided for @categorySnacks.
  ///
  /// In en, this message translates to:
  /// **'Snacks'**
  String get categorySnacks;

  /// No description provided for @categoryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get categoryOther;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'from'**
  String get from;

  /// No description provided for @deleted.
  ///
  /// In en, this message translates to:
  /// **'deleted'**
  String get deleted;

  /// No description provided for @currently.
  ///
  /// In en, this message translates to:
  /// **'Currently in'**
  String get currently;

  /// No description provided for @autoDetect.
  ///
  /// In en, this message translates to:
  /// **'Auto-detect'**
  String get autoDetect;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @actionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get actionNew;

  /// No description provided for @actionCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get actionCreate;

  /// No description provided for @tagsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get tagsAdd;

  /// No description provided for @tagsSearchOrCreate.
  ///
  /// In en, this message translates to:
  /// **'Search or create tag...'**
  String get tagsSearchOrCreate;

  /// No description provided for @tagsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No matching tags found'**
  String get tagsNoResults;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get icon;

  /// No description provided for @nutritionTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get nutritionTitle;

  /// No description provided for @nutritionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No nutrition data'**
  String get nutritionEmpty;

  /// No description provided for @nutritionEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Edit this recipe and calculate nutrition from ingredients'**
  String get nutritionEmptyHint;

  /// No description provided for @scaled.
  ///
  /// In en, this message translates to:
  /// **'scaled'**
  String get scaled;

  /// No description provided for @nutritionCalculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate Nutrition'**
  String get nutritionCalculate;

  /// No description provided for @nutritionCalculating.
  ///
  /// In en, this message translates to:
  /// **'Calculating nutrition...'**
  String get nutritionCalculating;

  /// No description provided for @nutritionMatchingIngredients.
  ///
  /// In en, this message translates to:
  /// **'Matching ingredients to USDA database'**
  String get nutritionMatchingIngredients;

  /// No description provided for @nutritionCalculationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not calculate nutrition'**
  String get nutritionCalculationFailed;

  /// No description provided for @nutritionDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Nutrition values are estimates based on USDA data. Actual values may vary depending on specific products, preparation methods, and portion sizes.'**
  String get nutritionDisclaimer;

  /// No description provided for @nutritionPerServing.
  ///
  /// In en, this message translates to:
  /// **'Per Serving'**
  String get nutritionPerServing;

  /// No description provided for @nutritionServings.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{serving} other{servings}}'**
  String nutritionServings(int count);

  /// No description provided for @nutritionIngredientBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Breakdown'**
  String get nutritionIngredientBreakdown;

  /// No description provided for @nutritionIngredientsMatched.
  ///
  /// In en, this message translates to:
  /// **'Ingredients Matched'**
  String get nutritionIngredientsMatched;

  /// No description provided for @nutritionMatchedCount.
  ///
  /// In en, this message translates to:
  /// **'{matched} of {total} matched'**
  String nutritionMatchedCount(int matched, int total);

  /// No description provided for @nutritionUncertainCount.
  ///
  /// In en, this message translates to:
  /// **'{count} need review'**
  String nutritionUncertainCount(int count);

  /// No description provided for @nutritionUncertain.
  ///
  /// In en, this message translates to:
  /// **'verify match'**
  String get nutritionUncertain;

  /// No description provided for @nutritionNotFound.
  ///
  /// In en, this message translates to:
  /// **'No match found - tap to search'**
  String get nutritionNotFound;

  /// No description provided for @nutritionRecalculate.
  ///
  /// In en, this message translates to:
  /// **'Recalculate'**
  String get nutritionRecalculate;

  /// No description provided for @nutritionOverwriteTitle.
  ///
  /// In en, this message translates to:
  /// **'Overwrite Nutrition Data?'**
  String get nutritionOverwriteTitle;

  /// No description provided for @nutritionOverwriteMessage.
  ///
  /// In en, this message translates to:
  /// **'This recipe already has nutrition data. Do you want to recalculate and replace it with new values?'**
  String get nutritionOverwriteMessage;

  /// No description provided for @nutritionCalculated.
  ///
  /// In en, this message translates to:
  /// **'Nutrition calculated successfully'**
  String get nutritionCalculated;

  /// No description provided for @nutritionSave.
  ///
  /// In en, this message translates to:
  /// **'Save Nutrition'**
  String get nutritionSave;

  /// No description provided for @nutritionSelectFood.
  ///
  /// In en, this message translates to:
  /// **'Select USDA Food'**
  String get nutritionSelectFood;

  /// No description provided for @nutritionSearchFood.
  ///
  /// In en, this message translates to:
  /// **'Search foods...'**
  String get nutritionSearchFood;

  /// No description provided for @nutritionNoResults.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get nutritionNoResults;

  /// No description provided for @nutritionCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get nutritionCalories;

  /// No description provided for @nutritionProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get nutritionProtein;

  /// No description provided for @nutritionCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get nutritionCarbs;

  /// No description provided for @nutritionFat.
  ///
  /// In en, this message translates to:
  /// **'Total Fat'**
  String get nutritionFat;

  /// No description provided for @nutritionSaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Saturated Fat'**
  String get nutritionSaturatedFat;

  /// No description provided for @nutritionTransFat.
  ///
  /// In en, this message translates to:
  /// **'Trans Fat'**
  String get nutritionTransFat;

  /// No description provided for @nutritionFiber.
  ///
  /// In en, this message translates to:
  /// **'Dietary Fiber'**
  String get nutritionFiber;

  /// No description provided for @nutritionSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugars'**
  String get nutritionSugar;

  /// No description provided for @nutritionCholesterol.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get nutritionCholesterol;

  /// No description provided for @nutritionSodium.
  ///
  /// In en, this message translates to:
  /// **'Sodium'**
  String get nutritionSodium;

  /// No description provided for @nutritionPotassium.
  ///
  /// In en, this message translates to:
  /// **'Potassium'**
  String get nutritionPotassium;

  /// No description provided for @nutritionCalcium.
  ///
  /// In en, this message translates to:
  /// **'Calcium'**
  String get nutritionCalcium;

  /// No description provided for @nutritionIron.
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get nutritionIron;

  /// No description provided for @nutritionVitaminA.
  ///
  /// In en, this message translates to:
  /// **'Vitamin A'**
  String get nutritionVitaminA;

  /// No description provided for @nutritionVitaminC.
  ///
  /// In en, this message translates to:
  /// **'Vitamin C'**
  String get nutritionVitaminC;

  /// No description provided for @nutritionVitaminD.
  ///
  /// In en, this message translates to:
  /// **'Vitamin D'**
  String get nutritionVitaminD;

  /// No description provided for @layoutInfoText.
  ///
  /// In en, this message translates to:
  /// **'Nutrition data (if calculated) will appear in both layouts. Tabbed layout allows swiping between sections.'**
  String get layoutInfoText;

  /// No description provided for @settingsManageTagsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create and organize recipe tags'**
  String get settingsManageTagsSubtitle;

  /// No description provided for @nutritionTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get nutritionTotal;

  /// No description provided for @nutritionAutoCalculate.
  ///
  /// In en, this message translates to:
  /// **'Auto-Calculate'**
  String get nutritionAutoCalculate;

  /// No description provided for @nutritionManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get nutritionManualEntry;

  /// No description provided for @nutritionManualEntryTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter Known Values'**
  String get nutritionManualEntryTitle;

  /// No description provided for @nutritionManualEntryDescription.
  ///
  /// In en, this message translates to:
  /// **'If you know the exact nutrition values (from packaging, website, etc.), enter them here.'**
  String get nutritionManualEntryDescription;

  /// No description provided for @nutritionMainNutrients.
  ///
  /// In en, this message translates to:
  /// **'Main Nutrients'**
  String get nutritionMainNutrients;

  /// No description provided for @nutritionOtherNutrients.
  ///
  /// In en, this message translates to:
  /// **'Other Nutrients'**
  String get nutritionOtherNutrients;

  /// No description provided for @nutritionEnterAtLeastOne.
  ///
  /// In en, this message translates to:
  /// **'Enter at least calories or one macro nutrient'**
  String get nutritionEnterAtLeastOne;

  /// No description provided for @nutritionHowToFix.
  ///
  /// In en, this message translates to:
  /// **'How to fix'**
  String get nutritionHowToFix;

  /// No description provided for @nutritionHowToImproveAccuracy.
  ///
  /// In en, this message translates to:
  /// **'How to Improve Accuracy'**
  String get nutritionHowToImproveAccuracy;

  /// No description provided for @nutritionEditIngredient.
  ///
  /// In en, this message translates to:
  /// **'Edit Ingredient'**
  String get nutritionEditIngredient;

  /// No description provided for @nutritionSearchUsda.
  ///
  /// In en, this message translates to:
  /// **'Search USDA'**
  String get nutritionSearchUsda;

  /// No description provided for @nutritionEnterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get nutritionEnterManually;

  /// No description provided for @nutritionManualIngredientHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the nutrition values for this ingredient amount. Check the package label or a nutrition database.'**
  String get nutritionManualIngredientHint;

  /// No description provided for @nutritionApplyManual.
  ///
  /// In en, this message translates to:
  /// **'Apply Manual Values'**
  String get nutritionApplyManual;

  /// No description provided for @nutritionTotalRecipe.
  ///
  /// In en, this message translates to:
  /// **'Total Recipe Nutrition'**
  String get nutritionTotalRecipe;

  /// No description provided for @nutritionMatchRate.
  ///
  /// In en, this message translates to:
  /// **'Match Rate'**
  String get nutritionMatchRate;

  /// No description provided for @allergySettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allergy Settings'**
  String get allergySettingsTitle;

  /// No description provided for @allergyInfoText.
  ///
  /// In en, this message translates to:
  /// **'Select your allergens below. Recipe Spellbook will warn you when recipes contain ingredients you\'re allergic to.'**
  String get allergyInfoText;

  /// No description provided for @allergySelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} allergens selected'**
  String allergySelectedCount(int count);

  /// No description provided for @allergySelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get allergySelectAll;

  /// No description provided for @allergyClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get allergyClearAll;

  /// No description provided for @allergyMajorTitle.
  ///
  /// In en, this message translates to:
  /// **'Major Allergens'**
  String get allergyMajorTitle;

  /// No description provided for @allergyMajorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'FDA-recognized major food allergens'**
  String get allergyMajorSubtitle;

  /// No description provided for @allergyAdditionalTitle.
  ///
  /// In en, this message translates to:
  /// **'Other allergens'**
  String get allergyAdditionalTitle;

  /// No description provided for @allergyAdditionalSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Other common food sensitivities'**
  String get allergyAdditionalSubtitle;

  /// No description provided for @allergyWillWarn.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be warned about this allergen'**
  String get allergyWillWarn;

  /// No description provided for @allergyWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Allergy Warning'**
  String get allergyWarningTitle;

  /// No description provided for @allergyWarningTitlePossible.
  ///
  /// In en, this message translates to:
  /// **'⚠️ Possible Allergens'**
  String get allergyWarningTitlePossible;

  /// No description provided for @allergyContains.
  ///
  /// In en, this message translates to:
  /// **'Contains:'**
  String get allergyContains;

  /// No description provided for @allergyMayContain.
  ///
  /// In en, this message translates to:
  /// **'May contain:'**
  String get allergyMayContain;

  /// No description provided for @allergyContainsAllergens.
  ///
  /// In en, this message translates to:
  /// **'Contains allergens'**
  String get allergyContainsAllergens;

  /// No description provided for @allergyManageSettings.
  ///
  /// In en, this message translates to:
  /// **'Manage allergy settings'**
  String get allergyManageSettings;

  /// No description provided for @allergyDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Allergen Details'**
  String get allergyDetailsTitle;

  /// No description provided for @settingsAllergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get settingsAllergies;

  /// No description provided for @settingsAllergiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Set up allergen warnings'**
  String get settingsAllergiesSubtitle;

  /// No description provided for @allergenMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk/Dairy'**
  String get allergenMilk;

  /// No description provided for @allergenEggs.
  ///
  /// In en, this message translates to:
  /// **'Eggs'**
  String get allergenEggs;

  /// No description provided for @allergenFish.
  ///
  /// In en, this message translates to:
  /// **'Fish'**
  String get allergenFish;

  /// No description provided for @allergenShellfish.
  ///
  /// In en, this message translates to:
  /// **'Shellfish'**
  String get allergenShellfish;

  /// No description provided for @allergenTreeNuts.
  ///
  /// In en, this message translates to:
  /// **'Tree Nuts'**
  String get allergenTreeNuts;

  /// No description provided for @allergenPeanuts.
  ///
  /// In en, this message translates to:
  /// **'Peanuts'**
  String get allergenPeanuts;

  /// No description provided for @allergenWheat.
  ///
  /// In en, this message translates to:
  /// **'Wheat/Gluten'**
  String get allergenWheat;

  /// No description provided for @allergenSoy.
  ///
  /// In en, this message translates to:
  /// **'Soy'**
  String get allergenSoy;

  /// No description provided for @allergenSesame.
  ///
  /// In en, this message translates to:
  /// **'Sesame'**
  String get allergenSesame;

  /// No description provided for @allergenMustard.
  ///
  /// In en, this message translates to:
  /// **'Mustard'**
  String get allergenMustard;

  /// No description provided for @allergenCelery.
  ///
  /// In en, this message translates to:
  /// **'Celery'**
  String get allergenCelery;

  /// No description provided for @allergenLupin.
  ///
  /// In en, this message translates to:
  /// **'Lupin'**
  String get allergenLupin;

  /// No description provided for @allergenMollusks.
  ///
  /// In en, this message translates to:
  /// **'Mollusks'**
  String get allergenMollusks;

  /// No description provided for @allergenSulfites.
  ///
  /// In en, this message translates to:
  /// **'Sulfites'**
  String get allergenSulfites;

  /// No description provided for @allergenCorn.
  ///
  /// In en, this message translates to:
  /// **'Corn'**
  String get allergenCorn;

  /// No description provided for @allergenNightshades.
  ///
  /// In en, this message translates to:
  /// **'Nightshades'**
  String get allergenNightshades;

  /// No description provided for @nutritionCopyFromAuto.
  ///
  /// In en, this message translates to:
  /// **'Copy from Auto-Calculate'**
  String get nutritionCopyFromAuto;

  /// No description provided for @nutritionEstimatedDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Values are estimated based on USDA data'**
  String get nutritionEstimatedDisclaimer;

  /// No description provided for @actionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Do you want to save them?'**
  String get unsavedChangesMessage;

  /// No description provided for @tagsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No Tags Yet'**
  String get tagsEmptyTitle;

  /// No description provided for @tagsEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Create tags to organize your recipes by dietary needs, meal type, and more.'**
  String get tagsEmptySubtitle;

  /// No description provided for @tagsLoadDefaults.
  ///
  /// In en, this message translates to:
  /// **'Load Default Tags'**
  String get tagsLoadDefaults;

  /// No description provided for @tagsAddNew.
  ///
  /// In en, this message translates to:
  /// **'Add Tag'**
  String get tagsAddNew;

  /// No description provided for @tagsEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit Tag'**
  String get tagsEdit;

  /// No description provided for @tagsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete Tag'**
  String get tagsDelete;

  /// No description provided for @tagsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String tagsDeleteConfirm(String name);

  /// No description provided for @tagsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Tag Name'**
  String get tagsNameLabel;

  /// No description provided for @tagsIconLabel.
  ///
  /// In en, this message translates to:
  /// **'Icon (emoji)'**
  String get tagsIconLabel;

  /// No description provided for @tagsColorLabel.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get tagsColorLabel;

  /// No description provided for @settingsKitchenBuddyEnabled.
  ///
  /// In en, this message translates to:
  /// **'Earn coins and dress up your buddy!'**
  String get settingsKitchenBuddyEnabled;

  /// No description provided for @settingsRecipeLayoutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize how recipes are displayed'**
  String get settingsRecipeLayoutSubtitle;

  /// No description provided for @shareLink.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get shareLink;

  /// No description provided for @shareDocument.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get shareDocument;

  /// No description provided for @sharePrint.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get sharePrint;

  /// No description provided for @shareLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Share a link that others can use to view this recipe.'**
  String get shareLinkDescription;

  /// No description provided for @shareLinkNote.
  ///
  /// In en, this message translates to:
  /// **'Recipients need the Recipe Spellbook app or can view on web.'**
  String get shareLinkNote;

  /// No description provided for @shareCreatingDocument.
  ///
  /// In en, this message translates to:
  /// **'Creating document...'**
  String get shareCreatingDocument;

  /// No description provided for @editLayoutTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Layout'**
  String get editLayoutTitle;

  /// No description provided for @editLayoutStacked.
  ///
  /// In en, this message translates to:
  /// **'Stacked'**
  String get editLayoutStacked;

  /// No description provided for @editLayoutTabbed.
  ///
  /// In en, this message translates to:
  /// **'Tabbed'**
  String get editLayoutTabbed;

  /// No description provided for @editLayoutStackedDesc.
  ///
  /// In en, this message translates to:
  /// **'All sections in one scrollable view'**
  String get editLayoutStackedDesc;

  /// No description provided for @editLayoutTabbedDesc.
  ///
  /// In en, this message translates to:
  /// **'Separate tabs for details, ingredients, instructions'**
  String get editLayoutTabbedDesc;

  /// No description provided for @tabDetails.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get tabDetails;

  /// No description provided for @tabIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get tabIngredients;

  /// No description provided for @tabInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get tabInstructions;

  /// No description provided for @stepImageAdd.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get stepImageAdd;

  /// No description provided for @stepImageChange.
  ///
  /// In en, this message translates to:
  /// **'Change Image'**
  String get stepImageChange;

  /// No description provided for @stepImageRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove Image'**
  String get stepImageRemove;

  /// No description provided for @stepTimer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get stepTimer;

  /// No description provided for @stepTimerMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String stepTimerMinutes(int minutes);

  /// No description provided for @recipeAddToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Add to Cookbook'**
  String get recipeAddToCookbook;

  /// No description provided for @recipeMoveToTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to Trash'**
  String get recipeMoveToTrash;

  /// No description provided for @tagsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tags'**
  String get tagsEmpty;

  /// No description provided for @nutritionPerServingLabel.
  ///
  /// In en, this message translates to:
  /// **'Per Serving'**
  String get nutritionPerServingLabel;

  /// No description provided for @nutritionTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Recipe'**
  String get nutritionTotalLabel;

  /// No description provided for @trendingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Trending recipes'**
  String get trendingRecipes;

  /// No description provided for @addShortcut.
  ///
  /// In en, this message translates to:
  /// **'Add the Recipe Spellbook shortcut'**
  String get addShortcut;

  /// No description provided for @addShortcutSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import recipes with one tap'**
  String get addShortcutSubtitle;

  /// No description provided for @importGuides.
  ///
  /// In en, this message translates to:
  /// **'Read our import guides'**
  String get importGuides;

  /// No description provided for @useOnDesktop.
  ///
  /// In en, this message translates to:
  /// **'Use Recipe Spellbook on desktop'**
  String get useOnDesktop;

  /// No description provided for @inviteFriends.
  ///
  /// In en, this message translates to:
  /// **'Invite friends'**
  String get inviteFriends;

  /// No description provided for @inviteFriendsTitle.
  ///
  /// In en, this message translates to:
  /// **'Share Recipe Spellbook'**
  String get inviteFriendsTitle;

  /// No description provided for @inviteFriendsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends and family to start cooking together!'**
  String get inviteFriendsSubtitle;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @maybeLater.
  ///
  /// In en, this message translates to:
  /// **'Maybe later'**
  String get maybeLater;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @upgradeToPremium.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Premium'**
  String get upgradeToPremium;

  /// No description provided for @premiumSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock sync, unlimited recipes & more'**
  String get premiumSubtitle;

  /// No description provided for @leaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get leaderboards;

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @cookingStats.
  ///
  /// In en, this message translates to:
  /// **'Cooking Stats'**
  String get cookingStats;

  /// No description provided for @stepByStepGuides.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step guides'**
  String get stepByStepGuides;

  /// No description provided for @importGuidesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Learn how to import recipes from your favorite apps and websites'**
  String get importGuidesSubtitle;

  /// No description provided for @importFromOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Import from other apps'**
  String get importFromOtherApps;

  /// No description provided for @orderOnline.
  ///
  /// In en, this message translates to:
  /// **'Order online'**
  String get orderOnline;

  /// No description provided for @helpTitle.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpTitle;

  /// No description provided for @navMenu.
  ///
  /// In en, this message translates to:
  /// **'Menu'**
  String get navMenu;

  /// No description provided for @mealPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'My Meal Plan'**
  String get mealPlanTitle;

  /// No description provided for @noRecipesYet.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet'**
  String get noRecipesYet;

  /// No description provided for @breakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get breakfast;

  /// No description provided for @lunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get lunch;

  /// No description provided for @dinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get dinner;

  /// No description provided for @snack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get snack;

  /// No description provided for @allergenGluten.
  ///
  /// In en, this message translates to:
  /// **'Gluten'**
  String get allergenGluten;

  /// No description provided for @allergenChocolate.
  ///
  /// In en, this message translates to:
  /// **'Chocolate & Cocoa'**
  String get allergenChocolate;

  /// No description provided for @allergenCaffeine.
  ///
  /// In en, this message translates to:
  /// **'Caffeine'**
  String get allergenCaffeine;

  /// No description provided for @allergenAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Alcohol'**
  String get allergenAlcohol;

  /// No description provided for @allergenCitrus.
  ///
  /// In en, this message translates to:
  /// **'Citrus'**
  String get allergenCitrus;

  /// No description provided for @allergenStoneFruits.
  ///
  /// In en, this message translates to:
  /// **'Stone Fruits'**
  String get allergenStoneFruits;

  /// No description provided for @allergenCoconut.
  ///
  /// In en, this message translates to:
  /// **'Coconut'**
  String get allergenCoconut;

  /// No description provided for @allergenGarlic.
  ///
  /// In en, this message translates to:
  /// **'Garlic'**
  String get allergenGarlic;

  /// No description provided for @allergenOnion.
  ///
  /// In en, this message translates to:
  /// **'Onion'**
  String get allergenOnion;

  /// No description provided for @allergenMushrooms.
  ///
  /// In en, this message translates to:
  /// **'Mushrooms'**
  String get allergenMushrooms;

  /// No description provided for @allergenAvocado.
  ///
  /// In en, this message translates to:
  /// **'Avocado'**
  String get allergenAvocado;

  /// No description provided for @allergenBanana.
  ///
  /// In en, this message translates to:
  /// **'Banana'**
  String get allergenBanana;

  /// No description provided for @allergenKiwi.
  ///
  /// In en, this message translates to:
  /// **'Kiwi'**
  String get allergenKiwi;

  /// No description provided for @allergenLatexFoods.
  ///
  /// In en, this message translates to:
  /// **'Latex Cross-Reactive'**
  String get allergenLatexFoods;

  /// No description provided for @allergenFodmap.
  ///
  /// In en, this message translates to:
  /// **'High FODMAP'**
  String get allergenFodmap;

  /// No description provided for @allergenHistamine.
  ///
  /// In en, this message translates to:
  /// **'High Histamine'**
  String get allergenHistamine;

  /// No description provided for @allergenSalicylates.
  ///
  /// In en, this message translates to:
  /// **'Salicylates'**
  String get allergenSalicylates;

  /// No description provided for @allergenMsg.
  ///
  /// In en, this message translates to:
  /// **'MSG'**
  String get allergenMsg;

  /// No description provided for @allergenRedMeat.
  ///
  /// In en, this message translates to:
  /// **'Red Meat (Alpha-gal)'**
  String get allergenRedMeat;

  /// No description provided for @allergenGelatin.
  ///
  /// In en, this message translates to:
  /// **'Gelatin'**
  String get allergenGelatin;

  /// No description provided for @allergyWarningContains.
  ///
  /// In en, this message translates to:
  /// **'May contain:'**
  String get allergyWarningContains;

  /// No description provided for @allergyDismissForRecipe.
  ///
  /// In en, this message translates to:
  /// **'Dismiss for this recipe'**
  String get allergyDismissForRecipe;

  /// No description provided for @allergyDismissUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get allergyDismissUndo;

  /// No description provided for @allergyWarningDismissed.
  ///
  /// In en, this message translates to:
  /// **'Warning dismissed for this recipe'**
  String get allergyWarningDismissed;

  /// No description provided for @scaleCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get scaleCustom;

  /// No description provided for @scaleCustomTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Scale'**
  String get scaleCustomTitle;

  /// No description provided for @scaleCustomHint.
  ///
  /// In en, this message translates to:
  /// **'Enter any number (e.g., 0.75 for 3/4, 2.5 for 2½)'**
  String get scaleCustomHint;

  /// No description provided for @scaleApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get scaleApply;

  /// No description provided for @addStep.
  ///
  /// In en, this message translates to:
  /// **'Add step'**
  String get addStep;

  /// No description provided for @noInstructionsYet.
  ///
  /// In en, this message translates to:
  /// **'No instructions yet'**
  String get noInstructionsYet;

  /// No description provided for @addFirstStep.
  ///
  /// In en, this message translates to:
  /// **'Add first step'**
  String get addFirstStep;

  /// No description provided for @enterInstruction.
  ///
  /// In en, this message translates to:
  /// **'Enter instruction...'**
  String get enterInstruction;

  /// No description provided for @addStepImage.
  ///
  /// In en, this message translates to:
  /// **'Add step image'**
  String get addStepImage;

  /// No description provided for @removeStep.
  ///
  /// In en, this message translates to:
  /// **'Remove step'**
  String get removeStep;

  /// No description provided for @plannerNoMeals.
  ///
  /// In en, this message translates to:
  /// **'No meals planned'**
  String get plannerNoMeals;

  /// No description provided for @plannerAddMealHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a meal for this day'**
  String get plannerAddMealHint;

  /// No description provided for @plannerMealAdded.
  ///
  /// In en, this message translates to:
  /// **'{recipe} added to {mealType}'**
  String plannerMealAdded(String recipe, String mealType);

  /// No description provided for @plannerShareMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Share meal plan'**
  String get plannerShareMealPlan;

  /// No description provided for @plannerAddWeekToShopping.
  ///
  /// In en, this message translates to:
  /// **'Add week to shopping list'**
  String get plannerAddWeekToShopping;

  /// No description provided for @plannerClearWeek.
  ///
  /// In en, this message translates to:
  /// **'Clear this week'**
  String get plannerClearWeek;

  /// No description provided for @plannerClearWeekConfirm.
  ///
  /// In en, this message translates to:
  /// **'This will remove all meals planned for this week. This cannot be undone.'**
  String get plannerClearWeekConfirm;

  /// No description provided for @plannerWeekCleared.
  ///
  /// In en, this message translates to:
  /// **'Week cleared'**
  String get plannerWeekCleared;

  /// No description provided for @plannerGoToToday.
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get plannerGoToToday;

  /// No description provided for @plannerAddAnother.
  ///
  /// In en, this message translates to:
  /// **'Add another meal'**
  String get plannerAddAnother;

  /// No description provided for @plannerSearchRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search recipes...'**
  String get plannerSearchRecipes;

  /// No description provided for @mealTypeBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealTypeBreakfast;

  /// No description provided for @mealTypeLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealTypeLunch;

  /// No description provided for @mealTypeDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealTypeDinner;

  /// No description provided for @mealTypeSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealTypeSnack;

  /// No description provided for @shoppingItems.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}}'**
  String shoppingItems(int count);

  /// No description provided for @shoppingBySection.
  ///
  /// In en, this message translates to:
  /// **'By Section'**
  String get shoppingBySection;

  /// No description provided for @shoppingByRecipe.
  ///
  /// In en, this message translates to:
  /// **'By Recipe'**
  String get shoppingByRecipe;

  /// No description provided for @shoppingUngrouped.
  ///
  /// In en, this message translates to:
  /// **'Ungrouped'**
  String get shoppingUngrouped;

  /// No description provided for @shoppingOrderOnline.
  ///
  /// In en, this message translates to:
  /// **'Order online'**
  String get shoppingOrderOnline;

  /// No description provided for @shoppingEditItem.
  ///
  /// In en, this message translates to:
  /// **'Edit Item'**
  String get shoppingEditItem;

  /// No description provided for @shoppingItemName.
  ///
  /// In en, this message translates to:
  /// **'Item name'**
  String get shoppingItemName;

  /// No description provided for @shoppingSelectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select category'**
  String get shoppingSelectCategory;

  /// No description provided for @shoppingAddedManually.
  ///
  /// In en, this message translates to:
  /// **'Added manually'**
  String get shoppingAddedManually;

  /// No description provided for @shoppingEmptyList.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get shoppingEmptyList;

  /// No description provided for @shoppingEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add items or add ingredients from your recipes'**
  String get shoppingEmptyHint;

  /// No description provided for @shoppingAddHint.
  ///
  /// In en, this message translates to:
  /// **'Press Enter or tap send to add, then type the next item'**
  String get shoppingAddHint;

  /// No description provided for @categoryDeli.
  ///
  /// In en, this message translates to:
  /// **'Deli'**
  String get categoryDeli;

  /// No description provided for @categoryBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast & Cereal'**
  String get categoryBreakfast;

  /// No description provided for @categoryCanned.
  ///
  /// In en, this message translates to:
  /// **'Canned Goods & Soups'**
  String get categoryCanned;

  /// No description provided for @categoryCondiments.
  ///
  /// In en, this message translates to:
  /// **'Condiments, Sauces & Spices'**
  String get categoryCondiments;

  /// No description provided for @categoryAlcohol.
  ///
  /// In en, this message translates to:
  /// **'Beer, Wine & Spirits'**
  String get categoryAlcohol;

  /// No description provided for @categoryBaby.
  ///
  /// In en, this message translates to:
  /// **'Baby'**
  String get categoryBaby;

  /// No description provided for @categoryBeauty.
  ///
  /// In en, this message translates to:
  /// **'Beauty & Personal Care'**
  String get categoryBeauty;

  /// No description provided for @categoryHousehold.
  ///
  /// In en, this message translates to:
  /// **'Housewares'**
  String get categoryHousehold;

  /// No description provided for @categoryPet.
  ///
  /// In en, this message translates to:
  /// **'Pet'**
  String get categoryPet;

  /// No description provided for @importFromPlatform.
  ///
  /// In en, this message translates to:
  /// **'Import from {platform}'**
  String importFromPlatform(String platform);

  /// No description provided for @importFromApp.
  ///
  /// In en, this message translates to:
  /// **'Import from {app}'**
  String importFromApp(String app);

  /// No description provided for @helpAddingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Adding Recipes'**
  String get helpAddingRecipes;

  /// No description provided for @helpAddingRecipesDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the + button in any cookbook to add a recipe. You can import from URLs, take photos, or enter manually.'**
  String get helpAddingRecipesDesc;

  /// No description provided for @helpImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing from Apps'**
  String get helpImporting;

  /// No description provided for @helpImportingDesc.
  ///
  /// In en, this message translates to:
  /// **'Share a recipe from Instagram, TikTok, or any website directly to Recipe Spellbook.'**
  String get helpImportingDesc;

  /// No description provided for @helpMealPlanning.
  ///
  /// In en, this message translates to:
  /// **'Meal Planning'**
  String get helpMealPlanning;

  /// No description provided for @helpMealPlanningDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap the Meal Plan tab to plan your meals for the week. Tap + on any day to add recipes.'**
  String get helpMealPlanningDesc;

  /// No description provided for @helpShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping Lists'**
  String get helpShopping;

  /// No description provided for @helpShoppingDesc.
  ///
  /// In en, this message translates to:
  /// **'Add ingredients from recipes to your shopping list. Items are organized by store section.'**
  String get helpShoppingDesc;

  /// No description provided for @helpSyncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing'**
  String get helpSyncing;

  /// No description provided for @helpSyncingDesc.
  ///
  /// In en, this message translates to:
  /// **'With Premium, your recipes, cookbooks and photos sync automatically across all your devices.'**
  String get helpSyncingDesc;

  /// No description provided for @helpContactUs.
  ///
  /// In en, this message translates to:
  /// **'Contact Us'**
  String get helpContactUs;

  /// No description provided for @helpContactUsDesc.
  ///
  /// In en, this message translates to:
  /// **'Have questions or feedback? Email us at support@recipespellbook.app'**
  String get helpContactUsDesc;

  /// No description provided for @navCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get navCommunity;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @navComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get navComingSoon;

  /// No description provided for @keyCtrl.
  ///
  /// In en, this message translates to:
  /// **'Ctrl'**
  String get keyCtrl;

  /// No description provided for @keyShift.
  ///
  /// In en, this message translates to:
  /// **'Shift'**
  String get keyShift;

  /// No description provided for @keyAlt.
  ///
  /// In en, this message translates to:
  /// **'Alt'**
  String get keyAlt;

  /// No description provided for @keyEsc.
  ///
  /// In en, this message translates to:
  /// **'Esc'**
  String get keyEsc;

  /// No description provided for @keyEnter.
  ///
  /// In en, this message translates to:
  /// **'Enter'**
  String get keyEnter;

  /// No description provided for @keyDelete.
  ///
  /// In en, this message translates to:
  /// **'Del'**
  String get keyDelete;

  /// No description provided for @keySpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get keySpace;

  /// No description provided for @sidebarLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get sidebarLibrary;

  /// No description provided for @sidebarPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get sidebarPlan;

  /// No description provided for @sidebarDiscover.
  ///
  /// In en, this message translates to:
  /// **'Discover'**
  String get sidebarDiscover;

  /// No description provided for @sidebarAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'All recipes'**
  String get sidebarAllRecipes;

  /// No description provided for @sidebarCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse sidebar'**
  String get sidebarCollapse;

  /// No description provided for @sidebarExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand sidebar'**
  String get sidebarExpand;

  /// No description provided for @sidebarSwitchCookbook.
  ///
  /// In en, this message translates to:
  /// **'Switch cookbook'**
  String get sidebarSwitchCookbook;

  /// No description provided for @sidebarManageCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Manage cookbooks'**
  String get sidebarManageCookbooks;

  /// No description provided for @sidebarSignInToSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync'**
  String get sidebarSignInToSync;

  /// No description provided for @syncStatusJustNow.
  ///
  /// In en, this message translates to:
  /// **'Synced just now'**
  String get syncStatusJustNow;

  /// No description provided for @syncStatusMinutes.
  ///
  /// In en, this message translates to:
  /// **'Synced {minutes} min ago'**
  String syncStatusMinutes(int minutes);

  /// No description provided for @syncStatusHours.
  ///
  /// In en, this message translates to:
  /// **'Synced {hours} h ago'**
  String syncStatusHours(int hours);

  /// No description provided for @syncStatusLocal.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get syncStatusLocal;

  /// No description provided for @paletteHint.
  ///
  /// In en, this message translates to:
  /// **'Search recipes and commands…'**
  String get paletteHint;

  /// No description provided for @paletteSectionRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get paletteSectionRecent;

  /// No description provided for @paletteSectionGoTo.
  ///
  /// In en, this message translates to:
  /// **'Go to'**
  String get paletteSectionGoTo;

  /// No description provided for @paletteSectionActions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get paletteSectionActions;

  /// No description provided for @paletteSectionRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get paletteSectionRecipes;

  /// No description provided for @paletteImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From a link, photo, or file'**
  String get paletteImportSubtitle;

  /// No description provided for @paletteAdvancedSearch.
  ///
  /// In en, this message translates to:
  /// **'Search with filters'**
  String get paletteAdvancedSearch;

  /// No description provided for @paletteToggleTheme.
  ///
  /// In en, this message translates to:
  /// **'Toggle light / dark'**
  String get paletteToggleTheme;

  /// No description provided for @paletteAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get paletteAppearance;

  /// No description provided for @paletteSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all recipes for “{query}”'**
  String paletteSearchAll(String query);

  /// No description provided for @paletteNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get paletteNoMatches;

  /// No description provided for @paletteNavigateHint.
  ///
  /// In en, this message translates to:
  /// **'Navigate'**
  String get paletteNavigateHint;

  /// No description provided for @paletteOpenHint.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get paletteOpenHint;

  /// No description provided for @shortcutsTitle.
  ///
  /// In en, this message translates to:
  /// **'Keyboard shortcuts'**
  String get shortcutsTitle;

  /// No description provided for @shortcutsGeneral.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get shortcutsGeneral;

  /// No description provided for @shortcutsNavigation.
  ///
  /// In en, this message translates to:
  /// **'Navigation'**
  String get shortcutsNavigation;

  /// No description provided for @shortcutsRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get shortcutsRecipes;

  /// No description provided for @shortcutsShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping'**
  String get shortcutsShopping;

  /// No description provided for @shortcutsEditor.
  ///
  /// In en, this message translates to:
  /// **'Editor'**
  String get shortcutsEditor;

  /// No description provided for @shortcutCommandPalette.
  ///
  /// In en, this message translates to:
  /// **'Command palette'**
  String get shortcutCommandPalette;

  /// No description provided for @shortcutNewRecipe.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get shortcutNewRecipe;

  /// No description provided for @shortcutToggleSidebar.
  ///
  /// In en, this message translates to:
  /// **'Toggle sidebar'**
  String get shortcutToggleSidebar;

  /// No description provided for @shortcutGoBack.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get shortcutGoBack;

  /// No description provided for @shortcutDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get shortcutDismiss;

  /// No description provided for @shortcutMoveSelection.
  ///
  /// In en, this message translates to:
  /// **'Move selection'**
  String get shortcutMoveSelection;

  /// No description provided for @shortcutOpenRecipe.
  ///
  /// In en, this message translates to:
  /// **'Open recipe'**
  String get shortcutOpenRecipe;

  /// No description provided for @shortcutAddToSelection.
  ///
  /// In en, this message translates to:
  /// **'Add to selection'**
  String get shortcutAddToSelection;

  /// No description provided for @shortcutRangeSelect.
  ///
  /// In en, this message translates to:
  /// **'Select a range'**
  String get shortcutRangeSelect;

  /// No description provided for @shortcutClick.
  ///
  /// In en, this message translates to:
  /// **'Click'**
  String get shortcutClick;

  /// No description provided for @shortcutTrash.
  ///
  /// In en, this message translates to:
  /// **'Move to trash'**
  String get shortcutTrash;

  /// No description provided for @shortcutAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get shortcutAddItem;

  /// No description provided for @shortcutToggleItem.
  ///
  /// In en, this message translates to:
  /// **'Check off item'**
  String get shortcutToggleItem;

  /// No description provided for @shortcutSaveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Save recipe'**
  String get shortcutSaveRecipe;

  /// No description provided for @windowMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get windowMinimize;

  /// No description provided for @windowMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get windowMaximize;

  /// No description provided for @windowRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get windowRestore;

  /// No description provided for @windowClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get windowClose;

  /// No description provided for @selectionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectionCount(int count);

  /// No description provided for @selectionClear.
  ///
  /// In en, this message translates to:
  /// **'Clear selection'**
  String get selectionClear;

  /// No description provided for @selectAction.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectAction;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGreetingEvening;

  /// No description provided for @homeNextSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get homeNextSevenDays;

  /// No description provided for @homeOpenList.
  ///
  /// In en, this message translates to:
  /// **'Open list'**
  String get homeOpenList;

  /// No description provided for @homeAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up'**
  String get homeAllCaughtUp;

  /// No description provided for @homeToBuy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to buy} other{{count} items to buy}}'**
  String homeToBuy(int count);

  /// No description provided for @homeAndMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String homeAndMore(int count);

  /// No description provided for @homeNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned'**
  String get homeNothingPlanned;

  /// No description provided for @homePlanAMeal.
  ///
  /// In en, this message translates to:
  /// **'Plan a meal'**
  String get homePlanAMeal;

  /// No description provided for @homeJumpBackIn.
  ///
  /// In en, this message translates to:
  /// **'Jump back in'**
  String get homeJumpBackIn;

  /// No description provided for @shoppingAddNamed.
  ///
  /// In en, this message translates to:
  /// **'Add “{name}”'**
  String shoppingAddNamed(String name);

  /// No description provided for @shoppingUncheck.
  ///
  /// In en, this message translates to:
  /// **'Put back on the list'**
  String get shoppingUncheck;

  /// No description provided for @cookbooksCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cookbook} other{{count} cookbooks}}'**
  String cookbooksCount(int count);

  /// No description provided for @detailChooseRecipe.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe'**
  String get detailChooseRecipe;

  /// No description provided for @detailChooseRecipeHint.
  ///
  /// In en, this message translates to:
  /// **'Pick one from the list to read it here.'**
  String get detailChooseRecipeHint;

  /// No description provided for @mealPlanButton.
  ///
  /// In en, this message translates to:
  /// **'Meal Plan'**
  String get mealPlanButton;

  /// No description provided for @groceriesButton.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get groceriesButton;

  /// No description provided for @shareButton.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareButton;

  /// No description provided for @scaleRecipeButton.
  ///
  /// In en, this message translates to:
  /// **'Scale'**
  String get scaleRecipeButton;

  /// No description provided for @convertUnitsButton.
  ///
  /// In en, this message translates to:
  /// **'Convert'**
  String get convertUnitsButton;

  /// No description provided for @allergyDismissTooltip.
  ///
  /// In en, this message translates to:
  /// **'Dismiss warning'**
  String get allergyDismissTooltip;

  /// No description provided for @allergyDisablePrompt.
  ///
  /// In en, this message translates to:
  /// **'Disable this warning permanently for this recipe?'**
  String get allergyDisablePrompt;

  /// No description provided for @allergyDisabledForRecipe.
  ///
  /// In en, this message translates to:
  /// **'Warning disabled for this recipe'**
  String get allergyDisabledForRecipe;

  /// No description provided for @allergyRestoreWarnings.
  ///
  /// In en, this message translates to:
  /// **'Restore warnings'**
  String get allergyRestoreWarnings;

  /// No description provided for @recipeDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Recipe duplicated'**
  String get recipeDuplicated;

  /// No description provided for @recipeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Recipe deleted'**
  String get recipeDeleted;

  /// No description provided for @deleteRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Recipe'**
  String get deleteRecipeTitle;

  /// No description provided for @deleteRecipeConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this recipe? It will be moved to trash.'**
  String get deleteRecipeConfirm;

  /// No description provided for @addToShoppingListTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Shopping List'**
  String get addToShoppingListTitle;

  /// No description provided for @viewList.
  ///
  /// In en, this message translates to:
  /// **'View List'**
  String get viewList;

  /// No description provided for @selectItems.
  ///
  /// In en, this message translates to:
  /// **'Select items'**
  String get selectItems;

  /// No description provided for @addToListCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count} items'**
  String addToListCount(int count);

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restore;

  /// No description provided for @unselectAll.
  ///
  /// In en, this message translates to:
  /// **'Unselect All'**
  String get unselectAll;

  /// No description provided for @deleteStep.
  ///
  /// In en, this message translates to:
  /// **'Delete Step'**
  String get deleteStep;

  /// No description provided for @deleteSteps.
  ///
  /// In en, this message translates to:
  /// **'Delete Steps'**
  String get deleteSteps;

  /// No description provided for @deleteStepConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this step?'**
  String get deleteStepConfirm;

  /// No description provided for @deleteStepsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} steps?'**
  String deleteStepsConfirm(int count);

  /// No description provided for @stepSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String stepSelected(int count);

  /// No description provided for @selectAllSteps.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get selectAllSteps;

  /// No description provided for @gradientBased.
  ///
  /// In en, this message translates to:
  /// **'Gradient-Based'**
  String get gradientBased;

  /// No description provided for @gradientBasedDescription.
  ///
  /// In en, this message translates to:
  /// **'Color gradient based on your theme'**
  String get gradientBasedDescription;

  /// No description provided for @startCooking.
  ///
  /// In en, this message translates to:
  /// **'Start Cooking'**
  String get startCooking;

  /// No description provided for @fontSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get fontSizeLabel;

  /// Shown when Kroger did not let the person sign in
  ///
  /// In en, this message translates to:
  /// **'Kroger login was denied.'**
  String get krogerLoginDenied;

  /// No description provided for @krogerNoAuthCode.
  ///
  /// In en, this message translates to:
  /// **'No authorization code received from Kroger.'**
  String get krogerNoAuthCode;

  /// No description provided for @krogerConnected.
  ///
  /// In en, this message translates to:
  /// **'Kroger connected! You can now send items directly to your cart.'**
  String get krogerConnected;

  /// No description provided for @krogerConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to connect Kroger. Please try again.'**
  String get krogerConnectFailed;

  /// No description provided for @krogerConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting to Kroger…'**
  String get krogerConnecting;

  /// No description provided for @krogerExchanging.
  ///
  /// In en, this message translates to:
  /// **'Exchanging authorization...'**
  String get krogerExchanging;

  /// No description provided for @krogerConnectedTitle.
  ///
  /// In en, this message translates to:
  /// **'Connected!'**
  String get krogerConnectedTitle;

  /// No description provided for @krogerConnectionFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection Failed'**
  String get krogerConnectionFailed;

  /// No description provided for @goToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Go to Shopping List'**
  String get goToShoppingList;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// Barcode and QR scanners: the camera or the barcode reader failed to start. A Try Again button follows.
  ///
  /// In en, this message translates to:
  /// **'The camera or the barcode reader could not start.'**
  String get scannerCameraError;

  /// Barcode and QR scanners: camera permission was refused.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access for Recipe Spellbook in your phone\'s settings to scan.'**
  String get scannerCameraDenied;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @skipDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Skip dupes'**
  String get skipDuplicates;

  /// No description provided for @deselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get deselectAll;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @recipesImported.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} imported'**
  String recipesImported(int count);

  /// No description provided for @importCountRecipes.
  ///
  /// In en, this message translates to:
  /// **'Import {count} {count, plural, =1{recipe} other{recipes}}'**
  String importCountRecipes(int count);

  /// No description provided for @importSelectRecipes.
  ///
  /// In en, this message translates to:
  /// **'Select recipes to import'**
  String get importSelectRecipes;

  /// No description provided for @importRecipesFound.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} found'**
  String importRecipesFound(int count);

  /// No description provided for @importDuplicatesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{duplicate} other{duplicates}}'**
  String importDuplicatesCount(int count);

  /// No description provided for @importCheckingDuplicates.
  ///
  /// In en, this message translates to:
  /// **'checking duplicates...'**
  String get importCheckingDuplicates;

  /// No description provided for @importMoreSteps.
  ///
  /// In en, this message translates to:
  /// **'+{count} more {count, plural, =1{step} other{steps}}'**
  String importMoreSteps(int count);

  /// No description provided for @importRenameRecipe.
  ///
  /// In en, this message translates to:
  /// **'Rename Recipe'**
  String get importRenameRecipe;

  /// No description provided for @importNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Some of this may not have been read correctly. Check the ingredients and steps after importing.'**
  String get importNeedsReview;

  /// No description provided for @importingCount.
  ///
  /// In en, this message translates to:
  /// **'Importing {current} of {total}...'**
  String importingCount(int current, int total);

  /// No description provided for @importStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping...'**
  String get importStopping;

  /// No description provided for @importStoppedCount.
  ///
  /// In en, this message translates to:
  /// **'{imported} of {total} {total, plural, =1{recipe} other{recipes}} imported'**
  String importStoppedCount(int imported, int total);

  /// No description provided for @importSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{imported} imported, {failed} failed'**
  String importSomeFailed(int imported, int failed);

  /// No description provided for @importImagesNotSaved.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{image} other{images}} could not be saved'**
  String importImagesNotSaved(int count);

  /// No description provided for @importEntriesLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{entry without ingredients or steps was} other{entries without ingredients or steps were}} left out'**
  String importEntriesLeftOut(int count);

  /// No description provided for @importNothingToImport.
  ///
  /// In en, this message translates to:
  /// **'No recipe found. There are no ingredients and no steps to import.'**
  String get importNothingToImport;

  /// No description provided for @importNoRecipeAtLink.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a recipe at that link.'**
  String get importNoRecipeAtLink;

  /// No description provided for @importNoRecipeInText.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find a recipe in that text. It needs the ingredients or the steps.'**
  String get importNoRecipeInText;

  /// No description provided for @importNoRecipeInFile.
  ///
  /// In en, this message translates to:
  /// **'No recipe found in that file.'**
  String get importNoRecipeInFile;

  /// No description provided for @importFileUnreadable.
  ///
  /// In en, this message translates to:
  /// **'That file could not be read.'**
  String get importFileUnreadable;

  /// No description provided for @importPdfMobileOnly.
  ///
  /// In en, this message translates to:
  /// **'PDFs can only be read in the mobile app. On this device, copy the recipe text and use Paste text.'**
  String get importPdfMobileOnly;

  /// Import on a computer: the PDF has no text of its own (a scan), and reading pictures of pages needs the phone app.
  ///
  /// In en, this message translates to:
  /// **'This PDF is a scan (pictures of pages), which only the mobile app can read. On this device, copy the recipe text and use Paste text.'**
  String get importPdfScanMobileOnly;

  /// No description provided for @importPhotoMobileOnly.
  ///
  /// In en, this message translates to:
  /// **'Photos can only be read in the mobile app.'**
  String get importPhotoMobileOnly;

  /// No description provided for @scanProductNoRecipe.
  ///
  /// In en, this message translates to:
  /// **'This product has no ingredients or nutrition facts to save as a recipe.'**
  String get scanProductNoRecipe;

  /// No description provided for @productNotFound.
  ///
  /// In en, this message translates to:
  /// **'Product Not Found'**
  String get productNotFound;

  /// No description provided for @barcodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'No product found for barcode:\n{barcode}'**
  String barcodeNotFound(String barcode);

  /// No description provided for @manualEntryHint.
  ///
  /// In en, this message translates to:
  /// **'You can manually enter the product name.'**
  String get manualEntryHint;

  /// No description provided for @productLookupFailed.
  ///
  /// In en, this message translates to:
  /// **'Could Not Look Up Product'**
  String get productLookupFailed;

  /// No description provided for @productLookupFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The product database did not answer. Check your connection and try again, or enter the product name yourself.'**
  String get productLookupFailedHint;

  /// No description provided for @scanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan Again'**
  String get scanAgain;

  /// No description provided for @enterManually.
  ///
  /// In en, this message translates to:
  /// **'Enter Manually'**
  String get enterManually;

  /// No description provided for @enterProductName.
  ///
  /// In en, this message translates to:
  /// **'Enter Product Name'**
  String get enterProductName;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @scanBarcode.
  ///
  /// In en, this message translates to:
  /// **'Scan Barcode'**
  String get scanBarcode;

  /// No description provided for @lookingUpProduct.
  ///
  /// In en, this message translates to:
  /// **'Looking up product...'**
  String get lookingUpProduct;

  /// No description provided for @pointCameraBarcode.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at a product barcode'**
  String get pointCameraBarcode;

  /// No description provided for @unknownProduct.
  ///
  /// In en, this message translates to:
  /// **'Unknown Product'**
  String get unknownProduct;

  /// No description provided for @nutritionPer100g.
  ///
  /// In en, this message translates to:
  /// **'Nutrition (per 100g)'**
  String get nutritionPer100g;

  /// No description provided for @findRecipesWithThis.
  ///
  /// In en, this message translates to:
  /// **'Find Recipes with This'**
  String get findRecipesWithThis;

  /// No description provided for @scanAnother.
  ///
  /// In en, this message translates to:
  /// **'Scan Another'**
  String get scanAnother;

  /// No description provided for @exportFormat.
  ///
  /// In en, this message translates to:
  /// **'Export Format'**
  String get exportFormat;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @shareMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Share meal plan'**
  String get shareMealPlan;

  /// No description provided for @addWeekToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add week to shopping list'**
  String get addWeekToShoppingList;

  /// No description provided for @clearThisWeek.
  ///
  /// In en, this message translates to:
  /// **'Clear this week?'**
  String get clearThisWeek;

  /// No description provided for @clearWeekWarning.
  ///
  /// In en, this message translates to:
  /// **'This will remove all meals planned for this week. This cannot be undone.'**
  String get clearWeekWarning;

  /// No description provided for @goToToday.
  ///
  /// In en, this message translates to:
  /// **'Go to today'**
  String get goToToday;

  /// No description provided for @addAnotherMeal.
  ///
  /// In en, this message translates to:
  /// **'Add another meal'**
  String get addAnotherMeal;

  /// No description provided for @meal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get meal;

  /// No description provided for @noMealsPlanned.
  ///
  /// In en, this message translates to:
  /// **'No meals planned'**
  String get noMealsPlanned;

  /// No description provided for @tapToAddMeal.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a meal for this day'**
  String get tapToAddMeal;

  /// No description provided for @addMeal.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get addMeal;

  /// No description provided for @addToDay.
  ///
  /// In en, this message translates to:
  /// **'Add to {dayName}'**
  String addToDay(String dayName);

  /// No description provided for @searchRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search recipes...'**
  String get searchRecipes;

  /// No description provided for @noRecipesFound.
  ///
  /// In en, this message translates to:
  /// **'No recipes found'**
  String get noRecipesFound;

  /// No description provided for @exitShoppingListGenerator.
  ///
  /// In en, this message translates to:
  /// **'Exit Shopping List Generator?'**
  String get exitShoppingListGenerator;

  /// No description provided for @actionExit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get actionExit;

  /// No description provided for @shoppingListGenerator.
  ///
  /// In en, this message translates to:
  /// **'Shopping List Generator'**
  String get shoppingListGenerator;

  /// No description provided for @reviewAndAdd.
  ///
  /// In en, this message translates to:
  /// **'Review & Add ({count} items)'**
  String reviewAndAdd(int count);

  /// No description provided for @addItemsToList.
  ///
  /// In en, this message translates to:
  /// **'Add {count} items to list'**
  String addItemsToList(int count);

  /// No description provided for @addedItemsToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Added {count} items to shopping list'**
  String addedItemsToShoppingList(int count);

  /// No description provided for @createNewList.
  ///
  /// In en, this message translates to:
  /// **'Create new list'**
  String get createNewList;

  /// No description provided for @listName.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listName;

  /// No description provided for @manage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get manage;

  /// No description provided for @myPantry.
  ///
  /// In en, this message translates to:
  /// **'My pantry'**
  String get myPantry;

  /// No description provided for @itemsAlwaysOnHand.
  ///
  /// In en, this message translates to:
  /// **'Items you always have on hand'**
  String get itemsAlwaysOnHand;

  /// No description provided for @whatToDelete.
  ///
  /// In en, this message translates to:
  /// **'What would you like to delete?'**
  String get whatToDelete;

  /// No description provided for @localData.
  ///
  /// In en, this message translates to:
  /// **'Local Data'**
  String get localData;

  /// No description provided for @localDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Deletes recipes, cookbooks, meal plans, and shopping lists on this device only. Cloud data stays intact and will sync back.'**
  String get localDataDesc;

  /// No description provided for @allData.
  ///
  /// In en, this message translates to:
  /// **'All Data'**
  String get allData;

  /// No description provided for @allDataDesc.
  ///
  /// In en, this message translates to:
  /// **'Permanently deletes EVERYTHING: local data, cloud data, and your account. Complete fresh start.'**
  String get allDataDesc;

  /// No description provided for @allDataWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'This will delete everything'**
  String get allDataWarningTitle;

  /// No description provided for @allDataWarningCloudData.
  ///
  /// In en, this message translates to:
  /// **'All recipes, cookbooks, and meal plans synced to the cloud'**
  String get allDataWarningCloudData;

  /// No description provided for @allDataWarningLocalData.
  ///
  /// In en, this message translates to:
  /// **'All local data on this device'**
  String get allDataWarningLocalData;

  /// No description provided for @allDataWarningAccount.
  ///
  /// In en, this message translates to:
  /// **'Your account (subscription restores automatically on sign-in)'**
  String get allDataWarningAccount;

  /// No description provided for @allDataWarningSettings.
  ///
  /// In en, this message translates to:
  /// **'All app settings and preferences'**
  String get allDataWarningSettings;

  /// No description provided for @allDataIUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand this will permanently delete all my data'**
  String get allDataIUnderstand;

  /// No description provided for @allDataNoUndo.
  ///
  /// In en, this message translates to:
  /// **'I understand this action cannot be undone'**
  String get allDataNoUndo;

  /// No description provided for @localNoCloudWarning.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have Cloud Sync, so there is no backup to recover from'**
  String get localNoCloudWarning;

  /// No description provided for @permanentDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete {scope}. This cannot be undone.'**
  String permanentDeleteWarning(String scope);

  /// No description provided for @dataResetComplete.
  ///
  /// In en, this message translates to:
  /// **'Data Reset Complete'**
  String get dataResetComplete;

  /// No description provided for @noThanks.
  ///
  /// In en, this message translates to:
  /// **'No thanks'**
  String get noThanks;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {error}'**
  String importFailed(String error);

  /// No description provided for @yesAddThem.
  ///
  /// In en, this message translates to:
  /// **'Yes, add them'**
  String get yesAddThem;

  /// No description provided for @nutritionDisplay.
  ///
  /// In en, this message translates to:
  /// **'Nutrition display'**
  String get nutritionDisplay;

  /// No description provided for @nutritionDisplaySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Chart style, visible nutrients'**
  String get nutritionDisplaySubtitle;

  /// No description provided for @storeIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Store Integrations'**
  String get storeIntegrations;

  /// No description provided for @instacart.
  ///
  /// In en, this message translates to:
  /// **'Instacart'**
  String get instacart;

  /// No description provided for @kroger.
  ///
  /// In en, this message translates to:
  /// **'Kroger'**
  String get kroger;

  /// No description provided for @connected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// No description provided for @setCustomApiKey.
  ///
  /// In en, this message translates to:
  /// **'Set custom API key'**
  String get setCustomApiKey;

  /// No description provided for @useOwnInstacartKey.
  ///
  /// In en, this message translates to:
  /// **'Use your own Instacart Connect key'**
  String get useOwnInstacartKey;

  /// No description provided for @instacartApiKey.
  ///
  /// In en, this message translates to:
  /// **'Instacart API Key'**
  String get instacartApiKey;

  /// No description provided for @resetToDefaultKey.
  ///
  /// In en, this message translates to:
  /// **'Reset to default key'**
  String get resetToDefaultKey;

  /// No description provided for @removeCustomKey.
  ///
  /// In en, this message translates to:
  /// **'Remove custom key, use built-in'**
  String get removeCustomKey;

  /// No description provided for @signInToKroger.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Kroger'**
  String get signInToKroger;

  /// No description provided for @connectToAddItems.
  ///
  /// In en, this message translates to:
  /// **'Connect to add items to your cart'**
  String get connectToAddItems;

  /// No description provided for @setPreferredStore.
  ///
  /// In en, this message translates to:
  /// **'Set preferred store'**
  String get setPreferredStore;

  /// No description provided for @searchByZipCode.
  ///
  /// In en, this message translates to:
  /// **'Search by zip code'**
  String get searchByZipCode;

  /// No description provided for @disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get disconnect;

  /// No description provided for @apiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved'**
  String get apiKeySaved;

  /// No description provided for @findYourKrogerStore.
  ///
  /// In en, this message translates to:
  /// **'Find your Kroger store'**
  String get findYourKrogerStore;

  /// No description provided for @enterZipCode.
  ///
  /// In en, this message translates to:
  /// **'Enter zip code'**
  String get enterZipCode;

  /// No description provided for @storeSet.
  ///
  /// In en, this message translates to:
  /// **'Store set: {name}'**
  String storeSet(String name);

  /// No description provided for @menuImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Instagram, TikTok, websites...'**
  String get menuImportSubtitle;

  /// No description provided for @menuSyncToMobile.
  ///
  /// In en, this message translates to:
  /// **'Sync to mobile'**
  String get menuSyncToMobile;

  /// No description provided for @menuSyncToDesktop.
  ///
  /// In en, this message translates to:
  /// **'Sync to desktop'**
  String get menuSyncToDesktop;

  /// No description provided for @menuTransferToPhone.
  ///
  /// In en, this message translates to:
  /// **'Transfer data to your phone'**
  String get menuTransferToPhone;

  /// No description provided for @menuTransferToDevice.
  ///
  /// In en, this message translates to:
  /// **'Transfer data to another device'**
  String get menuTransferToDevice;

  /// No description provided for @menuProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get menuProfile;

  /// No description provided for @menuProfileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'View your stats and progress'**
  String get menuProfileSubtitle;

  /// No description provided for @menuAchievementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Unlock rewards'**
  String get menuAchievementsSubtitle;

  /// No description provided for @menuCosmetics.
  ///
  /// In en, this message translates to:
  /// **'Cosmetics'**
  String get menuCosmetics;

  /// No description provided for @menuCosmeticsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Customize your look'**
  String get menuCosmeticsSubtitle;

  /// No description provided for @menuLeaderboardsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Compete with others'**
  String get menuLeaderboardsSubtitle;

  /// No description provided for @menuBossBattles.
  ///
  /// In en, this message translates to:
  /// **'Boss Battles'**
  String get menuBossBattles;

  /// No description provided for @menuBossBattlesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Epic cooking challenges'**
  String get menuBossBattlesSubtitle;

  /// No description provided for @menuImportRecipes.
  ///
  /// In en, this message translates to:
  /// **'Import Recipes'**
  String get menuImportRecipes;

  /// No description provided for @menuHelpSupport.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get menuHelpSupport;

  /// No description provided for @menuAppVersion.
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook v{version}'**
  String menuAppVersion(String version);

  /// No description provided for @menuShareApp.
  ///
  /// In en, this message translates to:
  /// **'Share Recipe Spellbook'**
  String get menuShareApp;

  /// No description provided for @menuShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Invite your friends and family to start cooking together!'**
  String get menuShareSubtitle;

  /// No description provided for @menuShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Check out Recipe Spellbook - the best recipe app! https://recipespellbook.app/get'**
  String get menuShareMessage;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @helpFromWebsite.
  ///
  /// In en, this message translates to:
  /// **'From a website'**
  String get helpFromWebsite;

  /// No description provided for @helpFromWebsiteDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap + in any cookbook, then paste a recipe URL. Works with most recipe sites including AllRecipes, Food Network, NYT Cooking, and thousands more.'**
  String get helpFromWebsiteDesc;

  /// No description provided for @helpFromSocial.
  ///
  /// In en, this message translates to:
  /// **'From Instagram or TikTok'**
  String get helpFromSocial;

  /// No description provided for @helpFromSocialDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy the link to a recipe post, then tap + and paste it. Recipe Spellbook will extract the recipe from the page.'**
  String get helpFromSocialDesc;

  /// No description provided for @helpFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From a photo'**
  String get helpFromPhoto;

  /// No description provided for @helpFromPhotoDesc.
  ///
  /// In en, this message translates to:
  /// **'Take a photo of a recipe in a cookbook or magazine. Tap + then choose Image to scan it with OCR.'**
  String get helpFromPhotoDesc;

  /// No description provided for @helpFromPdf.
  ///
  /// In en, this message translates to:
  /// **'From a PDF'**
  String get helpFromPdf;

  /// No description provided for @helpFromPdfDesc.
  ///
  /// In en, this message translates to:
  /// **'Tap + then choose File to import a PDF recipe. The text will be extracted automatically.'**
  String get helpFromPdfDesc;

  /// No description provided for @helpFromText.
  ///
  /// In en, this message translates to:
  /// **'From text'**
  String get helpFromText;

  /// No description provided for @helpFromTextDesc.
  ///
  /// In en, this message translates to:
  /// **'Copy recipe text from anywhere, tap + then Paste. Recipe Spellbook will detect ingredients and instructions.'**
  String get helpFromTextDesc;

  /// No description provided for @helpFromPaprika.
  ///
  /// In en, this message translates to:
  /// **'From Paprika'**
  String get helpFromPaprika;

  /// No description provided for @helpFromPaprikaDesc.
  ///
  /// In en, this message translates to:
  /// **'In Paprika, go to Export and choose \"HTML\" format. Then tap + in Recipe Spellbook and import the HTML file.'**
  String get helpFromPaprikaDesc;

  /// No description provided for @helpFromOtherApps.
  ///
  /// In en, this message translates to:
  /// **'From other apps'**
  String get helpFromOtherApps;

  /// No description provided for @helpFromOtherAppsDesc.
  ///
  /// In en, this message translates to:
  /// **'Most recipe apps can export as HTML or text. Export from your old app, then import the file here using the + button.'**
  String get helpFromOtherAppsDesc;

  /// No description provided for @helpCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get helpCloudSync;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// No description provided for @accountCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get accountCloudSync;

  /// No description provided for @accountSyncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get accountSyncNow;

  /// No description provided for @accountIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get accountIntegrations;

  /// No description provided for @accountDangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get accountDangerZone;

  /// No description provided for @purchasesRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored successfully!'**
  String get purchasesRestored;

  /// No description provided for @noPurchasesFound.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases found.'**
  String get noPurchasesFound;

  /// No description provided for @restoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed. Please try again.'**
  String get restoreFailed;

  /// No description provided for @restorePurchasesLong.
  ///
  /// In en, this message translates to:
  /// **'Restore Purchases'**
  String get restorePurchasesLong;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @accessUntil.
  ///
  /// In en, this message translates to:
  /// **'access until'**
  String get accessUntil;

  /// No description provided for @renews.
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get renews;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get plan;

  /// No description provided for @upgradeDescription.
  ///
  /// In en, this message translates to:
  /// **'Unlock cloud sync, smart import, and more.'**
  String get upgradeDescription;

  /// No description provided for @syncDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep your recipes synced across devices.'**
  String get syncDescription;

  /// No description provided for @sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get sync;

  /// No description provided for @signInToSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync recipes'**
  String get signInToSync;

  /// No description provided for @signInSyncDesc.
  ///
  /// In en, this message translates to:
  /// **'Back up your recipes, sync across devices, and unlock premium features.'**
  String get signInSyncDesc;

  /// No description provided for @continueWithGoogle.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In en, this message translates to:
  /// **'Continue with Apple'**
  String get continueWithApple;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutQuestion.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutQuestion;

  /// No description provided for @signOutDesc.
  ///
  /// In en, this message translates to:
  /// **'Your recipes stay on this device. You can sign back in anytime to re-enable sync.'**
  String get signOutDesc;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountQuestion.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountQuestion;

  /// No description provided for @deleteAccountDesc.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all synced data from our servers.\n\nRecipes stored locally on this device will NOT be deleted.'**
  String get deleteAccountDesc;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deletePermanently;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to delete account. Please try again.'**
  String get deleteAccountFailed;

  /// No description provided for @signInToApp.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Recipe Spellbook'**
  String get signInToApp;

  /// No description provided for @signInSyncLong.
  ///
  /// In en, this message translates to:
  /// **'Sync your recipes across devices, unlock cloud backup, and access Pro features.'**
  String get signInSyncLong;

  /// No description provided for @recipesStayOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Your recipes stay on this device even without an account.'**
  String get recipesStayOnDevice;

  /// No description provided for @upgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get upgradeToPro;

  /// No description provided for @affluentLabsPro.
  ///
  /// In en, this message translates to:
  /// **'Affluent Labs Pro'**
  String get affluentLabsPro;

  /// No description provided for @cancelledAccessUntil.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: access until {date}'**
  String cancelledAccessUntil(String date);

  /// No description provided for @lifetimeNeverExpires.
  ///
  /// In en, this message translates to:
  /// **'Lifetime: never expires'**
  String get lifetimeNeverExpires;

  /// No description provided for @renewsDate.
  ///
  /// In en, this message translates to:
  /// **'Renews {date}'**
  String renewsDate(String date);

  /// No description provided for @manageSubscription.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get manageSubscription;

  /// No description provided for @tierPremium.
  ///
  /// In en, this message translates to:
  /// **'PREMIUM'**
  String get tierPremium;

  /// No description provided for @tierStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get tierStandard;

  /// No description provided for @tierBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get tierBasic;

  /// No description provided for @tierFree.
  ///
  /// In en, this message translates to:
  /// **'FREE'**
  String get tierFree;

  /// No description provided for @tierPlan.
  ///
  /// In en, this message translates to:
  /// **'{tier} Plan'**
  String tierPlan(String tier);

  /// No description provided for @upgradeArrow.
  ///
  /// In en, this message translates to:
  /// **'Upgrade →'**
  String get upgradeArrow;

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync Now'**
  String get syncNow;

  /// No description provided for @syncing.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get syncing;

  /// No description provided for @lastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced {time}'**
  String lastSynced(String time);

  /// No description provided for @notYetSynced.
  ///
  /// In en, this message translates to:
  /// **'Not yet synced'**
  String get notYetSynced;

  /// No description provided for @cloudSyncSection.
  ///
  /// In en, this message translates to:
  /// **'CLOUD SYNC'**
  String get cloudSyncSection;

  /// No description provided for @noRecipesPlannedThisWeek.
  ///
  /// In en, this message translates to:
  /// **'No recipes planned this week'**
  String get noRecipesPlannedThisWeek;

  /// No description provided for @todayBadge.
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get todayBadge;

  /// No description provided for @noCourseAssigned.
  ///
  /// In en, this message translates to:
  /// **'No Course Assigned'**
  String get noCourseAssigned;

  /// No description provided for @uncategorized.
  ///
  /// In en, this message translates to:
  /// **'Uncategorized'**
  String get uncategorized;

  /// No description provided for @allRecipesHaveCourse.
  ///
  /// In en, this message translates to:
  /// **'All recipes have a course!'**
  String get allRecipesHaveCourse;

  /// No description provided for @allRecipesCategorized.
  ///
  /// In en, this message translates to:
  /// **'All recipes are categorized!'**
  String get allRecipesCategorized;

  /// No description provided for @greatJobOrganizing.
  ///
  /// In en, this message translates to:
  /// **'Great job organizing your recipes.'**
  String get greatJobOrganizing;

  /// No description provided for @countOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String countOfTotal(int count, int total);

  /// No description provided for @tapToAssignCourse.
  ///
  /// In en, this message translates to:
  /// **'Tap to assign a course'**
  String get tapToAssignCourse;

  /// No description provided for @tapToAssignCategory.
  ///
  /// In en, this message translates to:
  /// **'Tap to assign a category'**
  String get tapToAssignCategory;

  /// No description provided for @deleteCountRecipes.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} {count, plural, =1{recipe} other{recipes}}?'**
  String deleteCountRecipes(int count);

  /// No description provided for @countRecipesMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} moved to trash'**
  String countRecipesMovedToTrash(int count);

  /// No description provided for @setCourse.
  ///
  /// In en, this message translates to:
  /// **'Set Course'**
  String get setCourse;

  /// No description provided for @setCategory.
  ///
  /// In en, this message translates to:
  /// **'Set Category'**
  String get setCategory;

  /// No description provided for @courseSetForCount.
  ///
  /// In en, this message translates to:
  /// **'Course set for {count} {count, plural, =1{recipe} other{recipes}}'**
  String courseSetForCount(int count);

  /// No description provided for @categorySetForCount.
  ///
  /// In en, this message translates to:
  /// **'Category set for {count} {count, plural, =1{recipe} other{recipes}}'**
  String categorySetForCount(int count);

  /// No description provided for @countRecipesFavorited.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} favorited'**
  String countRecipesFavorited(int count);

  /// No description provided for @bulkCourse.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get bulkCourse;

  /// No description provided for @bulkCategory.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get bulkCategory;

  /// No description provided for @bulkFavorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get bulkFavorite;

  /// No description provided for @aiImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import from AI'**
  String get aiImportTitle;

  /// No description provided for @aiCopyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt'**
  String get aiCopyPrompt;

  /// No description provided for @aiCopyPromptSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste this into ChatGPT, Claude, Gemini, or any AI along with your recipe.'**
  String get aiCopyPromptSubtitle;

  /// No description provided for @aiCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied!'**
  String get aiCopied;

  /// No description provided for @aiCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy Prompt to Clipboard'**
  String get aiCopyToClipboard;

  /// No description provided for @aiPreviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'Preview prompt'**
  String get aiPreviewPrompt;

  /// No description provided for @aiPasteOutput.
  ///
  /// In en, this message translates to:
  /// **'Paste the AI output'**
  String get aiPasteOutput;

  /// No description provided for @aiPasteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste the JSON the AI gave you, or import a .json file.'**
  String get aiPasteSubtitle;

  /// No description provided for @aiPasteFirst.
  ///
  /// In en, this message translates to:
  /// **'Paste or load JSON first.'**
  String get aiPasteFirst;

  /// No description provided for @aiFailedReadFile.
  ///
  /// In en, this message translates to:
  /// **'Failed to read file: {error}'**
  String aiFailedReadFile(String error);

  /// No description provided for @aiUntitledRecipe.
  ///
  /// In en, this message translates to:
  /// **'Untitled Recipe'**
  String get aiUntitledRecipe;

  /// No description provided for @aiImporting.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get aiImporting;

  /// No description provided for @aiImportToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Import to Cookbook'**
  String get aiImportToCookbook;

  /// No description provided for @aiImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recipe imported successfully!'**
  String get aiImportSuccess;

  /// Shown in place of the usual success message when the cookbook that was asked for no longer exists and another one was used.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recipe imported into {cookbook}.} other{{count} recipes imported into {cookbook}.}}'**
  String aiImportedInto(int count, String cookbook);

  /// No description provided for @aiNoCookbook.
  ///
  /// In en, this message translates to:
  /// **'There is no cookbook to import into. Add a cookbook first.'**
  String get aiNoCookbook;

  /// No description provided for @aiPreviewImport.
  ///
  /// In en, this message translates to:
  /// **'Preview & Import'**
  String get aiPreviewImport;

  /// No description provided for @aiPromptCopied.
  ///
  /// In en, this message translates to:
  /// **'Prompt copied! Paste it into any AI with your recipe.'**
  String get aiPromptCopied;

  /// No description provided for @aiLoadJsonFile.
  ///
  /// In en, this message translates to:
  /// **'Load .json file'**
  String get aiLoadJsonFile;

  /// No description provided for @aiPaste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get aiPaste;

  /// No description provided for @aiTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Tips'**
  String get aiTipsTitle;

  /// No description provided for @aiTip1.
  ///
  /// In en, this message translates to:
  /// **'Works with ChatGPT, Claude, Gemini, Copilot, or any AI'**
  String get aiTip1;

  /// No description provided for @aiTip2.
  ///
  /// In en, this message translates to:
  /// **'You can also take a photo of a recipe and paste it with the prompt'**
  String get aiTip2;

  /// No description provided for @aiTip3.
  ///
  /// In en, this message translates to:
  /// **'The AI will convert handwritten, printed, or web recipes'**
  String get aiTip3;

  /// No description provided for @aiTip4.
  ///
  /// In en, this message translates to:
  /// **'If the JSON has errors, try telling the AI to fix it'**
  String get aiTip4;

  /// No description provided for @aiServingsLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{serving} other{servings}}'**
  String aiServingsLabel(int count);

  /// No description provided for @aiPrepLabel.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m prep'**
  String aiPrepLabel(String minutes);

  /// No description provided for @aiCookLabel.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m cook'**
  String aiCookLabel(String minutes);

  /// No description provided for @aiIngredientsCount.
  ///
  /// In en, this message translates to:
  /// **'Ingredients ({count})'**
  String aiIngredientsCount(int count);

  /// No description provided for @aiStepsCount.
  ///
  /// In en, this message translates to:
  /// **'Steps ({count})'**
  String aiStepsCount(int count);

  /// No description provided for @restoreAllWarnings.
  ///
  /// In en, this message translates to:
  /// **'Restore All Warnings'**
  String get restoreAllWarnings;

  /// No description provided for @warningsRestoredForRecipe.
  ///
  /// In en, this message translates to:
  /// **'Warnings restored for recipe'**
  String get warningsRestoredForRecipe;

  /// No description provided for @restoreAllWarningsQuestion.
  ///
  /// In en, this message translates to:
  /// **'Restore All Warnings?'**
  String get restoreAllWarningsQuestion;

  /// No description provided for @restoreAll.
  ///
  /// In en, this message translates to:
  /// **'Restore All'**
  String get restoreAll;

  /// No description provided for @allWarningsRestored.
  ///
  /// In en, this message translates to:
  /// **'All warnings restored'**
  String get allWarningsRestored;

  /// No description provided for @dismissedWarnings.
  ///
  /// In en, this message translates to:
  /// **'{count} dismissed'**
  String dismissedWarnings(int count);

  /// No description provided for @restoringPurchases.
  ///
  /// In en, this message translates to:
  /// **'Restoring purchases...'**
  String get restoringPurchases;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get restorePurchases;

  /// No description provided for @compareAllPlans.
  ///
  /// In en, this message translates to:
  /// **'Compare all plans'**
  String get compareAllPlans;

  /// No description provided for @oneTimeTab.
  ///
  /// In en, this message translates to:
  /// **'One-Time'**
  String get oneTimeTab;

  /// No description provided for @payOnceKeepForever.
  ///
  /// In en, this message translates to:
  /// **'Pay once, keep forever'**
  String get payOnceKeepForever;

  /// No description provided for @cloudSyncFreeTrial.
  ///
  /// In en, this message translates to:
  /// **'Try free for 1 week'**
  String get cloudSyncFreeTrial;

  /// No description provided for @cloudSyncFeature.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get cloudSyncFeature;

  /// No description provided for @cloudSyncFamilyFeature.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Family'**
  String get cloudSyncFamilyFeature;

  /// No description provided for @unableToLoadProducts.
  ///
  /// In en, this message translates to:
  /// **'Unable to load products. Try again.'**
  String get unableToLoadProducts;

  /// No description provided for @noOfferingsAvailable.
  ///
  /// In en, this message translates to:
  /// **'No offerings available. Try again later.'**
  String get noOfferingsAvailable;

  /// No description provided for @purchaseFailed.
  ///
  /// In en, this message translates to:
  /// **'Purchase failed: {error}'**
  String purchaseFailed(String error);

  /// No description provided for @hintProductExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Organic Pasta Sauce'**
  String get hintProductExample;

  /// No description provided for @previewPhoto.
  ///
  /// In en, this message translates to:
  /// **'Preview Photo'**
  String get previewPhoto;

  /// No description provided for @retake.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retake;

  /// No description provided for @usePhoto.
  ///
  /// In en, this message translates to:
  /// **'Use Photo'**
  String get usePhoto;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @chooseFromGallery.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGallery;

  /// No description provided for @removeImage.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImage;

  /// No description provided for @tipsPlaceholder.
  ///
  /// In en, this message translates to:
  /// **'Tips, variations, storage instructions...'**
  String get tipsPlaceholder;

  /// No description provided for @totalCalories.
  ///
  /// In en, this message translates to:
  /// **'Total cal'**
  String get totalCalories;

  /// No description provided for @caloriesPerServing.
  ///
  /// In en, this message translates to:
  /// **'Cal/serving'**
  String get caloriesPerServing;

  /// No description provided for @totalNutrition.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get totalNutrition;

  /// No description provided for @linkRecipe.
  ///
  /// In en, this message translates to:
  /// **'Link Recipe'**
  String get linkRecipe;

  /// No description provided for @addIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get addIngredient;

  /// No description provided for @searchRecipesToLink.
  ///
  /// In en, this message translates to:
  /// **'Search recipes to link...'**
  String get searchRecipesToLink;

  /// No description provided for @linkToIngredient.
  ///
  /// In en, this message translates to:
  /// **'Link to \"{name}\"'**
  String linkToIngredient(String name);

  /// No description provided for @errorSavingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Error saving recipe: {error}'**
  String errorSavingRecipe(String error);

  /// No description provided for @deleteSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'Delete {count}'**
  String deleteSelectedCount(int count);

  /// No description provided for @takeAPhoto.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takeAPhoto;

  /// No description provided for @defaultLabel.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get defaultLabel;

  /// No description provided for @scaleRecipe.
  ///
  /// In en, this message translates to:
  /// **'Scale Recipe'**
  String get scaleRecipe;

  /// No description provided for @scaleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2.5'**
  String get scaleHint;

  /// No description provided for @badgePinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get badgePinned;

  /// No description provided for @badgeRecentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently Viewed'**
  String get badgeRecentlyViewed;

  /// No description provided for @displayOptions.
  ///
  /// In en, this message translates to:
  /// **'Display Options'**
  String get displayOptions;

  /// No description provided for @showMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Show Meal Plan'**
  String get showMealPlan;

  /// No description provided for @showMealPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display today\'s scheduled recipes'**
  String get showMealPlanSubtitle;

  /// No description provided for @showPinnedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Show Pinned Recipes'**
  String get showPinnedRecipes;

  /// No description provided for @showPinnedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display recipes you\'ve pinned'**
  String get showPinnedSubtitle;

  /// No description provided for @showRecentHistory.
  ///
  /// In en, this message translates to:
  /// **'Show Recent History'**
  String get showRecentHistory;

  /// No description provided for @showRecentSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Display recently viewed recipes'**
  String get showRecentSubtitle;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String versionLabel(String version);

  /// No description provided for @measurementsUS.
  ///
  /// In en, this message translates to:
  /// **'cups, tablespoons, ounces, °F'**
  String get measurementsUS;

  /// No description provided for @measurementsMetric.
  ///
  /// In en, this message translates to:
  /// **'milliliters, grams, °C'**
  String get measurementsMetric;

  /// No description provided for @defaultRecipesImported.
  ///
  /// In en, this message translates to:
  /// **'{count} default recipes imported!'**
  String defaultRecipesImported(int count);

  /// No description provided for @shoppingListGeneratorTitle.
  ///
  /// In en, this message translates to:
  /// **'Shopping List Generator'**
  String get shoppingListGeneratorTitle;

  /// No description provided for @exitShoppingListGeneratorQuestion.
  ///
  /// In en, this message translates to:
  /// **'Exit Shopping List Generator?'**
  String get exitShoppingListGeneratorQuestion;

  /// No description provided for @reviewAndAddItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Review & Add (1 item)} other{Review & Add ({count} items)}}'**
  String reviewAndAddItems(int count);

  /// No description provided for @addedTotalItemsToList.
  ///
  /// In en, this message translates to:
  /// **'Added {count} items to shopping list'**
  String addedTotalItemsToList(int count);

  /// No description provided for @scaleMultiplier.
  ///
  /// In en, this message translates to:
  /// **'{scale}x'**
  String scaleMultiplier(String scale);

  /// No description provided for @printIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get printIngredients;

  /// No description provided for @printInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get printInstructions;

  /// No description provided for @printNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get printNotes;

  /// No description provided for @printPrep.
  ///
  /// In en, this message translates to:
  /// **'Prep: {minutes} min'**
  String printPrep(int minutes);

  /// No description provided for @printCook.
  ///
  /// In en, this message translates to:
  /// **'Cook: {minutes} min'**
  String printCook(int minutes);

  /// No description provided for @printFooter.
  ///
  /// In en, this message translates to:
  /// **'Printed from Recipe Spellbook'**
  String get printFooter;

  /// No description provided for @printPage.
  ///
  /// In en, this message translates to:
  /// **'Page {current} of {total}'**
  String printPage(int current, int total);

  /// No description provided for @menuNavigation.
  ///
  /// In en, this message translates to:
  /// **'NAVIGATION'**
  String get menuNavigation;

  /// No description provided for @menuImport.
  ///
  /// In en, this message translates to:
  /// **'IMPORT'**
  String get menuImport;

  /// No description provided for @menuKitchenBuddyMode.
  ///
  /// In en, this message translates to:
  /// **'KITCHEN BUDDY'**
  String get menuKitchenBuddyMode;

  /// No description provided for @menuSocial.
  ///
  /// In en, this message translates to:
  /// **'SOCIAL'**
  String get menuSocial;

  /// No description provided for @menuApp.
  ///
  /// In en, this message translates to:
  /// **'APP'**
  String get menuApp;

  /// No description provided for @historyCount.
  ///
  /// In en, this message translates to:
  /// **'History Count'**
  String get historyCount;

  /// No description provided for @historyCountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Maximum number of recent recipes to show'**
  String get historyCountSubtitle;

  /// No description provided for @restoreAllWarningsDesc.
  ///
  /// In en, this message translates to:
  /// **'This will re-enable allergy warnings for all recipes. You will start seeing warnings again when viewing these recipes.'**
  String get restoreAllWarningsDesc;

  /// No description provided for @signInToContinue.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get signInToContinue;

  /// No description provided for @signInForPurchaseDesc.
  ///
  /// In en, this message translates to:
  /// **'An account is required before purchasing so your subscription stays linked across devices.'**
  String get signInForPurchaseDesc;

  /// No description provided for @menuAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get menuAchievements;

  /// No description provided for @menuLeaderboards.
  ///
  /// In en, this message translates to:
  /// **'Leaderboards'**
  String get menuLeaderboards;

  /// No description provided for @requiresPremium.
  ///
  /// In en, this message translates to:
  /// **'Requires Premium'**
  String get requiresPremium;

  /// No description provided for @deleteCount.
  ///
  /// In en, this message translates to:
  /// **'Delete {count}'**
  String deleteCount(int count);

  /// No description provided for @tapToSelectPhoto.
  ///
  /// In en, this message translates to:
  /// **'Tap to select from gallery or camera'**
  String get tapToSelectPhoto;

  /// No description provided for @rating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get rating;

  /// No description provided for @usUnits.
  ///
  /// In en, this message translates to:
  /// **'cups, tablespoons, ounces, °F'**
  String get usUnits;

  /// No description provided for @metricUnits.
  ///
  /// In en, this message translates to:
  /// **'milliliters, grams, °C'**
  String get metricUnits;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @deleteRecipesConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {count} {count, plural, =1{recipe} other{recipes}}?'**
  String deleteRecipesConfirm(int count);

  /// No description provided for @courseSetForRecipes.
  ///
  /// In en, this message translates to:
  /// **'Course set for {count} {count, plural, =1{recipe} other{recipes}}'**
  String courseSetForRecipes(int count);

  /// No description provided for @recipeImportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Recipe imported successfully!'**
  String get recipeImportedSuccess;

  /// No description provided for @promptCopied.
  ///
  /// In en, this message translates to:
  /// **'Prompt copied! Paste it into any AI with your recipe.'**
  String get promptCopied;

  /// No description provided for @importFromAI.
  ///
  /// In en, this message translates to:
  /// **'Import from AI'**
  String get importFromAI;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @previewAndImport.
  ///
  /// In en, this message translates to:
  /// **'Preview & Import'**
  String get previewAndImport;

  /// No description provided for @signInDescription.
  ///
  /// In en, this message translates to:
  /// **'Back up your recipes, sync across devices, and unlock premium features.'**
  String get signInDescription;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Your recipes stay on this device. You can sign back in anytime to re-enable sync.'**
  String get signOutConfirmMessage;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account?'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your account and all synced data from our servers.\n\nRecipes stored locally on this device will NOT be deleted.'**
  String get deleteAccountConfirmMessage;

  /// No description provided for @planLabel.
  ///
  /// In en, this message translates to:
  /// **'{label} plan'**
  String planLabel(String label);

  /// No description provided for @permanentlyDeleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This will permanently delete {scope}. This cannot be undone.'**
  String permanentlyDeleteWarning(String scope);

  /// No description provided for @recipesMovedToTrash.
  ///
  /// In en, this message translates to:
  /// **'{count} recipe(s) moved to trash'**
  String recipesMovedToTrash(int count);

  /// No description provided for @recipesFavorited.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} added to favorites'**
  String recipesFavorited(int count);

  /// No description provided for @upgradeRecipeSpellbook.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Recipe Spellbook'**
  String get upgradeRecipeSpellbook;

  /// No description provided for @choosePlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose the plan that fits your kitchen'**
  String get choosePlanSubtitle;

  /// No description provided for @bestValue.
  ///
  /// In en, this message translates to:
  /// **'BEST VALUE'**
  String get bestValue;

  /// No description provided for @save16Badge.
  ///
  /// In en, this message translates to:
  /// **'SAVE 16%'**
  String get save16Badge;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @signInRequiredBeforePurchase.
  ///
  /// In en, this message translates to:
  /// **'Sign-in required before purchase'**
  String get signInRequiredBeforePurchase;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get terms;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @comparePlans.
  ///
  /// In en, this message translates to:
  /// **'Compare Plans'**
  String get comparePlans;

  /// No description provided for @featureCloudSyncPersonal.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync (personal)'**
  String get featureCloudSyncPersonal;

  /// No description provided for @featurePhotosOnSteps.
  ///
  /// In en, this message translates to:
  /// **'Photos on steps'**
  String get featurePhotosOnSteps;

  /// No description provided for @featureCloudStorageLimited.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage: Limited'**
  String get featureCloudStorageLimited;

  /// No description provided for @featureFamilySharing5.
  ///
  /// In en, this message translates to:
  /// **'Family sharing (30 members)'**
  String get featureFamilySharing5;

  /// No description provided for @featureCloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Cloud storage'**
  String get featureCloudStorage;

  /// No description provided for @featureSharedLists.
  ///
  /// In en, this message translates to:
  /// **'Shared shopping lists'**
  String get featureSharedLists;

  /// No description provided for @featureSharedCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks'**
  String get featureSharedCookbooks;

  /// No description provided for @featureSharedMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Shared meal planning'**
  String get featureSharedMealPlan;

  /// No description provided for @featureAutoBackups.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get featureAutoBackups;

  /// No description provided for @featureFamilySharing10.
  ///
  /// In en, this message translates to:
  /// **'Family sharing (10 members)'**
  String get featureFamilySharing10;

  /// No description provided for @featurePrioritySync.
  ///
  /// In en, this message translates to:
  /// **'Priority sync performance'**
  String get featurePrioritySync;

  /// No description provided for @featureFutureAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Future advanced features included'**
  String get featureFutureAdvanced;

  /// No description provided for @tierCloudSync.
  ///
  /// In en, this message translates to:
  /// **'CLOUD SYNC'**
  String get tierCloudSync;

  /// No description provided for @tierCloudSyncPlus.
  ///
  /// In en, this message translates to:
  /// **'Cloud\nSync+'**
  String get tierCloudSyncPlus;

  /// No description provided for @comparePrice.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get comparePrice;

  /// No description provided for @compareDeviceTransfer.
  ///
  /// In en, this message translates to:
  /// **'Device transfer'**
  String get compareDeviceTransfer;

  /// No description provided for @qrCode.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCode;

  /// No description provided for @cloud.
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get cloud;

  /// No description provided for @comparePhotoStorage.
  ///
  /// In en, this message translates to:
  /// **'Photo storage'**
  String get comparePhotoStorage;

  /// No description provided for @compareStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Step photos'**
  String get compareStepPhotos;

  /// No description provided for @compareFamilySharing.
  ///
  /// In en, this message translates to:
  /// **'Family sharing'**
  String get compareFamilySharing;

  /// No description provided for @compareSharedLists.
  ///
  /// In en, this message translates to:
  /// **'Shared lists'**
  String get compareSharedLists;

  /// No description provided for @compareSharedCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks'**
  String get compareSharedCookbooks;

  /// No description provided for @compareSharedMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Shared meal plan'**
  String get compareSharedMealPlan;

  /// No description provided for @compareBackups.
  ///
  /// In en, this message translates to:
  /// **'Backups'**
  String get compareBackups;

  /// No description provided for @compareCloudStorage.
  ///
  /// In en, this message translates to:
  /// **'Cloud Storage'**
  String get compareCloudStorage;

  /// No description provided for @compareCloudStorageBasic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get compareCloudStorageBasic;

  /// No description provided for @compareCloudStorageStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get compareCloudStorageStandard;

  /// No description provided for @compareCloudStorageExtended.
  ///
  /// In en, this message translates to:
  /// **'Extended'**
  String get compareCloudStorageExtended;

  /// No description provided for @printOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get printOf;

  /// No description provided for @printRecipe.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printRecipe;

  /// No description provided for @stackedLayout.
  ///
  /// In en, this message translates to:
  /// **'Stacked Layout'**
  String get stackedLayout;

  /// No description provided for @tabbedLayout.
  ///
  /// In en, this message translates to:
  /// **'Tabbed Layout'**
  String get tabbedLayout;

  /// No description provided for @printLabelIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get printLabelIngredients;

  /// No description provided for @printLabelInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get printLabelInstructions;

  /// No description provided for @printLabelNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get printLabelNotes;

  /// No description provided for @printLabelPrep.
  ///
  /// In en, this message translates to:
  /// **'Prep'**
  String get printLabelPrep;

  /// No description provided for @printLabelCook.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get printLabelCook;

  /// No description provided for @printLabelFooter.
  ///
  /// In en, this message translates to:
  /// **'Printed from Recipe Spellbook'**
  String get printLabelFooter;

  /// No description provided for @printLabelPage.
  ///
  /// In en, this message translates to:
  /// **'Page'**
  String get printLabelPage;

  /// No description provided for @printLabelOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get printLabelOf;

  /// No description provided for @smallerText.
  ///
  /// In en, this message translates to:
  /// **'Smaller text'**
  String get smallerText;

  /// No description provided for @largerText.
  ///
  /// In en, this message translates to:
  /// **'Larger text'**
  String get largerText;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @ingredientPreview.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Preview'**
  String get ingredientPreview;

  /// No description provided for @resetToDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to Default'**
  String get resetToDefault;

  /// No description provided for @learnMore.
  ///
  /// In en, this message translates to:
  /// **'Learn more'**
  String get learnMore;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @upgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgrade;

  /// No description provided for @cookingMode.
  ///
  /// In en, this message translates to:
  /// **'Cooking Mode'**
  String get cookingMode;

  /// No description provided for @mealTypeDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get mealTypeDessert;

  /// No description provided for @noContentToSave.
  ///
  /// In en, this message translates to:
  /// **'No content to save'**
  String get noContentToSave;

  /// No description provided for @recipeSaved.
  ///
  /// In en, this message translates to:
  /// **'Recipe saved!'**
  String get recipeSaved;

  /// No description provided for @qrScanningMobileOnly.
  ///
  /// In en, this message translates to:
  /// **'QR scanning is only available on mobile devices.'**
  String get qrScanningMobileOnly;

  /// No description provided for @communityComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Community features coming in a future update!'**
  String get communityComingSoon;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong: {error}'**
  String somethingWentWrong(String error);

  /// No description provided for @starterRecipesAdded.
  ///
  /// In en, this message translates to:
  /// **'Added {count} starter {count, plural, =1{recipe} other{recipes}}! 🎉'**
  String starterRecipesAdded(int count);

  /// No description provided for @enterAtLeastOneNutrient.
  ///
  /// In en, this message translates to:
  /// **'Enter at least calories or one macro nutrient'**
  String get enterAtLeastOneNutrient;

  /// No description provided for @addedToMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Added to {mealType} on {date}'**
  String addedToMealPlan(String mealType, String date);

  /// No description provided for @noItemsFoundInText.
  ///
  /// In en, this message translates to:
  /// **'No items found in text'**
  String get noItemsFoundInText;

  /// No description provided for @noTextFoundInImage.
  ///
  /// In en, this message translates to:
  /// **'No text found in image'**
  String get noTextFoundInImage;

  /// No description provided for @addDayToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Add day to shopping list'**
  String get addDayToShoppingList;

  /// No description provided for @sendDayToShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Send day to shopping list'**
  String get sendDayToShoppingList;

  /// No description provided for @sectionSchedule.
  ///
  /// In en, this message translates to:
  /// **'Schedule'**
  String get sectionSchedule;

  /// No description provided for @sectionMeal.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get sectionMeal;

  /// No description provided for @changeTime.
  ///
  /// In en, this message translates to:
  /// **'Change time'**
  String get changeTime;

  /// No description provided for @replaceMeal.
  ///
  /// In en, this message translates to:
  /// **'Replace meal'**
  String get replaceMeal;

  /// No description provided for @cardColor.
  ///
  /// In en, this message translates to:
  /// **'Card color'**
  String get cardColor;

  /// No description provided for @mealColorAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get mealColorAuto;

  /// No description provided for @removeMeal.
  ///
  /// In en, this message translates to:
  /// **'Remove meal'**
  String get removeMeal;

  /// No description provided for @removeMealConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {recipeName} from this day?'**
  String removeMealConfirm(String recipeName);

  /// No description provided for @actionRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get actionRemove;

  /// No description provided for @plannerMealRemoved.
  ///
  /// In en, this message translates to:
  /// **'Meal removed'**
  String get plannerMealRemoved;

  /// No description provided for @plannerMealsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal removed} other{{count} meals removed}}'**
  String plannerMealsRemoved(int count);

  /// No description provided for @plannerMealsMoved.
  ///
  /// In en, this message translates to:
  /// **'Moved to {date}'**
  String plannerMealsMoved(String date);

  /// No description provided for @plannerChangeMealType.
  ///
  /// In en, this message translates to:
  /// **'Change meal type'**
  String get plannerChangeMealType;

  /// No description provided for @plannerMoveToDate.
  ///
  /// In en, this message translates to:
  /// **'Move to date'**
  String get plannerMoveToDate;

  /// No description provided for @weekStartsOn.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get weekStartsOn;

  /// No description provided for @monday.
  ///
  /// In en, this message translates to:
  /// **'Monday'**
  String get monday;

  /// No description provided for @saturday.
  ///
  /// In en, this message translates to:
  /// **'Saturday'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In en, this message translates to:
  /// **'Sunday'**
  String get sunday;

  /// No description provided for @ingredientHeader.
  ///
  /// In en, this message translates to:
  /// **'Header'**
  String get ingredientHeader;

  /// No description provided for @ingredientHeaderHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., For the sauce'**
  String get ingredientHeaderHint;

  /// No description provided for @settingsWeekStartDay.
  ///
  /// In en, this message translates to:
  /// **'Week starts on'**
  String get settingsWeekStartDay;

  /// No description provided for @settingsSurpriseMe.
  ///
  /// In en, this message translates to:
  /// **'Show \'Surprise Me\' card'**
  String get settingsSurpriseMe;

  /// No description provided for @settingsSurpriseMeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Show recipe suggestion card on home screen'**
  String get settingsSurpriseMeSubtitle;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsNotifCooking.
  ///
  /// In en, this message translates to:
  /// **'Cooking Reminders'**
  String get settingsNotifCooking;

  /// No description provided for @settingsNotifCookingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Meal plan alerts and cooking reminders'**
  String get settingsNotifCookingSubtitle;

  /// No description provided for @settingsNotifCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community Updates'**
  String get settingsNotifCommunity;

  /// No description provided for @settingsNotifCommunitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Downloads, ratings, and comments on your recipes'**
  String get settingsNotifCommunitySubtitle;

  /// No description provided for @settingsNotifAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get settingsNotifAchievements;

  /// No description provided for @settingsNotifAchievementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocks and milestone alerts'**
  String get settingsNotifAchievementsSubtitle;

  /// No description provided for @settingsNotifBuddy.
  ///
  /// In en, this message translates to:
  /// **'Buddy Reminders'**
  String get settingsNotifBuddy;

  /// No description provided for @settingsNotifBuddySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Buddy login streaks and coin bonuses'**
  String get settingsNotifBuddySubtitle;

  /// No description provided for @settingsNotifManagePreferences.
  ///
  /// In en, this message translates to:
  /// **'Manage notification preferences'**
  String get settingsNotifManagePreferences;

  /// No description provided for @settingsNotifNewDownloads.
  ///
  /// In en, this message translates to:
  /// **'Someone saves my recipe'**
  String get settingsNotifNewDownloads;

  /// No description provided for @settingsNotifNewDownloadsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From what you published in Community'**
  String get settingsNotifNewDownloadsSubtitle;

  /// No description provided for @settingsNotifRatingUpdates.
  ///
  /// In en, this message translates to:
  /// **'Rating updates'**
  String get settingsNotifRatingUpdates;

  /// No description provided for @settingsNotifRatingUpdatesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When your published recipe gets a new rating'**
  String get settingsNotifRatingUpdatesSubtitle;

  /// No description provided for @settingsNotifComments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get settingsNotifComments;

  /// No description provided for @settingsNotifCommentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When someone comments on your recipe'**
  String get settingsNotifCommentsSubtitle;

  /// No description provided for @settingsNotifSyncNote.
  ///
  /// In en, this message translates to:
  /// **'Notification preferences are synced with your account.'**
  String get settingsNotifSyncNote;

  /// No description provided for @tuesday.
  ///
  /// In en, this message translates to:
  /// **'Tuesday'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In en, this message translates to:
  /// **'Wednesday'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In en, this message translates to:
  /// **'Thursday'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In en, this message translates to:
  /// **'Friday'**
  String get friday;

  /// No description provided for @shoppingAddedToList.
  ///
  /// In en, this message translates to:
  /// **'Added {count} {count, plural, =1{item} other{items}} to \"{listName}\"'**
  String shoppingAddedToList(int count, String listName);

  /// No description provided for @shoppingAddedAndCombined.
  ///
  /// In en, this message translates to:
  /// **'Added {added} {added, plural, =1{item} other{items}} to \"{listName}\", {combined} combined'**
  String shoppingAddedAndCombined(int added, int combined, String listName);

  /// No description provided for @shoppingItemsUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}} updated on \"{listName}\"'**
  String shoppingItemsUpdated(int count, String listName);

  /// No description provided for @shoppingAddError.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String shoppingAddError(String message);

  /// No description provided for @editCookbook.
  ///
  /// In en, this message translates to:
  /// **'Edit Cookbook'**
  String get editCookbook;

  /// No description provided for @newCookbook.
  ///
  /// In en, this message translates to:
  /// **'New Cookbook'**
  String get newCookbook;

  /// No description provided for @tapToAddCoverImage.
  ///
  /// In en, this message translates to:
  /// **'Tap to add cover image'**
  String get tapToAddCoverImage;

  /// No description provided for @cookbookDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get cookbookDescriptionLabel;

  /// No description provided for @cookbookDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'A collection of recipes...'**
  String get cookbookDescriptionHint;

  /// No description provided for @cookbookNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a name'**
  String get cookbookNameRequired;

  /// No description provided for @addCover.
  ///
  /// In en, this message translates to:
  /// **'Add Cover'**
  String get addCover;

  /// No description provided for @recipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}}'**
  String recipeCount(int count);

  /// No description provided for @cookbookDeleteWithRecipes.
  ///
  /// In en, this message translates to:
  /// **'This cookbook contains {count} {count, plural, =1{recipe} other{recipes}}. {count, plural, =1{It} other{They}} will be moved to trash.\n\nAre you sure you want to delete \"{name}\"?'**
  String cookbookDeleteWithRecipes(int count, String name);

  /// No description provided for @cookbookDeleteConfirmNamed.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String cookbookDeleteConfirmNamed(String name);

  /// Menu item and dialog title for a cookbook someone else shares with you: stop being a member instead of deleting it.
  ///
  /// In en, this message translates to:
  /// **'Leave cookbook'**
  String get cookbookLeave;

  /// Confirmation before leaving a shared cookbook.
  ///
  /// In en, this message translates to:
  /// **'Leave \"{name}\"? It goes from this device, and the owner keeps every recipe in it. To get it back, ask for a new invite.'**
  String cookbookLeaveConfirm(String name);

  /// Shown when leaving a shared cookbook did not reach the server.
  ///
  /// In en, this message translates to:
  /// **'Could not leave the cookbook. Check your connection and try again.'**
  String get cookbookLeaveFailed;

  /// No description provided for @shareCookbook.
  ///
  /// In en, this message translates to:
  /// **'Share Cookbook'**
  String get shareCookbook;

  /// No description provided for @cookbookEmpty.
  ///
  /// In en, this message translates to:
  /// **'This cookbook has no recipes to share'**
  String get cookbookEmpty;

  /// No description provided for @recipes.
  ///
  /// In en, this message translates to:
  /// **'recipes'**
  String get recipes;

  /// No description provided for @sendSuggestion.
  ///
  /// In en, this message translates to:
  /// **'Send a Suggestion'**
  String get sendSuggestion;

  /// No description provided for @sendSuggestionSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Help us improve Recipe Spellbook'**
  String get sendSuggestionSubtitle;

  /// No description provided for @reportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a Bug'**
  String get reportBug;

  /// No description provided for @reportBugSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Something not working right?'**
  String get reportBugSubtitle;

  /// No description provided for @joinDiscord.
  ///
  /// In en, this message translates to:
  /// **'Join our Discord'**
  String get joinDiscord;

  /// No description provided for @joinDiscordSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get help, chat, and share recipes'**
  String get joinDiscordSubtitle;

  /// No description provided for @mealTypeAppetizer.
  ///
  /// In en, this message translates to:
  /// **'Appetizer'**
  String get mealTypeAppetizer;

  /// No description provided for @allergenContains.
  ///
  /// In en, this message translates to:
  /// **'Contains'**
  String get allergenContains;

  /// No description provided for @settingsIngredientLayout.
  ///
  /// In en, this message translates to:
  /// **'Ingredient layout'**
  String get settingsIngredientLayout;

  /// No description provided for @ingredientLayoutInline.
  ///
  /// In en, this message translates to:
  /// **'Inline: 1 tsp butter'**
  String get ingredientLayoutInline;

  /// No description provided for @ingredientLayoutColumnar.
  ///
  /// In en, this message translates to:
  /// **'Columnar: amounts aligned'**
  String get ingredientLayoutColumnar;

  /// No description provided for @settingsIngredientLayoutDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how ingredient amounts and names are displayed in recipes, shopping lists, and print.'**
  String get settingsIngredientLayoutDescription;

  /// No description provided for @ingredientLayoutInlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Amount, unit, and name flow together naturally'**
  String get ingredientLayoutInlineDescription;

  /// No description provided for @ingredientLayoutColumnarDescription.
  ///
  /// In en, this message translates to:
  /// **'Amounts aligned in a fixed column for easy scanning'**
  String get ingredientLayoutColumnarDescription;

  /// No description provided for @ingredientLayoutInfoText.
  ///
  /// In en, this message translates to:
  /// **'This setting applies to recipe view, shopping list generator, and printed recipes.'**
  String get ingredientLayoutInfoText;

  /// No description provided for @searchCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Search cookbooks...'**
  String get searchCookbooks;

  /// No description provided for @aboutWebsite.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// No description provided for @aboutPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get aboutPrivacyPolicy;

  /// No description provided for @aboutPrivacyPolicySub.
  ///
  /// In en, this message translates to:
  /// **'How we handle your data'**
  String get aboutPrivacyPolicySub;

  /// No description provided for @aboutTermsOfService.
  ///
  /// In en, this message translates to:
  /// **'Terms of service'**
  String get aboutTermsOfService;

  /// No description provided for @aboutTermsOfServiceSub.
  ///
  /// In en, this message translates to:
  /// **'Usage terms and conditions'**
  String get aboutTermsOfServiceSub;

  /// No description provided for @aboutCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get aboutCommunity;

  /// No description provided for @aboutCommunitySub.
  ///
  /// In en, this message translates to:
  /// **'Join our Discord'**
  String get aboutCommunitySub;

  /// No description provided for @aboutReportBug.
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get aboutReportBug;

  /// No description provided for @aboutReportBugSub.
  ///
  /// In en, this message translates to:
  /// **'Help us improve the app'**
  String get aboutReportBugSub;

  /// No description provided for @aboutRateApp.
  ///
  /// In en, this message translates to:
  /// **'Rate the app'**
  String get aboutRateApp;

  /// No description provided for @aboutRateAppSub.
  ///
  /// In en, this message translates to:
  /// **'Leave a review on the store'**
  String get aboutRateAppSub;

  /// No description provided for @aboutLicenses.
  ///
  /// In en, this message translates to:
  /// **'Open source licenses'**
  String get aboutLicenses;

  /// No description provided for @aboutLicensesSub.
  ///
  /// In en, this message translates to:
  /// **'Third-party software used'**
  String get aboutLicensesSub;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Sort Order'**
  String get sortOrder;

  /// No description provided for @ingredientAddHeader.
  ///
  /// In en, this message translates to:
  /// **'Add Header'**
  String get ingredientAddHeader;

  /// No description provided for @saveAsRecipe.
  ///
  /// In en, this message translates to:
  /// **'Save as Recipe'**
  String get saveAsRecipe;

  /// No description provided for @exportFullBackup.
  ///
  /// In en, this message translates to:
  /// **'Full Backup'**
  String get exportFullBackup;

  /// No description provided for @exportCookbooksRecipes.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks & Recipes'**
  String get exportCookbooksRecipes;

  /// No description provided for @exportShoppingLists.
  ///
  /// In en, this message translates to:
  /// **'Shopping Lists'**
  String get exportShoppingLists;

  /// No description provided for @exportMealPlans.
  ///
  /// In en, this message translates to:
  /// **'Meal Plans'**
  String get exportMealPlans;

  /// No description provided for @exportTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get exportTags;

  /// No description provided for @exportCategories.
  ///
  /// In en, this message translates to:
  /// **'Custom Categories'**
  String get exportCategories;

  /// No description provided for @exportCourses.
  ///
  /// In en, this message translates to:
  /// **'Custom Courses'**
  String get exportCourses;

  /// No description provided for @createRecipeManually.
  ///
  /// In en, this message translates to:
  /// **'Or create a recipe manually'**
  String get createRecipeManually;

  /// No description provided for @transferYourRecipes.
  ///
  /// In en, this message translates to:
  /// **'Transfer your recipes'**
  String get transferYourRecipes;

  /// No description provided for @transferUpgradeBanner.
  ///
  /// In en, this message translates to:
  /// **'Want automatic sync? Upgrade to Premium for cloud sync across all your devices.'**
  String get transferUpgradeBanner;

  /// No description provided for @transferCodeLength.
  ///
  /// In en, this message translates to:
  /// **'Code must be 6 characters'**
  String get transferCodeLength;

  /// No description provided for @transferItemRecipes.
  ///
  /// In en, this message translates to:
  /// **'All recipes'**
  String get transferItemRecipes;

  /// No description provided for @transferItemCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks & categories'**
  String get transferItemCookbooks;

  /// No description provided for @transferItemMealPlans.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get transferItemMealPlans;

  /// No description provided for @transferItemShoppingLists.
  ///
  /// In en, this message translates to:
  /// **'Shopping lists'**
  String get transferItemShoppingLists;

  /// No description provided for @transferItemSettings.
  ///
  /// In en, this message translates to:
  /// **'App settings'**
  String get transferItemSettings;

  /// No description provided for @transferItemAccount.
  ///
  /// In en, this message translates to:
  /// **'Account sign-in (if sender is logged in)'**
  String get transferItemAccount;

  /// No description provided for @codeCopied.
  ///
  /// In en, this message translates to:
  /// **'Code copied!'**
  String get codeCopied;

  /// No description provided for @transferTitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer Data'**
  String get transferTitle;

  /// No description provided for @transferReceiveSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter a code or scan QR from the sending device'**
  String get transferReceiveSubtitle;

  /// No description provided for @transferPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing your data...'**
  String get transferPreparing;

  /// No description provided for @transferFailed.
  ///
  /// In en, this message translates to:
  /// **'Transfer failed'**
  String get transferFailed;

  /// No description provided for @transferScanDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR on your other device, or enter the code below.'**
  String get transferScanDesc;

  /// No description provided for @transferReady.
  ///
  /// In en, this message translates to:
  /// **'Ready to transfer'**
  String get transferReady;

  /// No description provided for @transferCodeExpires.
  ///
  /// In en, this message translates to:
  /// **'This code works for 15 minutes'**
  String get transferCodeExpires;

  /// No description provided for @transferCodeExpiresAt.
  ///
  /// In en, this message translates to:
  /// **'This code expires at {time}'**
  String transferCodeExpiresAt(String time);

  /// No description provided for @transferPhotosLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo did not fit into the transfer and stays on this device.} other{{count} photos did not fit into the transfer and stay on this device.}} To move everything with every photo, do not use this code. Use Export Data in Settings on this device and Import Data on the other instead.'**
  String transferPhotosLeftOut(int count);

  /// No description provided for @transferPhotosLeftOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Not every photo fits'**
  String get transferPhotosLeftOutTitle;

  /// No description provided for @transferPhotosLeftOutAsk.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo does not fit into a transfer and would stay on this device.} other{{count} photos do not fit into a transfer and would stay on this device.}} A backup file carries every photo: cancel, then use Export Data in Settings on this device and Import Data on the other. Use one or the other. A backup imported after a transfer adds every recipe a second time.'**
  String transferPhotosLeftOutAsk(int count);

  /// No description provided for @transferSendWithoutPhotos.
  ///
  /// In en, this message translates to:
  /// **'Send without them'**
  String get transferSendWithoutPhotos;

  /// No description provided for @transferSignInToSend.
  ///
  /// In en, this message translates to:
  /// **'Sign in to send your recipes to another device. The device that receives them does not need an account.'**
  String get transferSignInToSend;

  /// No description provided for @transferComplete.
  ///
  /// In en, this message translates to:
  /// **'Transfer complete!'**
  String get transferComplete;

  /// No description provided for @transferAlreadyHere.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe was already on this device and was left as it is.} other{{count} recipes were already on this device and were left as they are.}}'**
  String transferAlreadyHere(int count);

  /// No description provided for @transferAccountSynced.
  ///
  /// In en, this message translates to:
  /// **'Account signed in from sender'**
  String get transferAccountSynced;

  /// No description provided for @transferScanQr.
  ///
  /// In en, this message translates to:
  /// **'Scan the code'**
  String get transferScanQr;

  /// No description provided for @transferScanQrDesc.
  ///
  /// In en, this message translates to:
  /// **'Point your camera at the QR on the other device'**
  String get transferScanQrDesc;

  /// No description provided for @transferEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter transfer code'**
  String get transferEnterCode;

  /// No description provided for @transferWhatMoves.
  ///
  /// In en, this message translates to:
  /// **'What gets transferred:'**
  String get transferWhatMoves;

  /// No description provided for @transferMergeNote.
  ///
  /// In en, this message translates to:
  /// **'Existing data on this device will be merged. Duplicates are skipped.'**
  String get transferMergeNote;

  /// No description provided for @transferErrorTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Your library is too large to send in one transfer. Use Export Data in Settings to make a backup file, and Import Data on the other device.'**
  String get transferErrorTooLarge;

  /// No description provided for @transferErrorOffline.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the server. Check your connection and try again.'**
  String get transferErrorOffline;

  /// No description provided for @transferErrorServer.
  ///
  /// In en, this message translates to:
  /// **'The server could not complete the transfer. Try again in a moment.'**
  String get transferErrorServer;

  /// No description provided for @transferErrorCodeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Transfer code not found. Check the code and try again.'**
  String get transferErrorCodeNotFound;

  /// No description provided for @transferErrorCodeExpired.
  ///
  /// In en, this message translates to:
  /// **'This transfer code has expired. Create a new one on the sending device.'**
  String get transferErrorCodeExpired;

  /// No description provided for @transferErrorCodeUsed.
  ///
  /// In en, this message translates to:
  /// **'This transfer code has already been used. If the transfer did not finish, create a new code on the sending device. Nothing will be imported twice.'**
  String get transferErrorCodeUsed;

  /// No description provided for @transferErrorSyncRunning.
  ///
  /// In en, this message translates to:
  /// **'A sync is in progress. Try again in a moment.'**
  String get transferErrorSyncRunning;

  /// No description provided for @transferErrorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This transfer could not be read. Create a new code on the sending device.'**
  String get transferErrorUnreadable;

  /// No description provided for @transferErrorNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The transfer arrived but could not be saved. Nothing on this device was changed. Try again with the same code.'**
  String get transferErrorNotSaved;

  /// No description provided for @transferPointCamera.
  ///
  /// In en, this message translates to:
  /// **'Point at the QR code on the sending device'**
  String get transferPointCamera;

  /// No description provided for @labelPrepMin.
  ///
  /// In en, this message translates to:
  /// **'Prep (min)'**
  String get labelPrepMin;

  /// No description provided for @labelCookMin.
  ///
  /// In en, this message translates to:
  /// **'Cook (min)'**
  String get labelCookMin;

  /// No description provided for @labelTotalCal.
  ///
  /// In en, this message translates to:
  /// **'Total cal'**
  String get labelTotalCal;

  /// No description provided for @labelCalPerServing.
  ///
  /// In en, this message translates to:
  /// **'Cal/serving'**
  String get labelCalPerServing;

  /// No description provided for @tooltipViewSize.
  ///
  /// In en, this message translates to:
  /// **'View size'**
  String get tooltipViewSize;

  /// No description provided for @pantryClearTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear pantry?'**
  String get pantryClearTitle;

  /// No description provided for @pantryAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add item to pantry...'**
  String get pantryAddHint;

  /// No description provided for @pantryAddStaples.
  ///
  /// In en, this message translates to:
  /// **'Add all staples'**
  String get pantryAddStaples;

  /// No description provided for @pantrySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search pantry...'**
  String get pantrySearchHint;

  /// No description provided for @settingsRecipesShopping.
  ///
  /// In en, this message translates to:
  /// **'Recipes & Shopping'**
  String get settingsRecipesShopping;

  /// No description provided for @settingsAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get settingsAdvanced;

  /// No description provided for @settingsAdvancedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tags, courses, categories & more'**
  String get settingsAdvancedSubtitle;

  /// No description provided for @settingsRestoreDefaults.
  ///
  /// In en, this message translates to:
  /// **'Restore default recipes'**
  String get settingsRestoreDefaults;

  /// No description provided for @settingsRestoreDefaultsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Re-add the 10 starter recipes'**
  String get settingsRestoreDefaultsSubtitle;

  /// No description provided for @settingsRestoreDefaultsConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add 10 starter recipes to your cookbook? Existing recipes won\'t be affected.'**
  String get settingsRestoreDefaultsConfirm;

  /// No description provided for @settingsDeleteData.
  ///
  /// In en, this message translates to:
  /// **'Delete data'**
  String get settingsDeleteData;

  /// No description provided for @settingsDeleteDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Erase app or cloud data'**
  String get settingsDeleteDataSubtitle;

  /// No description provided for @settingsUpgradeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync, photos & more'**
  String get settingsUpgradeSubtitle;

  /// No description provided for @settingsTextSizeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Adjust text size across the entire app'**
  String get settingsTextSizeSubtitle;

  /// No description provided for @settingsGoogleOrApple.
  ///
  /// In en, this message translates to:
  /// **'Google or Apple'**
  String get settingsGoogleOrApple;

  /// No description provided for @alwaysVisible.
  ///
  /// In en, this message translates to:
  /// **'Always visible'**
  String get alwaysVisible;

  /// No description provided for @chartNumbers.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get chartNumbers;

  /// No description provided for @chartDonut.
  ///
  /// In en, this message translates to:
  /// **'Donut'**
  String get chartDonut;

  /// No description provided for @chartBars.
  ///
  /// In en, this message translates to:
  /// **'Bars'**
  String get chartBars;

  /// No description provided for @unitKcal.
  ///
  /// In en, this message translates to:
  /// **'kcal'**
  String get unitKcal;

  /// No description provided for @nutritionCustomScale.
  ///
  /// In en, this message translates to:
  /// **'Custom Scale'**
  String get nutritionCustomScale;

  /// No description provided for @nutritionScaleLabel.
  ///
  /// In en, this message translates to:
  /// **'Scale multiplier'**
  String get nutritionScaleLabel;

  /// No description provided for @nutritionScaleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0.5, 1.5, 3.0'**
  String get nutritionScaleHint;

  /// No description provided for @nutritionSet.
  ///
  /// In en, this message translates to:
  /// **'Set'**
  String get nutritionSet;

  /// No description provided for @nutritionApplyRecalculate.
  ///
  /// In en, this message translates to:
  /// **'Apply & Recalculate'**
  String get nutritionApplyRecalculate;

  /// No description provided for @calAbbrev.
  ///
  /// In en, this message translates to:
  /// **'Cal'**
  String get calAbbrev;

  /// No description provided for @nutritionServingSizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 1 cup, 100g'**
  String get nutritionServingSizeHint;

  /// No description provided for @shoppingExportList.
  ///
  /// In en, this message translates to:
  /// **'Export list'**
  String get shoppingExportList;

  /// No description provided for @shoppingExportListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share as a text file or backup'**
  String get shoppingExportListSubtitle;

  /// No description provided for @shoppingImportList.
  ///
  /// In en, this message translates to:
  /// **'Import list'**
  String get shoppingImportList;

  /// No description provided for @shoppingImportListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add items from a file, photo, or text'**
  String get shoppingImportListSubtitle;

  /// No description provided for @shoppingScanBarcodeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Look up a product to add'**
  String get shoppingScanBarcodeSubtitle;

  /// No description provided for @exportBackupFile.
  ///
  /// In en, this message translates to:
  /// **'Backup file'**
  String get exportBackupFile;

  /// No description provided for @exportBackupFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'For transferring to another device or app'**
  String get exportBackupFileSubtitle;

  /// No description provided for @exportFormattedList.
  ///
  /// In en, this message translates to:
  /// **'Formatted list'**
  String get exportFormattedList;

  /// No description provided for @exportFormattedListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'With checkboxes, great for notes apps'**
  String get exportFormattedListSubtitle;

  /// No description provided for @exportPlainText.
  ///
  /// In en, this message translates to:
  /// **'Plain text'**
  String get exportPlainText;

  /// No description provided for @exportPlainTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Simple list, paste anywhere'**
  String get exportPlainTextSubtitle;

  /// No description provided for @importFromBackupFile.
  ///
  /// In en, this message translates to:
  /// **'From backup file'**
  String get importFromBackupFile;

  /// No description provided for @importFromBackupSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a Recipe Spellbook backup'**
  String get importFromBackupSubtitle;

  /// No description provided for @importFromTextShoppingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste or type a list of items'**
  String get importFromTextShoppingSubtitle;

  /// No description provided for @importFromPhotoOcrSubtitle.
  ///
  /// In en, this message translates to:
  /// **'OCR scan a handwritten or printed list'**
  String get importFromPhotoOcrSubtitle;

  /// No description provided for @importFromPhotoGallerySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Take a photo or pick from gallery'**
  String get importFromPhotoGallerySubtitle;

  /// No description provided for @shoppingSendToStore.
  ///
  /// In en, this message translates to:
  /// **'Send to store'**
  String get shoppingSendToStore;

  /// No description provided for @shoppingSendToCart.
  ///
  /// In en, this message translates to:
  /// **'Send to cart'**
  String get shoppingSendToCart;

  /// No description provided for @shoppingCopyToClipboard.
  ///
  /// In en, this message translates to:
  /// **'Copy list to clipboard'**
  String get shoppingCopyToClipboard;

  /// No description provided for @shoppingGoToCart.
  ///
  /// In en, this message translates to:
  /// **'Go to cart'**
  String get shoppingGoToCart;

  /// No description provided for @shoppingAddItems.
  ///
  /// In en, this message translates to:
  /// **'Add items'**
  String get shoppingAddItems;

  /// No description provided for @shoppingAddItemHintLong.
  ///
  /// In en, this message translates to:
  /// **'e.g. 2 cups flour, chicken breast...'**
  String get shoppingAddItemHintLong;

  /// No description provided for @importReviewItems.
  ///
  /// In en, this message translates to:
  /// **'Review items'**
  String get importReviewItems;

  /// No description provided for @importNoItemsDetected.
  ///
  /// In en, this message translates to:
  /// **'No items detected'**
  String get importNoItemsDetected;

  /// No description provided for @mealPlanDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get mealPlanDate;

  /// No description provided for @mealPlanThisWeekend.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get mealPlanThisWeekend;

  /// No description provided for @menuKitchenBuddy.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Buddy'**
  String get menuKitchenBuddy;

  /// No description provided for @menuTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get menuTools;

  /// No description provided for @menuSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get menuSupport;

  /// No description provided for @menuHowCanWeHelp.
  ///
  /// In en, this message translates to:
  /// **'How can we help?'**
  String get menuHowCanWeHelp;

  /// No description provided for @menuGetInTouch.
  ///
  /// In en, this message translates to:
  /// **'Get in touch or browse our guides.'**
  String get menuGetInTouch;

  /// No description provided for @menuVisitWebsite.
  ///
  /// In en, this message translates to:
  /// **'Visit our Website'**
  String get menuVisitWebsite;

  /// No description provided for @feedbackTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get feedbackTitleLabel;

  /// No description provided for @feedbackDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get feedbackDetailsLabel;

  /// No description provided for @feedbackDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get feedbackDescriptionLabel;

  /// No description provided for @menuSigningIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get menuSigningIn;

  /// No description provided for @menuSignInSync.
  ///
  /// In en, this message translates to:
  /// **'Sign in to sync & back up'**
  String get menuSignInSync;

  /// No description provided for @tagsSave.
  ///
  /// In en, this message translates to:
  /// **'Save Tags'**
  String get tagsSave;

  /// No description provided for @recipeFieldCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get recipeFieldCategories;

  /// No description provided for @selectCategories.
  ///
  /// In en, this message translates to:
  /// **'Select categories'**
  String get selectCategories;

  /// No description provided for @searchOrCreateNew.
  ///
  /// In en, this message translates to:
  /// **'Search or create new...'**
  String get searchOrCreateNew;

  /// No description provided for @noMatchesFound.
  ///
  /// In en, this message translates to:
  /// **'No matches found'**
  String get noMatchesFound;

  /// No description provided for @taxonomyAddCategoryNew.
  ///
  /// In en, this message translates to:
  /// **'Add as new category'**
  String get taxonomyAddCategoryNew;

  /// No description provided for @ingredientSubstitutionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Substitutions'**
  String get ingredientSubstitutionsTitle;

  /// No description provided for @ingredientSubstitutionsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for an ingredient...'**
  String get ingredientSubstitutionsSearch;

  /// No description provided for @ingredientSubstitutionsSearchAll.
  ///
  /// In en, this message translates to:
  /// **'Search all substitutions'**
  String get ingredientSubstitutionsSearchAll;

  /// No description provided for @ingredientName.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Name'**
  String get ingredientName;

  /// No description provided for @ingredientNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. turmeric, tahini, miso'**
  String get ingredientNameHint;

  /// No description provided for @ingredientBulkHint.
  ///
  /// In en, this message translates to:
  /// **'Enter one ingredient per line:\n\n2 cups flour\n1 tsp salt\n3 eggs'**
  String get ingredientBulkHint;

  /// No description provided for @viewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
  String get viewPlans;

  /// No description provided for @renewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get renewsLabel;

  /// No description provided for @upgradeToProUnlock.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro to unlock'**
  String get upgradeToProUnlock;

  /// No description provided for @kitchenBuddyTitle.
  ///
  /// In en, this message translates to:
  /// **'Kitchen Buddy'**
  String get kitchenBuddyTitle;

  /// No description provided for @kitchenBuddyCloset.
  ///
  /// In en, this message translates to:
  /// **'Closet'**
  String get kitchenBuddyCloset;

  /// No description provided for @kitchenBuddyShop.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get kitchenBuddyShop;

  /// No description provided for @kitchenBuddyAchievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get kitchenBuddyAchievements;

  /// No description provided for @kitchenBuddyStreakDays.
  ///
  /// In en, this message translates to:
  /// **'{count} day streak'**
  String kitchenBuddyStreakDays(int count);

  /// No description provided for @kitchenBuddyClosetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No items yet! Visit the Shop to get started.'**
  String get kitchenBuddyClosetEmpty;

  /// No description provided for @kitchenBuddyShopOwnEverything.
  ///
  /// In en, this message translates to:
  /// **'You own everything!'**
  String get kitchenBuddyShopOwnEverything;

  /// No description provided for @kitchenBuddyShopCheckBack.
  ///
  /// In en, this message translates to:
  /// **'Check back when new items are added.'**
  String get kitchenBuddyShopCheckBack;

  /// No description provided for @kitchenBuddyConfirmPurchase.
  ///
  /// In en, this message translates to:
  /// **'Buy {itemName}?'**
  String kitchenBuddyConfirmPurchase(String itemName);

  /// No description provided for @kitchenBuddyCostSummary.
  ///
  /// In en, this message translates to:
  /// **'This will cost 🪙 {price} Spice Coins.'**
  String kitchenBuddyCostSummary(int price);

  /// No description provided for @kitchenBuddyBuy.
  ///
  /// In en, this message translates to:
  /// **'Buy'**
  String get kitchenBuddyBuy;

  /// No description provided for @kitchenBuddyPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchased {itemName}!'**
  String kitchenBuddyPurchaseSuccess(String itemName);

  /// No description provided for @kitchenBuddyNotEnoughCoins.
  ///
  /// In en, this message translates to:
  /// **'Not enough coins'**
  String get kitchenBuddyNotEnoughCoins;

  /// No description provided for @kitchenBuddyRequires.
  ///
  /// In en, this message translates to:
  /// **'Requires: {achievementName}'**
  String kitchenBuddyRequires(String achievementName);

  /// No description provided for @kitchenBuddyNamingTitle.
  ///
  /// In en, this message translates to:
  /// **'Name Your Buddy'**
  String get kitchenBuddyNamingTitle;

  /// No description provided for @kitchenBuddyIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Meet your Kitchen Buddy!'**
  String get kitchenBuddyIntroTitle;

  /// No description provided for @kitchenBuddyIntroDescription.
  ///
  /// In en, this message translates to:
  /// **'This little chef will be your kitchen companion.\nCook recipes and earn coins to dress them up!'**
  String get kitchenBuddyIntroDescription;

  /// No description provided for @kitchenBuddyNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Buddy Name'**
  String get kitchenBuddyNameLabel;

  /// No description provided for @kitchenBuddyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter a name...'**
  String get kitchenBuddyNameHint;

  /// No description provided for @kitchenBuddyCreate.
  ///
  /// In en, this message translates to:
  /// **'Create Buddy'**
  String get kitchenBuddyCreate;

  /// No description provided for @settingsNoMatchingSettings.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get settingsNoMatchingSettings;

  /// No description provided for @settingsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settingsSearchHint;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get textSizeDefault;

  /// No description provided for @textSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get textSizeMedium;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra Large'**
  String get textSizeExtraLarge;

  /// No description provided for @resetDataClearedDesc.
  ///
  /// In en, this message translates to:
  /// **'All data has been cleared successfully.\n\nWould you like to import the 10 default starter recipes?'**
  String get resetDataClearedDesc;

  /// No description provided for @yesImport.
  ///
  /// In en, this message translates to:
  /// **'Yes, Import'**
  String get yesImport;

  /// No description provided for @importingDefaultRecipes.
  ///
  /// In en, this message translates to:
  /// **'Importing default recipes...'**
  String get importingDefaultRecipes;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get checking;

  /// No description provided for @connectedTapToManage.
  ///
  /// In en, this message translates to:
  /// **'Connected • Tap to manage'**
  String get connectedTapToManage;

  /// No description provided for @notConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get notConnected;

  /// No description provided for @tapToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign in'**
  String get tapToSignIn;

  /// No description provided for @noneSelected.
  ///
  /// In en, this message translates to:
  /// **'None Selected'**
  String get noneSelected;

  /// No description provided for @partialBackup.
  ///
  /// In en, this message translates to:
  /// **'Partial Backup'**
  String get partialBackup;

  /// No description provided for @settingsShopping.
  ///
  /// In en, this message translates to:
  /// **'Shopping & Planning'**
  String get settingsShopping;

  /// No description provided for @settingsManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManage;

  /// No description provided for @manageTags.
  ///
  /// In en, this message translates to:
  /// **'Manage Tags'**
  String get manageTags;

  /// No description provided for @tagsApplied.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{tag} other{tags}} applied'**
  String tagsApplied(int count);

  /// No description provided for @tagsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit \"{name}\"'**
  String tagsEditTitle(String name);

  /// No description provided for @tagsEditComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Tag editing coming soon!'**
  String get tagsEditComingSoon;

  /// No description provided for @tagsRecipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}}'**
  String tagsRecipeCount(int count);

  /// No description provided for @communityMyPublications.
  ///
  /// In en, this message translates to:
  /// **'My publications'**
  String get communityMyPublications;

  /// No description provided for @communitySearchCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Search cookbooks...'**
  String get communitySearchCookbooks;

  /// No description provided for @communitySortRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get communitySortRecent;

  /// No description provided for @communitySortPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get communitySortPopular;

  /// No description provided for @communitySortMostDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get communitySortMostDownloaded;

  /// No description provided for @communityNoResultsFor.
  ///
  /// In en, this message translates to:
  /// **'No results for \"{query}\"'**
  String communityNoResultsFor(String query);

  /// No description provided for @communityNoCookbooksYet.
  ///
  /// In en, this message translates to:
  /// **'No cookbooks yet'**
  String get communityNoCookbooksYet;

  /// No description provided for @communityClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get communityClearSearch;

  /// No description provided for @communityPublish.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get communityPublish;

  /// No description provided for @communityByPublisher.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String communityByPublisher(String name);

  /// No description provided for @communityRecipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recipes'**
  String communityRecipeCount(int count);

  /// No description provided for @communityPublishCookbook.
  ///
  /// In en, this message translates to:
  /// **'Publish Cookbook'**
  String get communityPublishCookbook;

  /// No description provided for @communitySignInToPublish.
  ///
  /// In en, this message translates to:
  /// **'Sign in to publish'**
  String get communitySignInToPublish;

  /// No description provided for @communitySignInToPublishMessage.
  ///
  /// In en, this message translates to:
  /// **'You need an account to share cookbooks with the community.'**
  String get communitySignInToPublishMessage;

  /// No description provided for @communityGoToSettings.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings'**
  String get communityGoToSettings;

  /// No description provided for @communityNoCookbooksToPublish.
  ///
  /// In en, this message translates to:
  /// **'No cookbooks to publish'**
  String get communityNoCookbooksToPublish;

  /// No description provided for @communityPublishInfo.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks need at least 5 recipes to publish. Your recipes will be shared as a snapshot, updates won\'t sync.'**
  String get communityPublishInfo;

  /// No description provided for @communitySelectCookbook.
  ///
  /// In en, this message translates to:
  /// **'Select a cookbook to publish'**
  String get communitySelectCookbook;

  /// No description provided for @communityNeedMinRecipes.
  ///
  /// In en, this message translates to:
  /// **'Need at least 5 recipes to publish (has {count})'**
  String communityNeedMinRecipes(int count);

  /// No description provided for @communityPublishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish to Community?'**
  String get communityPublishConfirmTitle;

  /// No description provided for @communityPublishConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This will share \"{name}\" ({count} recipes) publicly. Anyone can browse and download it.\n\nYou can unpublish it anytime.'**
  String communityPublishConfirmMessage(String name, int count);

  /// No description provided for @communityPublishSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" published to the community!'**
  String communityPublishSuccess(String name);

  /// No description provided for @communityPublishFailed.
  ///
  /// In en, this message translates to:
  /// **'Publish failed'**
  String get communityPublishFailed;

  /// No description provided for @communityRecipeCountNeedMore.
  ///
  /// In en, this message translates to:
  /// **'{count} recipes (need 5+)'**
  String communityRecipeCountNeedMore(int count);

  /// No description provided for @communityNoPublicationsYet.
  ///
  /// In en, this message translates to:
  /// **'No publications yet'**
  String get communityNoPublicationsYet;

  /// No description provided for @communityNoPublicationsMessage.
  ///
  /// In en, this message translates to:
  /// **'Publish a cookbook to share it with the community.'**
  String get communityNoPublicationsMessage;

  /// No description provided for @communityUnpublish.
  ///
  /// In en, this message translates to:
  /// **'Unpublish'**
  String get communityUnpublish;

  /// No description provided for @communityUnpublishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish?'**
  String get communityUnpublishConfirmTitle;

  /// No description provided for @communityUnpublishConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\" from the community? People who already downloaded it will keep their copy.'**
  String communityUnpublishConfirmMessage(String title);

  /// No description provided for @communityUnpublishSuccess.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" unpublished'**
  String communityUnpublishSuccess(String title);

  /// No description provided for @communityUnpublishFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to unpublish'**
  String get communityUnpublishFailed;

  /// No description provided for @communityRemovedByModeration.
  ///
  /// In en, this message translates to:
  /// **'Removed by moderation'**
  String get communityRemovedByModeration;

  /// No description provided for @communityPublicationStats.
  ///
  /// In en, this message translates to:
  /// **'{recipeCount} recipes, {downloadCount} downloads, {timeAgo}'**
  String communityPublicationStats(int recipeCount, int downloadCount, String timeAgo);

  /// No description provided for @communityPublicationNotFound.
  ///
  /// In en, this message translates to:
  /// **'Publication not found'**
  String get communityPublicationNotFound;

  /// No description provided for @communityReport.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get communityReport;

  /// No description provided for @communityReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Report this cookbook'**
  String get communityReportTitle;

  /// No description provided for @communityReportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or low quality'**
  String get communityReportSpam;

  /// No description provided for @communityReportInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get communityReportInappropriate;

  /// No description provided for @communityReportStolen.
  ///
  /// In en, this message translates to:
  /// **'Stolen / copied recipes'**
  String get communityReportStolen;

  /// No description provided for @communityReportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get communityReportOther;

  /// No description provided for @communityReportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Report submitted. Thank you!'**
  String get communityReportSuccess;

  /// No description provided for @communitySignInToReport.
  ///
  /// In en, this message translates to:
  /// **'Sign in to report content'**
  String get communitySignInToReport;

  /// No description provided for @communityDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get communityDownloadFailed;

  /// No description provided for @communityDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'Downloaded \"{title}\", {count} {count, plural, =1{recipe} other{recipes}} added!'**
  String communityDownloadSuccess(String title, int count);

  /// No description provided for @communityDownloadFailedError.
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String communityDownloadFailedError(String error);

  /// No description provided for @communityDownloadCount.
  ///
  /// In en, this message translates to:
  /// **'{count} downloads'**
  String communityDownloadCount(int count);

  /// No description provided for @communityDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get communityDownloading;

  /// No description provided for @communityDownloadToMyCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Download to My Cookbooks'**
  String get communityDownloadToMyCookbooks;

  /// No description provided for @communityPrepTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m prep'**
  String communityPrepTime(int minutes);

  /// No description provided for @communityCookTime.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m cook'**
  String communityCookTime(int minutes);

  /// No description provided for @communityServingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{serving} other{servings}}'**
  String communityServingsCount(int count);

  /// No description provided for @communityIngredientCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{ingredient} other{ingredients}}'**
  String communityIngredientCount(int count);

  /// No description provided for @deleteRecipesTrashMessage.
  ///
  /// In en, this message translates to:
  /// **'Recipes will be moved to trash. You can restore them later.'**
  String get deleteRecipesTrashMessage;

  /// No description provided for @hintTitleExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., Grandma\'s Apple Pie'**
  String get hintTitleExample;

  /// No description provided for @hintDescription.
  ///
  /// In en, this message translates to:
  /// **'A brief description of the recipe'**
  String get hintDescription;

  /// No description provided for @hintServingsExample.
  ///
  /// In en, this message translates to:
  /// **'e.g., 4'**
  String get hintServingsExample;

  /// No description provided for @prepMin.
  ///
  /// In en, this message translates to:
  /// **'Prep (min)'**
  String get prepMin;

  /// No description provided for @cookMin.
  ///
  /// In en, this message translates to:
  /// **'Cook (min)'**
  String get cookMin;

  /// No description provided for @hintNotes.
  ///
  /// In en, this message translates to:
  /// **'Tips, variations, storage instructions...'**
  String get hintNotes;

  /// No description provided for @pinchToZoomCropped.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom. Cropped area will be saved'**
  String get pinchToZoomCropped;

  /// No description provided for @pinchToZoomOrUseAsIs.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom and crop. Or use as-is'**
  String get pinchToZoomOrUseAsIs;

  /// No description provided for @savingLabel.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get savingLabel;

  /// No description provided for @emptyHeader.
  ///
  /// In en, this message translates to:
  /// **'(empty header)'**
  String get emptyHeader;

  /// No description provided for @emptyIngredient.
  ///
  /// In en, this message translates to:
  /// **'(empty ingredient)'**
  String get emptyIngredient;

  /// No description provided for @recipeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recipe updated!'**
  String get recipeUpdated;

  /// No description provided for @nutritionLessInfo.
  ///
  /// In en, this message translates to:
  /// **'Less info'**
  String get nutritionLessInfo;

  /// No description provided for @nutritionMoreInfo.
  ///
  /// In en, this message translates to:
  /// **'More info'**
  String get nutritionMoreInfo;

  /// No description provided for @scaleOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original: {servings}'**
  String scaleOriginal(String servings);

  /// No description provided for @scaleAdjustQuantities.
  ///
  /// In en, this message translates to:
  /// **'Adjust ingredient quantities'**
  String get scaleAdjustQuantities;

  /// No description provided for @scaleOriginalLabel.
  ///
  /// In en, this message translates to:
  /// **'1x (Original)'**
  String get scaleOriginalLabel;

  /// No description provided for @stepWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'This step will be permanently removed.'**
  String get stepWillBeRemoved;

  /// No description provided for @stepsWillBeRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This step} other{These {count} steps}} will be permanently removed.'**
  String stepsWillBeRemoved(int count);

  /// No description provided for @stepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 step} other{{count} steps}}'**
  String stepCount(int count);

  /// No description provided for @instructionsNoSteps.
  ///
  /// In en, this message translates to:
  /// **'No instructions yet'**
  String get instructionsNoSteps;

  /// No description provided for @instructionsAddStepsGuide.
  ///
  /// In en, this message translates to:
  /// **'Add steps to guide through the recipe'**
  String get instructionsAddStepsGuide;

  /// No description provided for @pinchToZoomPreview.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom. This is how your photo will look'**
  String get pinchToZoomPreview;

  /// No description provided for @ingredientCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 ingredient} other{{count} ingredients}}'**
  String ingredientCount(int count);

  /// No description provided for @ingredientPerLineHint.
  ///
  /// In en, this message translates to:
  /// **'Enter one ingredient per line:\n\n2 cups flour\n1 tsp salt\n3 eggs'**
  String get ingredientPerLineHint;

  /// No description provided for @ingredientTip.
  ///
  /// In en, this message translates to:
  /// **'Tip: Enter one ingredient per line. Press Enter after each ingredient.'**
  String get ingredientTip;

  /// No description provided for @cookbookEditSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Rename, cover photo'**
  String get cookbookEditSubtitle;

  /// No description provided for @shareCookbookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link, family, or community'**
  String get shareCookbookSubtitle;

  /// No description provided for @shareNamedCookbook.
  ///
  /// In en, this message translates to:
  /// **'Share \"{name}\"'**
  String shareNamedCookbook(String name);

  /// No description provided for @shareNamedList.
  ///
  /// In en, this message translates to:
  /// **'Share \"{name}\"'**
  String shareNamedList(String name);

  /// No description provided for @shareAsTextDescription.
  ///
  /// In en, this message translates to:
  /// **'Send list items as plain text'**
  String get shareAsTextDescription;

  /// No description provided for @oneTimeLink.
  ///
  /// In en, this message translates to:
  /// **'One-Time Link'**
  String get oneTimeLink;

  /// No description provided for @oneTimeLinkDescription.
  ///
  /// In en, this message translates to:
  /// **'Free • 24h expiry • Anyone can download'**
  String get oneTimeLinkDescription;

  /// No description provided for @familyShare.
  ///
  /// In en, this message translates to:
  /// **'Family Share'**
  String get familyShare;

  /// No description provided for @familyShareDescription.
  ///
  /// In en, this message translates to:
  /// **'Real-time sync with family members'**
  String get familyShareDescription;

  /// No description provided for @postToCommunity.
  ///
  /// In en, this message translates to:
  /// **'Post to Community'**
  String get postToCommunity;

  /// No description provided for @postToCommunityDescription.
  ///
  /// In en, this message translates to:
  /// **'Publish for anyone to discover & download'**
  String get postToCommunityDescription;

  /// No description provided for @signInToShare.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create share links'**
  String get signInToShare;

  /// No description provided for @generatingLink.
  ///
  /// In en, this message translates to:
  /// **'Generating link...'**
  String get generatingLink;

  /// No description provided for @failedToCreateLink.
  ///
  /// In en, this message translates to:
  /// **'Failed to create link'**
  String get failedToCreateLink;

  /// No description provided for @linkCreated.
  ///
  /// In en, this message translates to:
  /// **'Link Created!'**
  String get linkCreated;

  /// No description provided for @expiresIn24Hours.
  ///
  /// In en, this message translates to:
  /// **'Expires in 24 hours'**
  String get expiresIn24Hours;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied!'**
  String get linkCopied;

  /// No description provided for @unlockFeature.
  ///
  /// In en, this message translates to:
  /// **'Unlock {feature}'**
  String unlockFeature(String feature);

  /// No description provided for @notNow.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get notNow;

  /// No description provided for @upgradeButton.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get upgradeButton;

  /// No description provided for @publishMinRecipes.
  ///
  /// In en, this message translates to:
  /// **'Need at least 10 recipes to publish (has {count})'**
  String publishMinRecipes(int count);

  /// No description provided for @publishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Post to Community?'**
  String get publishConfirmTitle;

  /// No description provided for @publishConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" ({count} recipes) will be publicly visible. Anyone can browse and download it.\n\nYou can remove it anytime from Community → My publications.'**
  String publishConfirmMessage(String name, int count);

  /// No description provided for @publishButton.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishButton;

  /// No description provided for @selectCourse.
  ///
  /// In en, this message translates to:
  /// **'Select Course'**
  String get selectCourse;

  /// No description provided for @selectCategory.
  ///
  /// In en, this message translates to:
  /// **'Select Category'**
  String get selectCategory;

  /// No description provided for @taxonomyNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get taxonomyNone;

  /// No description provided for @createTaxonomy.
  ///
  /// In en, this message translates to:
  /// **'Create \"{name}\"'**
  String createTaxonomy(String name);

  /// No description provided for @addAsNewCourse.
  ///
  /// In en, this message translates to:
  /// **'Add as new course'**
  String get addAsNewCourse;

  /// No description provided for @addAsNewCategory.
  ///
  /// In en, this message translates to:
  /// **'Add as new category'**
  String get addAsNewCategory;

  /// No description provided for @doneWithCount.
  ///
  /// In en, this message translates to:
  /// **'Done ({count})'**
  String doneWithCount(int count);

  /// No description provided for @quickAccessEmptyAll.
  ///
  /// In en, this message translates to:
  /// **'No quick access recipes yet'**
  String get quickAccessEmptyAll;

  /// No description provided for @quickAccessEmptyMealPlan.
  ///
  /// In en, this message translates to:
  /// **'No meals planned'**
  String get quickAccessEmptyMealPlan;

  /// No description provided for @quickAccessEmptyPinned.
  ///
  /// In en, this message translates to:
  /// **'No pinned recipes'**
  String get quickAccessEmptyPinned;

  /// No description provided for @quickAccessEmptyRecent.
  ///
  /// In en, this message translates to:
  /// **'No recent recipes'**
  String get quickAccessEmptyRecent;

  /// No description provided for @importingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Importing recipe…'**
  String get importingRecipe;

  /// No description provided for @errorWithMessage.
  ///
  /// In en, this message translates to:
  /// **'Error: {message}'**
  String errorWithMessage(String message);

  /// No description provided for @minutesPrepSuffix.
  ///
  /// In en, this message translates to:
  /// **'m prep'**
  String get minutesPrepSuffix;

  /// No description provided for @minutesCookSuffix.
  ///
  /// In en, this message translates to:
  /// **'m cook'**
  String get minutesCookSuffix;

  /// No description provided for @couldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String couldNotOpenUrl(String url);

  /// No description provided for @familyCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied!'**
  String get familyCodeCopied;

  /// No description provided for @familyCopyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get familyCopyLink;

  /// No description provided for @familyCreate.
  ///
  /// In en, this message translates to:
  /// **'Start a family'**
  String get familyCreate;

  /// No description provided for @familyCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create family'**
  String get familyCreateFailed;

  /// No description provided for @familyCreateTitle.
  ///
  /// In en, this message translates to:
  /// **'Name your family'**
  String get familyCreateTitle;

  /// No description provided for @familyCreated.
  ///
  /// In en, this message translates to:
  /// **'Family created!'**
  String get familyCreated;

  /// No description provided for @familyDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete family'**
  String get familyDelete;

  /// No description provided for @familyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this family? All members will be removed.'**
  String get familyDeleteConfirm;

  /// No description provided for @familyDeleted.
  ///
  /// In en, this message translates to:
  /// **'Family deleted'**
  String get familyDeleted;

  /// No description provided for @familyEnterInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Enter invite code'**
  String get familyEnterInviteCode;

  /// No description provided for @familyInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite people'**
  String get familyInvite;

  /// No description provided for @familyJoinAction.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get familyJoinAction;

  /// No description provided for @familyJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to join family'**
  String get familyJoinFailed;

  /// No description provided for @familyJoinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join Family'**
  String get familyJoinTitle;

  /// No description provided for @familyJoinWithCode.
  ///
  /// In en, this message translates to:
  /// **'Join with Code'**
  String get familyJoinWithCode;

  /// No description provided for @familyJoined.
  ///
  /// In en, this message translates to:
  /// **'Joined {familyName}!'**
  String familyJoined(String familyName);

  /// No description provided for @familyLeave.
  ///
  /// In en, this message translates to:
  /// **'Leave family'**
  String get familyLeave;

  /// No description provided for @familyLeaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get familyLeaveAction;

  /// No description provided for @familyLeaveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to leave this family?'**
  String get familyLeaveConfirm;

  /// No description provided for @familyLeft.
  ///
  /// In en, this message translates to:
  /// **'Left family'**
  String get familyLeft;

  /// No description provided for @familyLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied!'**
  String get familyLinkCopied;

  /// No description provided for @familyManage.
  ///
  /// In en, this message translates to:
  /// **'Manage your family'**
  String get familyManage;

  /// No description provided for @familyMemberRemoved.
  ///
  /// In en, this message translates to:
  /// **'{displayName} removed'**
  String familyMemberRemoved(String displayName);

  /// No description provided for @familyMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get familyMembers;

  /// No description provided for @familyMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{current} of {max} {max, plural, =1{member} other{members}}'**
  String familyMembersCount(int current, int max);

  /// No description provided for @familyNameHint.
  ///
  /// In en, this message translates to:
  /// **'Family name'**
  String get familyNameHint;

  /// No description provided for @familyNewCodeGenerated.
  ///
  /// In en, this message translates to:
  /// **'New invite code generated'**
  String get familyNewCodeGenerated;

  /// No description provided for @familyOwner.
  ///
  /// In en, this message translates to:
  /// **'OWNER'**
  String get familyOwner;

  /// No description provided for @familyRegenerateCode.
  ///
  /// In en, this message translates to:
  /// **'New code'**
  String get familyRegenerateCode;

  /// No description provided for @familyRemoveMember.
  ///
  /// In en, this message translates to:
  /// **'Remove Member'**
  String get familyRemoveMember;

  /// No description provided for @familyRemoveMemberConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {displayName} from the family?'**
  String familyRemoveMemberConfirm(String displayName);

  /// No description provided for @familyRename.
  ///
  /// In en, this message translates to:
  /// **'Rename family'**
  String get familyRename;

  /// No description provided for @familyShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Join my family on Recipe Spellbook! Code: {inviteCode} or use this link: {shareLink}'**
  String familyShareMessage(String inviteCode, String shareLink);

  /// No description provided for @familyShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Join my Recipe Spellbook family'**
  String get familyShareSubject;

  /// No description provided for @familyShareUpgradeMessage.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to share cookbooks with family members in real-time.'**
  String get familyShareUpgradeMessage;

  /// No description provided for @familySharing.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get familySharing;

  /// No description provided for @familySharingDescription.
  ///
  /// In en, this message translates to:
  /// **'Share cookbooks, shopping lists, and meal plans with your family.'**
  String get familySharingDescription;

  /// No description provided for @familySharingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share cookbooks, lists & meal plans'**
  String get familySharingSubtitle;

  /// No description provided for @ingredientSubstitutesFor.
  ///
  /// In en, this message translates to:
  /// **'Substitutes for {ingredientName}'**
  String ingredientSubstitutesFor(String ingredientName);

  /// No description provided for @ingredientSubstitutionsNoResults.
  ///
  /// In en, this message translates to:
  /// **'No substitutions found'**
  String get ingredientSubstitutionsNoResults;

  /// No description provided for @ingredientSubstitutionsNotFound.
  ///
  /// In en, this message translates to:
  /// **'No substitutions found for {ingredientName}'**
  String ingredientSubstitutionsNotFound(String ingredientName);

  /// No description provided for @ingredientSubstitutionsTryDifferent.
  ///
  /// In en, this message translates to:
  /// **'Try a different ingredient'**
  String get ingredientSubstitutionsTryDifferent;

  /// No description provided for @integrationsChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking...'**
  String get integrationsChecking;

  /// No description provided for @integrationsConnectedManage.
  ///
  /// In en, this message translates to:
  /// **'Connected - Tap to manage'**
  String get integrationsConnectedManage;

  /// No description provided for @integrationsNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get integrationsNotConnected;

  /// No description provided for @integrationsTapToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Tap to sign in'**
  String get integrationsTapToSignIn;

  /// No description provided for @nutritionCalculateFromEdit.
  ///
  /// In en, this message translates to:
  /// **'Calculate from the edit screen'**
  String get nutritionCalculateFromEdit;

  /// No description provided for @nutritionCaloriesAlwaysShow.
  ///
  /// In en, this message translates to:
  /// **'Always show calories'**
  String get nutritionCaloriesAlwaysShow;

  /// No description provided for @nutritionChartStyle.
  ///
  /// In en, this message translates to:
  /// **'Chart Style'**
  String get nutritionChartStyle;

  /// No description provided for @nutritionResetDefaults.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get nutritionResetDefaults;

  /// No description provided for @nutritionSettingsLink.
  ///
  /// In en, this message translates to:
  /// **'Nutrition settings'**
  String get nutritionSettingsLink;

  /// No description provided for @nutritionTapToCalculate.
  ///
  /// In en, this message translates to:
  /// **'Tap to calculate nutrition'**
  String get nutritionTapToCalculate;

  /// No description provided for @nutritionVisibleNutrients.
  ///
  /// In en, this message translates to:
  /// **'Visible Nutrients'**
  String get nutritionVisibleNutrients;

  /// No description provided for @pantryAddedStaples.
  ///
  /// In en, this message translates to:
  /// **'Added {count} staples to pantry'**
  String pantryAddedStaples(int count);

  /// No description provided for @pantryClearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear All'**
  String get pantryClearAll;

  /// No description provided for @pantryClearMessage.
  ///
  /// In en, this message translates to:
  /// **'Remove all items from your pantry?'**
  String get pantryClearMessage;

  /// No description provided for @pantryCommonStaples.
  ///
  /// In en, this message translates to:
  /// **'Common Staples'**
  String get pantryCommonStaples;

  /// No description provided for @pantryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Your pantry is empty'**
  String get pantryEmpty;

  /// No description provided for @pantryEmptySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add items you always have on hand'**
  String get pantryEmptySubtitle;

  /// No description provided for @pantryInfoMessage.
  ///
  /// In en, this message translates to:
  /// **'Items in your pantry will be excluded from shopping lists when adding recipe ingredients.'**
  String get pantryInfoMessage;

  /// No description provided for @pantryItemCount.
  ///
  /// In en, this message translates to:
  /// **'{count} items'**
  String pantryItemCount(int count);

  /// No description provided for @mealPlanAddTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to Meal Plan'**
  String get mealPlanAddTitle;

  /// No description provided for @mealPlanMealLabel.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get mealPlanMealLabel;

  /// No description provided for @mealPlanAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding...'**
  String get mealPlanAdding;

  /// No description provided for @mealPlanDateFormat.
  ///
  /// In en, this message translates to:
  /// **'{weekday}, {month} {day}'**
  String mealPlanDateFormat(String weekday, String month, int day);

  /// No description provided for @splashRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get splashRecipe;

  /// No description provided for @splashSpellbook.
  ///
  /// In en, this message translates to:
  /// **'Spellbook'**
  String get splashSpellbook;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Your culinary adventure awaits'**
  String get splashTagline;

  /// No description provided for @servingSizeHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 1 cup, 100g'**
  String get servingSizeHint;

  /// No description provided for @mainNutrients.
  ///
  /// In en, this message translates to:
  /// **'Main Nutrients'**
  String get mainNutrients;

  /// No description provided for @additionalNutrients.
  ///
  /// In en, this message translates to:
  /// **'Additional Nutrients'**
  String get additionalNutrients;

  /// No description provided for @onboardingWelcomeTo.
  ///
  /// In en, this message translates to:
  /// **'Welcome to'**
  String get onboardingWelcomeTo;

  /// No description provided for @onboardingAppName.
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook!'**
  String get onboardingAppName;

  /// No description provided for @onboardingDescription.
  ///
  /// In en, this message translates to:
  /// **'10 handpicked recipes from around the world to get you started.'**
  String get onboardingDescription;

  /// No description provided for @onboardingDeleteLater.
  ///
  /// In en, this message translates to:
  /// **'You can always delete them later.'**
  String get onboardingDeleteLater;

  /// No description provided for @onboardingAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding...'**
  String get onboardingAdding;

  /// No description provided for @onboardingAddStarter.
  ///
  /// In en, this message translates to:
  /// **'Add starter recipes'**
  String get onboardingAddStarter;

  /// No description provided for @onboardingBlankCookbook.
  ///
  /// In en, this message translates to:
  /// **'Start with a blank cookbook'**
  String get onboardingBlankCookbook;

  /// No description provided for @onboardingBlankConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Start with nothing?'**
  String get onboardingBlankConfirmTitle;

  /// No description provided for @onboardingBlankConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'You can always add the starter recipes later from Settings.'**
  String get onboardingBlankConfirmBody;

  /// No description provided for @onboardingBlankConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, start empty'**
  String get onboardingBlankConfirmYes;

  /// No description provided for @onboardingSpellbookAwaits.
  ///
  /// In en, this message translates to:
  /// **'Your Spellbook Awaits'**
  String get onboardingSpellbookAwaits;

  /// No description provided for @onboardingYourSpellbookAwaits.
  ///
  /// In en, this message translates to:
  /// **'Your spellbook awaits...'**
  String get onboardingYourSpellbookAwaits;

  /// No description provided for @onboardingSummoning.
  ///
  /// In en, this message translates to:
  /// **'Summoning...'**
  String get onboardingSummoning;

  /// No description provided for @onboardingBlankSpellbook.
  ///
  /// In en, this message translates to:
  /// **'Start with a blank spellbook'**
  String get onboardingBlankSpellbook;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get onboardingSkip;

  /// No description provided for @communitySearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search recipes and cookbooks'**
  String get communitySearchHint;

  /// No description provided for @badgeNewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'New this week'**
  String get badgeNewThisWeek;

  /// No description provided for @bylineByAuthor.
  ///
  /// In en, this message translates to:
  /// **'by {author}'**
  String bylineByAuthor(String author);

  /// No description provided for @countServings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 serving} other{{count} servings}}'**
  String countServings(int count);

  /// No description provided for @countSaves.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 save} other{{count} saves}}'**
  String countSaves(int count);

  /// No description provided for @countPhotos.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 photo} other{{count} photos}}'**
  String countPhotos(int count);

  /// No description provided for @durationPrep.
  ///
  /// In en, this message translates to:
  /// **'{duration} prep'**
  String durationPrep(String duration);

  /// No description provided for @durationCook.
  ///
  /// In en, this message translates to:
  /// **'{duration} cook'**
  String durationCook(String duration);

  /// No description provided for @filterHasPhotosOnly.
  ///
  /// In en, this message translates to:
  /// **'Has photos only'**
  String get filterHasPhotosOnly;

  /// No description provided for @filterHasPhotosOnlySub.
  ///
  /// In en, this message translates to:
  /// **'Hide recipes without an image'**
  String get filterHasPhotosOnlySub;

  /// No description provided for @filterApply.
  ///
  /// In en, this message translates to:
  /// **'Show {count} {count, plural, =1{result} other{results}}'**
  String filterApply(int count);

  /// No description provided for @filterNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get filterNoMatches;

  /// No description provided for @previewSavedRecipe.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get previewSavedRecipe;

  /// No description provided for @cookbookDownloadAll.
  ///
  /// In en, this message translates to:
  /// **'Download all {count} recipes'**
  String cookbookDownloadAll(int count);

  /// No description provided for @cookbookChooseRecipes.
  ///
  /// In en, this message translates to:
  /// **'Choose recipes'**
  String get cookbookChooseRecipes;

  /// No description provided for @cookbookInside.
  ///
  /// In en, this message translates to:
  /// **'INSIDE THIS COOKBOOK'**
  String get cookbookInside;

  /// No description provided for @cookbookSize.
  ///
  /// In en, this message translates to:
  /// **'{size} MB'**
  String cookbookSize(String size);

  /// No description provided for @publicationStateLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get publicationStateLive;

  /// No description provided for @publicationStatePending.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get publicationStatePending;

  /// No description provided for @publicationUpdatedAgo.
  ///
  /// In en, this message translates to:
  /// **'Updated {relativeTime}'**
  String publicationUpdatedAgo(String relativeTime);

  /// No description provided for @publicationPushUpdate.
  ///
  /// In en, this message translates to:
  /// **'Push update'**
  String get publicationPushUpdate;

  /// No description provided for @publicationChanged.
  ///
  /// In en, this message translates to:
  /// **'Changed'**
  String get publicationChanged;

  /// No description provided for @publicationsChangedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cookbook changed since it was published} other{{count} cookbooks changed since they were published}}'**
  String publicationsChangedCount(int count);

  /// No description provided for @publicationsUpdateAllChanged.
  ///
  /// In en, this message translates to:
  /// **'Update all changed'**
  String get publicationsUpdateAllChanged;

  /// No description provided for @publicationsUpdateAllConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Update 1 cookbook?} other{Update {count} cookbooks?}}'**
  String publicationsUpdateAllConfirmTitle(int count);

  /// No description provided for @publicationsUpdateAllTitle.
  ///
  /// In en, this message translates to:
  /// **'Updating your published cookbooks'**
  String get publicationsUpdateAllTitle;

  /// No description provided for @publicationsUpdateAllChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for changes ({current}/{total})'**
  String publicationsUpdateAllChecking(int current, int total);

  /// No description provided for @publicationsUpdateAllCurrent.
  ///
  /// In en, this message translates to:
  /// **'Cookbook {current} of {total}'**
  String publicationsUpdateAllCurrent(int current, int total);

  /// No description provided for @publicationsUpdateAllStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get publicationsUpdateAllStop;

  /// No description provided for @publicationsUpdateAllStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping...'**
  String get publicationsUpdateAllStopping;

  /// No description provided for @publicationsUpdateAllDone.
  ///
  /// In en, this message translates to:
  /// **'Update finished'**
  String get publicationsUpdateAllDone;

  /// No description provided for @publicationsUpdateAllStopped.
  ///
  /// In en, this message translates to:
  /// **'Update stopped'**
  String get publicationsUpdateAllStopped;

  /// No description provided for @publicationsUpdateAllUpdated.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 updated} other{{count} updated}}'**
  String publicationsUpdateAllUpdated(int count);

  /// No description provided for @publicationsUpdateAllUnchanged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 already up to date} other{{count} already up to date}}'**
  String publicationsUpdateAllUnchanged(int count);

  /// No description provided for @publicationsUpdateAllNoSource.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 is not linked to a cookbook on this device. Update it on its own with Push update.} other{{count} are not linked to a cookbook on this device. Update them one by one with Push update.}}'**
  String publicationsUpdateAllNoSource(int count);

  /// No description provided for @publicationsUpdateAllFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 could not be updated:} other{{count} could not be updated:}}'**
  String publicationsUpdateAllFailed(int count);

  /// No description provided for @publicationsUpdateAllNotRun.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more was not updated. Run Update all changed again to finish.} other{{count} more were not updated. Run Update all changed again to finish.}}'**
  String publicationsUpdateAllNotRun(int count);

  /// No description provided for @publicationsUpdateAllRateLimited.
  ///
  /// In en, this message translates to:
  /// **'Community is limiting uploads right now. Try the rest again later.'**
  String get publicationsUpdateAllRateLimited;

  /// No description provided for @publicationsUpdateAllNameNotSaved.
  ///
  /// In en, this message translates to:
  /// **'The recipes were updated, but the new name was not saved.'**
  String get publicationsUpdateAllNameNotSaved;

  /// No description provided for @publicationsUpdateAllNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing needed an update.'**
  String get publicationsUpdateAllNothing;

  /// No description provided for @publicationNotRated.
  ///
  /// In en, this message translates to:
  /// **'Not rated'**
  String get publicationNotRated;

  /// No description provided for @publicationStatRecipes.
  ///
  /// In en, this message translates to:
  /// **'recipes'**
  String get publicationStatRecipes;

  /// No description provided for @publicationStatSaves.
  ///
  /// In en, this message translates to:
  /// **'saves'**
  String get publicationStatSaves;

  /// No description provided for @publicationStatRating.
  ///
  /// In en, this message translates to:
  /// **'rating'**
  String get publicationStatRating;

  /// No description provided for @unpublishConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish {name}?'**
  String unpublishConfirmTitle(String name);

  /// No description provided for @unpublishCancel.
  ///
  /// In en, this message translates to:
  /// **'Keep published'**
  String get unpublishCancel;

  /// No description provided for @communityKindRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get communityKindRecipe;

  /// No description provided for @communityKindCookbook.
  ///
  /// In en, this message translates to:
  /// **'Cookbook'**
  String get communityKindCookbook;

  /// No description provided for @preparationTitle.
  ///
  /// In en, this message translates to:
  /// **'Preparation'**
  String get preparationTitle;

  /// No description provided for @settingsBrowseCommunity.
  ///
  /// In en, this message translates to:
  /// **'Browse Community'**
  String get settingsBrowseCommunity;

  /// No description provided for @settingsBrowseCommunitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Discover public cookbooks'**
  String get settingsBrowseCommunitySubtitle;

  /// No description provided for @settingsCommunity.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get settingsCommunity;

  /// No description provided for @settingsFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get settingsFamily;

  /// No description provided for @settingsIntegrations.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get settingsIntegrations;

  /// No description provided for @settingsMyPublications.
  ///
  /// In en, this message translates to:
  /// **'My publications'**
  String get settingsMyPublications;

  /// No description provided for @settingsMyPublicationsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage your published cookbooks'**
  String get settingsMyPublicationsSubtitle;

  /// No description provided for @settingsShoppingPlanning.
  ///
  /// In en, this message translates to:
  /// **'Shopping and planning'**
  String get settingsShoppingPlanning;

  /// No description provided for @shoppingAddCountItems.
  ///
  /// In en, this message translates to:
  /// **'Add {count} {count, plural, =1{item} other{items}}'**
  String shoppingAddCountItems(int count);

  /// No description provided for @shoppingAddIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add Ingredient'**
  String get shoppingAddIngredient;

  /// No description provided for @shoppingAddedItemName.
  ///
  /// In en, this message translates to:
  /// **'Added \"{name}\"'**
  String shoppingAddedItemName(String name);

  /// No description provided for @shoppingAddedNotFound.
  ///
  /// In en, this message translates to:
  /// **'{added} added, {failed} not found'**
  String shoppingAddedNotFound(int added, int failed);

  /// No description provided for @shoppingAddingTo.
  ///
  /// In en, this message translates to:
  /// **'Adding to {provider}…'**
  String shoppingAddingTo(String provider);

  /// No description provided for @shoppingCamera.
  ///
  /// In en, this message translates to:
  /// **'camera'**
  String get shoppingCamera;

  /// No description provided for @shoppingCheckedItemsCount.
  ///
  /// In en, this message translates to:
  /// **'Checked items ({count})'**
  String shoppingCheckedItemsCount(int count);

  /// No description provided for @shoppingCouldNotAccessSource.
  ///
  /// In en, this message translates to:
  /// **'Could not access {source}'**
  String shoppingCouldNotAccessSource(String source);

  /// No description provided for @shoppingCountAdded.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String shoppingCountAdded(int count);

  /// No description provided for @shoppingCreatingListOn.
  ///
  /// In en, this message translates to:
  /// **'Creating list on {provider}…'**
  String shoppingCreatingListOn(String provider);

  /// No description provided for @shoppingCurrentOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{current} of {total} {total, plural, =1{item} other{items}}'**
  String shoppingCurrentOfTotal(int current, int total);

  /// No description provided for @shoppingDeleteListConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String shoppingDeleteListConfirm(String name);

  /// No description provided for @shoppingErrorReadingImage.
  ///
  /// In en, this message translates to:
  /// **'Error reading image: {error}'**
  String shoppingErrorReadingImage(String error);

  /// No description provided for @shoppingExportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String shoppingExportFailed(String error);

  /// No description provided for @shoppingExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export \"{name}\"'**
  String shoppingExportTitle(String name);

  /// No description provided for @shoppingFamilyShare.
  ///
  /// In en, this message translates to:
  /// **'Family Share'**
  String get shoppingFamilyShare;

  /// No description provided for @shoppingFamilyShareSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share list with family or one-time link'**
  String get shoppingFamilyShareSubtitle;

  /// No description provided for @shoppingFromPhoto.
  ///
  /// In en, this message translates to:
  /// **'From photo'**
  String get shoppingFromPhoto;

  /// No description provided for @shoppingFromText.
  ///
  /// In en, this message translates to:
  /// **'From text'**
  String get shoppingFromText;

  /// No description provided for @shoppingGallery.
  ///
  /// In en, this message translates to:
  /// **'gallery'**
  String get shoppingGallery;

  /// No description provided for @shoppingImportItems.
  ///
  /// In en, this message translates to:
  /// **'Import items'**
  String get shoppingImportItems;

  /// No description provided for @shoppingImportShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Import shopping list'**
  String get shoppingImportShoppingList;

  /// No description provided for @shoppingImportTextHint.
  ///
  /// In en, this message translates to:
  /// **'2 cups flour\nchicken breast\n1 lb ground beef\nmilk\n...'**
  String get shoppingImportTextHint;

  /// No description provided for @shoppingImportedList.
  ///
  /// In en, this message translates to:
  /// **'Imported List'**
  String get shoppingImportedList;

  /// No description provided for @shoppingIngredientHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., chicken breast, olive oil'**
  String get shoppingIngredientHint;

  /// No description provided for @shoppingIngredientName.
  ///
  /// In en, this message translates to:
  /// **'Ingredient Name'**
  String get shoppingIngredientName;

  /// No description provided for @shoppingIngredientsAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{ingredient} other{ingredients}} available'**
  String shoppingIngredientsAvailable(int count);

  /// No description provided for @shoppingItemsAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}} added'**
  String shoppingItemsAddedCount(int count);

  /// No description provided for @shoppingItemsAddedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Items added!'**
  String get shoppingItemsAddedSuccess;

  /// No description provided for @shoppingItemsCopiedToClipboard.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}} copied to clipboard'**
  String shoppingItemsCopiedToClipboard(int count);

  /// No description provided for @shoppingItemsInCart.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}} in your {provider} cart'**
  String shoppingItemsInCart(int count, String provider);

  /// No description provided for @shoppingItemsOnInstacartList.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{item} other{items}} on your Instacart list'**
  String shoppingItemsOnInstacartList(int count);

  /// No description provided for @shoppingJustAdded.
  ///
  /// In en, this message translates to:
  /// **'Just added'**
  String get shoppingJustAdded;

  /// No description provided for @shoppingListCopiedOpening.
  ///
  /// In en, this message translates to:
  /// **'List copied! Opening {name}...'**
  String shoppingListCopiedOpening(String name);

  /// No description provided for @shoppingListReady.
  ///
  /// In en, this message translates to:
  /// **'Shopping list ready!'**
  String get shoppingListReady;

  /// No description provided for @shoppingNotFoundItems.
  ///
  /// In en, this message translates to:
  /// **'Not found: {items}'**
  String shoppingNotFoundItems(String items);

  /// No description provided for @shoppingOneItemPerLine.
  ///
  /// In en, this message translates to:
  /// **'One item per line'**
  String get shoppingOneItemPerLine;

  /// No description provided for @shoppingPartiallyAdded.
  ///
  /// In en, this message translates to:
  /// **'Partially added'**
  String get shoppingPartiallyAdded;

  /// No description provided for @shoppingProviderConnected.
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get shoppingProviderConnected;

  /// No description provided for @shoppingRemoveFromList.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get shoppingRemoveFromList;

  /// No description provided for @shoppingStartTyping.
  ///
  /// In en, this message translates to:
  /// **'Start typing to see suggestions'**
  String get shoppingStartTyping;

  /// No description provided for @shoppingTapToAddToCart.
  ///
  /// In en, this message translates to:
  /// **'Tap to add items directly to your cart'**
  String get shoppingTapToAddToCart;

  /// No description provided for @shoppingTapToCreateShoppableList.
  ///
  /// In en, this message translates to:
  /// **'Tap to create a shoppable list'**
  String get shoppingTapToCreateShoppableList;

  /// No description provided for @swipeToSwitch.
  ///
  /// In en, this message translates to:
  /// **'Swipe to switch sections'**
  String get swipeToSwitch;

  /// No description provided for @syncFailed.
  ///
  /// In en, this message translates to:
  /// **'Sync failed'**
  String get syncFailed;

  /// No description provided for @syncPhotosStuck.
  ///
  /// In en, this message translates to:
  /// **'Photos not uploading'**
  String get syncPhotosStuck;

  /// No description provided for @syncPhotosStuckDetail.
  ///
  /// In en, this message translates to:
  /// **'Your recipes are synced, but some photos can\'t upload right now. They keep trying on their own.'**
  String get syncPhotosStuckDetail;

  /// Cloud Sync settings, under Sync now: the last sync could not send edits made to cookbooks someone else shares with you.
  ///
  /// In en, this message translates to:
  /// **'Your edits to shared cookbooks have not gone out yet. The next sync sends them.'**
  String get syncHealthSharedPush;

  /// Cloud Sync settings, under Sync now: the last sync could not fetch the cookbooks and lists shared with you.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks and lists could not be updated. The next sync tries again.'**
  String get syncHealthSharedPull;

  /// Cloud Sync settings, under Sync now: the last sync could not sync the pantry.
  ///
  /// In en, this message translates to:
  /// **'The pantry did not sync. The next sync tries again.'**
  String get syncHealthPantry;

  /// No description provided for @syncSuccess.
  ///
  /// In en, this message translates to:
  /// **'Synced: {pushed} pushed, {pulled} pulled'**
  String syncSuccess(int pushed, int pulled);

  /// No description provided for @textSizePreview.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get textSizePreview;

  /// No description provided for @transferDeviceDesktop.
  ///
  /// In en, this message translates to:
  /// **'desktop'**
  String get transferDeviceDesktop;

  /// No description provided for @transferDeviceMobileApp.
  ///
  /// In en, this message translates to:
  /// **'mobile app'**
  String get transferDeviceMobileApp;

  /// No description provided for @transferDeviceThisDevice.
  ///
  /// In en, this message translates to:
  /// **'this device'**
  String get transferDeviceThisDevice;

  /// No description provided for @transferExplanation.
  ///
  /// In en, this message translates to:
  /// **'Move all your recipes, cookbooks, and meal plans from {currentDevice} to your {targetDevice}. This is a one-time copy, not a sync.'**
  String transferExplanation(String currentDevice, String targetDevice);

  /// No description provided for @transferImportedSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Nothing new was imported.} =1{1 item imported successfully.} other{{count} items imported successfully.}}'**
  String transferImportedSuccess(int count);

  /// No description provided for @transferOr.
  ///
  /// In en, this message translates to:
  /// **'OR'**
  String get transferOr;

  /// No description provided for @transferReceiveOn.
  ///
  /// In en, this message translates to:
  /// **'Receive on {device}'**
  String transferReceiveOn(String device);

  /// No description provided for @transferSendFrom.
  ///
  /// In en, this message translates to:
  /// **'Send from {device}'**
  String transferSendFrom(String device);

  /// No description provided for @transferSendSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate a code for your {device} to receive'**
  String transferSendSubtitle(String device);

  /// No description provided for @importGuidesTitle.
  ///
  /// In en, this message translates to:
  /// **'Import guides'**
  String get importGuidesTitle;

  /// No description provided for @importGuidesOpenInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Open guides in browser'**
  String get importGuidesOpenInBrowser;

  /// No description provided for @importGuideHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Bring your recipes from anywhere'**
  String get importGuideHeroTitle;

  /// No description provided for @importGuideHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Tap any guide below for step-by-step instructions with screenshots.'**
  String get importGuideHeroSubtitle;

  /// No description provided for @importGuideQuickTipLabel.
  ///
  /// In en, this message translates to:
  /// **'Quick tip'**
  String get importGuideQuickTipLabel;

  /// No description provided for @importGuideQuickTipText.
  ///
  /// In en, this message translates to:
  /// **'The fastest way? Copy any recipe link and share it to Recipe Spellbook. It works from almost any app.'**
  String get importGuideQuickTipText;

  /// No description provided for @importGuideWebButton.
  ///
  /// In en, this message translates to:
  /// **'Web'**
  String get importGuideWebButton;

  /// No description provided for @importGuideFollowInBrowser.
  ///
  /// In en, this message translates to:
  /// **'Follow along in browser'**
  String get importGuideFollowInBrowser;

  /// No description provided for @importGuideTagPopular.
  ///
  /// In en, this message translates to:
  /// **'Popular'**
  String get importGuideTagPopular;

  /// No description provided for @importGuideTagEasiest.
  ///
  /// In en, this message translates to:
  /// **'Easiest'**
  String get importGuideTagEasiest;

  /// No description provided for @importGuideDifficultyEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get importGuideDifficultyEasy;

  /// No description provided for @importGuideDifficultyMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get importGuideDifficultyMedium;

  /// No description provided for @importGuideTime15Sec.
  ///
  /// In en, this message translates to:
  /// **'15 sec'**
  String get importGuideTime15Sec;

  /// No description provided for @importGuideTime30Sec.
  ///
  /// In en, this message translates to:
  /// **'30 sec'**
  String get importGuideTime30Sec;

  /// No description provided for @importGuideTime1Min.
  ///
  /// In en, this message translates to:
  /// **'1 min'**
  String get importGuideTime1Min;

  /// No description provided for @importGuideTime2To5Min.
  ///
  /// In en, this message translates to:
  /// **'2-5 min'**
  String get importGuideTime2To5Min;

  /// No description provided for @importGuideStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{step} other{steps}}'**
  String importGuideStepsCount(int count);

  /// No description provided for @importGuideCategorySocial.
  ///
  /// In en, this message translates to:
  /// **'Social Media'**
  String get importGuideCategorySocial;

  /// No description provided for @importGuideCategoryWebsites.
  ///
  /// In en, this message translates to:
  /// **'Websites'**
  String get importGuideCategoryWebsites;

  /// No description provided for @importGuideCategoryPhotos.
  ///
  /// In en, this message translates to:
  /// **'Photos & Files'**
  String get importGuideCategoryPhotos;

  /// No description provided for @importGuideCategoryOtherApps.
  ///
  /// In en, this message translates to:
  /// **'Recipe apps'**
  String get importGuideCategoryOtherApps;

  /// No description provided for @importGuideCategoryAi.
  ///
  /// In en, this message translates to:
  /// **'AI Import'**
  String get importGuideCategoryAi;

  /// No description provided for @importGuideTagNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get importGuideTagNew;

  /// No description provided for @importGuideScreenshotNeeded.
  ///
  /// In en, this message translates to:
  /// **'Screenshot needed'**
  String get importGuideScreenshotNeeded;

  /// No description provided for @importGuideGifNeeded.
  ///
  /// In en, this message translates to:
  /// **'GIF needed'**
  String get importGuideGifNeeded;

  /// No description provided for @importGuideVideoNeeded.
  ///
  /// In en, this message translates to:
  /// **'Video needed'**
  String get importGuideVideoNeeded;

  /// No description provided for @importGuideInstagramTitle.
  ///
  /// In en, this message translates to:
  /// **'Instagram'**
  String get importGuideInstagramTitle;

  /// No description provided for @importGuideInstagramSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Reels, posts, and stories'**
  String get importGuideInstagramSubtitle;

  /// No description provided for @importGuideInstagramStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe post or Reel'**
  String get importGuideInstagramStep1Title;

  /// No description provided for @importGuideInstagramStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open Instagram and find a recipe you want to save. This works with feed posts, Reels, and carousels.'**
  String get importGuideInstagramStep1Desc;

  /// No description provided for @importGuideInstagramStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap the share button'**
  String get importGuideInstagramStep2Title;

  /// No description provided for @importGuideInstagramStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the paper plane icon (share) below the post.'**
  String get importGuideInstagramStep2Desc;

  /// No description provided for @importGuideInstagramStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Share to Recipe Spellbook'**
  String get importGuideInstagramStep3Title;

  /// No description provided for @importGuideInstagramStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Scroll the app row and tap Recipe Spellbook. If you don\'t see it, tap \"More\" and find it in the list.'**
  String get importGuideInstagramStep3Desc;

  /// No description provided for @importGuideInstagramStep3Tip.
  ///
  /// In en, this message translates to:
  /// **'You can also copy the link, tap + in the app and paste it.'**
  String get importGuideInstagramStep3Tip;

  /// No description provided for @importGuideInstagramStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Find Recipe Spellbook'**
  String get importGuideInstagramStep4Title;

  /// No description provided for @importGuideInstagramStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap More to see all your apps, then find and tap Recipe Spellbook.'**
  String get importGuideInstagramStep4Desc;

  /// No description provided for @importGuideInstagramStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuideInstagramStep5Title;

  /// No description provided for @importGuideInstagramStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Review the recipe details and tap Import to save it to your cookbook.'**
  String get importGuideInstagramStep5Desc;

  /// No description provided for @importGuideTiktokTitle.
  ///
  /// In en, this message translates to:
  /// **'TikTok'**
  String get importGuideTiktokTitle;

  /// No description provided for @importGuideTiktokSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save recipes from cooking videos'**
  String get importGuideTiktokSubtitle;

  /// No description provided for @importGuideTiktokStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe TikTok'**
  String get importGuideTiktokStep1Title;

  /// No description provided for @importGuideTiktokStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open TikTok and find a cooking video you want to save.'**
  String get importGuideTiktokStep1Desc;

  /// No description provided for @importGuideTiktokStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap the share arrow'**
  String get importGuideTiktokStep2Title;

  /// No description provided for @importGuideTiktokStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the arrow icon on the right side of the video.'**
  String get importGuideTiktokStep2Desc;

  /// No description provided for @importGuideTiktokStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Copy link\" or share directly'**
  String get importGuideTiktokStep3Title;

  /// No description provided for @importGuideTiktokStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Either tap \"Copy link\" and paste in Recipe Spellbook, or find Recipe Spellbook in the share options.'**
  String get importGuideTiktokStep3Desc;

  /// No description provided for @importGuideTiktokStep3Tip.
  ///
  /// In en, this message translates to:
  /// **'\"Copy link\" is often the most reliable method for TikTok.'**
  String get importGuideTiktokStep3Tip;

  /// No description provided for @importGuideTiktokStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Find Recipe Spellbook'**
  String get importGuideTiktokStep4Title;

  /// No description provided for @importGuideTiktokStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap More to see all your apps, then find and tap Recipe Spellbook.'**
  String get importGuideTiktokStep4Desc;

  /// No description provided for @importGuideTiktokStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuideTiktokStep5Title;

  /// No description provided for @importGuideTiktokStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Review the recipe details and tap Import to save it to your cookbook.'**
  String get importGuideTiktokStep5Desc;

  /// No description provided for @importGuideYoutubeTitle.
  ///
  /// In en, this message translates to:
  /// **'YouTube'**
  String get importGuideYoutubeTitle;

  /// No description provided for @importGuideYoutubeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from cooking channels & Shorts'**
  String get importGuideYoutubeSubtitle;

  /// No description provided for @importGuideYoutubeStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Find a recipe video'**
  String get importGuideYoutubeStep1Title;

  /// No description provided for @importGuideYoutubeStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open YouTube and find a cooking video. Works with regular videos, Shorts, and livestream replays.'**
  String get importGuideYoutubeStep1Desc;

  /// No description provided for @importGuideYoutubeStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap Share'**
  String get importGuideYoutubeStep2Title;

  /// No description provided for @importGuideYoutubeStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the Share button below the video title.'**
  String get importGuideYoutubeStep2Desc;

  /// No description provided for @importGuideYoutubeStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Copy link or share to app'**
  String get importGuideYoutubeStep3Title;

  /// No description provided for @importGuideYoutubeStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Copy link\" or find Recipe Spellbook in the share sheet.'**
  String get importGuideYoutubeStep3Desc;

  /// No description provided for @importGuideYoutubeStep3Tip.
  ///
  /// In en, this message translates to:
  /// **'Many YouTube creators put the full recipe in the video description, which makes extraction more accurate.'**
  String get importGuideYoutubeStep3Tip;

  /// No description provided for @importGuideYoutubeStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuideYoutubeStep4Title;

  /// No description provided for @importGuideYoutubeStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Review the extracted recipe and tap Import to save it to your cookbook.'**
  String get importGuideYoutubeStep4Desc;

  /// No description provided for @importGuidePinterestTitle.
  ///
  /// In en, this message translates to:
  /// **'Pinterest'**
  String get importGuidePinterestTitle;

  /// No description provided for @importGuidePinterestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save pinned recipes to your cookbook'**
  String get importGuidePinterestSubtitle;

  /// No description provided for @importGuidePinterestStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe pin'**
  String get importGuidePinterestStep1Title;

  /// No description provided for @importGuidePinterestStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap a recipe pin to open it. Most pins link to the original recipe website.'**
  String get importGuidePinterestStep1Desc;

  /// No description provided for @importGuidePinterestStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap the source link'**
  String get importGuidePinterestStep2Title;

  /// No description provided for @importGuidePinterestStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the link at the top or bottom of the pin to visit the original recipe page.'**
  String get importGuidePinterestStep2Desc;

  /// No description provided for @importGuidePinterestStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'If the pin doesn\'t have a source link, try the share method below instead.'**
  String get importGuidePinterestStep2Tip;

  /// No description provided for @importGuidePinterestStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Share to Recipe Spellbook'**
  String get importGuidePinterestStep3Title;

  /// No description provided for @importGuidePinterestStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the share button and select Recipe Spellbook from the app list.'**
  String get importGuidePinterestStep3Desc;

  /// No description provided for @importGuidePinterestStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuidePinterestStep4Title;

  /// No description provided for @importGuidePinterestStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Review the recipe details and tap Import to save it to your cookbook.'**
  String get importGuidePinterestStep4Desc;

  /// No description provided for @importGuideWebsiteTitle.
  ///
  /// In en, this message translates to:
  /// **'Websites'**
  String get importGuideWebsiteTitle;

  /// No description provided for @importGuideWebsiteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'AllRecipes, Food Network, BBC, blogs & more'**
  String get importGuideWebsiteSubtitle;

  /// No description provided for @importGuideWebsiteStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open the recipe page'**
  String get importGuideWebsiteStep1Title;

  /// No description provided for @importGuideWebsiteStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Navigate to any recipe on sites like AllRecipes, Food Network, BBC Good Food, Serious Eats, NYT Cooking, or any food blog.'**
  String get importGuideWebsiteStep1Desc;

  /// No description provided for @importGuideWebsiteStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Copy the URL'**
  String get importGuideWebsiteStep2Title;

  /// No description provided for @importGuideWebsiteStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the address bar and copy the full URL to the recipe.'**
  String get importGuideWebsiteStep2Desc;

  /// No description provided for @importGuideWebsiteStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Tap the Share button'**
  String get importGuideWebsiteStep3Title;

  /// No description provided for @importGuideWebsiteStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the browser\'s share or More button to see sharing options.'**
  String get importGuideWebsiteStep3Desc;

  /// No description provided for @importGuideWebsiteStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Choose Recipe Spellbook'**
  String get importGuideWebsiteStep4Title;

  /// No description provided for @importGuideWebsiteStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Find and tap Recipe Spellbook in the app list.'**
  String get importGuideWebsiteStep4Desc;

  /// No description provided for @importGuideWebsiteStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuideWebsiteStep5Title;

  /// No description provided for @importGuideWebsiteStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Review the extracted recipe and tap Import to save it to your cookbook.'**
  String get importGuideWebsiteStep5Desc;

  /// No description provided for @importGuideWebsiteStep5Tip.
  ///
  /// In en, this message translates to:
  /// **'Works with 10,000+ recipe sites. If extraction fails, try the \"From Text\" method.'**
  String get importGuideWebsiteStep5Tip;

  /// No description provided for @importGuidePhotoTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos and printed pages'**
  String get importGuidePhotoTitle;

  /// No description provided for @importGuidePhotoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Scan recipes from books, magazines, or handwritten cards'**
  String get importGuidePhotoSubtitle;

  /// No description provided for @importGuidePhotoStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Photograph the recipe'**
  String get importGuidePhotoStep1Title;

  /// No description provided for @importGuidePhotoStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Take a clear, well-lit photo of a recipe from a cookbook, magazine page, or handwritten recipe card. Make sure all text is readable.'**
  String get importGuidePhotoStep1Desc;

  /// No description provided for @importGuidePhotoStep1Tip.
  ///
  /// In en, this message translates to:
  /// **'For best results: use good lighting, hold steady, and make sure the entire recipe is in frame. Avoid shadows.'**
  String get importGuidePhotoStep1Tip;

  /// No description provided for @importGuidePhotoStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap +, then \"Scan a page or photo\"'**
  String get importGuidePhotoStep2Title;

  /// No description provided for @importGuidePhotoStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Spellbook, tap + and choose \"Scan a page or photo\".'**
  String get importGuidePhotoStep2Desc;

  /// No description provided for @importGuidePhotoStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Select your image'**
  String get importGuidePhotoStep3Title;

  /// No description provided for @importGuidePhotoStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Pick the recipe image from your gallery.'**
  String get importGuidePhotoStep3Desc;

  /// No description provided for @importGuidePhotoStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Review & fix any errors'**
  String get importGuidePhotoStep4Title;

  /// No description provided for @importGuidePhotoStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Check the extracted recipe. OCR occasionally misreads characters: \"1/2\" might become \"1l2\". Fix any errors and save.'**
  String get importGuidePhotoStep4Desc;

  /// No description provided for @importGuidePhotoStep4Tip.
  ///
  /// In en, this message translates to:
  /// **'Handwritten recipes work too, but printed text gives the best results.'**
  String get importGuidePhotoStep4Tip;

  /// No description provided for @importGuidePdfTitle.
  ///
  /// In en, this message translates to:
  /// **'PDF files'**
  String get importGuidePdfTitle;

  /// No description provided for @importGuidePdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from PDF cookbooks or downloads'**
  String get importGuidePdfSubtitle;

  /// No description provided for @importGuidePdfStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Have a recipe PDF ready'**
  String get importGuidePdfStep1Title;

  /// No description provided for @importGuidePdfStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'This works with downloaded recipe PDFs, ebook cookbooks, scanned documents, or PDFs shared via email.'**
  String get importGuidePdfStep1Desc;

  /// No description provided for @importGuidePdfStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap +, then \"Import a file\"'**
  String get importGuidePdfStep2Title;

  /// No description provided for @importGuidePdfStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Spellbook, tap + and choose \"Import a file\".'**
  String get importGuidePdfStep2Desc;

  /// No description provided for @importGuidePdfStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Pick the recipes'**
  String get importGuidePdfStep3Title;

  /// No description provided for @importGuidePdfStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Every recipe found in the PDF is listed. Untick the ones you do not want.'**
  String get importGuidePdfStep3Desc;

  /// No description provided for @importGuidePdfStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Review & save'**
  String get importGuidePdfStep4Title;

  /// No description provided for @importGuidePdfStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'The recipe is extracted from the PDF. Review the ingredients and steps, then save to your cookbook.'**
  String get importGuidePdfStep4Desc;

  /// No description provided for @importGuideTextTitle.
  ///
  /// In en, this message translates to:
  /// **'Text from anywhere'**
  String get importGuideTextTitle;

  /// No description provided for @importGuideTextSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe from messages, email, or notes'**
  String get importGuideTextSubtitle;

  /// No description provided for @importGuideTextStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Copy recipe text'**
  String get importGuideTextStep1Title;

  /// No description provided for @importGuideTextStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Copy the recipe text from a text message, email, notes app, WhatsApp, or anywhere else.'**
  String get importGuideTextStep1Desc;

  /// No description provided for @importGuideTextStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Tap +, then \"Paste recipe text\"'**
  String get importGuideTextStep2Title;

  /// No description provided for @importGuideTextStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Spellbook, tap + and choose \"Paste recipe text\".'**
  String get importGuideTextStep2Desc;

  /// No description provided for @importGuideTextStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Paste your recipe'**
  String get importGuideTextStep3Title;

  /// No description provided for @importGuideTextStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Paste the copied text into the text field. The app sorts it into title, ingredients and steps.'**
  String get importGuideTextStep3Desc;

  /// No description provided for @importGuideTextStep3Tip.
  ///
  /// In en, this message translates to:
  /// **'This works without any formatting. Headings such as Ingredients and Instructions make it more accurate.'**
  String get importGuideTextStep3Tip;

  /// No description provided for @importGuideTextStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Review & save'**
  String get importGuideTextStep4Title;

  /// No description provided for @importGuideTextStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Check the parsed recipe, make any adjustments, and save.'**
  String get importGuideTextStep4Desc;

  /// No description provided for @importGuideAiTitle.
  ///
  /// In en, this message translates to:
  /// **'AI (ChatGPT, Claude, etc.)'**
  String get importGuideAiTitle;

  /// No description provided for @importGuideAiSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate recipes with AI and import them instantly'**
  String get importGuideAiSubtitle;

  /// No description provided for @importGuideAiStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open AI Import'**
  String get importGuideAiStep1Title;

  /// No description provided for @importGuideAiStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap + to add a recipe, then choose \"AI (ChatGPT, Claude, etc.)\".'**
  String get importGuideAiStep1Desc;

  /// No description provided for @importGuideAiStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt'**
  String get importGuideAiStep2Title;

  /// No description provided for @importGuideAiStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the copy prompt button. Then open your favorite AI, ChatGPT, Claude, Gemini, or any other, and paste the prompt.'**
  String get importGuideAiStep2Desc;

  /// No description provided for @importGuideAiStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Copy the AI\'s response'**
  String get importGuideAiStep3Title;

  /// No description provided for @importGuideAiStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'The AI will generate a recipe in JSON format. Copy the entire response.'**
  String get importGuideAiStep3Desc;

  /// No description provided for @importGuideAiStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Paste into Recipe Spellbook'**
  String get importGuideAiStep4Title;

  /// No description provided for @importGuideAiStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Go back to Recipe Spellbook, tap the paste button, then tap Preview to see the parsed recipe.'**
  String get importGuideAiStep4Desc;

  /// No description provided for @importGuideAiStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Preview & import'**
  String get importGuideAiStep5Title;

  /// No description provided for @importGuideAiStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Check that everything looks correct, then tap Import to save the recipe to your cookbook.'**
  String get importGuideAiStep5Desc;

  /// No description provided for @importGuideOtherAppsTitle.
  ///
  /// In en, this message translates to:
  /// **'Another recipe app'**
  String get importGuideOtherAppsTitle;

  /// No description provided for @importGuideOtherAppsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Any app that can export its recipes'**
  String get importGuideOtherAppsSubtitle;

  /// No description provided for @importGuideOtherAppsStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Export from your current app'**
  String get importGuideOtherAppsStep1Title;

  /// No description provided for @importGuideOtherAppsStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Most recipe apps support exporting to JSON, HTML, or text. Check their Settings > Export or Backup section.'**
  String get importGuideOtherAppsStep1Desc;

  /// No description provided for @importGuideOtherAppsStep1Tip.
  ///
  /// In en, this message translates to:
  /// **'JSON keeps the most. HTML, PDF, Word and plain text work too. If your app has no export, copy the text of a recipe and use \"Paste recipe text\".'**
  String get importGuideOtherAppsStep1Tip;

  /// No description provided for @importGuideOtherAppsStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Get the file on your device'**
  String get importGuideOtherAppsStep2Title;

  /// No description provided for @importGuideOtherAppsStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Save or transfer the exported file to your phone using email, cloud storage, or a file transfer method.'**
  String get importGuideOtherAppsStep2Desc;

  /// No description provided for @importGuideOtherAppsStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Import the file'**
  String get importGuideOtherAppsStep3Title;

  /// No description provided for @importGuideOtherAppsStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'In Recipe Spellbook, tap +, choose \"Import a file\" and pick the exported file.'**
  String get importGuideOtherAppsStep3Desc;

  /// No description provided for @importGuideOtherAppsStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Check your recipes'**
  String get importGuideOtherAppsStep4Title;

  /// No description provided for @importGuideOtherAppsStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'The recipes go into the cookbook you have open. You can move them to other cookbooks later.'**
  String get importGuideOtherAppsStep4Desc;

  /// No description provided for @importGuideDeviceTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Another phone or tablet'**
  String get importGuideDeviceTransferTitle;

  /// No description provided for @importGuideDeviceTransferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy your recipes to a new device with a code'**
  String get importGuideDeviceTransferSubtitle;

  /// No description provided for @importGuideDeviceTransferStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open Transfer on the OLD device'**
  String get importGuideDeviceTransferStep1Title;

  /// No description provided for @importGuideDeviceTransferStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'On the old device, sign in, then open Settings, Transfer Data, and choose \"This device has my recipes\".'**
  String get importGuideDeviceTransferStep1Desc;

  /// No description provided for @importGuideDeviceTransferStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Get the transfer code'**
  String get importGuideDeviceTransferStep2Title;

  /// No description provided for @importGuideDeviceTransferStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'A 6-character code appears. It works for 15 minutes.'**
  String get importGuideDeviceTransferStep2Desc;

  /// No description provided for @importGuideDeviceTransferStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Enter code on NEW device'**
  String get importGuideDeviceTransferStep3Title;

  /// No description provided for @importGuideDeviceTransferStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'On the new device, open Settings, Transfer Data, choose \"This is the new device\" and enter the code. No account is needed there.'**
  String get importGuideDeviceTransferStep3Desc;

  /// No description provided for @importGuideDeviceTransferStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Recipes transferred!'**
  String get importGuideDeviceTransferStep4Title;

  /// No description provided for @importGuideDeviceTransferStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'All your recipes, cookbooks, shopping lists, and meal plans are transferred to the new device.'**
  String get importGuideDeviceTransferStep4Desc;

  /// No description provided for @importGuideDeviceTransferStep4Tip.
  ///
  /// In en, this message translates to:
  /// **'Have a paid account? Just sign in on the new device and everything syncs automatically.'**
  String get importGuideDeviceTransferStep4Tip;

  /// No description provided for @faqTitle.
  ///
  /// In en, this message translates to:
  /// **'FAQs'**
  String get faqTitle;

  /// No description provided for @faqHeroTitle.
  ///
  /// In en, this message translates to:
  /// **'Frequently asked questions'**
  String get faqHeroTitle;

  /// No description provided for @faqHeroSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find answers and step-by-step guides for common features.'**
  String get faqHeroSubtitle;

  /// No description provided for @faqHowToGuides.
  ///
  /// In en, this message translates to:
  /// **'How-to guides'**
  String get faqHowToGuides;

  /// No description provided for @faqCommonQuestions.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get faqCommonQuestions;

  /// No description provided for @faqSeeHowTo.
  ///
  /// In en, this message translates to:
  /// **'See how-to guide'**
  String get faqSeeHowTo;

  /// No description provided for @faqStepsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{step} other{steps}}'**
  String faqStepsCount(int count);

  /// No description provided for @faqAddHeadersTitle.
  ///
  /// In en, this message translates to:
  /// **'How to add headers'**
  String get faqAddHeadersTitle;

  /// No description provided for @faqAddHeadersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize your recipe ingredients and steps into sections'**
  String get faqAddHeadersSubtitle;

  /// No description provided for @faqAddHeadersStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open the recipe editor'**
  String get faqAddHeadersStep1Title;

  /// No description provided for @faqAddHeadersStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe and tap the edit icon.'**
  String get faqAddHeadersStep1Desc;

  /// No description provided for @faqAddHeadersStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Add a header'**
  String get faqAddHeadersStep2Title;

  /// No description provided for @faqAddHeadersStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the \'Add Header\' button to insert a section header.'**
  String get faqAddHeadersStep2Desc;

  /// No description provided for @faqAddHeadersStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Open the header menu'**
  String get faqAddHeadersStep3Title;

  /// No description provided for @faqAddHeadersStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the three dots (⋮) next to the header for more options.'**
  String get faqAddHeadersStep3Desc;

  /// No description provided for @faqAddHeadersStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Reorder your headers'**
  String get faqAddHeadersStep4Title;

  /// No description provided for @faqAddHeadersStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Sort Order to rearrange. Drag the ≡ handle to move headers up or down.'**
  String get faqAddHeadersStep4Desc;

  /// No description provided for @faqAddHeadersStep4Tip.
  ///
  /// In en, this message translates to:
  /// **'You can drag headers by holding the ≡ (two lines) handle on the left side.'**
  String get faqAddHeadersStep4Tip;

  /// No description provided for @faqAddHeadersStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Save your changes'**
  String get faqAddHeadersStep5Title;

  /// No description provided for @faqAddHeadersStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the save button to keep your new headers.'**
  String get faqAddHeadersStep5Desc;

  /// No description provided for @faqAddHeadersStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get faqAddHeadersStep6Title;

  /// No description provided for @faqAddHeadersStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Your recipe now has organized sections with headers.'**
  String get faqAddHeadersStep6Desc;

  /// No description provided for @faqAddSublinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'How to add sublinked recipes'**
  String get faqAddSublinkedTitle;

  /// No description provided for @faqAddSublinkedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Link related recipes together for quick access'**
  String get faqAddSublinkedSubtitle;

  /// No description provided for @faqAddSublinkedStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open the recipe editor'**
  String get faqAddSublinkedStep1Title;

  /// No description provided for @faqAddSublinkedStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe and tap the edit icon.'**
  String get faqAddSublinkedStep1Desc;

  /// No description provided for @faqAddSublinkedStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Open the menu'**
  String get faqAddSublinkedStep2Title;

  /// No description provided for @faqAddSublinkedStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the three dots (⋮) in the edit screen.'**
  String get faqAddSublinkedStep2Desc;

  /// No description provided for @faqAddSublinkedStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Tap Link Recipe'**
  String get faqAddSublinkedStep3Title;

  /// No description provided for @faqAddSublinkedStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Select \'Link Recipe\' from the menu.'**
  String get faqAddSublinkedStep3Desc;

  /// No description provided for @faqAddSublinkedStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe to link'**
  String get faqAddSublinkedStep4Title;

  /// No description provided for @faqAddSublinkedStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the link icon next to the recipe you want to connect (e.g., Pizza Dough).'**
  String get faqAddSublinkedStep4Desc;

  /// No description provided for @faqAddSublinkedStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Save your changes'**
  String get faqAddSublinkedStep5Title;

  /// No description provided for @faqAddSublinkedStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the save icon to keep the linked recipe.'**
  String get faqAddSublinkedStep5Desc;

  /// No description provided for @faqAddSublinkedStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Done!'**
  String get faqAddSublinkedStep6Title;

  /// No description provided for @faqAddSublinkedStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'The linked recipe now appears in your recipe, ready to tap and view.'**
  String get faqAddSublinkedStep6Desc;

  /// No description provided for @faqWhatAreHeadersTitle.
  ///
  /// In en, this message translates to:
  /// **'What are headers?'**
  String get faqWhatAreHeadersTitle;

  /// No description provided for @faqWhatAreHeadersSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Organize recipes into sections'**
  String get faqWhatAreHeadersSubtitle;

  /// No description provided for @faqWhatAreHeadersAnswer.
  ///
  /// In en, this message translates to:
  /// **'Headers let you divide your recipe ingredients and steps into sections. For example, you could have separate sections for \'Sauce\', \'Dough\', and \'Topping\' in a pizza recipe. They make long recipes much easier to follow.'**
  String get faqWhatAreHeadersAnswer;

  /// No description provided for @faqWhatAreSublinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'What are sublinked recipes?'**
  String get faqWhatAreSublinkedTitle;

  /// No description provided for @faqWhatAreSublinkedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Connect related recipes together'**
  String get faqWhatAreSublinkedSubtitle;

  /// No description provided for @faqWhatAreSublinkedAnswer.
  ///
  /// In en, this message translates to:
  /// **'Sublinked recipes let you connect related recipes together. For example, a Margherita Pizza recipe can link to your Pizza Dough recipe. When viewing the main recipe, you can tap the linked recipe to jump straight to it, no searching needed.'**
  String get faqWhatAreSublinkedAnswer;

  /// No description provided for @faqMacroCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use the Macro Calculator'**
  String get faqMacroCalcTitle;

  /// No description provided for @faqMacroCalcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-calculate calories and macros for any recipe'**
  String get faqMacroCalcSubtitle;

  /// No description provided for @faqMacroCalcStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe'**
  String get faqMacroCalcStep1Title;

  /// No description provided for @faqMacroCalcStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Open any recipe to view its details.'**
  String get faqMacroCalcStep1Desc;

  /// No description provided for @faqMacroCalcStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Find the Nutrition section'**
  String get faqMacroCalcStep2Title;

  /// No description provided for @faqMacroCalcStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Scroll to the bottom of the recipe. If no nutrition data exists yet, you\'ll see an empty state. Tap it to start the calculator.'**
  String get faqMacroCalcStep2Desc;

  /// No description provided for @faqMacroCalcStep3Title.
  ///
  /// In en, this message translates to:
  /// **'View the calculator'**
  String get faqMacroCalcStep3Title;

  /// No description provided for @faqMacroCalcStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'The calculator automatically matches your ingredients to the USDA food database and shows the match rate, calories, and macro breakdown.'**
  String get faqMacroCalcStep3Desc;

  /// No description provided for @faqMacroCalcStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Enter manually'**
  String get faqMacroCalcStep4Title;

  /// No description provided for @faqMacroCalcStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap \'Enter Manually\' to edit nutrition values by hand if you prefer to input your own data instead of using the auto-calculated results.'**
  String get faqMacroCalcStep4Desc;

  /// No description provided for @faqMacroCalcStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Review ingredient matches'**
  String get faqMacroCalcStep5Title;

  /// No description provided for @faqMacroCalcStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Scroll down to see each ingredient matched to a USDA food item. Sublinked recipes (like Pizza Dough) use their own stored nutrition instead.'**
  String get faqMacroCalcStep5Desc;

  /// No description provided for @faqMacroCalcStep5Tip.
  ///
  /// In en, this message translates to:
  /// **'Not sure what a sublinked recipe is? Check out the \'What are sublinked recipes?\' section in the FAQ!'**
  String get faqMacroCalcStep5Tip;

  /// No description provided for @faqMacroCalcStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Browse the USDA database'**
  String get faqMacroCalcStep6Title;

  /// No description provided for @faqMacroCalcStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap any ingredient to search the USDA database for a better match. You can pick from thousands of verified food items.'**
  String get faqMacroCalcStep6Desc;

  /// No description provided for @faqMacroCalcStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Linked recipe nutrition'**
  String get faqMacroCalcStep7Title;

  /// No description provided for @faqMacroCalcStep7Desc.
  ///
  /// In en, this message translates to:
  /// **'Ingredients linked to other recipes show the linked recipe\'s nutrition data. You can adjust the scale to use a fraction of the linked recipe.'**
  String get faqMacroCalcStep7Desc;

  /// No description provided for @faqMacroCalcStep8Title.
  ///
  /// In en, this message translates to:
  /// **'Save your results'**
  String get faqMacroCalcStep8Title;

  /// No description provided for @faqMacroCalcStep8Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Save to store the nutrition data. The macros will now appear on your recipe with charts and detailed breakdowns per serving.'**
  String get faqMacroCalcStep8Desc;

  /// No description provided for @faqMacroCalcStep9Title.
  ///
  /// In en, this message translates to:
  /// **'Customize the display'**
  String get faqMacroCalcStep9Title;

  /// No description provided for @faqMacroCalcStep9Desc.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings > Nutrition Display to choose which nutrients to show and how the charts are displayed.'**
  String get faqMacroCalcStep9Desc;

  /// No description provided for @faqWhatIsMacroCalcTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the Macro Calculator?'**
  String get faqWhatIsMacroCalcTitle;

  /// No description provided for @faqWhatIsMacroCalcSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Automatic nutrition estimation for recipes'**
  String get faqWhatIsMacroCalcSubtitle;

  /// No description provided for @faqWhatIsMacroCalcAnswer.
  ///
  /// In en, this message translates to:
  /// **'The Macro Calculator automatically estimates the nutritional content of your recipes by matching each ingredient to the USDA food database. It calculates calories, protein, carbs, fat, fiber, sugar, sodium, and more, all per serving. You can find it in the Nutrition section of any recipe.'**
  String get faqWhatIsMacroCalcAnswer;

  /// No description provided for @faqImportFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Why did my import fail?'**
  String get faqImportFailedTitle;

  /// No description provided for @faqImportFailedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Common reasons and fixes'**
  String get faqImportFailedSubtitle;

  /// No description provided for @faqImportFailedAnswer.
  ///
  /// In en, this message translates to:
  /// **'Imports can fail for a few reasons:\n\n• The website may block automated access. Try copying the recipe text and using Text Import instead.\n• The link may have expired or be private. Make sure it’s a public link.\n• Some sites use formats that are harder to parse. Try the AI import as an alternative.\n• Check your internet connection and try again.'**
  String get faqImportFailedAnswer;

  /// No description provided for @faqDeviceTransferTitle.
  ///
  /// In en, this message translates to:
  /// **'Can I import from other devices?'**
  String get faqDeviceTransferTitle;

  /// No description provided for @faqDeviceTransferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Transfer recipes between phones and tablets'**
  String get faqDeviceTransferSubtitle;

  /// No description provided for @faqDeviceTransferAnswer.
  ///
  /// In en, this message translates to:
  /// **'Yes! Use the Device Transfer feature in Settings > Data > Device Transfer. Generate a code on your old device and enter it on your new one. All your recipes, cookbooks, and images will be transferred.'**
  String get faqDeviceTransferAnswer;

  /// No description provided for @themeFrost.
  ///
  /// In en, this message translates to:
  /// **'Frost'**
  String get themeFrost;

  /// No description provided for @themeEmber.
  ///
  /// In en, this message translates to:
  /// **'Ember'**
  String get themeEmber;

  /// No description provided for @themeSpring.
  ///
  /// In en, this message translates to:
  /// **'Spring'**
  String get themeSpring;

  /// No description provided for @themeAlchemist.
  ///
  /// In en, this message translates to:
  /// **'Alchemist'**
  String get themeAlchemist;

  /// No description provided for @themeMatcha.
  ///
  /// In en, this message translates to:
  /// **'Matcha'**
  String get themeMatcha;

  /// No description provided for @themeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get themeCustom;

  /// No description provided for @communitySortTopRated.
  ///
  /// In en, this message translates to:
  /// **'Top rated'**
  String get communitySortTopRated;

  /// No description provided for @communityHasImages.
  ///
  /// In en, this message translates to:
  /// **'Has images'**
  String get communityHasImages;

  /// No description provided for @communityListView.
  ///
  /// In en, this message translates to:
  /// **'List view'**
  String get communityListView;

  /// No description provided for @communityGridView.
  ///
  /// In en, this message translates to:
  /// **'Grid view'**
  String get communityGridView;

  /// No description provided for @communityDownloadOptions.
  ///
  /// In en, this message translates to:
  /// **'Download Options'**
  String get communityDownloadOptions;

  /// No description provided for @communityDownloadWithImages.
  ///
  /// In en, this message translates to:
  /// **'With images ({size})'**
  String communityDownloadWithImages(String size);

  /// No description provided for @communityDownloadImagesIncluded.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{photo} other{photos}} included'**
  String communityDownloadImagesIncluded(int count);

  /// No description provided for @communityDownloadTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get communityDownloadTextOnly;

  /// No description provided for @communityDownloadTextOnlySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Just recipes, no images'**
  String get communityDownloadTextOnlySubtitle;

  /// No description provided for @communityTapToPreview.
  ///
  /// In en, this message translates to:
  /// **'Tap any recipe to preview'**
  String get communityTapToPreview;

  /// No description provided for @communityImageCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} photos'**
  String communityImageCountLabel(int count);

  /// No description provided for @communityYourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating'**
  String get communityYourRating;

  /// No description provided for @communityRateThis.
  ///
  /// In en, this message translates to:
  /// **'Rate this'**
  String get communityRateThis;

  /// No description provided for @communityDownloadingImages.
  ///
  /// In en, this message translates to:
  /// **'Downloading images... ({current}/{total})'**
  String communityDownloadingImages(int current, int total);

  /// No description provided for @communityViewFullRecipe.
  ///
  /// In en, this message translates to:
  /// **'View Full Recipe'**
  String get communityViewFullRecipe;

  /// No description provided for @communityMoreIngredients.
  ///
  /// In en, this message translates to:
  /// **'+ {count} more'**
  String communityMoreIngredients(int count);

  /// No description provided for @communityStepCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Step} other{{count} Steps}}'**
  String communityStepCount(int count);

  /// No description provided for @communityNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get communityNotes;

  /// No description provided for @communityStatPrep.
  ///
  /// In en, this message translates to:
  /// **'Prep'**
  String get communityStatPrep;

  /// No description provided for @communityStatCook.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get communityStatCook;

  /// No description provided for @communityStatTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get communityStatTotal;

  /// No description provided for @communityStatServings.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get communityStatServings;

  /// No description provided for @communityStepDuration.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String communityStepDuration(int minutes);

  /// No description provided for @communityEditPublication.
  ///
  /// In en, this message translates to:
  /// **'Edit Publication'**
  String get communityEditPublication;

  /// No description provided for @communityEditDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityEditDescription;

  /// No description provided for @communityEditDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add a description...'**
  String get communityEditDescriptionHint;

  /// No description provided for @communityEditTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get communityEditTags;

  /// No description provided for @communityEditSuccess.
  ///
  /// In en, this message translates to:
  /// **'Publication updated'**
  String get communityEditSuccess;

  /// No description provided for @communityEditFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update publication'**
  String get communityEditFailed;

  /// No description provided for @communityNoRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get communityNoRatingsYet;

  /// No description provided for @communityStatusPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get communityStatusPublished;

  /// No description provided for @communityStatusUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Under Review'**
  String get communityStatusUnderReview;

  /// No description provided for @communityStatusRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get communityStatusRemoved;

  /// No description provided for @communityUnderReview.
  ///
  /// In en, this message translates to:
  /// **'This cookbook is under review by our moderation team.'**
  String get communityUnderReview;

  /// No description provided for @communityPublishPreparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing...'**
  String get communityPublishPreparing;

  /// No description provided for @communityPublishUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading images ({current}/{total})...'**
  String communityPublishUploading(int current, int total);

  /// No description provided for @communityPublishPublishing.
  ///
  /// In en, this message translates to:
  /// **'Publishing...'**
  String get communityPublishPublishing;

  /// No description provided for @communityPublishBackground.
  ///
  /// In en, this message translates to:
  /// **'You can browse while publishing continues.\nKeep the app open, switching apps may cause uploads to fail.'**
  String get communityPublishBackground;

  /// No description provided for @communityPublishDone.
  ///
  /// In en, this message translates to:
  /// **'Published!'**
  String get communityPublishDone;

  /// No description provided for @communityPublishImagesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count} images could not be uploaded (upload failed or rejected)'**
  String communityPublishImagesSkipped(int count);

  /// No description provided for @communityPublishRejected.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{image} other{images}} failed to upload'**
  String communityPublishRejected(int count);

  /// No description provided for @communityConfigurePublication.
  ///
  /// In en, this message translates to:
  /// **'Configure Publication'**
  String get communityConfigurePublication;

  /// No description provided for @communityPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get communityPublishTitle;

  /// No description provided for @communityPublishTitleHint.
  ///
  /// In en, this message translates to:
  /// **'Cookbook title'**
  String get communityPublishTitleHint;

  /// No description provided for @communityPublishDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityPublishDescription;

  /// No description provided for @communityPublishDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe your cookbook...'**
  String get communityPublishDescriptionHint;

  /// No description provided for @communityPublishTags.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get communityPublishTags;

  /// No description provided for @communityPublishIncludeImages.
  ///
  /// In en, this message translates to:
  /// **'Include Images'**
  String get communityPublishIncludeImages;

  /// No description provided for @communityPublishIncludeImagesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Upload recipe photos with the cookbook'**
  String get communityPublishIncludeImagesSubtitle;

  /// No description provided for @communityPublishSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get communityPublishSummary;

  /// No description provided for @communityPublishRecipesSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} recipes will be published'**
  String communityPublishRecipesSummary(int count);

  /// No description provided for @communityPublishImagesWillUpload.
  ///
  /// In en, this message translates to:
  /// **'Images will be uploaded'**
  String get communityPublishImagesWillUpload;

  /// No description provided for @communityPublishTextOnlyNoImages.
  ///
  /// In en, this message translates to:
  /// **'Text only, no images'**
  String get communityPublishTextOnlyNoImages;

  /// No description provided for @communityPublishTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get communityPublishTryAgain;

  /// No description provided for @communityPublishUploadInProgress.
  ///
  /// In en, this message translates to:
  /// **'Upload in progress ({current}/{total}). Wait for it to finish before publishing again.'**
  String communityPublishUploadInProgress(int current, int total);

  /// No description provided for @surpriseMeTitle.
  ///
  /// In en, this message translates to:
  /// **'Surprise Me!'**
  String get surpriseMeTitle;

  /// No description provided for @surpriseMeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What should I cook?'**
  String get surpriseMeSubtitle;

  /// No description provided for @hintNutritionCalculator.
  ///
  /// In en, this message translates to:
  /// **'Did you know? Tap the nutrition icon to auto-calculate nutrition for any recipe.'**
  String get hintNutritionCalculator;

  /// No description provided for @hintCookingScreen.
  ///
  /// In en, this message translates to:
  /// **'Try cooking mode! Tap \'Cook\' on any recipe for hands-free step-by-step instructions.'**
  String get hintCookingScreen;

  /// No description provided for @hintIngredientHeaders.
  ///
  /// In en, this message translates to:
  /// **'Tip: Type a line ending with \':\' in ingredients to create a section header.'**
  String get hintIngredientHeaders;

  /// No description provided for @hintImportMethods.
  ///
  /// In en, this message translates to:
  /// **'Import recipes from URLs, photos, PDFs, or even Instagram and TikTok!'**
  String get hintImportMethods;

  /// No description provided for @hintMealPlanAutoFill.
  ///
  /// In en, this message translates to:
  /// **'Drag recipes into your meal plan, or tap a day to pick from your collection.'**
  String get hintMealPlanAutoFill;

  /// No description provided for @hintRecipeScaling.
  ///
  /// In en, this message translates to:
  /// **'Tap the servings number on any recipe to scale ingredients up or down.'**
  String get hintRecipeScaling;

  /// No description provided for @hintShoppingListGen.
  ///
  /// In en, this message translates to:
  /// **'Add recipe ingredients to your shopping list with one tap.'**
  String get hintShoppingListGen;

  /// No description provided for @hintRecipeNotes.
  ///
  /// In en, this message translates to:
  /// **'Add personal notes to any recipe - tips, modifications, or memories.'**
  String get hintRecipeNotes;

  /// No description provided for @hintCookbookOrganization.
  ///
  /// In en, this message translates to:
  /// **'Create multiple cookbooks to organize your recipes by theme or occasion.'**
  String get hintCookbookOrganization;

  /// No description provided for @hintTagSystem.
  ///
  /// In en, this message translates to:
  /// **'Tag recipes for easy filtering - create custom tags like \'Quick\', \'Favorite\', etc.'**
  String get hintTagSystem;

  /// No description provided for @allergyMyAllergies.
  ///
  /// In en, this message translates to:
  /// **'My allergies'**
  String get allergyMyAllergies;

  /// No description provided for @allergyDisabledTab.
  ///
  /// In en, this message translates to:
  /// **'Turned off'**
  String get allergyDisabledTab;

  /// No description provided for @allergyNoDisabledTitle.
  ///
  /// In en, this message translates to:
  /// **'No warnings turned off'**
  String get allergyNoDisabledTitle;

  /// No description provided for @allergyNoDisabledSubtitle.
  ///
  /// In en, this message translates to:
  /// **'When you dismiss allergy warnings on recipes, they will appear here so you can restore them later.'**
  String get allergyNoDisabledSubtitle;

  /// No description provided for @allergyDisabledInfo.
  ///
  /// In en, this message translates to:
  /// **'These recipes have had their allergy warnings disabled. Tap to restore warnings.'**
  String get allergyDisabledInfo;

  /// No description provided for @trashRestoredMessage.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" restored'**
  String trashRestoredMessage(String title);

  /// No description provided for @nutrientCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get nutrientCalories;

  /// No description provided for @nutrientTotalFat.
  ///
  /// In en, this message translates to:
  /// **'Total Fat'**
  String get nutrientTotalFat;

  /// No description provided for @nutrientSaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Saturated Fat'**
  String get nutrientSaturatedFat;

  /// No description provided for @nutrientTransFat.
  ///
  /// In en, this message translates to:
  /// **'Trans Fat'**
  String get nutrientTransFat;

  /// No description provided for @nutrientMonounsaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Monounsaturated Fat'**
  String get nutrientMonounsaturatedFat;

  /// No description provided for @nutrientPolyunsaturatedFat.
  ///
  /// In en, this message translates to:
  /// **'Polyunsaturated Fat'**
  String get nutrientPolyunsaturatedFat;

  /// No description provided for @nutrientCarbohydrates.
  ///
  /// In en, this message translates to:
  /// **'Carbohydrates'**
  String get nutrientCarbohydrates;

  /// No description provided for @nutrientFiber.
  ///
  /// In en, this message translates to:
  /// **'Fiber'**
  String get nutrientFiber;

  /// No description provided for @nutrientSugars.
  ///
  /// In en, this message translates to:
  /// **'Sugars'**
  String get nutrientSugars;

  /// No description provided for @nutrientProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get nutrientProtein;

  /// No description provided for @nutrientCholesterol.
  ///
  /// In en, this message translates to:
  /// **'Cholesterol'**
  String get nutrientCholesterol;

  /// No description provided for @nutrientSodium.
  ///
  /// In en, this message translates to:
  /// **'Sodium'**
  String get nutrientSodium;

  /// No description provided for @nutrientPotassium.
  ///
  /// In en, this message translates to:
  /// **'Potassium'**
  String get nutrientPotassium;

  /// No description provided for @nutrientCalcium.
  ///
  /// In en, this message translates to:
  /// **'Calcium'**
  String get nutrientCalcium;

  /// No description provided for @nutrientIron.
  ///
  /// In en, this message translates to:
  /// **'Iron'**
  String get nutrientIron;

  /// No description provided for @nutrientMagnesium.
  ///
  /// In en, this message translates to:
  /// **'Magnesium'**
  String get nutrientMagnesium;

  /// No description provided for @nutrientPhosphorus.
  ///
  /// In en, this message translates to:
  /// **'Phosphorus'**
  String get nutrientPhosphorus;

  /// No description provided for @nutrientZinc.
  ///
  /// In en, this message translates to:
  /// **'Zinc'**
  String get nutrientZinc;

  /// No description provided for @nutrientCopper.
  ///
  /// In en, this message translates to:
  /// **'Copper'**
  String get nutrientCopper;

  /// No description provided for @nutrientManganese.
  ///
  /// In en, this message translates to:
  /// **'Manganese'**
  String get nutrientManganese;

  /// No description provided for @nutrientSelenium.
  ///
  /// In en, this message translates to:
  /// **'Selenium'**
  String get nutrientSelenium;

  /// No description provided for @nutrientVitaminA.
  ///
  /// In en, this message translates to:
  /// **'Vitamin A'**
  String get nutrientVitaminA;

  /// No description provided for @nutrientVitaminC.
  ///
  /// In en, this message translates to:
  /// **'Vitamin C'**
  String get nutrientVitaminC;

  /// No description provided for @nutrientVitaminD.
  ///
  /// In en, this message translates to:
  /// **'Vitamin D'**
  String get nutrientVitaminD;

  /// No description provided for @nutrientVitaminE.
  ///
  /// In en, this message translates to:
  /// **'Vitamin E'**
  String get nutrientVitaminE;

  /// No description provided for @nutrientVitaminK.
  ///
  /// In en, this message translates to:
  /// **'Vitamin K'**
  String get nutrientVitaminK;

  /// No description provided for @nutrientThiaminB1.
  ///
  /// In en, this message translates to:
  /// **'Thiamin (B1)'**
  String get nutrientThiaminB1;

  /// No description provided for @nutrientRiboflavinB2.
  ///
  /// In en, this message translates to:
  /// **'Riboflavin (B2)'**
  String get nutrientRiboflavinB2;

  /// No description provided for @nutrientNiacinB3.
  ///
  /// In en, this message translates to:
  /// **'Niacin (B3)'**
  String get nutrientNiacinB3;

  /// No description provided for @nutrientPantothenicAcidB5.
  ///
  /// In en, this message translates to:
  /// **'Pantothenic Acid (B5)'**
  String get nutrientPantothenicAcidB5;

  /// No description provided for @nutrientVitaminB6.
  ///
  /// In en, this message translates to:
  /// **'Vitamin B6'**
  String get nutrientVitaminB6;

  /// No description provided for @nutrientVitaminB12.
  ///
  /// In en, this message translates to:
  /// **'Vitamin B12'**
  String get nutrientVitaminB12;

  /// No description provided for @nutrientFolate.
  ///
  /// In en, this message translates to:
  /// **'Folate'**
  String get nutrientFolate;

  /// No description provided for @nutrientCholine.
  ///
  /// In en, this message translates to:
  /// **'Choline'**
  String get nutrientCholine;

  /// No description provided for @nutrientCategoryMacronutrients.
  ///
  /// In en, this message translates to:
  /// **'Macronutrients'**
  String get nutrientCategoryMacronutrients;

  /// No description provided for @nutrientCategoryMinerals.
  ///
  /// In en, this message translates to:
  /// **'Minerals'**
  String get nutrientCategoryMinerals;

  /// No description provided for @nutrientCategoryVitamins.
  ///
  /// In en, this message translates to:
  /// **'Vitamins'**
  String get nutrientCategoryVitamins;

  /// No description provided for @nutrientCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get nutrientCarbs;

  /// No description provided for @nutrientFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get nutrientFat;

  /// No description provided for @nutritionKcalPerServing.
  ///
  /// In en, this message translates to:
  /// **'{count} kcal per serving'**
  String nutritionKcalPerServing(int count);

  /// No description provided for @nutritionKcalTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} kcal total'**
  String nutritionKcalTotal(int count);

  /// No description provided for @shareShoppingList.
  ///
  /// In en, this message translates to:
  /// **'Share Shopping List'**
  String get shareShoppingList;

  /// No description provided for @shareOneTimeLink.
  ///
  /// In en, this message translates to:
  /// **'One-Time Link'**
  String get shareOneTimeLink;

  /// No description provided for @shareOneTimeLinkSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Free • 24h expiry • View/download only'**
  String get shareOneTimeLinkSubtitle;

  /// No description provided for @shareGenerateLink.
  ///
  /// In en, this message translates to:
  /// **'Generate Link'**
  String get shareGenerateLink;

  /// No description provided for @shareFamilyShare.
  ///
  /// In en, this message translates to:
  /// **'Family Share'**
  String get shareFamilyShare;

  /// No description provided for @shareFamilySyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Real-time sync • Per-member permissions'**
  String get shareFamilySyncSubtitle;

  /// No description provided for @shareFamilyCreateJoin.
  ///
  /// In en, this message translates to:
  /// **'Create or join a family to share'**
  String get shareFamilyCreateJoin;

  /// No description provided for @shareFamilyUpgradeMessage.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Cloud Sync to share cookbooks and lists with your family in real-time.'**
  String get shareFamilyUpgradeMessage;

  /// No description provided for @shareFamilySignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use family sharing'**
  String get shareFamilySignIn;

  /// No description provided for @shareFamilySetupInSettings.
  ///
  /// In en, this message translates to:
  /// **'Create or join a family in Settings → Family Sharing'**
  String get shareFamilySetupInSettings;

  /// No description provided for @shareSharedWith.
  ///
  /// In en, this message translates to:
  /// **'Shared with'**
  String get shareSharedWith;

  /// No description provided for @shareRevoked.
  ///
  /// In en, this message translates to:
  /// **'Share revoked'**
  String get shareRevoked;

  /// No description provided for @shareSignInRequired.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create share links'**
  String get shareSignInRequired;

  /// No description provided for @shareCreateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to create link'**
  String get shareCreateFailed;

  /// No description provided for @shareNoFamilyMembers.
  ///
  /// In en, this message translates to:
  /// **'No other family members to share with'**
  String get shareNoFamilyMembers;

  /// No description provided for @shareAddFamilyMembers.
  ///
  /// In en, this message translates to:
  /// **'Add family members'**
  String get shareAddFamilyMembers;

  /// No description provided for @shareWith.
  ///
  /// In en, this message translates to:
  /// **'Share with'**
  String get shareWith;

  /// No description provided for @shareSharedWithMember.
  ///
  /// In en, this message translates to:
  /// **'Shared with {name}'**
  String shareSharedWithMember(String name);

  /// No description provided for @shareShareFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to share'**
  String get shareShareFailed;

  /// No description provided for @shareLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Link copied!'**
  String get shareLinkCopied;

  /// No description provided for @shareLinkExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'Expires in {hours}h'**
  String shareLinkExpiresIn(int hours);

  /// No description provided for @shareRevoke.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get shareRevoke;

  /// No description provided for @shareUpgrade.
  ///
  /// In en, this message translates to:
  /// **'Upgrade'**
  String get shareUpgrade;

  /// No description provided for @sharePermReadOnly.
  ///
  /// In en, this message translates to:
  /// **'Read Only'**
  String get sharePermReadOnly;

  /// No description provided for @sharePermAddOnly.
  ///
  /// In en, this message translates to:
  /// **'Add Only'**
  String get sharePermAddOnly;

  /// No description provided for @sharePermFullEdit.
  ///
  /// In en, this message translates to:
  /// **'Full Edit'**
  String get sharePermFullEdit;

  /// No description provided for @sharePermFullAccess.
  ///
  /// In en, this message translates to:
  /// **'Full Access'**
  String get sharePermFullAccess;

  /// No description provided for @sharePermViewRecipes.
  ///
  /// In en, this message translates to:
  /// **'Can view recipes'**
  String get sharePermViewRecipes;

  /// No description provided for @sharePermAddRecipes.
  ///
  /// In en, this message translates to:
  /// **'Can add new recipes'**
  String get sharePermAddRecipes;

  /// No description provided for @sharePermEditRecipes.
  ///
  /// In en, this message translates to:
  /// **'Can edit any recipe'**
  String get sharePermEditRecipes;

  /// No description provided for @sharePermViewItems.
  ///
  /// In en, this message translates to:
  /// **'Can view items'**
  String get sharePermViewItems;

  /// No description provided for @sharePermAddItems.
  ///
  /// In en, this message translates to:
  /// **'Can add items, edit own'**
  String get sharePermAddItems;

  /// No description provided for @sharePermEditItems.
  ///
  /// In en, this message translates to:
  /// **'Can edit & delete items'**
  String get sharePermEditItems;

  /// No description provided for @shareUnknownMember.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get shareUnknownMember;

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionUpgradeToPro.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro'**
  String get subscriptionUpgradeToPro;

  /// No description provided for @subscriptionUnlockFeatures.
  ///
  /// In en, this message translates to:
  /// **'Unlock cloud sync, smart import, and more.'**
  String get subscriptionUnlockFeatures;

  /// No description provided for @subscriptionViewPlans.
  ///
  /// In en, this message translates to:
  /// **'View Plans'**
  String get subscriptionViewPlans;

  /// No description provided for @subscriptionRestored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored successfully!'**
  String get subscriptionRestored;

  /// No description provided for @subscriptionNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No previous purchases found.'**
  String get subscriptionNoPurchases;

  /// No description provided for @subscriptionRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Restore failed: {error}'**
  String subscriptionRestoreFailed(String error);

  /// No description provided for @subscriptionRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get subscriptionRestorePurchases;

  /// No description provided for @subscriptionCancelledUntil.
  ///
  /// In en, this message translates to:
  /// **'Cancelled: access until {date}'**
  String subscriptionCancelledUntil(String date);

  /// No description provided for @subscriptionRenews.
  ///
  /// In en, this message translates to:
  /// **'Renews'**
  String get subscriptionRenews;

  /// No description provided for @subscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get subscriptionPlan;

  /// No description provided for @subscriptionLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime: never expires'**
  String get subscriptionLifetime;

  /// No description provided for @subscriptionManage.
  ///
  /// In en, this message translates to:
  /// **'Manage subscription'**
  String get subscriptionManage;

  /// No description provided for @subscriptionUnknownDate.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get subscriptionUnknownDate;

  /// No description provided for @subscriptionUpgradeToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Upgrade to Pro to unlock'**
  String get subscriptionUpgradeToUnlock;

  /// No description provided for @subscriptionProBadge.
  ///
  /// In en, this message translates to:
  /// **'PRO'**
  String get subscriptionProBadge;

  /// No description provided for @customThemeTitle.
  ///
  /// In en, this message translates to:
  /// **'Custom Theme'**
  String get customThemeTitle;

  /// No description provided for @customThemeColors.
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get customThemeColors;

  /// No description provided for @customThemeBackground.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get customThemeBackground;

  /// No description provided for @customThemeBackgroundDesc.
  ///
  /// In en, this message translates to:
  /// **'App background, scaffold'**
  String get customThemeBackgroundDesc;

  /// No description provided for @customThemePrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get customThemePrimary;

  /// No description provided for @customThemePrimaryDesc.
  ///
  /// In en, this message translates to:
  /// **'Buttons, highlights, app bar'**
  String get customThemePrimaryDesc;

  /// No description provided for @customThemeAccent.
  ///
  /// In en, this message translates to:
  /// **'Accent'**
  String get customThemeAccent;

  /// No description provided for @customThemeAccentDesc.
  ///
  /// In en, this message translates to:
  /// **'FAB, switches, secondary highlights'**
  String get customThemeAccentDesc;

  /// No description provided for @customThemeStartFromPreset.
  ///
  /// In en, this message translates to:
  /// **'Start from a preset'**
  String get customThemeStartFromPreset;

  /// No description provided for @customThemeLightMode.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get customThemeLightMode;

  /// No description provided for @customThemeDarkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get customThemeDarkMode;

  /// No description provided for @customThemeLinkedOverlay.
  ///
  /// In en, this message translates to:
  /// **'Colors are auto-generated from your {mode} theme'**
  String customThemeLinkedOverlay(String mode);

  /// No description provided for @customThemeUnlockButton.
  ///
  /// In en, this message translates to:
  /// **'Customize colors'**
  String get customThemeUnlockButton;

  /// No description provided for @customThemeLinkButton.
  ///
  /// In en, this message translates to:
  /// **'Link to {mode}'**
  String customThemeLinkButton(String mode);

  /// No description provided for @customThemeLivePreview.
  ///
  /// In en, this message translates to:
  /// **'Live Preview'**
  String get customThemeLivePreview;

  /// No description provided for @settingsUserFallback.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get settingsUserFallback;

  /// No description provided for @settingsManageSection.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get settingsManageSection;

  /// No description provided for @settingsExportNone.
  ///
  /// In en, this message translates to:
  /// **'None Selected'**
  String get settingsExportNone;

  /// No description provided for @settingsExportPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial Backup'**
  String get settingsExportPartial;

  /// No description provided for @settingsSystemLanguage.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsSystemLanguage;

  /// No description provided for @tierFamily.
  ///
  /// In en, this message translates to:
  /// **'FAMILY'**
  String get tierFamily;

  /// No description provided for @tierCreator.
  ///
  /// In en, this message translates to:
  /// **'CREATOR'**
  String get tierCreator;

  /// No description provided for @tierFreeName.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get tierFreeName;

  /// No description provided for @tierPremiumName.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get tierPremiumName;

  /// No description provided for @tierCloudSyncName.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync'**
  String get tierCloudSyncName;

  /// No description provided for @tierCloudSyncFamilyName.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync Family'**
  String get tierCloudSyncFamilyName;

  /// No description provided for @tierCreatorName.
  ///
  /// In en, this message translates to:
  /// **'Creator'**
  String get tierCreatorName;

  /// No description provided for @nutritionEstimated.
  ///
  /// In en, this message translates to:
  /// **'Estimated values'**
  String get nutritionEstimated;

  /// No description provided for @nutritionTipMatch.
  ///
  /// In en, this message translates to:
  /// **'Tap any ingredient to change its USDA food match'**
  String get nutritionTipMatch;

  /// No description provided for @nutritionTipManual.
  ///
  /// In en, this message translates to:
  /// **'Enter exact nutrition values if you know them'**
  String get nutritionTipManual;

  /// No description provided for @nutritionTipSpecific.
  ///
  /// In en, this message translates to:
  /// **'Choose specific types (e.g., \"all-purpose flour\" not just \"flour\")'**
  String get nutritionTipSpecific;

  /// No description provided for @nutritionTipSaved.
  ///
  /// In en, this message translates to:
  /// **'Your corrections are saved for future recipes'**
  String get nutritionTipSaved;

  /// No description provided for @nutritionGotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get nutritionGotIt;

  /// No description provided for @nutritionScaleMultiplier.
  ///
  /// In en, this message translates to:
  /// **'Scale multiplier'**
  String get nutritionScaleMultiplier;

  /// No description provided for @nutritionScaleHelper.
  ///
  /// In en, this message translates to:
  /// **'1.0 = full recipe'**
  String get nutritionScaleHelper;

  /// No description provided for @nutritionOpenRecipe.
  ///
  /// In en, this message translates to:
  /// **'Open {title}'**
  String nutritionOpenRecipe(String title);

  /// No description provided for @nutrientCal.
  ///
  /// In en, this message translates to:
  /// **'Cal'**
  String get nutrientCal;

  /// No description provided for @nutrientSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get nutrientSugar;

  /// No description provided for @appearanceCustomThemeRequiresPremium.
  ///
  /// In en, this message translates to:
  /// **'Custom theme requires Premium'**
  String get appearanceCustomThemeRequiresPremium;

  /// No description provided for @appearancePremiumBadge.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get appearancePremiumBadge;

  /// No description provided for @substitutionsAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get substitutionsAll;

  /// No description provided for @substitutionsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} substitutes • {category}'**
  String substitutionsCount(int count, String category);

  /// No description provided for @colorPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a color'**
  String get colorPickerTitle;

  /// No description provided for @colorPickerHex.
  ///
  /// In en, this message translates to:
  /// **'Hex'**
  String get colorPickerHex;

  /// No description provided for @colorPickerSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get colorPickerSelect;

  /// No description provided for @scanSelectPages.
  ///
  /// In en, this message translates to:
  /// **'Select multiple pages'**
  String get scanSelectPages;

  /// No description provided for @scanNoTextPdf.
  ///
  /// In en, this message translates to:
  /// **'No text found in PDF. Try using a clearer scan or the Text paste option instead.'**
  String get scanNoTextPdf;

  /// No description provided for @scanLittleTextPdf.
  ///
  /// In en, this message translates to:
  /// **'Very little text detected in PDF ({count} {count, plural, =1{character} other{characters}}). The scan may be too blurry. Try a higher quality PDF, or use the Text paste option instead.'**
  String scanLittleTextPdf(int count);

  /// No description provided for @scanNoRecipePdf.
  ///
  /// In en, this message translates to:
  /// **'No recipe found in PDF. Check that the pages show the ingredients or the steps, or use the Text paste option instead.'**
  String get scanNoRecipePdf;

  /// No description provided for @scanNoTextImage.
  ///
  /// In en, this message translates to:
  /// **'No text found in image. Try taking the photo in better lighting, or use the Text paste option instead.'**
  String get scanNoTextImage;

  /// No description provided for @scanLittleTextImage.
  ///
  /// In en, this message translates to:
  /// **'Very little text detected ({count} {count, plural, =1{character} other{characters}}). Try a clearer photo with better lighting, or use the Text paste option instead.'**
  String scanLittleTextImage(int count);

  /// No description provided for @scanNoRecipeImage.
  ///
  /// In en, this message translates to:
  /// **'No recipe found in image. Check that the photo shows the ingredients or the steps, or use the Text paste option instead.'**
  String get scanNoRecipeImage;

  /// No description provided for @scanProgress.
  ///
  /// In en, this message translates to:
  /// **'Scanning page {current} of {total}...'**
  String scanProgress(int current, int total);

  /// No description provided for @communityTagHint.
  ///
  /// In en, this message translates to:
  /// **'Add custom tag...'**
  String get communityTagHint;

  /// No description provided for @tagPickerOrganize.
  ///
  /// In en, this message translates to:
  /// **'Tags help you organize your recipes'**
  String get tagPickerOrganize;

  /// No description provided for @tagPickerLoadDefaults.
  ///
  /// In en, this message translates to:
  /// **'Load Default Tags'**
  String get tagPickerLoadDefaults;

  /// No description provided for @tagPickerExampleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., Date Night'**
  String get tagPickerExampleHint;

  /// No description provided for @drawerProTier.
  ///
  /// In en, this message translates to:
  /// **'Pro, {tier}'**
  String drawerProTier(String tier);

  /// No description provided for @accountStoreFallback.
  ///
  /// In en, this message translates to:
  /// **'Store'**
  String get accountStoreFallback;

  /// No description provided for @communityUnpublishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Unpublish this cookbook?'**
  String get communityUnpublishDialogTitle;

  /// No description provided for @communityUnpublishDialogMessage.
  ///
  /// In en, this message translates to:
  /// **'It will be removed from the community. Your recipes are unaffected.'**
  String get communityUnpublishDialogMessage;

  /// No description provided for @communityPublishAnotherCookbook.
  ///
  /// In en, this message translates to:
  /// **'+ Publish another cookbook'**
  String get communityPublishAnotherCookbook;

  /// No description provided for @communityShareMoreWithCommunity.
  ///
  /// In en, this message translates to:
  /// **'Share more with the community'**
  String get communityShareMoreWithCommunity;

  /// No description provided for @communityUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get communityUploading;

  /// No description provided for @communityStatRecipes.
  ///
  /// In en, this message translates to:
  /// **'recipes'**
  String get communityStatRecipes;

  /// No description provided for @communityStatDownloads.
  ///
  /// In en, this message translates to:
  /// **'downloads'**
  String get communityStatDownloads;

  /// No description provided for @communityStatRating.
  ///
  /// In en, this message translates to:
  /// **'rating'**
  String get communityStatRating;

  /// No description provided for @communityRemovedByModerator.
  ///
  /// In en, this message translates to:
  /// **'This cookbook was removed by a moderator.'**
  String get communityRemovedByModerator;

  /// No description provided for @communityBrowseRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get communityBrowseRecipes;

  /// No description provided for @communityBrowseCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks'**
  String get communityBrowseCookbooks;

  /// No description provided for @communityNoRecipesYet.
  ///
  /// In en, this message translates to:
  /// **'No community recipes yet'**
  String get communityNoRecipesYet;

  /// No description provided for @communityTryDifferentSearch.
  ///
  /// In en, this message translates to:
  /// **'Try a different search term or clear your filters'**
  String get communityTryDifferentSearch;

  /// No description provided for @communityBeFirstToShare.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share a cookbook with the community!'**
  String get communityBeFirstToShare;

  /// No description provided for @communityPublishToShare.
  ///
  /// In en, this message translates to:
  /// **'Publish a cookbook to share your recipes with everyone!'**
  String get communityPublishToShare;

  /// No description provided for @communityFromCookbook.
  ///
  /// In en, this message translates to:
  /// **'from {name}'**
  String communityFromCookbook(String name);

  /// No description provided for @communityIngredientsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} ingredients'**
  String communityIngredientsCount(int count);

  /// No description provided for @communitySaveRecipeTo.
  ///
  /// In en, this message translates to:
  /// **'Save \"{title}\" to...'**
  String communitySaveRecipeTo(String title);

  /// No description provided for @communityNewCookbook.
  ///
  /// In en, this message translates to:
  /// **'New Cookbook'**
  String get communityNewCookbook;

  /// No description provided for @communityExistingCookbook.
  ///
  /// In en, this message translates to:
  /// **'Existing Cookbook'**
  String get communityExistingCookbook;

  /// No description provided for @communityAddToExistingCookbook.
  ///
  /// In en, this message translates to:
  /// **'Add to one of your cookbooks'**
  String get communityAddToExistingCookbook;

  /// No description provided for @communityChooseCookbook.
  ///
  /// In en, this message translates to:
  /// **'Choose Cookbook'**
  String get communityChooseCookbook;

  /// No description provided for @communityNoCookbooksYetSaveNew.
  ///
  /// In en, this message translates to:
  /// **'No cookbooks yet. Recipes will be saved to a new cookbook.'**
  String get communityNoCookbooksYetSaveNew;

  /// No description provided for @communityCreateCookbookFirstToSave.
  ///
  /// In en, this message translates to:
  /// **'Create a cookbook first to save recipes'**
  String get communityCreateCookbookFirstToSave;

  /// No description provided for @communitySaveTo.
  ///
  /// In en, this message translates to:
  /// **'Save to:'**
  String get communitySaveTo;

  /// No description provided for @communitySaveRecipeCount.
  ///
  /// In en, this message translates to:
  /// **'Save {count} Recipes'**
  String communitySaveRecipeCount(int count);

  /// No description provided for @communityFailedToSaveRating.
  ///
  /// In en, this message translates to:
  /// **'Failed to save rating. Please try again.'**
  String get communityFailedToSaveRating;

  /// No description provided for @communityDownloadingCookbook.
  ///
  /// In en, this message translates to:
  /// **'Downloading cookbook...'**
  String get communityDownloadingCookbook;

  /// No description provided for @communitySavingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Saving recipes...'**
  String get communitySavingRecipes;

  /// No description provided for @communityPartialDownloadSuccess.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} saved from \"{title}\"'**
  String communityPartialDownloadSuccess(int count, String title);

  /// No description provided for @communityCannotReportOwn.
  ///
  /// In en, this message translates to:
  /// **'You cannot report your own publication'**
  String get communityCannotReportOwn;

  /// No description provided for @communityEditCookbook.
  ///
  /// In en, this message translates to:
  /// **'Edit Cookbook'**
  String get communityEditCookbook;

  /// No description provided for @communityEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get communityEditTitle;

  /// No description provided for @communityEditDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get communityEditDescriptionLabel;

  /// No description provided for @communityEditTagsLabel.
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get communityEditTagsLabel;

  /// No description provided for @communityCookbookUpdated.
  ///
  /// In en, this message translates to:
  /// **'Cookbook updated'**
  String get communityCookbookUpdated;

  /// No description provided for @communityFailedToUpdate.
  ///
  /// In en, this message translates to:
  /// **'Failed to update'**
  String get communityFailedToUpdate;

  /// No description provided for @communitySaveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get communitySaveChanges;

  /// No description provided for @communityEditTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get communityEditTooltip;

  /// No description provided for @communitySelectAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'Select All'**
  String get communitySelectAllRecipes;

  /// No description provided for @communityDeselectAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'Deselect All'**
  String get communityDeselectAllRecipes;

  /// No description provided for @communitySelectedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected'**
  String communitySelectedOfTotal(int selected, int total);

  /// No description provided for @communityDownloadRecipes.
  ///
  /// In en, this message translates to:
  /// **'Download {count} Recipes'**
  String communityDownloadRecipes(int count);

  /// No description provided for @communityNotCurrentlyRated.
  ///
  /// In en, this message translates to:
  /// **'Not currently rated'**
  String get communityNotCurrentlyRated;

  /// No description provided for @communityCannotRateOwnCookbook.
  ///
  /// In en, this message translates to:
  /// **'You cannot rate your own cookbook'**
  String get communityCannotRateOwnCookbook;

  /// No description provided for @communitySelectIndividualRecipes.
  ///
  /// In en, this message translates to:
  /// **'Select Individual Recipes'**
  String get communitySelectIndividualRecipes;

  /// No description provided for @communityWithImages.
  ///
  /// In en, this message translates to:
  /// **'{size} with images'**
  String communityWithImages(String size);

  /// No description provided for @communitySaveRecipe.
  ///
  /// In en, this message translates to:
  /// **'Save recipe'**
  String get communitySaveRecipe;

  /// No description provided for @communityNoCookbooksYetCreate.
  ///
  /// In en, this message translates to:
  /// **'No cookbooks yet'**
  String get communityNoCookbooksYetCreate;

  /// No description provided for @communityCreateCookbookFirst.
  ///
  /// In en, this message translates to:
  /// **'Create a cookbook first'**
  String get communityCreateCookbookFirst;

  /// No description provided for @communitySavingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Saving recipe...'**
  String get communitySavingRecipe;

  /// No description provided for @communityRecipeSaved.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" saved!'**
  String communityRecipeSaved(String title);

  /// No description provided for @communityFailedToSave.
  ///
  /// In en, this message translates to:
  /// **'Failed to save: {error}'**
  String communityFailedToSave(String error);

  /// No description provided for @communitySaveToMyCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Save to My Cookbooks'**
  String get communitySaveToMyCookbooks;

  /// No description provided for @communityViewCookbook.
  ///
  /// In en, this message translates to:
  /// **'View cookbook'**
  String get communityViewCookbook;

  /// No description provided for @communityPublishInProgress.
  ///
  /// In en, this message translates to:
  /// **'Publishing in progress, cancel the upload first'**
  String get communityPublishInProgress;

  /// No description provided for @communityUnknownError.
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get communityUnknownError;

  /// No description provided for @communityUploadCancelled.
  ///
  /// In en, this message translates to:
  /// **'Upload cancelled'**
  String get communityUploadCancelled;

  /// No description provided for @communityCancelUpload.
  ///
  /// In en, this message translates to:
  /// **'Cancel Upload'**
  String get communityCancelUpload;

  /// No description provided for @communityCancelling.
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get communityCancelling;

  /// No description provided for @communityPublishingFailed.
  ///
  /// In en, this message translates to:
  /// **'Publishing failed'**
  String get communityPublishingFailed;

  /// No description provided for @communityTagsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} tags'**
  String communityTagsSummary(int count);

  /// No description provided for @creatorNotFound.
  ///
  /// In en, this message translates to:
  /// **'Creator not found'**
  String get creatorNotFound;

  /// No description provided for @creatorMemberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String creatorMemberSince(String date);

  /// No description provided for @creatorStatRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get creatorStatRecipes;

  /// No description provided for @creatorStatCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Cookbooks'**
  String get creatorStatCookbooks;

  /// No description provided for @creatorStatDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get creatorStatDownloads;

  /// No description provided for @creatorStatAvgRating.
  ///
  /// In en, this message translates to:
  /// **'Avg Rating'**
  String get creatorStatAvgRating;

  /// No description provided for @creatorPublishedCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Published Cookbooks'**
  String get creatorPublishedCookbooks;

  /// No description provided for @creatorNoCookbooksYet.
  ///
  /// In en, this message translates to:
  /// **'No published cookbooks yet'**
  String get creatorNoCookbooksYet;

  /// No description provided for @creatorRecipesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} recipes'**
  String creatorRecipesCount(int count);

  /// No description provided for @follow.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get follow;

  /// No description provided for @following.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get following;

  /// No description provided for @unfollow.
  ///
  /// In en, this message translates to:
  /// **'Unfollow'**
  String get unfollow;

  /// No description provided for @followers.
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get followers;

  /// No description provided for @followingLabel.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get followingLabel;

  /// No description provided for @cannotFollowSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot follow yourself'**
  String get cannotFollowSelf;

  /// No description provided for @paywallUpgradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Upgrade Recipe Spellbook'**
  String get paywallUpgradeTitle;

  /// No description provided for @paywallSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your recipes on every device.\nForever.'**
  String get paywallSubtitle;

  /// No description provided for @paywallPremiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get paywallPremiumTitle;

  /// No description provided for @paywallFamilyTitle.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get paywallFamilyTitle;

  /// No description provided for @paywallPremiumFeature1.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync across all devices'**
  String get paywallPremiumFeature1;

  /// No description provided for @paywallPremiumFeature2.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step photos'**
  String get paywallPremiumFeature2;

  /// No description provided for @paywallPremiumFeature3.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get paywallPremiumFeature3;

  /// No description provided for @paywallFamilyFeature1.
  ///
  /// In en, this message translates to:
  /// **'Everything in Premium'**
  String get paywallFamilyFeature1;

  /// No description provided for @paywallFamilyFeature2.
  ///
  /// In en, this message translates to:
  /// **'Up to 30 family members sync together'**
  String get paywallFamilyFeature2;

  /// No description provided for @paywallFamilyFeature3.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks & shopping lists'**
  String get paywallFamilyFeature3;

  /// No description provided for @paywallGetPlan.
  ///
  /// In en, this message translates to:
  /// **'Get {planName}: {planPrice}'**
  String paywallGetPlan(String planName, String planPrice);

  /// No description provided for @paywallRestorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get paywallRestorePurchases;

  /// No description provided for @paywallCompleteYourPurchase.
  ///
  /// In en, this message translates to:
  /// **'Complete Your Purchase'**
  String get paywallCompleteYourPurchase;

  /// No description provided for @paywallCompleteMessage.
  ///
  /// In en, this message translates to:
  /// **'After completing your purchase, tap \"Refresh\" below to activate it.'**
  String get paywallCompleteMessage;

  /// No description provided for @paywallRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get paywallRefresh;

  /// No description provided for @paywallYoureAllSet.
  ///
  /// In en, this message translates to:
  /// **'You\'re all set!'**
  String get paywallYoureAllSet;

  /// No description provided for @paywallPurchaseNotDetected.
  ///
  /// In en, this message translates to:
  /// **'Purchase not detected yet. Try refreshing again.'**
  String get paywallPurchaseNotDetected;

  /// No description provided for @paywallWebComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Web Purchases Coming Soon'**
  String get paywallWebComingSoon;

  /// No description provided for @paywallWebMessage.
  ///
  /// In en, this message translates to:
  /// **'In the meantime, upgrade on Android or iOS and it syncs everywhere.'**
  String get paywallWebMessage;

  /// No description provided for @paywallFreeLabel.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paywallFreeLabel;

  /// No description provided for @paywallPremiumLabel.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get paywallPremiumLabel;

  /// No description provided for @paywallFamilyLabel.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get paywallFamilyLabel;

  /// No description provided for @paywallUnlimitedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Unlimited recipes'**
  String get paywallUnlimitedRecipes;

  /// No description provided for @paywallCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get paywallCloudSync;

  /// No description provided for @paywallFamilySharing.
  ///
  /// In en, this message translates to:
  /// **'Family sharing'**
  String get paywallFamilySharing;

  /// No description provided for @adminModerationPanel.
  ///
  /// In en, this message translates to:
  /// **'Moderation Panel'**
  String get adminModerationPanel;

  /// No description provided for @adminPendingReview.
  ///
  /// In en, this message translates to:
  /// **'Pending Review'**
  String get adminPendingReview;

  /// No description provided for @adminPendingFlags.
  ///
  /// In en, this message translates to:
  /// **'Pending Flags'**
  String get adminPendingFlags;

  /// No description provided for @adminPendingReports.
  ///
  /// In en, this message translates to:
  /// **'Pending Reports'**
  String get adminPendingReports;

  /// No description provided for @adminUserReports.
  ///
  /// In en, this message translates to:
  /// **'User Reports'**
  String get adminUserReports;

  /// No description provided for @adminAllClear.
  ///
  /// In en, this message translates to:
  /// **'All clear!'**
  String get adminAllClear;

  /// No description provided for @adminNoPendingItems.
  ///
  /// In en, this message translates to:
  /// **'No pending items to review.'**
  String get adminNoPendingItems;

  /// No description provided for @adminFailedToApprove.
  ///
  /// In en, this message translates to:
  /// **'Failed to approve'**
  String get adminFailedToApprove;

  /// No description provided for @adminFailedToRemove.
  ///
  /// In en, this message translates to:
  /// **'Failed to remove'**
  String get adminFailedToRemove;

  /// No description provided for @adminFlagApproved.
  ///
  /// In en, this message translates to:
  /// **'Flag approved (publication removed)'**
  String get adminFlagApproved;

  /// No description provided for @adminFailedToApproveFlag.
  ///
  /// In en, this message translates to:
  /// **'Failed to approve flag'**
  String get adminFailedToApproveFlag;

  /// No description provided for @adminFlagRejected.
  ///
  /// In en, this message translates to:
  /// **'Flag rejected (publication kept)'**
  String get adminFlagRejected;

  /// No description provided for @adminFailedToRejectFlag.
  ///
  /// In en, this message translates to:
  /// **'Failed to reject flag'**
  String get adminFailedToRejectFlag;

  /// No description provided for @adminContentRemovedResolved.
  ///
  /// In en, this message translates to:
  /// **'Content removed & report resolved'**
  String get adminContentRemovedResolved;

  /// No description provided for @adminReportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Report dismissed'**
  String get adminReportDismissed;

  /// No description provided for @adminFailedToResolveReport.
  ///
  /// In en, this message translates to:
  /// **'Failed to resolve report'**
  String get adminFailedToResolveReport;

  /// No description provided for @adminByPublisher.
  ///
  /// In en, this message translates to:
  /// **'By {name}, {count} {count, plural, =1{recipe} other{recipes}}'**
  String adminByPublisher(String name, int count);

  /// No description provided for @adminApprove.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get adminApprove;

  /// No description provided for @adminRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get adminRemove;

  /// No description provided for @adminReportedBy.
  ///
  /// In en, this message translates to:
  /// **'Reported by: {name}'**
  String adminReportedBy(String name);

  /// No description provided for @adminReason.
  ///
  /// In en, this message translates to:
  /// **'Reason: {reason}'**
  String adminReason(String reason);

  /// No description provided for @adminRemoveContent.
  ///
  /// In en, this message translates to:
  /// **'Remove Content'**
  String get adminRemoveContent;

  /// No description provided for @adminDismissReport.
  ///
  /// In en, this message translates to:
  /// **'Dismiss Report'**
  String get adminDismissReport;

  /// No description provided for @adminDismissFlag.
  ///
  /// In en, this message translates to:
  /// **'Dismiss Flag'**
  String get adminDismissFlag;

  /// No description provided for @accountProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get accountProfileUpdated;

  /// No description provided for @accountProfileUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile'**
  String get accountProfileUpdateFailed;

  /// No description provided for @accountProfilePictureUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile picture updated'**
  String get accountProfilePictureUpdated;

  /// No description provided for @accountProfilePictureUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update profile picture'**
  String get accountProfilePictureUpdateFailed;

  /// No description provided for @accountFailedToUploadImage.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload image'**
  String get accountFailedToUploadImage;

  /// No description provided for @accountDisplayNameHint.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get accountDisplayNameHint;

  /// No description provided for @menuDrawerYourStuff.
  ///
  /// In en, this message translates to:
  /// **'Your Stuff'**
  String get menuDrawerYourStuff;

  /// No description provided for @menuDrawerOrganize.
  ///
  /// In en, this message translates to:
  /// **'Organize your recipe collections'**
  String get menuDrawerOrganize;

  /// No description provided for @menuDrawerImportSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From any URL, photo or file'**
  String get menuDrawerImportSubtitle;

  /// No description provided for @menuDrawerTransferSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Move recipes between devices'**
  String get menuDrawerTransferSubtitle;

  /// No description provided for @menuDrawerApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get menuDrawerApp;

  /// No description provided for @menuDrawerSettingsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Theme, language & preferences'**
  String get menuDrawerSettingsSubtitle;

  /// No description provided for @moreAddRecipes.
  ///
  /// In en, this message translates to:
  /// **'Add recipes'**
  String get moreAddRecipes;

  /// No description provided for @moreSharing.
  ///
  /// In en, this message translates to:
  /// **'Sharing & family'**
  String get moreSharing;

  /// No description provided for @moreScanProduct.
  ///
  /// In en, this message translates to:
  /// **'Scan a product barcode'**
  String get moreScanProduct;

  /// No description provided for @moreScanProductSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Look up a packaged product'**
  String get moreScanProductSubtitle;

  /// No description provided for @menuDrawerCouldNotOpenUrl.
  ///
  /// In en, this message translates to:
  /// **'Could not open {url}'**
  String menuDrawerCouldNotOpenUrl(String url);

  /// No description provided for @menuDrawerCouldNotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Could not open link: {error}'**
  String menuDrawerCouldNotOpenLink(String error);

  /// No description provided for @menuDrawerCouldNotOpenEmail.
  ///
  /// In en, this message translates to:
  /// **'Could not open email client'**
  String get menuDrawerCouldNotOpenEmail;

  /// No description provided for @menuDrawerCouldNotOpenEmailError.
  ///
  /// In en, this message translates to:
  /// **'Could not open email: {error}'**
  String menuDrawerCouldNotOpenEmailError(String error);

  /// No description provided for @menuDrawerGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get menuDrawerGuest;

  /// No description provided for @menuDrawerCommunity.
  ///
  /// In en, this message translates to:
  /// **'COMMUNITY'**
  String get menuDrawerCommunity;

  /// No description provided for @menuDrawerPublishToBuildStats.
  ///
  /// In en, this message translates to:
  /// **'Publish a cookbook to start building your stats here'**
  String get menuDrawerPublishToBuildStats;

  /// No description provided for @menuDrawerRecipesUploaded.
  ///
  /// In en, this message translates to:
  /// **'recipes\nuploaded'**
  String get menuDrawerRecipesUploaded;

  /// No description provided for @menuDrawerDownloads.
  ///
  /// In en, this message translates to:
  /// **'downloads'**
  String get menuDrawerDownloads;

  /// No description provided for @menuDrawerRating.
  ///
  /// In en, this message translates to:
  /// **'rating'**
  String get menuDrawerRating;

  /// No description provided for @recipeListCopyToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Copy to Cookbook'**
  String get recipeListCopyToCookbook;

  /// No description provided for @recipeListMoveToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Move to Cookbook'**
  String get recipeListMoveToCookbook;

  /// No description provided for @recipeListCopyingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Copying {count} {count, plural, =1{recipe} other{recipes}}...'**
  String recipeListCopyingRecipes(int count);

  /// No description provided for @recipeListMovingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Moving {count} {count, plural, =1{recipe} other{recipes}}...'**
  String recipeListMovingRecipes(int count);

  /// No description provided for @recipeListCreateAnotherFirst.
  ///
  /// In en, this message translates to:
  /// **'Create another cookbook first'**
  String get recipeListCreateAnotherFirst;

  /// No description provided for @recipeListSortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get recipeListSortNewest;

  /// No description provided for @recipeListSortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get recipeListSortOldest;

  /// No description provided for @recipeListSortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get recipeListSortRating;

  /// No description provided for @recipeListSortQuickest.
  ///
  /// In en, this message translates to:
  /// **'Quickest'**
  String get recipeListSortQuickest;

  /// No description provided for @recipeListSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get recipeListSizeSmall;

  /// No description provided for @recipeListSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get recipeListSizeMedium;

  /// No description provided for @recipeListSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get recipeListSizeLarge;

  /// No description provided for @recipeListPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get recipeListPinned;

  /// No description provided for @recipeListDeselectAll.
  ///
  /// In en, this message translates to:
  /// **'Deselect all'**
  String get recipeListDeselectAll;

  /// No description provided for @recipeListSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get recipeListSelectAll;

  /// No description provided for @plannerPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get plannerPreviousWeek;

  /// No description provided for @plannerNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get plannerNextWeek;

  /// No description provided for @plannerMoreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get plannerMoreOptions;

  /// No description provided for @homeScreenSwitchCookbook.
  ///
  /// In en, this message translates to:
  /// **'Switch Cookbook'**
  String get homeScreenSwitchCookbook;

  /// No description provided for @homeScreenNewCookbook.
  ///
  /// In en, this message translates to:
  /// **'New Cookbook'**
  String get homeScreenNewCookbook;

  /// No description provided for @shareViewerSharedRecipe.
  ///
  /// In en, this message translates to:
  /// **'Shared Recipe'**
  String get shareViewerSharedRecipe;

  /// No description provided for @shareViewerGoHome.
  ///
  /// In en, this message translates to:
  /// **'Go Home'**
  String get shareViewerGoHome;

  /// No description provided for @shareViewerSharedBy.
  ///
  /// In en, this message translates to:
  /// **'Shared by {name}'**
  String shareViewerSharedBy(String name);

  /// No description provided for @shareViewerExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires: {date}'**
  String shareViewerExpires(String date);

  /// No description provided for @importIssues.
  ///
  /// In en, this message translates to:
  /// **'Import Issues'**
  String get importIssues;

  /// No description provided for @trashPermanentlyDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {count} {count, plural, =1{recipe} other{recipes}}? This cannot be undone.'**
  String trashPermanentlyDeleteConfirm(int count);

  /// No description provided for @trashDeletingRecipes.
  ///
  /// In en, this message translates to:
  /// **'Deleting {count} recipes...'**
  String trashDeletingRecipes(int count);

  /// No description provided for @trashDeletingAllRecipes.
  ///
  /// In en, this message translates to:
  /// **'Deleting recipes...'**
  String get trashDeletingAllRecipes;

  /// No description provided for @cookbooksError.
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String cookbooksError(String error);

  /// No description provided for @cookbooksShareFromApp.
  ///
  /// In en, this message translates to:
  /// **'Shared from Recipe Spellbook'**
  String get cookbooksShareFromApp;

  /// No description provided for @cookbooksPublishFailed.
  ///
  /// In en, this message translates to:
  /// **'Publish failed'**
  String get cookbooksPublishFailed;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayName;

  /// No description provided for @editDisplayName.
  ///
  /// In en, this message translates to:
  /// **'Edit Display Name'**
  String get editDisplayName;

  /// No description provided for @displayNameHelper.
  ///
  /// In en, this message translates to:
  /// **'Used on your profile and in the community.'**
  String get displayNameHelper;

  /// No description provided for @saveName.
  ///
  /// In en, this message translates to:
  /// **'Save Name'**
  String get saveName;

  /// No description provided for @nameContainsUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Name contains unsupported characters'**
  String get nameContainsUnsupported;

  /// No description provided for @nameTooShort.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameTooShort;

  /// No description provided for @communitySection.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get communitySection;

  /// No description provided for @subscriptionSection.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get subscriptionSection;

  /// No description provided for @integrationsSection.
  ///
  /// In en, this message translates to:
  /// **'INTEGRATIONS'**
  String get integrationsSection;

  /// No description provided for @dangerZoneSection.
  ///
  /// In en, this message translates to:
  /// **'DANGER ZONE'**
  String get dangerZoneSection;

  /// No description provided for @unlockPremium.
  ///
  /// In en, this message translates to:
  /// **'Unlock Premium'**
  String get unlockPremium;

  /// No description provided for @oneTimePurchaseDesc.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase, yours forever, no subscription'**
  String get oneTimePurchaseDesc;

  /// No description provided for @viewPlansPrice.
  ///
  /// In en, this message translates to:
  /// **'View Plans: \$6.99'**
  String get viewPlansPrice;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium: Active'**
  String get premiumActive;

  /// No description provided for @familyActive.
  ///
  /// In en, this message translates to:
  /// **'Family: Active'**
  String get familyActive;

  /// No description provided for @cloudSyncEnabled.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync enabled'**
  String get cloudSyncEnabled;

  /// No description provided for @sharedWithMembers.
  ///
  /// In en, this message translates to:
  /// **'Shared with up to 30 members'**
  String get sharedWithMembers;

  /// No description provided for @yourForever.
  ///
  /// In en, this message translates to:
  /// **'yours forever'**
  String get yourForever;

  /// No description provided for @publishCookbookToStart.
  ///
  /// In en, this message translates to:
  /// **'Publish a cookbook to start building your stats here'**
  String get publishCookbookToStart;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @chooseFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get chooseFromLibrary;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In en, this message translates to:
  /// **'This will delete:\n· All your saved recipes\n· All your cookbooks\n· Your community publications\n· All account data\n\nThis cannot be undone.'**
  String get deleteAccountWarning;

  /// No description provided for @typeDeleteToConfirmAccount.
  ///
  /// In en, this message translates to:
  /// **'Type DELETE to confirm:'**
  String get typeDeleteToConfirmAccount;

  /// No description provided for @deleteForever.
  ///
  /// In en, this message translates to:
  /// **'Delete Forever'**
  String get deleteForever;

  /// No description provided for @nameCooldownMessage.
  ///
  /// In en, this message translates to:
  /// **'You can change your name again on {date}'**
  String nameCooldownMessage(String date);

  /// No description provided for @reportAccount.
  ///
  /// In en, this message translates to:
  /// **'Report this account'**
  String get reportAccount;

  /// No description provided for @reportAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Why are you reporting this account?'**
  String get reportAccountTitle;

  /// No description provided for @reportSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or fake account'**
  String get reportSpam;

  /// No description provided for @reportInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportInappropriate;

  /// No description provided for @reportStolen.
  ///
  /// In en, this message translates to:
  /// **'Stolen recipes / copyright'**
  String get reportStolen;

  /// No description provided for @reportHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment'**
  String get reportHarassment;

  /// No description provided for @reportOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportOther;

  /// No description provided for @submitReport.
  ///
  /// In en, this message translates to:
  /// **'Submit Report'**
  String get submitReport;

  /// No description provided for @reportSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your report. We\'ll review it shortly.'**
  String get reportSubmitted;

  /// No description provided for @alreadyReportedRecently.
  ///
  /// In en, this message translates to:
  /// **'You already reported this account recently'**
  String get alreadyReportedRecently;

  /// No description provided for @cannotReportSelf.
  ///
  /// In en, this message translates to:
  /// **'You cannot report yourself'**
  String get cannotReportSelf;

  /// No description provided for @pendingAccountReports.
  ///
  /// In en, this message translates to:
  /// **'Account Reports'**
  String get pendingAccountReports;

  /// No description provided for @accountReportsResolved.
  ///
  /// In en, this message translates to:
  /// **'Account report resolved'**
  String get accountReportsResolved;

  /// No description provided for @accountReportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Account report dismissed'**
  String get accountReportDismissed;

  /// No description provided for @communityTrending.
  ///
  /// In en, this message translates to:
  /// **'TRENDING'**
  String get communityTrending;

  /// No description provided for @communitySearchTags.
  ///
  /// In en, this message translates to:
  /// **'Search tags'**
  String get communitySearchTags;

  /// No description provided for @communityNoTagsFound.
  ///
  /// In en, this message translates to:
  /// **'No tags found for \"{query}\"'**
  String communityNoTagsFound(String query);

  /// No description provided for @communityConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get communityConfirm;

  /// No description provided for @cravingCardTitle.
  ///
  /// In en, this message translates to:
  /// **'What are you craving?'**
  String get cravingCardTitle;

  /// No description provided for @cravingCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Find recipes that match your mood'**
  String get cravingCardSubtitle;

  /// No description provided for @cravingStep1Title.
  ///
  /// In en, this message translates to:
  /// **'What are you feeling?'**
  String get cravingStep1Title;

  /// No description provided for @cravingStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Anything more specific?'**
  String get cravingStep2Title;

  /// No description provided for @cravingStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Where should we look?'**
  String get cravingStep3Title;

  /// No description provided for @cravingResultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Here\'s what we found'**
  String get cravingResultsTitle;

  /// No description provided for @cravingPickOneOrMore.
  ///
  /// In en, this message translates to:
  /// **'Pick one or more'**
  String get cravingPickOneOrMore;

  /// No description provided for @cravingMoodHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll find something you\'ll love'**
  String get cravingMoodHint;

  /// No description provided for @cravingCountSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String cravingCountSelected(int count);

  /// No description provided for @cravingCategoryHint.
  ///
  /// In en, this message translates to:
  /// **'Optional, skip if you\'re open to anything'**
  String get cravingCategoryHint;

  /// No description provided for @cravingCategoryNarrowHint.
  ///
  /// In en, this message translates to:
  /// **'Narrow it down or skip ahead'**
  String get cravingCategoryNarrowHint;

  /// No description provided for @cravingMoodSweet.
  ///
  /// In en, this message translates to:
  /// **'Sweet'**
  String get cravingMoodSweet;

  /// No description provided for @cravingMoodSavory.
  ///
  /// In en, this message translates to:
  /// **'Savory'**
  String get cravingMoodSavory;

  /// No description provided for @cravingMoodLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get cravingMoodLight;

  /// No description provided for @cravingMoodFilling.
  ///
  /// In en, this message translates to:
  /// **'Filling'**
  String get cravingMoodFilling;

  /// No description provided for @cravingMoodQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get cravingMoodQuick;

  /// No description provided for @cravingMoodSpecial.
  ///
  /// In en, this message translates to:
  /// **'Something Special'**
  String get cravingMoodSpecial;

  /// No description provided for @cravingCatDessert.
  ///
  /// In en, this message translates to:
  /// **'Dessert'**
  String get cravingCatDessert;

  /// No description provided for @cravingCatPastry.
  ///
  /// In en, this message translates to:
  /// **'Pastry'**
  String get cravingCatPastry;

  /// No description provided for @cravingCatBakedGoods.
  ///
  /// In en, this message translates to:
  /// **'Baked Goods'**
  String get cravingCatBakedGoods;

  /// No description provided for @cravingCatBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get cravingCatBreakfast;

  /// No description provided for @cravingCatDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get cravingCatDinner;

  /// No description provided for @cravingCatLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get cravingCatLunch;

  /// No description provided for @cravingCatAppetizer.
  ///
  /// In en, this message translates to:
  /// **'Appetizer'**
  String get cravingCatAppetizer;

  /// No description provided for @cravingCatSoup.
  ///
  /// In en, this message translates to:
  /// **'Soup'**
  String get cravingCatSoup;

  /// No description provided for @cravingCatSauce.
  ///
  /// In en, this message translates to:
  /// **'Sauce'**
  String get cravingCatSauce;

  /// No description provided for @cravingCatSalad.
  ///
  /// In en, this message translates to:
  /// **'Salad'**
  String get cravingCatSalad;

  /// No description provided for @cravingCatSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get cravingCatSnack;

  /// No description provided for @cravingCatMainDish.
  ///
  /// In en, this message translates to:
  /// **'Main Dish'**
  String get cravingCatMainDish;

  /// No description provided for @cravingCatPasta.
  ///
  /// In en, this message translates to:
  /// **'Pasta'**
  String get cravingCatPasta;

  /// No description provided for @cravingCatRice.
  ///
  /// In en, this message translates to:
  /// **'Rice Dishes'**
  String get cravingCatRice;

  /// No description provided for @cravingCatCasserole.
  ///
  /// In en, this message translates to:
  /// **'Casserole'**
  String get cravingCatCasserole;

  /// No description provided for @cravingCatUnder20.
  ///
  /// In en, this message translates to:
  /// **'Under 20 min'**
  String get cravingCatUnder20;

  /// No description provided for @cravingCatUnder30.
  ///
  /// In en, this message translates to:
  /// **'Under 30 min'**
  String get cravingCatUnder30;

  /// No description provided for @cravingCat5Ings.
  ///
  /// In en, this message translates to:
  /// **'5 ingredients or less'**
  String get cravingCat5Ings;

  /// No description provided for @cravingCatImpressive.
  ///
  /// In en, this message translates to:
  /// **'Impressive'**
  String get cravingCatImpressive;

  /// No description provided for @cravingCatCrowdPleaser.
  ///
  /// In en, this message translates to:
  /// **'Crowd Pleaser'**
  String get cravingCatCrowdPleaser;

  /// No description provided for @cravingCatFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get cravingCatFavorites;

  /// No description provided for @cravingSourceMyRecipesTitle.
  ///
  /// In en, this message translates to:
  /// **'My saved recipes'**
  String get cravingSourceMyRecipesTitle;

  /// No description provided for @cravingSourceMyRecipesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'From your personal library'**
  String get cravingSourceMyRecipesSubtitle;

  /// No description provided for @cravingSourceCommunityTitle.
  ///
  /// In en, this message translates to:
  /// **'Discover something new'**
  String get cravingSourceCommunityTitle;

  /// No description provided for @cravingSourceCommunitySubtitle.
  ///
  /// In en, this message translates to:
  /// **'From the community'**
  String get cravingSourceCommunitySubtitle;

  /// No description provided for @cravingSourceBothTitle.
  ///
  /// In en, this message translates to:
  /// **'Both: surprise me'**
  String get cravingSourceBothTitle;

  /// No description provided for @cravingSourceBothSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mix of yours and community'**
  String get cravingSourceBothSubtitle;

  /// No description provided for @cravingReshuffle.
  ///
  /// In en, this message translates to:
  /// **'Reshuffle'**
  String get cravingReshuffle;

  /// No description provided for @cravingFoundRecipes.
  ///
  /// In en, this message translates to:
  /// **'Found {count} {count, plural, =1{recipe} other{recipes}} matching your vibe'**
  String cravingFoundRecipes(int count);

  /// No description provided for @cravingNothingFound.
  ///
  /// In en, this message translates to:
  /// **'Nothing found for these filters'**
  String get cravingNothingFound;

  /// No description provided for @cravingTryBroader.
  ///
  /// In en, this message translates to:
  /// **'Try broader options or reshuffle'**
  String get cravingTryBroader;

  /// No description provided for @cravingAdjustFilters.
  ///
  /// In en, this message translates to:
  /// **'Adjust filters'**
  String get cravingAdjustFilters;

  /// No description provided for @cravingCookThis.
  ///
  /// In en, this message translates to:
  /// **'Cook this recipe'**
  String get cravingCookThis;

  /// No description provided for @cravingViewRecipe.
  ///
  /// In en, this message translates to:
  /// **'View recipe'**
  String get cravingViewRecipe;

  /// No description provided for @cravingNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get cravingNext;

  /// No description provided for @cravingBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get cravingBack;

  /// No description provided for @cravingSkipStep.
  ///
  /// In en, this message translates to:
  /// **'Skip this step →'**
  String get cravingSkipStep;

  /// No description provided for @cravingFindRecipes.
  ///
  /// In en, this message translates to:
  /// **'Find recipes'**
  String get cravingFindRecipes;

  /// No description provided for @mergeCookbooksMenu.
  ///
  /// In en, this message translates to:
  /// **'Merge cookbooks'**
  String get mergeCookbooksMenu;

  /// No description provided for @mergeCookbooksTitle.
  ///
  /// In en, this message translates to:
  /// **'Merge Cookbooks'**
  String get mergeCookbooksTitle;

  /// No description provided for @mergeCookbooksNameLabel.
  ///
  /// In en, this message translates to:
  /// **'New cookbook name'**
  String get mergeCookbooksNameLabel;

  /// No description provided for @mergeCookbooksDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Merged Cookbook'**
  String get mergeCookbooksDefaultName;

  /// No description provided for @mergeCookbooksNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'You need at least 2 cookbooks to merge'**
  String get mergeCookbooksNeedTwo;

  /// No description provided for @mergeCookbooksNoRecipes.
  ///
  /// In en, this message translates to:
  /// **'No recipes to merge'**
  String get mergeCookbooksNoRecipes;

  /// No description provided for @mergeCookbooksMerging.
  ///
  /// In en, this message translates to:
  /// **'Merging {count} {count, plural, =1{recipe} other{recipes}}...'**
  String mergeCookbooksMerging(int count);

  /// No description provided for @mergeCookbooksCreated.
  ///
  /// In en, this message translates to:
  /// **'Created \"{name}\" with {count} {count, plural, =1{recipe} other{recipes}}'**
  String mergeCookbooksCreated(String name, int count);

  /// No description provided for @mergeCookbooksFailed.
  ///
  /// In en, this message translates to:
  /// **'Merge failed: {error}'**
  String mergeCookbooksFailed(String error);

  /// No description provided for @mergeCookbooksButton.
  ///
  /// In en, this message translates to:
  /// **'Merge {count} {count, plural, =1{cookbook} other{cookbooks}}'**
  String mergeCookbooksButton(int count);

  /// No description provided for @mergeCookbooksCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get mergeCookbooksCancel;

  /// No description provided for @combinedIngredients.
  ///
  /// In en, this message translates to:
  /// **'Combined Ingredients'**
  String get combinedIngredients;

  /// No description provided for @communitySubRecipe.
  ///
  /// In en, this message translates to:
  /// **'Sub-recipe'**
  String get communitySubRecipe;

  /// No description provided for @copyToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Copy to cookbook'**
  String get copyToCookbook;

  /// No description provided for @moveToCookbook.
  ///
  /// In en, this message translates to:
  /// **'Move to cookbook'**
  String get moveToCookbook;

  /// No description provided for @hintCookbookSwitcher.
  ///
  /// In en, this message translates to:
  /// **'Tap the cookbook name at the top to switch between your cookbooks!'**
  String get hintCookbookSwitcher;

  /// No description provided for @paywallPlanPremium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get paywallPlanPremium;

  /// No description provided for @paywallPricePremium.
  ///
  /// In en, this message translates to:
  /// **'\$6.99'**
  String get paywallPricePremium;

  /// No description provided for @paywallSublinePremium.
  ///
  /// In en, this message translates to:
  /// **'one-time, yours forever'**
  String get paywallSublinePremium;

  /// No description provided for @paywallFeatureCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync across devices'**
  String get paywallFeatureCloudSync;

  /// No description provided for @paywallFeatureStepPhotos.
  ///
  /// In en, this message translates to:
  /// **'Step-by-step photos'**
  String get paywallFeatureStepPhotos;

  /// No description provided for @paywallFeatureAutoBackups.
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get paywallFeatureAutoBackups;

  /// No description provided for @paywallPlanFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get paywallPlanFamily;

  /// No description provided for @paywallSublineFamily.
  ///
  /// In en, this message translates to:
  /// **'one-time, share with 30 people'**
  String get paywallSublineFamily;

  /// No description provided for @paywallFeatureEverythingPremium.
  ///
  /// In en, this message translates to:
  /// **'Everything in Premium'**
  String get paywallFeatureEverythingPremium;

  /// No description provided for @paywallFeatureFamilySync.
  ///
  /// In en, this message translates to:
  /// **'Up to 30 family members sync together'**
  String get paywallFeatureFamilySync;

  /// No description provided for @paywallFeatureSharedCookbooks.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks & shopping lists'**
  String get paywallFeatureSharedCookbooks;

  /// No description provided for @paywallPriceAnchor.
  ///
  /// In en, this message translates to:
  /// **'Most recipe apps charge \$5-10/month. This isn\'t that.'**
  String get paywallPriceAnchor;

  /// No description provided for @paywallTrustLine.
  ///
  /// In en, this message translates to:
  /// **'Pay once, yours forever.'**
  String get paywallTrustLine;

  /// No description provided for @paywallPrivacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get paywallPrivacyPolicy;

  /// No description provided for @paywallTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get paywallTerms;

  /// No description provided for @paywallPurchaseSuccess.
  ///
  /// In en, this message translates to:
  /// **'Purchase successful!'**
  String get paywallPurchaseSuccess;

  /// No description provided for @paywallCheckoutOpened.
  ///
  /// In en, this message translates to:
  /// **'Complete your purchase in the browser window that just opened.'**
  String get paywallCheckoutOpened;

  /// No description provided for @paywallWebComingSoonDesc.
  ///
  /// In en, this message translates to:
  /// **'In-app purchases for web are coming soon. Please use the mobile app to subscribe.'**
  String get paywallWebComingSoonDesc;

  /// No description provided for @paywallCompareFree.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get paywallCompareFree;

  /// No description provided for @paywallCompareUnlimitedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Unlimited recipes'**
  String get paywallCompareUnlimitedRecipes;

  /// No description provided for @paywallCompareCloudSync.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync'**
  String get paywallCompareCloudSync;

  /// No description provided for @paywallCompareFamilySharing.
  ///
  /// In en, this message translates to:
  /// **'Family sharing'**
  String get paywallCompareFamilySharing;

  /// No description provided for @linkCurrentlyLinked.
  ///
  /// In en, this message translates to:
  /// **'{count} currently linked'**
  String linkCurrentlyLinked(int count);

  /// No description provided for @linkSearchRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search recipes...'**
  String get linkSearchRecipes;

  /// No description provided for @linkAvailable.
  ///
  /// In en, this message translates to:
  /// **'{count} available'**
  String linkAvailable(int count);

  /// No description provided for @linkNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No match for \"{query}\"'**
  String linkNoMatch(String query);

  /// No description provided for @linkNoRecipesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No recipes available'**
  String get linkNoRecipesAvailable;

  /// No description provided for @linkFoundInOtherCookbooks.
  ///
  /// In en, this message translates to:
  /// **'{count} found in other cookbooks'**
  String linkFoundInOtherCookbooks(int count);

  /// No description provided for @linkCopyToCookbookNote.
  ///
  /// In en, this message translates to:
  /// **'Recipes from other cookbooks will be copied to this cookbook when linked.'**
  String get linkCopyToCookbookNote;

  /// No description provided for @linkWillBeCopied.
  ///
  /// In en, this message translates to:
  /// **'Will be copied to this cookbook'**
  String get linkWillBeCopied;

  /// No description provided for @bulkCopyLabel.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get bulkCopyLabel;

  /// No description provided for @bulkDeleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get bulkDeleteLabel;

  /// No description provided for @bulkMoveLabel.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get bulkMoveLabel;

  /// No description provided for @bulkPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get bulkPinned;

  /// No description provided for @recipeListCreateCookbookFirst.
  ///
  /// In en, this message translates to:
  /// **'Create another cookbook first'**
  String get recipeListCreateCookbookFirst;

  /// No description provided for @recipeListRecipesCopied.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} copied'**
  String recipeListRecipesCopied(int count);

  /// No description provided for @recipeListRecipesMoved.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} moved'**
  String recipeListRecipesMoved(int count);

  /// No description provided for @selectAllBar.
  ///
  /// In en, this message translates to:
  /// **'{selectedCount} of {totalCount} selected'**
  String selectAllBar(int selectedCount, int totalCount);

  /// No description provided for @sortAToZ.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get sortAToZ;

  /// No description provided for @sortZToA.
  ///
  /// In en, this message translates to:
  /// **'Z to A'**
  String get sortZToA;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @sortRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get sortRating;

  /// No description provided for @sortQuickest.
  ///
  /// In en, this message translates to:
  /// **'Quickest'**
  String get sortQuickest;

  /// No description provided for @sortFavorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites'**
  String get sortFavorites;

  /// No description provided for @viewSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get viewSizeSmall;

  /// No description provided for @viewSizeMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get viewSizeMedium;

  /// No description provided for @viewSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get viewSizeLarge;

  /// No description provided for @trashSelectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String trashSelectedCount(int count);

  /// No description provided for @trashBulkRestored.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} restored'**
  String trashBulkRestored(int count);

  /// No description provided for @trashBulkDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete {count} {count, plural, =1{recipe} other{recipes}}? This cannot be undone.'**
  String trashBulkDeleteConfirm(int count);

  /// No description provided for @trashDeletingCount.
  ///
  /// In en, this message translates to:
  /// **'Deleting {count} {count, plural, =1{recipe} other{recipes}}...'**
  String trashDeletingCount(int count);

  /// No description provided for @trashBulkDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}} deleted'**
  String trashBulkDeleted(int count);

  /// No description provided for @shareViewerExpired.
  ///
  /// In en, this message translates to:
  /// **'This share link has expired'**
  String get shareViewerExpired;

  /// No description provided for @shareViewerExpiredLabel.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get shareViewerExpiredLabel;

  /// No description provided for @shareViewerFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to load shared recipes'**
  String get shareViewerFailed;

  /// No description provided for @shareViewerNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get shareViewerNoConnection;

  /// No description provided for @shareViewerHoursRemaining.
  ///
  /// In en, this message translates to:
  /// **'{hours}h remaining'**
  String shareViewerHoursRemaining(int hours);

  /// No description provided for @shareViewerMinutesRemaining.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m remaining'**
  String shareViewerMinutesRemaining(int minutes);

  /// No description provided for @shareViewerRecipeCount.
  ///
  /// In en, this message translates to:
  /// **'{count} {count, plural, =1{recipe} other{recipes}}'**
  String shareViewerRecipeCount(int count);

  /// No description provided for @shareViewerUntitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled Recipe'**
  String get shareViewerUntitled;

  /// No description provided for @subRecipeSheetCopyTitle.
  ///
  /// In en, this message translates to:
  /// **'Copy with sub-recipes?'**
  String get subRecipeSheetCopyTitle;

  /// No description provided for @subRecipeSheetMoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Move with sub-recipes?'**
  String get subRecipeSheetMoveTitle;

  /// No description provided for @subRecipeSheetDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete recipe and sub-recipes?'**
  String get subRecipeSheetDeleteTitle;

  /// No description provided for @subRecipeSheetPublishTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish with sub-recipes?'**
  String get subRecipeSheetPublishTitle;

  /// No description provided for @subRecipeSheetDownloadTitle.
  ///
  /// In en, this message translates to:
  /// **'Download with sub-recipes?'**
  String get subRecipeSheetDownloadTitle;

  /// No description provided for @subRecipeSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This recipe links 1 sub-recipe} other{This recipe links {count} sub-recipes}}. Uncheck any you don\'t want to include.'**
  String subRecipeSheetSubtitle(int count);

  /// No description provided for @subRecipeUsedInOthers.
  ///
  /// In en, this message translates to:
  /// **'Used in {count, plural, =1{1 other recipe} other{{count} other recipes}}'**
  String subRecipeUsedInOthers(int count);

  /// No description provided for @subRecipeUsedNowhere.
  ///
  /// In en, this message translates to:
  /// **'Not used in any other recipes'**
  String get subRecipeUsedNowhere;

  /// No description provided for @autoLinkedSubRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{auto-linked 1 sub-recipe} other{auto-linked {count} sub-recipes}}'**
  String autoLinkedSubRecipes(int count);

  /// No description provided for @importNearDuplicateExisting.
  ///
  /// In en, this message translates to:
  /// **'Similar exists'**
  String get importNearDuplicateExisting;

  /// No description provided for @importNearDuplicateInternal.
  ///
  /// In en, this message translates to:
  /// **'Similar in batch'**
  String get importNearDuplicateInternal;

  /// No description provided for @backupReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Cloud sync isn\'t on'**
  String get backupReminderTitle;

  /// No description provided for @backupReminderDaysAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Last backup was 1 day ago} other{Last backup was {count} days ago}}'**
  String backupReminderDaysAgo(int count);

  /// No description provided for @backupReminderNever.
  ///
  /// In en, this message translates to:
  /// **'Sign in to keep your recipes synced, or back up manually.'**
  String get backupReminderNever;

  /// No description provided for @backupReminderAction.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get backupReminderAction;

  /// No description provided for @backupReminderSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get backupReminderSnooze;

  /// No description provided for @communityDownloadIncludeSubRecipesTitle.
  ///
  /// In en, this message translates to:
  /// **'Include linked sub-recipes?'**
  String get communityDownloadIncludeSubRecipesTitle;

  /// No description provided for @communityDownloadIncludeSubRecipesBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The recipes you selected reference 1 sub-recipe. Include it so the link doesn\'t break?} other{The recipes you selected reference {count} sub-recipes. Include them so the links don\'t break?}}'**
  String communityDownloadIncludeSubRecipesBody(int count);

  /// No description provided for @communityDownloadIncludeSubRecipes.
  ///
  /// In en, this message translates to:
  /// **'Include sub-recipes'**
  String get communityDownloadIncludeSubRecipes;

  /// No description provided for @communityDownloadSkipSubRecipes.
  ///
  /// In en, this message translates to:
  /// **'Skip them'**
  String get communityDownloadSkipSubRecipes;

  /// No description provided for @actionMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get actionMove;

  /// No description provided for @communityDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get communityDownload;

  /// No description provided for @exportFullZip.
  ///
  /// In en, this message translates to:
  /// **'Full Backup (ZIP)'**
  String get exportFullZip;

  /// No description provided for @exportFullZipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'All data + images in a portable archive'**
  String get exportFullZipSubtitle;

  /// No description provided for @importFromFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Supports .json and .zip backup files'**
  String get importFromFileSubtitle;

  /// No description provided for @importErrorNoPicker.
  ///
  /// In en, this message translates to:
  /// **'The file picker could not be opened. Try again.'**
  String get importErrorNoPicker;

  /// No description provided for @importErrorUnreadable.
  ///
  /// In en, this message translates to:
  /// **'This backup file could not be read. It may be damaged or incomplete.'**
  String get importErrorUnreadable;

  /// No description provided for @importErrorNotABackup.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Recipe Spellbook backup.'**
  String get importErrorNotABackup;

  /// No description provided for @importErrorMissingData.
  ///
  /// In en, this message translates to:
  /// **'This zip file is not a Recipe Spellbook backup. It has no data.json in it.'**
  String get importErrorMissingData;

  /// No description provided for @importErrorRestoreFailed.
  ///
  /// In en, this message translates to:
  /// **'This backup could not be restored. Nothing was imported.'**
  String get importErrorRestoreFailed;

  /// No description provided for @exportAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced options'**
  String get exportAdvanced;

  /// No description provided for @exportCurrentCookbookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'JSON file of current cookbook only'**
  String get exportCurrentCookbookSubtitle;

  /// No description provided for @exportJsonCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom JSON export'**
  String get exportJsonCustom;

  /// No description provided for @editAsText.
  ///
  /// In en, this message translates to:
  /// **'Edit as text'**
  String get editAsText;

  /// No description provided for @editAsList.
  ///
  /// In en, this message translates to:
  /// **'Edit as list'**
  String get editAsList;

  /// No description provided for @stepsBulkEditHint.
  ///
  /// In en, this message translates to:
  /// **'Separate each step with a blank line'**
  String get stepsBulkEditHint;

  /// No description provided for @stepsBulkEditImagesWarning.
  ///
  /// In en, this message translates to:
  /// **'Some step photos may be lost if you change the number of steps.'**
  String get stepsBulkEditImagesWarning;

  /// No description provided for @publishToCommunity.
  ///
  /// In en, this message translates to:
  /// **'Publish to community'**
  String get publishToCommunity;

  /// No description provided for @publishSingleRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish recipe'**
  String get publishSingleRecipeTitle;

  /// No description provided for @publishSingleRecipeBody.
  ///
  /// In en, this message translates to:
  /// **'Share this recipe to the community feed. Updates won\'t sync, so re-publish to push changes.'**
  String get publishSingleRecipeBody;

  /// No description provided for @publishSingleRecipeAction.
  ///
  /// In en, this message translates to:
  /// **'Publish'**
  String get publishSingleRecipeAction;

  /// No description provided for @publishSingleRecipeSuccess.
  ///
  /// In en, this message translates to:
  /// **'Published!'**
  String get publishSingleRecipeSuccess;

  /// No description provided for @creatorsYouFollow.
  ///
  /// In en, this message translates to:
  /// **'Creators you follow'**
  String get creatorsYouFollow;

  /// No description provided for @noCreatorsYouFollow.
  ///
  /// In en, this message translates to:
  /// **'Follow creators to see their latest publications here.'**
  String get noCreatorsYouFollow;

  /// No description provided for @shoppingAlsoAddToMealPlan.
  ///
  /// In en, this message translates to:
  /// **'Also add to meal plan'**
  String get shoppingAlsoAddToMealPlan;

  /// No description provided for @shoppingMealPlanAddedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 recipe to meal plan} other{Added {count} recipes to meal plan}}'**
  String shoppingMealPlanAddedCount(int count);

  /// No description provided for @shoppingRecipesIngredientsSelected.
  ///
  /// In en, this message translates to:
  /// **'{recipeCount, plural, =1{1 recipe} other{{recipeCount} recipes}} • {ingredientCount, plural, =1{1 ingredient selected} other{{ingredientCount} ingredients selected}}'**
  String shoppingRecipesIngredientsSelected(int recipeCount, int ingredientCount);

  /// No description provided for @shoppingItemsFromRecipes.
  ///
  /// In en, this message translates to:
  /// **'{itemCount, plural, =1{1 item} other{{itemCount} items}} from {recipeCount, plural, =1{1 recipe} other{{recipeCount} recipes}}'**
  String shoppingItemsFromRecipes(int itemCount, int recipeCount);

  /// No description provided for @shoppingAddItemsToList.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Add 1 item to list} other{Add {count} items to list}}'**
  String shoppingAddItemsToList(int count);

  /// No description provided for @shoppingAddingToList.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get shoppingAddingToList;

  /// No description provided for @shoppingMarkBought.
  ///
  /// In en, this message translates to:
  /// **'Mark as bought'**
  String get shoppingMarkBought;

  /// No description provided for @shoppingDeleteChecked.
  ///
  /// In en, this message translates to:
  /// **'Delete checked'**
  String get shoppingDeleteChecked;

  /// No description provided for @shareLinkEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can join and edit this list'**
  String get shareLinkEditDesc;

  /// No description provided for @shareLinkCheckDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can join and check off items'**
  String get shareLinkCheckDesc;

  /// No description provided for @shareLinkViewDesc.
  ///
  /// In en, this message translates to:
  /// **'Anyone with the link can view this list'**
  String get shareLinkViewDesc;

  /// No description provided for @communityICookedThis.
  ///
  /// In en, this message translates to:
  /// **'I cooked this'**
  String get communityICookedThis;

  /// No description provided for @communityICookedThisActive.
  ///
  /// In en, this message translates to:
  /// **'Cooked'**
  String get communityICookedThisActive;

  /// No description provided for @communitySignInToMarkCooked.
  ///
  /// In en, this message translates to:
  /// **'Sign in to mark recipes you cooked and add to their count.'**
  String get communitySignInToMarkCooked;

  /// No description provided for @communityRepublishRecipes.
  ///
  /// In en, this message translates to:
  /// **'Update published version'**
  String get communityRepublishRecipes;

  /// No description provided for @communityRepublishRecipesBody.
  ///
  /// In en, this message translates to:
  /// **'Replaces the published recipe content with your current version. Ratings and downloads are kept.'**
  String get communityRepublishRecipesBody;

  /// No description provided for @communityRepublishRecipesAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get communityRepublishRecipesAction;

  /// No description provided for @communityRepublishSuccess.
  ///
  /// In en, this message translates to:
  /// **'Published version updated'**
  String get communityRepublishSuccess;

  /// No description provided for @shoppingItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'Item removed'**
  String get shoppingItemRemoved;

  /// No description provided for @shoppingItemsRemoved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item removed} other{{count} items removed}}'**
  String shoppingItemsRemoved(int count);

  /// No description provided for @publicationUnpublished.
  ///
  /// In en, this message translates to:
  /// **'Unpublished'**
  String get publicationUnpublished;

  /// No description provided for @cookModeVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice control'**
  String get cookModeVoiceTitle;

  /// No description provided for @cookModeVoiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… say next, back, pause, or set timer'**
  String get cookModeVoiceListening;

  /// No description provided for @cookModeVoiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice control unavailable on this device'**
  String get cookModeVoiceUnavailable;

  /// No description provided for @communityRepublishSourceMissing.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find the original recipe on this device. Publish it again from the recipe to share an updated version.'**
  String get communityRepublishSourceMissing;

  /// No description provided for @importNothingSaved.
  ///
  /// In en, this message translates to:
  /// **'Import failed: nothing was saved. Please try again.'**
  String get importNothingSaved;

  /// No description provided for @unsavedChangesBody.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Leave without saving?'**
  String get unsavedChangesBody;

  /// No description provided for @unsavedKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get unsavedKeepEditing;

  /// No description provided for @unsavedDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get unsavedDiscard;

  /// No description provided for @ingredientMakeHeader.
  ///
  /// In en, this message translates to:
  /// **'Make section header'**
  String get ingredientMakeHeader;

  /// No description provided for @ingredientMakeIngredient.
  ///
  /// In en, this message translates to:
  /// **'Make ingredient'**
  String get ingredientMakeIngredient;

  /// No description provided for @shoppingMoveToList.
  ///
  /// In en, this message translates to:
  /// **'Move to list'**
  String get shoppingMoveToList;

  /// No description provided for @shoppingNoOtherLists.
  ///
  /// In en, this message translates to:
  /// **'No other lists to move to'**
  String get shoppingNoOtherLists;

  /// No description provided for @shoppingMovedToList.
  ///
  /// In en, this message translates to:
  /// **'Moved to {name}'**
  String shoppingMovedToList(String name);

  /// No description provided for @exportSaveToDevice.
  ///
  /// In en, this message translates to:
  /// **'Save to device'**
  String get exportSaveToDevice;

  /// No description provided for @exportSaveToDeviceSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save the backup zip to your files or Downloads'**
  String get exportSaveToDeviceSubtitle;

  /// No description provided for @exportShareZip.
  ///
  /// In en, this message translates to:
  /// **'Share backup'**
  String get exportShareZip;

  /// No description provided for @exportShareZipSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Send the backup to another app or device'**
  String get exportShareZipSubtitle;

  /// No description provided for @exportSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved'**
  String get exportSaved;

  /// No description provided for @exportZipIncludeShopping.
  ///
  /// In en, this message translates to:
  /// **'Include shopping lists'**
  String get exportZipIncludeShopping;

  /// No description provided for @exportZipIncludeShoppingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Add your shopping lists to the full backup'**
  String get exportZipIncludeShoppingSubtitle;

  /// No description provided for @communityPublishCookbookOption.
  ///
  /// In en, this message translates to:
  /// **'Publish a cookbook'**
  String get communityPublishCookbookOption;

  /// No description provided for @communityPublishCookbookOptionSub.
  ///
  /// In en, this message translates to:
  /// **'Share a whole cookbook (5+ recipes)'**
  String get communityPublishCookbookOptionSub;

  /// No description provided for @communityPublishSingleRecipeOption.
  ///
  /// In en, this message translates to:
  /// **'Publish a single recipe'**
  String get communityPublishSingleRecipeOption;

  /// No description provided for @communityPublishSingleRecipeOptionSub.
  ///
  /// In en, this message translates to:
  /// **'Share one recipe, no cookbook needed'**
  String get communityPublishSingleRecipeOptionSub;

  /// No description provided for @communityPickRecipeToPublish.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe to publish'**
  String get communityPickRecipeToPublish;

  /// No description provided for @communitySearchYourRecipes.
  ///
  /// In en, this message translates to:
  /// **'Search your recipes…'**
  String get communitySearchYourRecipes;

  /// No description provided for @chartCompactDonut.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get chartCompactDonut;

  /// No description provided for @nutritionPaletteTitle.
  ///
  /// In en, this message translates to:
  /// **'Color palette'**
  String get nutritionPaletteTitle;

  /// No description provided for @paletteClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic'**
  String get paletteClassic;

  /// No description provided for @paletteWarm.
  ///
  /// In en, this message translates to:
  /// **'Warm'**
  String get paletteWarm;

  /// No description provided for @paletteCool.
  ///
  /// In en, this message translates to:
  /// **'Cool'**
  String get paletteCool;

  /// No description provided for @paletteMono.
  ///
  /// In en, this message translates to:
  /// **'Mono'**
  String get paletteMono;

  /// No description provided for @plannerMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get plannerMonth;

  /// No description provided for @plannerWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get plannerWeek;

  /// No description provided for @plannerDay.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get plannerDay;

  /// No description provided for @addItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get addItem;

  /// No description provided for @quickAddHint.
  ///
  /// In en, this message translates to:
  /// **'Add an item…'**
  String get quickAddHint;

  /// No description provided for @recentlyAdded.
  ///
  /// In en, this message translates to:
  /// **'Just added'**
  String get recentlyAdded;

  /// No description provided for @recipeEditIngredientsSteps.
  ///
  /// In en, this message translates to:
  /// **'Ingredients & instructions'**
  String get recipeEditIngredientsSteps;

  /// No description provided for @plannerPrevMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get plannerPrevMonth;

  /// No description provided for @plannerNextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get plannerNextMonth;

  /// No description provided for @plannerPrevDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get plannerPrevDay;

  /// No description provided for @plannerNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get plannerNextDay;

  /// No description provided for @joinLinkMenuLabel.
  ///
  /// In en, this message translates to:
  /// **'Join with invite link'**
  String get joinLinkMenuLabel;

  /// No description provided for @joinLinkMenuSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Shared list, cookbook or family'**
  String get joinLinkMenuSubtitle;

  /// No description provided for @joinLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Join with an invite link'**
  String get joinLinkTitle;

  /// No description provided for @joinLinkTitleList.
  ///
  /// In en, this message translates to:
  /// **'Join a shared list'**
  String get joinLinkTitleList;

  /// No description provided for @joinLinkTitleCookbook.
  ///
  /// In en, this message translates to:
  /// **'Join a shared cookbook'**
  String get joinLinkTitleCookbook;

  /// No description provided for @joinLinkTitleFamily.
  ///
  /// In en, this message translates to:
  /// **'Join a family'**
  String get joinLinkTitleFamily;

  /// No description provided for @joinLinkListSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste an invite link someone sent you'**
  String get joinLinkListSubtitle;

  /// No description provided for @joinLinkBody.
  ///
  /// In en, this message translates to:
  /// **'Paste the invite link or code someone sent you. It works for shared shopping lists, cookbooks and family invites.'**
  String get joinLinkBody;

  /// No description provided for @joinLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste an invite link or code'**
  String get joinLinkHint;

  /// No description provided for @joinLinkFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Filled in from your clipboard'**
  String get joinLinkFromClipboard;

  /// No description provided for @joinLinkInvalid.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look like an invite link or code'**
  String get joinLinkInvalid;

  /// No description provided for @joinLinkOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check that code. Check your connection and try again.'**
  String get joinLinkOffline;

  /// No description provided for @inviteTryAnother.
  ///
  /// In en, this message translates to:
  /// **'Try another link'**
  String get inviteTryAnother;

  /// No description provided for @inviteErrorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get inviteErrorNetwork;

  /// No description provided for @inviteErrorSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again to continue.'**
  String get inviteErrorSessionExpired;

  /// No description provided for @shareViewerTitleList.
  ///
  /// In en, this message translates to:
  /// **'Shared shopping list'**
  String get shareViewerTitleList;

  /// No description provided for @shareViewerTitleCookbook.
  ///
  /// In en, this message translates to:
  /// **'Shared cookbook'**
  String get shareViewerTitleCookbook;

  /// No description provided for @shareViewerTitleLink.
  ///
  /// In en, this message translates to:
  /// **'Shared link'**
  String get shareViewerTitleLink;

  /// No description provided for @shareViewerLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this link'**
  String get shareViewerLoadFailed;

  /// No description provided for @shareViewerExpiredHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the person who shared it for a new link, or paste another one.'**
  String get shareViewerExpiredHint;

  /// No description provided for @shareViewerJoinList.
  ///
  /// In en, this message translates to:
  /// **'Join this list'**
  String get shareViewerJoinList;

  /// No description provided for @shareViewerAddToLists.
  ///
  /// In en, this message translates to:
  /// **'Add to my lists'**
  String get shareViewerAddToLists;

  /// No description provided for @shareViewerJoinCookbook.
  ///
  /// In en, this message translates to:
  /// **'Join \"{name}\"'**
  String shareViewerJoinCookbook(String name);

  /// No description provided for @shareViewerSignInToJoinList.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join this shopping list. You\'ll be added as soon as you\'re signed in.'**
  String get shareViewerSignInToJoinList;

  /// No description provided for @shareViewerSignInToJoinCookbook.
  ///
  /// In en, this message translates to:
  /// **'Sign in to collaborate on this cookbook. You\'ll be added as soon as you\'re signed in.'**
  String get shareViewerSignInToJoinCookbook;

  /// No description provided for @shareViewerJoinedList.
  ///
  /// In en, this message translates to:
  /// **'Joined! It\'s in your Shopping tab.'**
  String get shareViewerJoinedList;

  /// No description provided for @shareViewerJoinedCookbook.
  ///
  /// In en, this message translates to:
  /// **'Joined! It\'s in your cookbooks.'**
  String get shareViewerJoinedCookbook;

  /// No description provided for @shareViewerOwnItem.
  ///
  /// In en, this message translates to:
  /// **'This is yours. You already have it.'**
  String get shareViewerOwnItem;

  /// No description provided for @shareViewerJoinNeedsSubscription.
  ///
  /// In en, this message translates to:
  /// **'Collaborating on cookbooks needs a subscription.'**
  String get shareViewerJoinNeedsSubscription;

  /// No description provided for @shareViewerOwnerLapsed.
  ///
  /// In en, this message translates to:
  /// **'The owner\'s subscription is no longer active, so this cookbook can\'t be shared right now.'**
  String get shareViewerOwnerLapsed;

  /// No description provided for @shareViewerNotCollab.
  ///
  /// In en, this message translates to:
  /// **'This link is a one-time copy, not a live invite.'**
  String get shareViewerNotCollab;

  /// No description provided for @shareViewerJoinFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t join. Please try again.'**
  String get shareViewerJoinFailed;

  /// No description provided for @familyJoinWithCodeOrLink.
  ///
  /// In en, this message translates to:
  /// **'Join with code or link'**
  String get familyJoinWithCodeOrLink;

  /// No description provided for @familySignInToUse.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create or join a family.'**
  String get familySignInToUse;

  /// No description provided for @familyInviteMember.
  ///
  /// In en, this message translates to:
  /// **'Invite family member'**
  String get familyInviteMember;

  /// No description provided for @familyInviteSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Invite to {familyName}'**
  String familyInviteSheetTitle(String familyName);

  /// No description provided for @familyInviteSheetBody.
  ///
  /// In en, this message translates to:
  /// **'Have them scan this code with their phone camera, or send them the link. They can also paste the link or code in Family → Join with code or link.'**
  String get familyInviteSheetBody;

  /// No description provided for @familyInviteCode.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get familyInviteCode;

  /// No description provided for @familyInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Invite link'**
  String get familyInviteLink;

  /// No description provided for @familySeatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 spot left} other{{count} spots left}}'**
  String familySeatsLeft(int count);

  /// No description provided for @familyFullTitle.
  ///
  /// In en, this message translates to:
  /// **'Your family is full'**
  String get familyFullTitle;

  /// No description provided for @familyFullOwnerBody.
  ///
  /// In en, this message translates to:
  /// **'All {max} spots are taken. Remove a member or upgrade your plan to invite someone new.'**
  String familyFullOwnerBody(int max);

  /// No description provided for @familyFullMemberBody.
  ///
  /// In en, this message translates to:
  /// **'All {max} spots are taken. Ask the family owner to make room.'**
  String familyFullMemberBody(int max);

  /// No description provided for @familyAloneHint.
  ///
  /// In en, this message translates to:
  /// **'No one else has joined yet. Invite someone to start sharing.'**
  String get familyAloneHint;

  /// No description provided for @familyYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get familyYou;

  /// Family screen: switch that makes this account use the one pantry shared by the family members who turn it on.
  ///
  /// In en, this message translates to:
  /// **'Share my pantry with the family'**
  String get familyPantrySwitch;

  /// No description provided for @familyPantryHint.
  ///
  /// In en, this message translates to:
  /// **'Everyone who turns this on uses one pantry: what one of you adds or uses up, the others see.'**
  String get familyPantryHint;

  /// Family screen, under the pantry switch: who shares the pantry. names: member names joined with commas (the user is "You").
  ///
  /// In en, this message translates to:
  /// **'Sharing the pantry: {names}'**
  String familyPantrySharedBy(String names);

  /// No description provided for @familyPantryNobody.
  ///
  /// In en, this message translates to:
  /// **'Nobody shares their pantry yet.'**
  String get familyPantryNobody;

  /// No description provided for @familyPantryOn.
  ///
  /// In en, this message translates to:
  /// **'Your pantry is now the family pantry.'**
  String get familyPantryOn;

  /// No description provided for @familyPantryOff.
  ///
  /// In en, this message translates to:
  /// **'Your pantry is your own again, with a copy of what was in the family pantry.'**
  String get familyPantryOff;

  /// No description provided for @familyPantryFailed.
  ///
  /// In en, this message translates to:
  /// **'Pantry sharing could not be changed. Please try again.'**
  String get familyPantryFailed;

  /// Pantry screen, near the top, while the pantry is the family pantry.
  ///
  /// In en, this message translates to:
  /// **'This is your family\'s pantry: changes here show for everyone sharing it.'**
  String get pantryFamilyShared;

  /// No description provided for @familyErrorSubscription.
  ///
  /// In en, this message translates to:
  /// **'A Premium plan is required to create a family.'**
  String get familyErrorSubscription;

  /// No description provided for @familyErrorFull.
  ///
  /// In en, this message translates to:
  /// **'This family is full.'**
  String get familyErrorFull;

  /// No description provided for @familyErrorAlreadyInFamily.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in a family. Leave it first to join another.'**
  String get familyErrorAlreadyInFamily;

  /// No description provided for @familyErrorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'That invite code isn\'t valid. Check it or ask for a new link.'**
  String get familyErrorInvalidCode;

  /// No description provided for @familyJoinScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Family invite'**
  String get familyJoinScreenTitle;

  /// No description provided for @familyJoinPrompt.
  ///
  /// In en, this message translates to:
  /// **'Join {familyName}?'**
  String familyJoinPrompt(String familyName);

  /// No description provided for @familyJoinInvitedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} invited you to share cookbooks, shopping lists and meal plans.'**
  String familyJoinInvitedBy(String name);

  /// No description provided for @familyJoinGenericPrompt.
  ///
  /// In en, this message translates to:
  /// **'Join the family with invite code {code}?'**
  String familyJoinGenericPrompt(String code);

  /// No description provided for @familyJoinSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in to join this family. You\'ll join as soon as you\'re signed in.'**
  String get familyJoinSignIn;

  /// No description provided for @familyJoinConfirm.
  ///
  /// In en, this message translates to:
  /// **'Join family'**
  String get familyJoinConfirm;

  /// No description provided for @familyJoinAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in {familyName}.'**
  String familyJoinAlreadyMember(String familyName);

  /// No description provided for @familyJoinInOtherFamily.
  ///
  /// In en, this message translates to:
  /// **'You\'re already in {familyName}. Leave that family first to join this one.'**
  String familyJoinInOtherFamily(String familyName);

  /// No description provided for @familyJoinFullBody.
  ///
  /// In en, this message translates to:
  /// **'{familyName} is full ({max} of {max} members). Ask the owner to remove someone or upgrade their plan.'**
  String familyJoinFullBody(String familyName, int max);

  /// No description provided for @familyJoinOpenFamily.
  ///
  /// In en, this message translates to:
  /// **'Open family'**
  String get familyJoinOpenFamily;

  /// No description provided for @familyJoinInvalid.
  ///
  /// In en, this message translates to:
  /// **'This family invite isn\'t valid anymore'**
  String get familyJoinInvalid;

  /// No description provided for @familyJoinInvalidHint.
  ///
  /// In en, this message translates to:
  /// **'The invite code may have been changed. Ask for a new link, or paste another one.'**
  String get familyJoinInvalidHint;

  /// No description provided for @importLinksNotSaved.
  ///
  /// In en, this message translates to:
  /// **'links between recipes could not be saved'**
  String get importLinksNotSaved;

  /// No description provided for @importStoppedSomeFailed.
  ///
  /// In en, this message translates to:
  /// **'{imported} of {total} {total, plural, =1{recipe} other{recipes}} imported, {failed} failed'**
  String importStoppedSomeFailed(int imported, int total, int failed);

  /// No description provided for @importDuplicateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'duplicates could not be checked'**
  String get importDuplicateCheckFailed;

  /// No description provided for @scanProductFrom.
  ///
  /// In en, this message translates to:
  /// **'Scanned product from {brand}'**
  String scanProductFrom(String brand);

  /// No description provided for @scanProductNoName.
  ///
  /// In en, this message translates to:
  /// **'This product has no name to add to the shopping list.'**
  String get scanProductNoName;

  /// No description provided for @communityUsedInRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Used in 1 recipe} other{Used in {count} recipes}}'**
  String communityUsedInRecipes(int count);

  /// No description provided for @communityPhotosNotDownloaded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo could not be downloaded} other{{count} photos could not be downloaded}}'**
  String communityPhotosNotDownloaded(int count);

  /// No description provided for @communityRecipesSelected.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total} selected'**
  String communityRecipesSelected(int selected, int total);

  /// No description provided for @communityPublishUnderReview.
  ///
  /// In en, this message translates to:
  /// **'Your publication is under review. It will be visible once it is approved.'**
  String get communityPublishUnderReview;

  /// No description provided for @communityTagsSelected.
  ///
  /// In en, this message translates to:
  /// **'{count}/{max} tags selected'**
  String communityTagsSelected(int count, int max);

  /// No description provided for @communityPublishPhotosRejected.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo was not accepted by moderation and was left out of:} other{{count} photos were not accepted by moderation and were left out of:}}'**
  String communityPublishPhotosRejected(int count);

  /// No description provided for @communityPublishPhotosFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Some photos did not upload'**
  String get communityPublishPhotosFailedTitle;

  /// No description provided for @communityPublishPhotosFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Nothing was published. These recipes have photos that could not be uploaded:'**
  String get communityPublishPhotosFailedBody;

  /// No description provided for @communityRetryFailedPhotos.
  ///
  /// In en, this message translates to:
  /// **'Retry failed photos'**
  String get communityRetryFailedPhotos;

  /// No description provided for @communityPublishRateLimitWait.
  ///
  /// In en, this message translates to:
  /// **'{seconds, plural, =1{Upload limit reached. Continuing in 1 second} other{Upload limit reached. Continuing in {seconds} seconds}}'**
  String communityPublishRateLimitWait(int seconds);

  /// No description provided for @communityPublishServerBusy.
  ///
  /// In en, this message translates to:
  /// **'Another upload is still being processed. Try again in a few minutes.'**
  String get communityPublishServerBusy;

  /// No description provided for @communityPublishDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'This would go over today\'s photo upload limit. Try again tomorrow, or publish without photos.'**
  String get communityPublishDailyLimit;

  /// No description provided for @communityFeedLoadMoreFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load more'**
  String get communityFeedLoadMoreFailed;

  /// No description provided for @notifDownloadsOffer.
  ///
  /// In en, this message translates to:
  /// **'Notify me about downloads'**
  String get notifDownloadsOffer;

  /// No description provided for @notifDownloadsOn.
  ///
  /// In en, this message translates to:
  /// **'You\'ll get a notification when someone downloads it.'**
  String get notifDownloadsOn;

  /// No description provided for @notifPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off for Recipe Spellbook. Turn them on in your device settings.'**
  String get notifPermissionDenied;

  /// Shown when notifications were allowed but the device got no push token (for example the Push setup is missing), so the switch stays off.
  ///
  /// In en, this message translates to:
  /// **'This device could not be registered for notifications. Try again later.'**
  String get notifPushUnavailable;

  /// Google or Apple sign-in, or the server, refused the sign-in.
  ///
  /// In en, this message translates to:
  /// **'Sign-in failed. Please try again.'**
  String get signInFailed;

  /// A transfer from another device carried a sign-in that the server no longer accepts.
  ///
  /// In en, this message translates to:
  /// **'The sign-in from your other device has expired. Sign in again on this device.'**
  String get signInTransferExpired;

  /// After a store purchase that went through but is not confirmed yet (for example a pending payment), so the plan is still Free.
  ///
  /// In en, this message translates to:
  /// **'Your purchase is being processed. Premium unlocks as soon as the store confirms it.'**
  String get paywallPurchasePending;

  /// No description provided for @syncNotInPlan.
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync is not included in your plan'**
  String get syncNotInPlan;

  /// No description provided for @transferRowsLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item could not be saved on this device.} other{{count} items could not be saved on this device.}} To try once more, enter the same code again within a day.'**
  String transferRowsLeftOut(int count);

  /// No description provided for @backupPhotosLeftOut.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Backup saved, but 1 photo is not in it.} other{Backup saved, but {count} photos are not in it.}} Photos kept only in the cloud need an internet connection. Connect and make the backup again to include them.'**
  String backupPhotosLeftOut(int count);

  /// No description provided for @deleteAllDataAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'Your account could not be deleted, so nothing was deleted. Check your internet connection and try again.'**
  String get deleteAllDataAccountFailed;

  /// No description provided for @addRecipeSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Add a recipe'**
  String get addRecipeSheetTitle;

  /// No description provided for @addRecipeSheetSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a link from Instagram, TikTok, a website, anywhere.'**
  String get addRecipeSheetSubtitle;

  /// Chip shown above the link field when a pasted link is recognised, e.g. 'Instagram link'.
  ///
  /// In en, this message translates to:
  /// **'{platform} link'**
  String addRecipeSheetPlatformLink(String platform);

  /// No description provided for @addRecipeSheetLinkHint.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe link…'**
  String get addRecipeSheetLinkHint;

  /// No description provided for @addRecipeSheetPasteFromClipboard.
  ///
  /// In en, this message translates to:
  /// **'Paste link from clipboard'**
  String get addRecipeSheetPasteFromClipboard;

  /// No description provided for @addRecipeSheetImportFromLink.
  ///
  /// In en, this message translates to:
  /// **'Import recipe from link'**
  String get addRecipeSheetImportFromLink;

  /// Main button when the pasted link is from a known platform, e.g. 'Import from TikTok'.
  ///
  /// In en, this message translates to:
  /// **'Import from {platform}'**
  String addRecipeSheetImportFrom(String platform);

  /// No description provided for @addRecipeSheetImportRecipe.
  ///
  /// In en, this message translates to:
  /// **'Import recipe'**
  String get addRecipeSheetImportRecipe;

  /// Divider label above the other ways to add a recipe (photo, text, file, AI, scan).
  ///
  /// In en, this message translates to:
  /// **'or another way'**
  String get addRecipeSheetOtherWay;

  /// No description provided for @addRecipeSheetPhoto.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get addRecipeSheetPhoto;

  /// No description provided for @addRecipeSheetPasteText.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get addRecipeSheetPasteText;

  /// No description provided for @addRecipeSheetAi.
  ///
  /// In en, this message translates to:
  /// **'AI'**
  String get addRecipeSheetAi;

  /// Tile that opens the barcode/QR scanner.
  ///
  /// In en, this message translates to:
  /// **'Scan'**
  String get addRecipeSheetScan;

  /// No description provided for @addRecipeSheetHowToImport.
  ///
  /// In en, this message translates to:
  /// **'How to import'**
  String get addRecipeSheetHowToImport;

  /// Link that opens an empty recipe to type in by hand.
  ///
  /// In en, this message translates to:
  /// **'Type it in'**
  String get addRecipeSheetTypeItIn;

  /// No description provided for @addRecipeSheetGrabbing.
  ///
  /// In en, this message translates to:
  /// **'Grabbing the recipe from {platform}…'**
  String addRecipeSheetGrabbing(String platform);

  /// No description provided for @addRecipeNothingToPaste.
  ///
  /// In en, this message translates to:
  /// **'Nothing to paste, copy a recipe link first.'**
  String get addRecipeNothingToPaste;

  /// No description provided for @addRecipePasteLinkFirst.
  ///
  /// In en, this message translates to:
  /// **'Paste a recipe link first.'**
  String get addRecipePasteLinkFirst;

  /// No description provided for @addRecipeNotALink.
  ///
  /// In en, this message translates to:
  /// **'That doesn’t look like a recipe link. Paste a link starting with https://, or use “Paste text” below.'**
  String get addRecipeNotALink;

  /// No description provided for @addRecipeNoRecipeInJson.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t read a recipe from that JSON. For AI-generated recipes, use the “AI” option below.'**
  String get addRecipeNoRecipeInJson;

  /// No description provided for @addRecipeInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'That looks like recipe data, but it isn’t valid JSON. Copy the whole thing and try again.'**
  String get addRecipeInvalidJson;

  /// No description provided for @addRecipeNoRecipeInText.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find a recipe in that text. For long recipes, use “Paste text” below.'**
  String get addRecipeNoRecipeInText;

  /// No description provided for @addRecipeLinkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach that link. Check your connection and try again.'**
  String get addRecipeLinkUnreachable;

  /// No description provided for @addRecipeLinkNeedsLogin.
  ///
  /// In en, this message translates to:
  /// **'That page needs a login, so we can’t read it. Try a public link.'**
  String get addRecipeLinkNeedsLogin;

  /// No description provided for @addRecipeLinkNotFound.
  ///
  /// In en, this message translates to:
  /// **'That link couldn’t be found. Double-check the URL.'**
  String get addRecipeLinkNotFound;

  /// No description provided for @addRecipeLinkUnreadable.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t read a recipe from that link. Try a different link, or paste the recipe text below.'**
  String get addRecipeLinkUnreadable;

  /// No description provided for @addRecipeAddedToShopping.
  ///
  /// In en, this message translates to:
  /// **'Added to shopping list: {item}'**
  String addRecipeAddedToShopping(String item);

  /// No description provided for @addRecipeAddToShoppingFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to add to shopping list: {error}'**
  String addRecipeAddToShoppingFailed(String error);

  /// Paywall headline. The line break keeps it on two balanced lines.
  ///
  /// In en, this message translates to:
  /// **'Sync recipes, cookbooks and more\nwith your family'**
  String get paywallHeadline;

  /// No description provided for @recipeEnhanceWithAi.
  ///
  /// In en, this message translates to:
  /// **'Enhance with AI'**
  String get recipeEnhanceWithAi;

  /// Under a locked feature. {tier} is a plan name: Free, Premium or Family.
  ///
  /// In en, this message translates to:
  /// **'Requires {tier} or higher'**
  String featureGateRequiresTier(String tier);

  /// {tier} is a plan name (Premium, Family); {feature} is a feature name such as Cloud Sync.
  ///
  /// In en, this message translates to:
  /// **'This feature requires {tier} or higher. Upgrade to access {feature} and more.'**
  String featureGateUpgradeBody(String tier, String feature);

  /// No description provided for @gatedFeatureCreatorPage.
  ///
  /// In en, this message translates to:
  /// **'Creator Page'**
  String get gatedFeatureCreatorPage;

  /// No description provided for @gatedFeatureCustomDomain.
  ///
  /// In en, this message translates to:
  /// **'Custom Domain'**
  String get gatedFeatureCustomDomain;

  /// No description provided for @storageLimitReachedTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Limit Reached'**
  String get storageLimitReachedTitle;

  /// {used} is a number of megabytes like 48.5; {limit} is a size like 50 MB.
  ///
  /// In en, this message translates to:
  /// **'You\'ve used {used} MB of your {limit} limit. Delete some photos or upgrade for more storage.'**
  String storageLimitReachedBody(String used, String limit);

  /// No description provided for @familySheetPermCanEdit.
  ///
  /// In en, this message translates to:
  /// **'Can edit'**
  String get familySheetPermCanEdit;

  /// No description provided for @familySheetPermCanEditDesc.
  ///
  /// In en, this message translates to:
  /// **'Add & edit recipes'**
  String get familySheetPermCanEditDesc;

  /// No description provided for @familySheetPermViewOnly.
  ///
  /// In en, this message translates to:
  /// **'View only'**
  String get familySheetPermViewOnly;

  /// No description provided for @familySheetPermViewOnlyDesc.
  ///
  /// In en, this message translates to:
  /// **'Can\'t make changes'**
  String get familySheetPermViewOnlyDesc;

  /// No description provided for @familySheetPermEditItems.
  ///
  /// In en, this message translates to:
  /// **'Edit items'**
  String get familySheetPermEditItems;

  /// No description provided for @familySheetPermEditItemsDesc.
  ///
  /// In en, this message translates to:
  /// **'Add, remove & check off'**
  String get familySheetPermEditItemsDesc;

  /// No description provided for @familySheetPermCheckItems.
  ///
  /// In en, this message translates to:
  /// **'Check items'**
  String get familySheetPermCheckItems;

  /// No description provided for @familySheetPermCheckItemsDesc.
  ///
  /// In en, this message translates to:
  /// **'Tick items off only'**
  String get familySheetPermCheckItemsDesc;

  /// No description provided for @familySheetCollaborateLive.
  ///
  /// In en, this message translates to:
  /// **'Collaborate live'**
  String get familySheetCollaborateLive;

  /// No description provided for @familySheetInviteViewCookbook.
  ///
  /// In en, this message translates to:
  /// **'Invite people to view this cookbook'**
  String get familySheetInviteViewCookbook;

  /// No description provided for @familySheetInviteEditCookbook.
  ///
  /// In en, this message translates to:
  /// **'Invite people to view or edit this cookbook'**
  String get familySheetInviteEditCookbook;

  /// No description provided for @familySheetCookbookNeedsPlan.
  ///
  /// In en, this message translates to:
  /// **'Live cookbook collaboration needs a subscription. Sharing shopping lists is free.'**
  String get familySheetCookbookNeedsPlan;

  /// No description provided for @familySheetPeopleWithAccess.
  ///
  /// In en, this message translates to:
  /// **'People with access'**
  String get familySheetPeopleWithAccess;

  /// No description provided for @familySheetInviteWithLink.
  ///
  /// In en, this message translates to:
  /// **'Invite with a link'**
  String get familySheetInviteWithLink;

  /// No description provided for @familySheetCreateInviteLink.
  ///
  /// In en, this message translates to:
  /// **'Create invite link'**
  String get familySheetCreateInviteLink;

  /// No description provided for @familySheetSendCopy.
  ///
  /// In en, this message translates to:
  /// **'Send a copy'**
  String get familySheetSendCopy;

  /// No description provided for @familySheetSendCopySubtitle.
  ///
  /// In en, this message translates to:
  /// **'A one-time snapshot they can import (expires in 24h)'**
  String get familySheetSendCopySubtitle;

  /// No description provided for @familySheetInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite link copied. Send it to anyone.'**
  String get familySheetInviteCopied;

  /// No description provided for @familySheetAnyoneCanJoin.
  ///
  /// In en, this message translates to:
  /// **'Anyone with this link can join'**
  String get familySheetAnyoneCanJoin;

  /// No description provided for @enhanceCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied! Paste it into ChatGPT, Claude, or any AI.'**
  String get enhanceCopied;

  /// No description provided for @enhanceRecipeUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recipe updated.'**
  String get enhanceRecipeUpdated;

  /// No description provided for @enhanceUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t update the recipe: {error}'**
  String enhanceUpdateFailed(String error);

  /// No description provided for @enhanceBackToEdit.
  ///
  /// In en, this message translates to:
  /// **'Back to edit'**
  String get enhanceBackToEdit;

  /// No description provided for @enhanceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this recipe.'**
  String get enhanceLoadFailed;

  /// No description provided for @enhanceIntroTitle.
  ///
  /// In en, this message translates to:
  /// **'Clean up this recipe with any AI'**
  String get enhanceIntroTitle;

  /// No description provided for @enhanceIntroBody.
  ///
  /// In en, this message translates to:
  /// **'It adds section headers, writes the exact amounts into each step, and tidies the formatting, without changing your ingredients or method. Your photos, rating, and notes are kept.'**
  String get enhanceIntroBody;

  /// No description provided for @enhanceStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Copy your recipe + the instructions'**
  String get enhanceStep1Title;

  /// No description provided for @enhanceCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy recipe + prompt'**
  String get enhanceCopyButton;

  /// No description provided for @enhanceStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Paste it into ChatGPT, Claude, or any AI'**
  String get enhanceStep2Title;

  /// No description provided for @enhanceStep2Body.
  ///
  /// In en, this message translates to:
  /// **'The AI returns updated recipe JSON. Copy that JSON.'**
  String get enhanceStep2Body;

  /// No description provided for @enhanceStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Paste the AI\'s JSON back here'**
  String get enhanceStep3Title;

  /// No description provided for @enhancePreviewChanges.
  ///
  /// In en, this message translates to:
  /// **'Preview changes'**
  String get enhancePreviewChanges;

  /// No description provided for @enhanceAccept.
  ///
  /// In en, this message translates to:
  /// **'Accept & update recipe'**
  String get enhanceAccept;

  /// No description provided for @enhanceSectionsAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+1 section} other{+{count} sections}}'**
  String enhanceSectionsAdded(int count);

  /// Ingredient count before and after the AI edit.
  ///
  /// In en, this message translates to:
  /// **'Ingredients {before} → {after}'**
  String enhanceIngredientCount(int before, int after);

  /// Step count before and after the AI edit.
  ///
  /// In en, this message translates to:
  /// **'Steps {before} → {after}'**
  String enhanceStepCount(int before, int after);

  /// No description provided for @enhanceCourseAdded.
  ///
  /// In en, this message translates to:
  /// **'Course added'**
  String get enhanceCourseAdded;

  /// No description provided for @enhanceCategoryAdded.
  ///
  /// In en, this message translates to:
  /// **'Category added'**
  String get enhanceCategoryAdded;

  /// No description provided for @enhanceFormattingRefined.
  ///
  /// In en, this message translates to:
  /// **'Formatting refined'**
  String get enhanceFormattingRefined;

  /// No description provided for @enhanceWhatChanged.
  ///
  /// In en, this message translates to:
  /// **'What changed'**
  String get enhanceWhatChanged;

  /// No description provided for @enhanceIngredientCountWarning.
  ///
  /// In en, this message translates to:
  /// **'Heads up: the ingredient count changed. Double-check nothing was dropped before accepting.'**
  String get enhanceIngredientCountWarning;

  /// No description provided for @enhanceResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get enhanceResult;

  /// No description provided for @enhanceCompare.
  ///
  /// In en, this message translates to:
  /// **'Compare'**
  String get enhanceCompare;

  /// No description provided for @enhanceAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get enhanceAdded;

  /// No description provided for @enhanceRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get enhanceRemoved;

  /// No description provided for @aiRecipesFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Recipe Found} other{{count} Recipes Found}}'**
  String aiRecipesFound(int count);

  /// No description provided for @aiCopyPromptHelp.
  ///
  /// In en, this message translates to:
  /// **'Copy this prompt, paste it into any AI (ChatGPT, Claude, Gemini) along with your recipe, then paste the response below.'**
  String get aiCopyPromptHelp;

  /// No description provided for @aiWeirdFormatTip.
  ///
  /// In en, this message translates to:
  /// **'Have recipes in a weird format? Paste them into any free AI (ChatGPT, Claude, etc.) with this prompt and it\'ll convert them for you. Works with spreadsheets, emails, screenshots, and more!'**
  String get aiWeirdFormatTip;

  /// No description provided for @aiPasteResponseTitle.
  ///
  /// In en, this message translates to:
  /// **'Paste AI Response'**
  String get aiPasteResponseTitle;

  /// No description provided for @aiTipsBody.
  ///
  /// In en, this message translates to:
  /// **'Works with any AI. You can also take a photo of a recipe and paste it with the prompt. If the JSON has errors, ask the AI to fix it.'**
  String get aiTipsBody;

  /// No description provided for @nutriSheetReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Review'**
  String get nutriSheetReviewTitle;

  /// No description provided for @nutriSheetReviewHint.
  ///
  /// In en, this message translates to:
  /// **'Tap ingredients below to change their USDA match or enter values manually.'**
  String get nutriSheetReviewHint;

  /// Number of ingredients whose nutrition was edited by hand.
  ///
  /// In en, this message translates to:
  /// **'{count} manually edited'**
  String nutriSheetManuallyEdited(int count);

  /// Calories, short form, e.g. '250 cal'.
  ///
  /// In en, this message translates to:
  /// **'{count} cal'**
  String nutritionCalCount(int count);

  /// Short unit label shown under a calorie number.
  ///
  /// In en, this message translates to:
  /// **'cal'**
  String get nutritionCalUnit;

  /// No description provided for @nutriSheetTapIngredientHint.
  ///
  /// In en, this message translates to:
  /// **'Tap any ingredient to change its USDA match or enter nutrition manually.'**
  String get nutriSheetTapIngredientHint;

  /// No description provided for @nutriSheetResultsFound.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 result found} other{{count} results found}}'**
  String nutriSheetResultsFound(int count);

  /// No description provided for @nutriSheetCalPerServing.
  ///
  /// In en, this message translates to:
  /// **'{count} cal per serving'**
  String nutriSheetCalPerServing(int count);

  /// No description provided for @nutriSheetLinkedRecipe.
  ///
  /// In en, this message translates to:
  /// **'Linked Recipe'**
  String get nutriSheetLinkedRecipe;

  /// No description provided for @nutriSheetRecipesLinked.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe linked} other{{count} recipes linked}}'**
  String nutriSheetRecipesLinked(int count);

  /// No description provided for @nutriSheetCalTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} cal total'**
  String nutriSheetCalTotal(int count);

  /// No description provided for @nutriSheetNoData.
  ///
  /// In en, this message translates to:
  /// **'No nutrition data'**
  String get nutriSheetNoData;

  /// No description provided for @nutriSheetFromRecipe.
  ///
  /// In en, this message translates to:
  /// **'Nutrition from {recipe}'**
  String nutriSheetFromRecipe(String recipe);

  /// No description provided for @nutriSheetFromLinkedRecipe.
  ///
  /// In en, this message translates to:
  /// **'Nutrition from linked recipe'**
  String get nutriSheetFromLinkedRecipe;

  /// No description provided for @nutriSheetNoDataOpenRecipe.
  ///
  /// In en, this message translates to:
  /// **'No nutrition data. Open the recipe to calculate it first.'**
  String get nutriSheetNoDataOpenRecipe;

  /// No description provided for @nutriSheetRecipeScale.
  ///
  /// In en, this message translates to:
  /// **'Recipe scale'**
  String get nutriSheetRecipeScale;

  /// No description provided for @nutriSheetRecipeScaleHint.
  ///
  /// In en, this message translates to:
  /// **'How much of the linked recipe does this ingredient use?'**
  String get nutriSheetRecipeScaleHint;

  /// No description provided for @nutritionFactsTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition Facts'**
  String get nutritionFactsTitle;

  /// No description provided for @recipeEditDetailedNutrition.
  ///
  /// In en, this message translates to:
  /// **'Detailed Nutrition'**
  String get recipeEditDetailedNutrition;

  /// No description provided for @listGenExitBody.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you wish to exit the shopping list generator? Unsaved changes will be lost.'**
  String get listGenExitBody;

  /// No description provided for @listGenChooseLinked.
  ///
  /// In en, this message translates to:
  /// **'Choose Linked Recipes'**
  String get listGenChooseLinked;

  /// No description provided for @listGenChooseLinkedBody.
  ///
  /// In en, this message translates to:
  /// **'Some ingredients link to multiple recipes. Select which ones to include.'**
  String get listGenChooseLinkedBody;

  /// No description provided for @listGenSelectIngredients.
  ///
  /// In en, this message translates to:
  /// **'Select Ingredients'**
  String get listGenSelectIngredients;

  /// No description provided for @listGenReviewAdd.
  ///
  /// In en, this message translates to:
  /// **'Review & Add'**
  String get listGenReviewAdd;

  /// Under an ingredient: the recipe it belongs to.
  ///
  /// In en, this message translates to:
  /// **'in {recipe}'**
  String listGenInRecipe(String recipe);

  /// No description provided for @listGenLinksTo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Links to 1 recipe. Select which to include:} other{Links to {count} recipes. Select which to include:}}'**
  String listGenLinksTo(int count);

  /// No description provided for @listGenSelectedOf.
  ///
  /// In en, this message translates to:
  /// **'{selected}/{total} {total, plural, =1{ingredient} other{ingredients}}'**
  String listGenSelectedOf(int selected, int total);

  /// Small badge on an ingredient that links to another recipe.
  ///
  /// In en, this message translates to:
  /// **'linked'**
  String get listGenLinkedBadge;

  /// Small badge on an ingredient that is already in the pantry.
  ///
  /// In en, this message translates to:
  /// **'pantry'**
  String get listGenPantryBadge;

  /// No description provided for @listGenSeeBelow.
  ///
  /// In en, this message translates to:
  /// **'See \"{title}\" below'**
  String listGenSeeBelow(String title);

  /// No description provided for @shoppingSharingStopped.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped'**
  String get shoppingSharingStopped;

  /// No description provided for @shoppingStopSharingOnly.
  ///
  /// In en, this message translates to:
  /// **'Stop Sharing Only'**
  String get shoppingStopSharingOnly;

  /// No description provided for @shoppingShopOnInstacart.
  ///
  /// In en, this message translates to:
  /// **'Shop on Instacart'**
  String get shoppingShopOnInstacart;

  /// No description provided for @shoppingNamedItemRemoved.
  ///
  /// In en, this message translates to:
  /// **'{name} removed'**
  String shoppingNamedItemRemoved(String name);

  /// No description provided for @exportLinkedTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Linked Recipes?'**
  String get exportLinkedTitle;

  /// No description provided for @exportLinkedBody.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This recipe has 1 linked recipe:} other{This recipe has {count} linked recipes:}}'**
  String exportLinkedBody(int count);

  /// No description provided for @exportLinkedQuestion.
  ///
  /// In en, this message translates to:
  /// **'Would you like to include them in the export so the links are preserved when imported?'**
  String get exportLinkedQuestion;

  /// No description provided for @exportOnlyRecipe.
  ///
  /// In en, this message translates to:
  /// **'Only {title}'**
  String exportOnlyRecipe(String title);

  /// No description provided for @exportLinkedAll.
  ///
  /// In en, this message translates to:
  /// **'Export All'**
  String get exportLinkedAll;

  /// No description provided for @pdfLinkedRecipes.
  ///
  /// In en, this message translates to:
  /// **'Linked Recipes'**
  String get pdfLinkedRecipes;

  /// No description provided for @taxonomyCourseExists.
  ///
  /// In en, this message translates to:
  /// **'Course \"{name}\" already exists'**
  String taxonomyCourseExists(String name);

  /// No description provided for @taxonomyCategoryExists.
  ///
  /// In en, this message translates to:
  /// **'Category \"{name}\" already exists'**
  String taxonomyCategoryExists(String name);

  /// No description provided for @taxonomyCreateError.
  ///
  /// In en, this message translates to:
  /// **'Error creating: {error}'**
  String taxonomyCreateError(String error);

  /// Appended after the item count, e.g. '5 items · live collaboration'.
  ///
  /// In en, this message translates to:
  /// **'live collaboration'**
  String get shareViewerLiveCollab;

  /// No description provided for @shareViewerAddedToLists.
  ///
  /// In en, this message translates to:
  /// **'Added to your lists'**
  String get shareViewerAddedToLists;

  /// No description provided for @cookbookPeopleTitle.
  ///
  /// In en, this message translates to:
  /// **'People in this cookbook'**
  String get cookbookPeopleTitle;

  /// No description provided for @cravingMoreSteps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{+ 1 more step} other{+ {count} more steps}}'**
  String cravingMoreSteps(int count);

  /// No description provided for @authSignedInAs.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String authSignedInAs(String name);

  /// No description provided for @authSignedOut.
  ///
  /// In en, this message translates to:
  /// **'Signed out'**
  String get authSignedOut;

  /// No description provided for @accountStatFollowers.
  ///
  /// In en, this message translates to:
  /// **'followers'**
  String get accountStatFollowers;

  /// No description provided for @accountStatFollowing.
  ///
  /// In en, this message translates to:
  /// **'following'**
  String get accountStatFollowing;

  /// No description provided for @settingsSwitchedToImported.
  ///
  /// In en, this message translates to:
  /// **'Switched to imported cookbook'**
  String get settingsSwitchedToImported;

  /// Shown when a reset did not go through
  ///
  /// In en, this message translates to:
  /// **'Reset failed: no data was deleted.'**
  String get resetFailedNothingDeleted;

  /// No description provided for @selectedOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{selected} of {total}'**
  String selectedOfTotal(int selected, int total);

  /// No description provided for @platformStripSemantics.
  ///
  /// In en, this message translates to:
  /// **'Works with Instagram, TikTok, YouTube, Pinterest and any recipe website'**
  String get platformStripSemantics;

  /// Sample recipe title in the text size preview.
  ///
  /// In en, this message translates to:
  /// **'Grandma\'s Famous Chocolate Cake'**
  String get previewRecipeTitle;

  /// Sample ingredients in the text size preview.
  ///
  /// In en, this message translates to:
  /// **'2 cups flour, 1 cup sugar, 3 eggs'**
  String get previewRecipeIngredients;

  /// Sample ingredient line in the font size preview.
  ///
  /// In en, this message translates to:
  /// **'• 2 cups all-purpose flour'**
  String get previewIngredientFlour;

  /// Sample ingredient line in the font size preview.
  ///
  /// In en, this message translates to:
  /// **'• 1 tsp vanilla extract'**
  String get previewIngredientVanilla;

  /// Sample recipe name in the custom theme preview.
  ///
  /// In en, this message translates to:
  /// **'Butter Chicken'**
  String get themePreviewRecipe;

  /// Sample primary button in the custom theme preview.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get themePreviewPrimary;

  /// Sample secondary button in the custom theme preview.
  ///
  /// In en, this message translates to:
  /// **'Secondary'**
  String get themePreviewSecondary;

  /// No description provided for @nutriSheetEditedStatus.
  ///
  /// In en, this message translates to:
  /// **'Manually edited'**
  String get nutriSheetEditedStatus;

  /// No description provided for @nutriSheetZeroWater.
  ///
  /// In en, this message translates to:
  /// **'Water, no calories'**
  String get nutriSheetZeroWater;

  /// No description provided for @nutriSheetZeroBones.
  ///
  /// In en, this message translates to:
  /// **'Bones for stock, not eaten'**
  String get nutriSheetZeroBones;

  /// No description provided for @nutriSheetZeroNotEaten.
  ///
  /// In en, this message translates to:
  /// **'Not eaten, no calories'**
  String get nutriSheetZeroNotEaten;

  /// No description provided for @nutriSheetZeroToTaste.
  ///
  /// In en, this message translates to:
  /// **'To taste, too little to count'**
  String get nutriSheetZeroToTaste;

  /// No description provided for @nutriSheetZeroPinch.
  ///
  /// In en, this message translates to:
  /// **'A pinch, too little to count'**
  String get nutriSheetZeroPinch;

  /// No description provided for @nutriSheetLinkedNoNutrition.
  ///
  /// In en, this message translates to:
  /// **'{title}: no nutrition data'**
  String nutriSheetLinkedNoNutrition(String title);

  /// No description provided for @productReportMismatch.
  ///
  /// In en, this message translates to:
  /// **'Doesn\'t match the label? View or fix'**
  String get productReportMismatch;

  /// No description provided for @clipScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Recipe from your browser'**
  String get clipScreenTitle;

  /// No description provided for @clipChooseCookbookTitle.
  ///
  /// In en, this message translates to:
  /// **'Save to which cookbook?'**
  String get clipChooseCookbookTitle;

  /// No description provided for @clipChooseCookbookMessage.
  ///
  /// In en, this message translates to:
  /// **'Pick the cookbook for the recipe from your browser.'**
  String get clipChooseCookbookMessage;

  /// No description provided for @clipNoCookbook.
  ///
  /// In en, this message translates to:
  /// **'There is no cookbook to save the recipe in. Create one, then save the recipe again.'**
  String get clipNoCookbook;

  /// No description provided for @webClipperGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Web Clipper'**
  String get webClipperGuideTitle;

  /// No description provided for @webClipperGuideSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Save recipes from Chrome, Edge, Brave or Firefox in one click'**
  String get webClipperGuideSubtitle;

  /// No description provided for @webClipperStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Add the extension'**
  String get webClipperStep1Title;

  /// No description provided for @webClipperStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Install the Recipe Spellbook Web Clipper in Chrome, Edge, Brave or Firefox on your computer.'**
  String get webClipperStep1Desc;

  /// No description provided for @webClipperStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Open a recipe'**
  String get webClipperStep2Title;

  /// No description provided for @webClipperStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Go to any recipe page in that browser.'**
  String get webClipperStep2Desc;

  /// No description provided for @webClipperStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Click Save'**
  String get webClipperStep3Title;

  /// No description provided for @webClipperStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Click the Recipe Spellbook button in the toolbar, then Save. Or right-click the page and choose “Save to Recipe Spellbook”.'**
  String get webClipperStep3Desc;

  /// No description provided for @webClipperStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Check and save'**
  String get webClipperStep4Title;

  /// No description provided for @webClipperStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Let the browser open Recipe Spellbook, pick a cookbook and save the recipe from the preview.'**
  String get webClipperStep4Desc;

  /// No description provided for @webClipperTip.
  ///
  /// In en, this message translates to:
  /// **'Works with the Recipe Spellbook app for Windows and Mac. The extension reads a page only when you click it and sends nothing to any server.'**
  String get webClipperTip;

  /// No description provided for @webClipperGetExtension.
  ///
  /// In en, this message translates to:
  /// **'Get the extension'**
  String get webClipperGetExtension;

  /// No description provided for @videoImportFromDescription.
  ///
  /// In en, this message translates to:
  /// **'From the video description'**
  String get videoImportFromDescription;

  /// No description provided for @videoImportFromCaptions.
  ///
  /// In en, this message translates to:
  /// **'From the captions'**
  String get videoImportFromCaptions;

  /// No description provided for @videoImportCheckText.
  ///
  /// In en, this message translates to:
  /// **'Read from the video’s text. Check the ingredients and steps before you save.'**
  String get videoImportCheckText;

  /// No description provided for @videoImportNoRecipeTitle.
  ///
  /// In en, this message translates to:
  /// **'No written recipe found'**
  String get videoImportNoRecipeTitle;

  /// No description provided for @videoImportNoRecipeBody.
  ///
  /// In en, this message translates to:
  /// **'The video’s description doesn’t list the ingredients. The AI import can read the video’s text and turn it into a recipe.'**
  String get videoImportNoRecipeBody;

  /// No description provided for @videoImportUseAi.
  ///
  /// In en, this message translates to:
  /// **'Use AI import'**
  String get videoImportUseAi;

  /// No description provided for @videoImportNoRecipe.
  ///
  /// In en, this message translates to:
  /// **'No recipe found in this video’s description or captions.'**
  String get videoImportNoRecipe;

  /// No description provided for @videoImportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This video is private, removed or not available.'**
  String get videoImportUnavailable;

  /// No description provided for @videoImportRateLimited.
  ///
  /// In en, this message translates to:
  /// **'{platform} is limiting requests right now. Try again in a few minutes.'**
  String videoImportRateLimited(String platform);

  /// No description provided for @videoImportOffline.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t reach {platform}. Check your internet connection and try again.'**
  String videoImportOffline(String platform);

  /// No description provided for @videoImportTimedOut.
  ///
  /// In en, this message translates to:
  /// **'{platform} took too long to answer. Try again.'**
  String videoImportTimedOut(String platform);

  /// No description provided for @videoImportBlocked.
  ///
  /// In en, this message translates to:
  /// **'{platform} didn’t let the app read this video. Copy the description, then use Paste text.'**
  String videoImportBlocked(String platform);

  /// No description provided for @videoImportInstagramBlocked.
  ///
  /// In en, this message translates to:
  /// **'Instagram didn’t share this post’s caption. Open the post, copy the caption, then use Paste text.'**
  String get videoImportInstagramBlocked;

  /// No description provided for @videoImportUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t read this video’s page. Try again later, or copy the description and use Paste text.'**
  String get videoImportUnreadable;

  /// No description provided for @aiVideoTextIncluded.
  ///
  /// In en, this message translates to:
  /// **'The video’s text is copied together with the prompt. Paste both into your AI chat, then paste its answer below.'**
  String get aiVideoTextIncluded;

  /// No description provided for @plannedServingsHeading.
  ///
  /// In en, this message translates to:
  /// **'How many people'**
  String get plannedServingsHeading;

  /// No description provided for @plannedServingsPeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person} other{{count} people}}'**
  String plannedServingsPeople(int count);

  /// No description provided for @plannedServingsRecipeDefault.
  ///
  /// In en, this message translates to:
  /// **'Recipe\'s servings'**
  String get plannedServingsRecipeDefault;

  /// No description provided for @plannedServingsAsWritten.
  ///
  /// In en, this message translates to:
  /// **'As written: {servings}'**
  String plannedServingsAsWritten(String servings);

  /// No description provided for @plannedServingsBadge.
  ///
  /// In en, this message translates to:
  /// **'For {count}'**
  String plannedServingsBadge(int count);

  /// No description provided for @plannedServingsSaveUsual.
  ///
  /// In en, this message translates to:
  /// **'Save as our usual'**
  String get plannedServingsSaveUsual;

  /// No description provided for @plannedServingsUsual.
  ///
  /// In en, this message translates to:
  /// **'Our usual'**
  String get plannedServingsUsual;

  /// No description provided for @plannedServingsFewer.
  ///
  /// In en, this message translates to:
  /// **'Fewer people'**
  String get plannedServingsFewer;

  /// No description provided for @plannedServingsMore.
  ///
  /// In en, this message translates to:
  /// **'More people'**
  String get plannedServingsMore;

  /// No description provided for @settingsHouseholdServings.
  ///
  /// In en, this message translates to:
  /// **'Household size'**
  String get settingsHouseholdServings;

  /// No description provided for @settingsHouseholdServingsUnset.
  ///
  /// In en, this message translates to:
  /// **'Each recipe\'s own servings'**
  String get settingsHouseholdServingsUnset;

  /// No description provided for @settingsHouseholdServingsHint.
  ///
  /// In en, this message translates to:
  /// **'New meals in the planner start at this many people, and their shopping lists scale to match.'**
  String get settingsHouseholdServingsHint;

  /// No description provided for @cookbookUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get cookbookUpdateAvailable;

  /// No description provided for @cookbookUpdateBannerBody.
  ///
  /// In en, this message translates to:
  /// **'The creator changed this cookbook since you downloaded it.'**
  String get cookbookUpdateBannerBody;

  /// No description provided for @cookbookUpdateReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get cookbookUpdateReview;

  /// No description provided for @cookbookUpdateSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Update \"{name}\"'**
  String cookbookUpdateSheetTitle(String name);

  /// No description provided for @cookbookUpdateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking what changed…'**
  String get cookbookUpdateChecking;

  /// No description provided for @cookbookUpdateLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not load the update. Check your connection and try again.'**
  String get cookbookUpdateLoadFailed;

  /// No description provided for @cookbookUpdateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'This cookbook is already up to date.'**
  String get cookbookUpdateUpToDate;

  /// No description provided for @cookbookUpdateNewRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new recipe} other{{count} new recipes}}'**
  String cookbookUpdateNewRecipes(int count);

  /// No description provided for @cookbookUpdateChangedRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 changed recipe} other{{count} changed recipes}}'**
  String cookbookUpdateChangedRecipes(int count);

  /// No description provided for @cookbookUpdateRemovedRecipes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe removed by the creator} other{{count} recipes removed by the creator}}'**
  String cookbookUpdateRemovedRecipes(int count);

  /// No description provided for @cookbookUpdateNewDetails.
  ///
  /// In en, this message translates to:
  /// **'New title or description from the creator'**
  String get cookbookUpdateNewDetails;

  /// No description provided for @cookbookUpdateWillUpdate.
  ///
  /// In en, this message translates to:
  /// **'Updates to the new version'**
  String get cookbookUpdateWillUpdate;

  /// No description provided for @cookbookUpdateYoursDiffers.
  ///
  /// In en, this message translates to:
  /// **'Your copy has changes of its own'**
  String get cookbookUpdateYoursDiffers;

  /// No description provided for @cookbookUpdateKeepMine.
  ///
  /// In en, this message translates to:
  /// **'Keep mine'**
  String get cookbookUpdateKeepMine;

  /// No description provided for @cookbookUpdateUseNew.
  ///
  /// In en, this message translates to:
  /// **'Use the new version'**
  String get cookbookUpdateUseNew;

  /// No description provided for @cookbookUpdateRemovedHint.
  ///
  /// In en, this message translates to:
  /// **'Tick the ones to move to the trash. The rest stay in your cookbook.'**
  String get cookbookUpdateRemovedHint;

  /// No description provided for @cookbookUpdateApply.
  ///
  /// In en, this message translates to:
  /// **'Update cookbook'**
  String get cookbookUpdateApply;

  /// No description provided for @cookbookUpdateSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip this update'**
  String get cookbookUpdateSkip;

  /// No description provided for @cookbookUpdateApplying.
  ///
  /// In en, this message translates to:
  /// **'Updating the cookbook…'**
  String get cookbookUpdateApplying;

  /// No description provided for @cookbookUpdateDone.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" is up to date'**
  String cookbookUpdateDone(String name);

  /// No description provided for @cookbookUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'The update could not be saved. Nothing in your cookbook was changed.'**
  String get cookbookUpdateFailed;

  /// Name of the Today's meals home screen widget and its heading.
  ///
  /// In en, this message translates to:
  /// **'Today\'s meals'**
  String get widgetTodaysMealsTitle;

  /// Today's meals widget when no meal is planned for today.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned today'**
  String get widgetTodaysMealsEmpty;

  /// Today's meals widget description in the system widget picker.
  ///
  /// In en, this message translates to:
  /// **'Today\'s planned meals. Tap one to open its recipe.'**
  String get widgetTodaysMealsDescription;

  /// Name of the Shopping list home screen widget, and its heading when the list has no name.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get widgetShoppingListTitle;

  /// Shopping list widget when nothing is left to buy.
  ///
  /// In en, this message translates to:
  /// **'Your list is empty'**
  String get widgetShoppingListEmpty;

  /// Shopping list widget description in the system widget picker.
  ///
  /// In en, this message translates to:
  /// **'What is left to buy on your shopping list.'**
  String get widgetShoppingListDescription;

  /// Title of the page that ranks recipes by what is in the pantry, and of its Home card.
  ///
  /// In en, this message translates to:
  /// **'What can I make?'**
  String get pantryCookTitle;

  /// No description provided for @pantryCookHomeEmpty.
  ///
  /// In en, this message translates to:
  /// **'Add what\'s in your pantry and see which recipes you can cook'**
  String get pantryCookHomeEmpty;

  /// No description provided for @pantryCookHomeSetUp.
  ///
  /// In en, this message translates to:
  /// **'Add items'**
  String get pantryCookHomeSetUp;

  /// No description provided for @pantryCookHomeOpen.
  ///
  /// In en, this message translates to:
  /// **'See recipes'**
  String get pantryCookHomeOpen;

  /// Home card: how many recipes can be cooked with nothing to buy.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None ready yet} =1{1 ready now} other{{count} ready now}}'**
  String pantryCookHomeReady(int count);

  /// Home card: how many recipes need only one or two things bought.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missing 1 or 2 things} other{{count} missing 1 or 2 things}}'**
  String pantryCookHomeFew(int count);

  /// No description provided for @pantryCookItemsInPantry.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Your pantry is empty} =1{1 item in your pantry} other{{count} items in your pantry}}'**
  String pantryCookItemsInPantry(int count);

  /// No description provided for @pantryCookRecipesUsing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes use them yet} =1{1 recipe uses them} other{{count} recipes use them}}'**
  String pantryCookRecipesUsing(int count);

  /// No description provided for @pantryCookEditPantry.
  ///
  /// In en, this message translates to:
  /// **'Edit pantry'**
  String get pantryCookEditPantry;

  /// No description provided for @pantryCookEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'What\'s in your pantry?'**
  String get pantryCookEmptyTitle;

  /// No description provided for @pantryCookEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add what you have on hand and see which of your recipes you can cook right now, and what is missing for the rest.'**
  String get pantryCookEmptyBody;

  /// No description provided for @pantryCookFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get pantryCookFilterAll;

  /// No description provided for @pantryCookFilterReady.
  ///
  /// In en, this message translates to:
  /// **'Ready now'**
  String get pantryCookFilterReady;

  /// No description provided for @pantryCookFilterFew.
  ///
  /// In en, this message translates to:
  /// **'Missing 1 to 2'**
  String get pantryCookFilterFew;

  /// No description provided for @pantryCookAllCourses.
  ///
  /// In en, this message translates to:
  /// **'All courses'**
  String get pantryCookAllCourses;

  /// No description provided for @pantryCookAllCookbooks.
  ///
  /// In en, this message translates to:
  /// **'All cookbooks'**
  String get pantryCookAllCookbooks;

  /// A cookbook in the What can I make menu: how many of its recipes use something in the pantry, of all its recipes.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total}'**
  String pantryCookCookbookCount(int count, int total);

  /// No description provided for @pantryCookNoResults.
  ///
  /// In en, this message translates to:
  /// **'Nothing uses your pantry yet'**
  String get pantryCookNoResults;

  /// No description provided for @pantryCookNoResultsHint.
  ///
  /// In en, this message translates to:
  /// **'Add a few more things you have to see recipes here.'**
  String get pantryCookNoResultsHint;

  /// No description provided for @pantryCookNoFilterResults.
  ///
  /// In en, this message translates to:
  /// **'No recipes match these filters'**
  String get pantryCookNoFilterResults;

  /// How many of a recipe's ingredients are in the pantry.
  ///
  /// In en, this message translates to:
  /// **'{covered} of {total} in your pantry'**
  String pantryCookCovered(int covered, int total);

  /// Label before the list of ingredients a recipe still needs.
  ///
  /// In en, this message translates to:
  /// **'Missing:'**
  String get pantryCookMissingLabel;

  /// Tooltip on a missing ingredient: tapping it adds it to the pantry.
  ///
  /// In en, this message translates to:
  /// **'Have {item}? Tap to add it to your pantry'**
  String pantryCookHaveIt(String item);

  /// No description provided for @pantryCookMoreMissing.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String pantryCookMoreMissing(int count);

  /// No description provided for @pantryCookAddMissing.
  ///
  /// In en, this message translates to:
  /// **'Add missing'**
  String get pantryCookAddMissing;

  /// No description provided for @pantryCookAddMissingTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add missing to shopping list'**
  String get pantryCookAddMissingTooltip;

  /// No description provided for @pantryCookAddedToPantry.
  ///
  /// In en, this message translates to:
  /// **'Added {item} to your pantry'**
  String pantryCookAddedToPantry(String item);

  /// No description provided for @pantryCookRecentlyBought.
  ///
  /// In en, this message translates to:
  /// **'Recently bought'**
  String get pantryCookRecentlyBought;

  /// No description provided for @pantryCookAddAll.
  ///
  /// In en, this message translates to:
  /// **'Add all'**
  String get pantryCookAddAll;

  /// Section for basics like water, salt and pepper that never count as missing.
  ///
  /// In en, this message translates to:
  /// **'Always have'**
  String get pantryCookAlwaysHave;

  /// No description provided for @pantryCookAlwaysHaveHint.
  ///
  /// In en, this message translates to:
  /// **'Left out of every recipe, so they never show as missing.'**
  String get pantryCookAlwaysHaveHint;

  /// No description provided for @pantryCookAddBasicHint.
  ///
  /// In en, this message translates to:
  /// **'Add a basic'**
  String get pantryCookAddBasicHint;

  /// No description provided for @pantryCookPaletteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recipes you can cook with what you have'**
  String get pantryCookPaletteSubtitle;

  /// No description provided for @pantryCookSeeRecipes.
  ///
  /// In en, this message translates to:
  /// **'See what you can make'**
  String get pantryCookSeeRecipes;

  /// Heading of the dinner suggestions on Home.
  ///
  /// In en, this message translates to:
  /// **'What\'s for dinner?'**
  String get dinnerTitle;

  /// No description provided for @dinnerShowOthers.
  ///
  /// In en, this message translates to:
  /// **'Show others'**
  String get dinnerShowOthers;

  /// No description provided for @dinnerPlannerSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Suggestions'**
  String get dinnerPlannerSuggestions;

  /// No description provided for @dinnerReasonAllInPantry.
  ///
  /// In en, this message translates to:
  /// **'All in your pantry'**
  String get dinnerReasonAllInPantry;

  /// Why a recipe is suggested: a favorite last made this many weeks ago.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{A favorite you haven\'t made in 1 week} other{A favorite you haven\'t made in {weeks} weeks}}'**
  String dinnerReasonFavouriteWeeks(int weeks);

  /// No description provided for @dinnerReasonFavourite.
  ///
  /// In en, this message translates to:
  /// **'One of your favorites'**
  String get dinnerReasonFavourite;

  /// Why a recipe is suggested: only this many ingredients need buying.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Just 1 thing to buy} other{Just {count} things to buy}}'**
  String dinnerReasonMissing(int count);

  /// Why a recipe is suggested: it takes this many minutes in total.
  ///
  /// In en, this message translates to:
  /// **'Quick: {minutes} min'**
  String dinnerReasonQuick(int minutes);

  /// No description provided for @dinnerReasonLastMade.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Last made 1 week ago} other{Last made {weeks} weeks ago}}'**
  String dinnerReasonLastMade(int weeks);

  /// No description provided for @dinnerReasonNotOpened.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{Not opened in 1 week} other{Not opened in {weeks} weeks}}'**
  String dinnerReasonNotOpened(int weeks);

  /// No description provided for @dinnerReasonRated.
  ///
  /// In en, this message translates to:
  /// **'{stars, plural, =1{Rated 1 star} other{Rated {stars} stars}}'**
  String dinnerReasonRated(int stars);

  /// No description provided for @dinnerReasonNew.
  ///
  /// In en, this message translates to:
  /// **'Not tried yet'**
  String get dinnerReasonNew;

  /// No description provided for @dinnerReasonFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'From your cookbooks'**
  String get dinnerReasonFromLibrary;

  /// No description provided for @pantryNowTitle.
  ///
  /// In en, this message translates to:
  /// **'On hand now'**
  String get pantryNowTitle;

  /// No description provided for @pantryNowHint.
  ///
  /// In en, this message translates to:
  /// **'What you have right now. After you shop, clear these and add what you bought.'**
  String get pantryNowHint;

  /// No description provided for @pantryClearNow.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get pantryClearNow;

  /// No description provided for @pantryClearNowTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear everything on hand?'**
  String get pantryClearNowTitle;

  /// No description provided for @pantryClearNowMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This removes 1 item. Your Always have list stays.} other{This removes {count} items. Your Always have list stays.}}'**
  String pantryClearNowMessage(int count);

  /// No description provided for @pantryAddedAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Added today} =1{Added yesterday} other{Added {count} days ago}}'**
  String pantryAddedAgo(int count);

  /// No description provided for @pantryAddedWeeksAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 week ago} other{Added {count} weeks ago}}'**
  String pantryAddedWeeksAgo(int count);

  /// No description provided for @pantryFrozenAgo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Frozen today} =1{Frozen yesterday} other{Frozen {count} days ago}}'**
  String pantryFrozenAgo(int count);

  /// No description provided for @pantryFrozenWeeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Frozen 1 week ago} other{Frozen {count} weeks ago}}'**
  String pantryFrozenWeeks(int count);

  /// No description provided for @pantryMoveToFreezer.
  ///
  /// In en, this message translates to:
  /// **'Put in the freezer'**
  String get pantryMoveToFreezer;

  /// No description provided for @pantryTakeOutOfFreezer.
  ///
  /// In en, this message translates to:
  /// **'Take out of the freezer'**
  String get pantryTakeOutOfFreezer;

  /// No description provided for @pantryMakeAlwaysHave.
  ///
  /// In en, this message translates to:
  /// **'Move to Always have'**
  String get pantryMakeAlwaysHave;

  /// No description provided for @pantryMovedToAlwaysHave.
  ///
  /// In en, this message translates to:
  /// **'Moved {item} to Always have'**
  String pantryMovedToAlwaysHave(String item);

  /// No description provided for @pantryFreezerSection.
  ///
  /// In en, this message translates to:
  /// **'Freezer'**
  String get pantryFreezerSection;

  /// No description provided for @pantryStillHaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Still have these?'**
  String get pantryStillHaveTitle;

  /// No description provided for @pantryStillHaveHint.
  ///
  /// In en, this message translates to:
  /// **'These have probably been used up or gone off. Keep what you still have.'**
  String get pantryStillHaveHint;

  /// No description provided for @pantryKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get pantryKeep;

  /// No description provided for @pantryRemoveThese.
  ///
  /// In en, this message translates to:
  /// **'Remove these'**
  String get pantryRemoveThese;

  /// No description provided for @pantryItemsToCheck.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item to check} other{{count} items to check}}'**
  String pantryItemsToCheck(int count);

  /// No description provided for @pantryCommonButton.
  ///
  /// In en, this message translates to:
  /// **'Add common ingredients'**
  String get pantryCommonButton;

  /// No description provided for @pantryCommonTitle.
  ///
  /// In en, this message translates to:
  /// **'Common ingredients'**
  String get pantryCommonTitle;

  /// No description provided for @pantryCommonHint.
  ///
  /// In en, this message translates to:
  /// **'Tick what you keep in your kitchen, then add them all at once.'**
  String get pantryCommonHint;

  /// No description provided for @pantryCommonAlwaysHint.
  ///
  /// In en, this message translates to:
  /// **'Always have: never counted as missing. Best for flour, spices and oils.'**
  String get pantryCommonAlwaysHint;

  /// No description provided for @pantryCommonNowHint.
  ///
  /// In en, this message translates to:
  /// **'On hand now: counted until you use them up. Best for fresh food.'**
  String get pantryCommonNowHint;

  /// No description provided for @pantryCommonSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all'**
  String get pantryCommonSelectAll;

  /// No description provided for @pantryCommonSelectNone.
  ///
  /// In en, this message translates to:
  /// **'Select none'**
  String get pantryCommonSelectNone;

  /// No description provided for @pantryCommonAddCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Add} =1{Add 1 ingredient} other{Add {count} ingredients}}'**
  String pantryCommonAddCount(int count);

  /// No description provided for @pantryCommonAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 ingredient} other{Added {count} ingredients}}'**
  String pantryCommonAdded(int count);

  /// No description provided for @pantryPackBaking.
  ///
  /// In en, this message translates to:
  /// **'Flour and baking'**
  String get pantryPackBaking;

  /// No description provided for @pantryPackSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices and seasonings'**
  String get pantryPackSpices;

  /// No description provided for @pantryPackHerbs.
  ///
  /// In en, this message translates to:
  /// **'Dried herbs'**
  String get pantryPackHerbs;

  /// No description provided for @pantryPackOils.
  ///
  /// In en, this message translates to:
  /// **'Oils and vinegars'**
  String get pantryPackOils;

  /// No description provided for @pantryPackSauces.
  ///
  /// In en, this message translates to:
  /// **'Sauces and condiments'**
  String get pantryPackSauces;

  /// No description provided for @pantryPackGrains.
  ///
  /// In en, this message translates to:
  /// **'Rice, grains and pasta'**
  String get pantryPackGrains;

  /// No description provided for @pantryPackCanned.
  ///
  /// In en, this message translates to:
  /// **'Cans and broths'**
  String get pantryPackCanned;

  /// No description provided for @pantryPackFridge.
  ///
  /// In en, this message translates to:
  /// **'Fridge basics'**
  String get pantryPackFridge;

  /// No description provided for @pantryPackFresh.
  ///
  /// In en, this message translates to:
  /// **'Fresh basics'**
  String get pantryPackFresh;

  /// No description provided for @pantryMoveToNow.
  ///
  /// In en, this message translates to:
  /// **'Move to On hand now'**
  String get pantryMoveToNow;

  /// No description provided for @moreKitchen.
  ///
  /// In en, this message translates to:
  /// **'Kitchen'**
  String get moreKitchen;

  /// No description provided for @moreMyPantrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'What you have on hand and always keep'**
  String get moreMyPantrySubtitle;

  /// No description provided for @faqPantryTitle.
  ///
  /// In en, this message translates to:
  /// **'How to use your pantry'**
  String get faqPantryTitle;

  /// No description provided for @faqPantrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep track of what you have and see what you can cook'**
  String get faqPantrySubtitle;

  /// No description provided for @faqPantryStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open your pantry'**
  String get faqPantryStep1Title;

  /// No description provided for @faqPantryStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap More at the bottom of the screen, then My Pantry. What can I make? is right above it, and on the Home screen too.'**
  String get faqPantryStep1Desc;

  /// No description provided for @faqPantryStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Add what you have'**
  String get faqPantryStep2Title;

  /// No description provided for @faqPantryStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Type what you have and tap the tick. Add several at once with commas, like eggs, milk, butter.'**
  String get faqPantryStep2Desc;

  /// No description provided for @faqPantryStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Add common ingredients'**
  String get faqPantryStep3Title;

  /// No description provided for @faqPantryStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Add common ingredients and tick what you keep, or tap Select all for a whole group. Pick Always have for things you rarely run out of, like flour and spices, or On hand now for fresh food.'**
  String get faqPantryStep3Desc;

  /// No description provided for @faqPantryStep4Title.
  ///
  /// In en, this message translates to:
  /// **'On hand now and Always have'**
  String get faqPantryStep4Title;

  /// No description provided for @faqPantryStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'On hand now is what you have this week, with the day you added it. Tap the pin to move an item to Always have, or the snowflake when it goes in the freezer.'**
  String get faqPantryStep4Desc;

  /// No description provided for @faqPantryStep4Tip.
  ///
  /// In en, this message translates to:
  /// **'Always have items never count as missing, so recipes that use them can still be ready to cook.'**
  String get faqPantryStep4Tip;

  /// No description provided for @faqPantryStep5Title.
  ///
  /// In en, this message translates to:
  /// **'After you shop'**
  String get faqPantryStep5Title;

  /// No description provided for @faqPantryStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Clear all and answer Yes, then add what you bought. Your Always have list stays as it is.'**
  String get faqPantryStep5Desc;

  /// No description provided for @faqPantryStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Still have these?'**
  String get faqPantryStep6Title;

  /// No description provided for @faqPantryStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'After a while the app asks about fresh food: about 3 days for meat, a week for most vegetables. Tap Keep if you still have it, or remove it. Frozen food lasts about 6 months.'**
  String get faqPantryStep6Desc;

  /// No description provided for @faqPantryStep7Title.
  ///
  /// In en, this message translates to:
  /// **'See what you can make'**
  String get faqPantryStep7Title;

  /// No description provided for @faqPantryStep7Desc.
  ///
  /// In en, this message translates to:
  /// **'What can I make? shows your recipes with the ones you can cook right now first. Tap Add missing to put what you need on your shopping list.'**
  String get faqPantryStep7Desc;

  /// No description provided for @faqPantryQTitle.
  ///
  /// In en, this message translates to:
  /// **'What is the difference between On hand now and Always have?'**
  String get faqPantryQTitle;

  /// No description provided for @faqPantryQSubtitle.
  ///
  /// In en, this message translates to:
  /// **'The two lists in your pantry'**
  String get faqPantryQSubtitle;

  /// No description provided for @faqPantryQAnswer.
  ///
  /// In en, this message translates to:
  /// **'On hand now is food you use up, like milk, eggs and meat. The app asks about it after a while, and you can clear it all after a shopping trip. Always have is for things you rarely run out of, like salt, flour, spices and oil. They are never counted as missing and never cleared.'**
  String get faqPantryQAnswer;

  /// No description provided for @pantryHowItWorks.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get pantryHowItWorks;

  /// No description provided for @shoppingPutAway.
  ///
  /// In en, this message translates to:
  /// **'Put away'**
  String get shoppingPutAway;

  /// No description provided for @shoppingPutAwayDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Put 1 item in your pantry} other{Put {count} items in your pantry}}'**
  String shoppingPutAwayDone(int count);

  /// No description provided for @shoppingPutAwayClear.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get shoppingPutAwayClear;

  /// No description provided for @shoppingPutAwayNothing.
  ///
  /// In en, this message translates to:
  /// **'Nothing ticked goes in a pantry'**
  String get shoppingPutAwayNothing;

  /// No description provided for @guidesTipTitle.
  ///
  /// In en, this message translates to:
  /// **'New here?'**
  String get guidesTipTitle;

  /// No description provided for @guidesTipBody.
  ///
  /// In en, this message translates to:
  /// **'Short guides with pictures show how everything works.'**
  String get guidesTipBody;

  /// No description provided for @guidesTipOpen.
  ///
  /// In en, this message translates to:
  /// **'See the guides'**
  String get guidesTipOpen;

  /// No description provided for @faqPlanTitle.
  ///
  /// In en, this message translates to:
  /// **'How to plan your week and shop'**
  String get faqPlanTitle;

  /// No description provided for @faqPlanSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Plan meals, make the shopping list, put the food away'**
  String get faqPlanSubtitle;

  /// No description provided for @faqPlanStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open the Planner'**
  String get faqPlanStep1Title;

  /// No description provided for @faqPlanStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Planner at the bottom. Pick a day at the top, then tap Add meal.'**
  String get faqPlanStep1Desc;

  /// No description provided for @faqPlanStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Choose the meal and the people'**
  String get faqPlanStep2Title;

  /// No description provided for @faqPlanStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Pick Breakfast, Lunch or Dinner and set how many people you are cooking for, then tap a recipe. The shopping list follows the number of people.'**
  String get faqPlanStep2Desc;

  /// No description provided for @faqPlanStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Your week at a glance'**
  String get faqPlanStep3Title;

  /// No description provided for @faqPlanStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Planned meals show on their day with the number of servings. Tap one to open the recipe.'**
  String get faqPlanStep3Desc;

  /// No description provided for @faqPlanStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Make the shopping list'**
  String get faqPlanStep4Title;

  /// No description provided for @faqPlanStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Groceries. Everything the recipes need is listed, and what is already in your pantry is left unticked. Tap Review & Add.'**
  String get faqPlanStep4Desc;

  /// No description provided for @faqPlanStep4Tip.
  ///
  /// In en, this message translates to:
  /// **'Keep your pantry up to date and the shopping list gets shorter on its own.'**
  String get faqPlanStep4Tip;

  /// No description provided for @faqPlanStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Shop'**
  String get faqPlanStep5Title;

  /// No description provided for @faqPlanStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'The list is sorted by aisle. Tap the circle next to an item when it is in your cart.'**
  String get faqPlanStep5Desc;

  /// No description provided for @faqPlanStep6Title.
  ///
  /// In en, this message translates to:
  /// **'Put it away'**
  String get faqPlanStep6Title;

  /// No description provided for @faqPlanStep6Desc.
  ///
  /// In en, this message translates to:
  /// **'Back home, tap Put away above the ticked items. The food goes into your pantry, dated today.'**
  String get faqPlanStep6Desc;

  /// No description provided for @faqPlanStep7Title.
  ///
  /// In en, this message translates to:
  /// **'Clear the list'**
  String get faqPlanStep7Title;

  /// No description provided for @faqPlanStep7Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Remove from list on the message to clear the ticked items, or Delete checked later.'**
  String get faqPlanStep7Desc;

  /// No description provided for @faqCommTitle.
  ///
  /// In en, this message translates to:
  /// **'How to get cookbooks from the community'**
  String get faqCommTitle;

  /// No description provided for @faqCommSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Download free cookbooks and share your own'**
  String get faqCommSubtitle;

  /// No description provided for @faqCommStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open Community'**
  String get faqCommStep1Title;

  /// No description provided for @faqCommStep1Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Community at the bottom, then Cookbooks to see whole cookbooks instead of single recipes.'**
  String get faqCommStep1Desc;

  /// No description provided for @faqCommStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Download a cookbook'**
  String get faqCommStep2Title;

  /// No description provided for @faqCommStep2Desc.
  ///
  /// In en, this message translates to:
  /// **'Open a cookbook and tap Download all. Tap Select Individual Recipes if you only want some.'**
  String get faqCommStep2Desc;

  /// No description provided for @faqCommStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'When the author improves a cookbook you downloaded, the app offers the new version and keeps your own changes.'**
  String get faqCommStep2Tip;

  /// No description provided for @faqCommStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Choose where it goes'**
  String get faqCommStep3Title;

  /// No description provided for @faqCommStep3Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap the arrow next to Download all to save it as a New Cookbook or add it to an Existing Cookbook.'**
  String get faqCommStep3Desc;

  /// No description provided for @faqCommStep4Title.
  ///
  /// In en, this message translates to:
  /// **'Look before you download'**
  String get faqCommStep4Title;

  /// No description provided for @faqCommStep4Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap a recipe for a quick look, or View Full Recipe to see all of it.'**
  String get faqCommStep4Desc;

  /// No description provided for @faqCommStep5Title.
  ///
  /// In en, this message translates to:
  /// **'Share your own'**
  String get faqCommStep5Title;

  /// No description provided for @faqCommStep5Desc.
  ///
  /// In en, this message translates to:
  /// **'Tap Publish to share one of your cookbooks or recipes with everyone. You need to be signed in.'**
  String get faqCommStep5Desc;

  /// No description provided for @bulkNutritionAction.
  ///
  /// In en, this message translates to:
  /// **'Calculate nutrition'**
  String get bulkNutritionAction;

  /// No description provided for @bulkNutritionCookbookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in nutrition for the recipes in this cookbook'**
  String get bulkNutritionCookbookSubtitle;

  /// No description provided for @bulkNutritionAllCookbooks.
  ///
  /// In en, this message translates to:
  /// **'All your cookbooks'**
  String get bulkNutritionAllCookbooks;

  /// No description provided for @bulkNutritionLibraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculate nutrition for all recipes'**
  String get bulkNutritionLibraryTitle;

  /// No description provided for @bulkNutritionLibrarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in nutrition across all your cookbooks'**
  String get bulkNutritionLibrarySubtitle;

  /// No description provided for @bulkNutritionMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe has no nutrition yet} other{{count} recipes have no nutrition yet}}'**
  String bulkNutritionMissing(int count);

  /// No description provided for @bulkNutritionExisting.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe already has nutrition} other{{count} recipes already have nutrition}}'**
  String bulkNutritionExisting(int count);

  /// No description provided for @bulkNutritionEntered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of them was entered by hand or came with the recipe} other{{count} of them were entered by hand or came with the recipe}}'**
  String bulkNutritionEntered(int count);

  /// No description provided for @bulkNutritionNoRecipes.
  ///
  /// In en, this message translates to:
  /// **'There are no recipes to calculate.'**
  String get bulkNutritionNoRecipes;

  /// No description provided for @bulkNutritionOnlyMissing.
  ///
  /// In en, this message translates to:
  /// **'Only recipes without nutrition'**
  String get bulkNutritionOnlyMissing;

  /// No description provided for @bulkNutritionOnlyMissingHint.
  ///
  /// In en, this message translates to:
  /// **'Nutrition that is already there stays as it is.'**
  String get bulkNutritionOnlyMissingHint;

  /// No description provided for @bulkNutritionAll.
  ///
  /// In en, this message translates to:
  /// **'All recipes'**
  String get bulkNutritionAll;

  /// No description provided for @bulkNutritionAllHint.
  ///
  /// In en, this message translates to:
  /// **'Calculates every recipe again and replaces its nutrition, also values entered by hand.'**
  String get bulkNutritionAllHint;

  /// No description provided for @bulkNutritionProgress.
  ///
  /// In en, this message translates to:
  /// **'Calculating recipe {current} of {total}'**
  String bulkNutritionProgress(int current, int total);

  /// No description provided for @bulkNutritionStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get bulkNutritionStop;

  /// No description provided for @bulkNutritionStopped.
  ///
  /// In en, this message translates to:
  /// **'Stopped. The recipes calculated so far are saved.'**
  String get bulkNutritionStopped;

  /// No description provided for @bulkNutritionCalculatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe calculated} other{{count} recipes calculated}}'**
  String bulkNutritionCalculatedCount(int count);

  /// No description provided for @bulkNutritionSkippedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe skipped} other{{count} recipes skipped}}'**
  String bulkNutritionSkippedCount(int count);

  /// No description provided for @bulkNutritionExternalCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Includes 1 sub-recipe from another cookbook} other{Includes {count} sub-recipes from other cookbooks}}'**
  String bulkNutritionExternalCount(int count);

  /// No description provided for @bulkNutritionLowMatchCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe matched less than 70% of its ingredients} other{{count} recipes matched less than 70% of their ingredients}}'**
  String bulkNutritionLowMatchCount(int count);

  /// No description provided for @bulkNutritionNotCalculatedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe could not be calculated} other{{count} recipes could not be calculated}}'**
  String bulkNutritionNotCalculatedCount(int count);

  /// No description provided for @bulkNutritionNoIngredients.
  ///
  /// In en, this message translates to:
  /// **'No ingredients'**
  String get bulkNutritionNoIngredients;

  /// No description provided for @bulkNutritionNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No ingredient was recognized'**
  String get bulkNutritionNoMatch;

  /// Shown after the first Android back press on Home; a second press within two seconds closes the app.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit'**
  String get pressBackAgainToExit;

  /// Quick date pick in Add to meal plan on a Saturday or Sunday: next week's Saturday.
  ///
  /// In en, this message translates to:
  /// **'Next weekend'**
  String get mealPlanNextWeekend;

  /// Under "Also add to meal plan" when the recipe is already planned. The placeholder is a day (Today, Tomorrow, Sat, Nov 14), or recipe names each with their day.
  ///
  /// In en, this message translates to:
  /// **'Already in your meal plan: {when}'**
  String shoppingAlreadyPlanned(String when);

  /// Button in the Community recipe preview that opens the whole recipe.
  ///
  /// In en, this message translates to:
  /// **'View full recipe'**
  String get communityPreviewViewFullRecipe;

  /// A span of days in the planner, both ends included: under the week's title, and under Add week to shopping list and Clear this week. The placeholders are short dates such as Nov 10.
  ///
  /// In en, this message translates to:
  /// **'{start} to {end}'**
  String plannerDateRange(String start, String end);

  /// Body of the Clear this week? dialog in the planner. The placeholders are the first and last day of the week, short dates such as Nov 10.
  ///
  /// In en, this message translates to:
  /// **'This will remove all meals planned from {start} to {end}. This cannot be undone.'**
  String clearWeekRangeWarning(String start, String end);

  /// Delete list dialog for a shopping list shared with other people. The placeholder is how many people it is shared with.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{This list is shared with 1 person. Deleting it stops syncing for everyone.} other{This list is shared with {count} people. Deleting it stops syncing for everyone.}}'**
  String shoppingDeleteSharedListConfirm(int count);

  /// Under a recipe in What can I make?: the pantry items it uses, separated by commas.
  ///
  /// In en, this message translates to:
  /// **'From your pantry: {items}'**
  String pantryCookFromPantry(String items);

  /// One line of the tooltip on From your pantry in What can I make?: a recipe's ingredient and the pantry item that covers it.
  ///
  /// In en, this message translates to:
  /// **'{ingredient}: {items}'**
  String pantryCookLineFrom(String ingredient, String items);

  /// Tooltip of the stop button on a running timer in cooking mode.
  ///
  /// In en, this message translates to:
  /// **'Stop timer'**
  String get cookingStopTimer;

  /// Tooltip of a one-tap timer under a cooking mode step, for a time the step names. The placeholder is the time, such as 10 min.
  ///
  /// In en, this message translates to:
  /// **'Start a {duration} timer'**
  String cookingStartTimerFor(String duration);

  /// A length of time under a minute, as a cooking mode timer shows it.
  ///
  /// In en, this message translates to:
  /// **'{count} sec'**
  String durationSeconds(int count);

  /// No description provided for @notifChannelCookingTimers.
  ///
  /// In en, this message translates to:
  /// **'Cooking timers'**
  String get notifChannelCookingTimers;

  /// No description provided for @notifChannelCookingTimersDesc.
  ///
  /// In en, this message translates to:
  /// **'When a timer in cooking mode finishes'**
  String get notifChannelCookingTimersDesc;

  /// Snackbar on a creator's profile when following or unfollowing did not go through.
  ///
  /// In en, this message translates to:
  /// **'Could not change who you follow. Check your connection and try again.'**
  String get communityFollowFailed;

  /// On the publish screen once published: some photos were in a format the device cannot read (HEIC or AVIF) and were left out. The recipe titles follow in a list.
  ///
  /// In en, this message translates to:
  /// **'Some photos are in a format this device cannot read (such as HEIC), so they were left out of:'**
  String get communityPublishPhotosUnsupported;

  /// Switch on the Community publish screen: also publish the notes the person wrote on their recipes. Off by default.
  ///
  /// In en, this message translates to:
  /// **'Include my notes'**
  String get communityPublishIncludeNotes;

  /// Under the "Include my notes" switch on the publish screen.
  ///
  /// In en, this message translates to:
  /// **'Publish the notes you wrote on each recipe. Your own star ratings are never published.'**
  String get communityPublishIncludeNotesSubtitle;

  /// Body of the confirmation before Update all in My publications. Each publication is updated with the photo and notes choices it was published with.
  ///
  /// In en, this message translates to:
  /// **'Each one gets the recipes from its cookbook on this device. Photos go only to the ones published with photos, and your notes only where you chose to include them. Ratings and downloads are kept.'**
  String get publicationsUpdateAllConfirmBody;

  /// Snackbar after updating a published cookbook from the publish screen: the recipes went in but the edited title, description or tags did not.
  ///
  /// In en, this message translates to:
  /// **'The recipes were updated, but the new title, description or tags were not saved. Try again from My publications.'**
  String get communityRepublishDetailsNotSaved;

  /// On the publish screen when updating a publication whose title, description and tags could not be loaded: those fields are locked and kept as they are.
  ///
  /// In en, this message translates to:
  /// **'The publication\'s title, description and tags could not be loaded, so they stay as they are. The recipes are still updated.'**
  String get communityRepublishDetailsUnavailable;

  /// Error when saving a Community or shared recipe into a cookbook did not work (for example offline).
  ///
  /// In en, this message translates to:
  /// **'Could not save the recipe. Check your connection and try again.'**
  String get communitySaveRecipeFailed;

  /// A Community recipe that was removed, unpublished or put under review since it was shown.
  ///
  /// In en, this message translates to:
  /// **'This recipe is no longer available in the Community.'**
  String get communityRecipeNoLongerAvailable;

  /// Shown with a Retry button when a Community page (feed, cookbook, recipe, My publications) could not load.
  ///
  /// In en, this message translates to:
  /// **'Could not load this. Check your connection and try again.'**
  String get communityLoadFailed;

  /// In the update sheet of a downloaded Community cookbook whose publication was unpublished, removed or put under review.
  ///
  /// In en, this message translates to:
  /// **'This cookbook is no longer available in the Community, so there is nothing to update from. Your copy stays as it is.'**
  String get cookbookUpdateSourceGone;

  /// Saving picked recipes of a Community cookbook found that the creator changed it since it was shown; it is reloaded so the person can pick again.
  ///
  /// In en, this message translates to:
  /// **'The creator just changed this cookbook. Check your selection and try again.'**
  String get communityDownloadSelectionChanged;

  /// Error when a report of Community content did not go through (the person is signed in).
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Check your connection and try again.'**
  String get communityReportFailed;

  /// After a one-time share link was made: some photos were left out because they took too long to upload.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{The link leaves out 1 photo that took too long to upload.} other{The link leaves out {count} photos that took too long to upload.}}'**
  String shareLinkPhotosLeftOut(int count);

  /// Title of the dialog when a recipe share link could not be made.
  ///
  /// In en, this message translates to:
  /// **'Could not create the link'**
  String get shareLinkFailedTitle;

  /// Body of the dialog when a recipe share link could not be made; the buttons are Retry and Share as text.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again, or share the recipe as text instead.'**
  String get shareLinkFailedBody;

  /// Button in the dialog when a share link could not be made: share the recipe as text instead.
  ///
  /// In en, this message translates to:
  /// **'Share as text'**
  String get shareLinkShareAsText;

  /// Error when a cookbook is too large to send as a one-time share link.
  ///
  /// In en, this message translates to:
  /// **'This cookbook is too big for a one-time link. Share its recipes one at a time, or post the cookbook to the Community.'**
  String get shareCookbookTooLarge;

  /// Nutrition sheet, in brackets after an ingredient whose food was found but whose amount or unit could not be turned into grams, so it adds nothing yet.
  ///
  /// In en, this message translates to:
  /// **'check the amount'**
  String get nutriSheetAmountNotWeighed;

  /// Nutrition sheet, the status of an ingredient whose nutrition lookup failed with an error.
  ///
  /// In en, this message translates to:
  /// **'Could not be looked up'**
  String get nutriSheetLookupFailed;

  /// Import > File: the picked file holds nothing.
  ///
  /// In en, this message translates to:
  /// **'This file is empty.'**
  String get fileImportEmpty;

  /// Import > File: a photo, a video, a Word document or another kind of file the app does not read.
  ///
  /// In en, this message translates to:
  /// **'This file type is not supported.'**
  String get fileImportUnsupported;

  /// Import > File: a file with a recipe extension that holds something other than text.
  ///
  /// In en, this message translates to:
  /// **'This file is damaged or is not a text file.'**
  String get fileImportNotText;

  /// Import > File: an RTF document.
  ///
  /// In en, this message translates to:
  /// **'There is no text in this document. Save the recipe as plain text and retry.'**
  String get fileImportRichText;

  /// Import > File: XML that is none of the recipe exports the app reads.
  ///
  /// In en, this message translates to:
  /// **'This XML file is not a recipe export the app can read.'**
  String get fileImportUnknownXml;

  /// Import > File: a ZIP file that does not open.
  ///
  /// In en, this message translates to:
  /// **'This ZIP file is damaged or incomplete. Export it again and retry.'**
  String get fileImportDamagedZip;

  /// Import > File: a backup of this app found where single recipes were expected.
  ///
  /// In en, this message translates to:
  /// **'This is a Recipe Spellbook backup. Restore it from Settings, Import Data.'**
  String get fileImportOwnBackup;

  /// Import > File: an export of another recipe app that is damaged or cut short.
  ///
  /// In en, this message translates to:
  /// **'This {app} file is damaged or incomplete. Export it again and retry.'**
  String fileImportDamaged(String app);

  /// Import > File: an archive with the name of another app's export that holds none of its recipes.
  ///
  /// In en, this message translates to:
  /// **'This file does not contain any {app} recipes.'**
  String fileImportNoRecipes(String app);

  /// Import > File: an archive that unpacks to far more than any recipe export (a zip bomb, or an entry of gigabytes).
  ///
  /// In en, this message translates to:
  /// **'This file unpacks to more than the app can read at once. Export fewer recipes at a time and retry.'**
  String get fileImportTooLarge;

  /// Title of a recipe read from a PDF of several recipes whose own title could not be read: the PDF's file name and the recipe's place in it.
  ///
  /// In en, this message translates to:
  /// **'{name}, recipe {number}'**
  String importPdfRecipeNumbered(String name, int number);

  /// AI import: Preview was tapped with nothing pasted.
  ///
  /// In en, this message translates to:
  /// **'Paste or load the AI response first.'**
  String get aiImportPasteFirst;

  /// AI import: several recipes were imported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} recipe imported successfully!} other{{count} recipes imported successfully!}}'**
  String aiImportedCount(int count);

  /// AI import: a problem in one recipe of the pasted answer, counted from 1.
  ///
  /// In en, this message translates to:
  /// **'Recipe {number}: {problem}'**
  String aiImportErrInRecipe(int number, String problem);

  /// AI import: the pasted answer holds no recipe.
  ///
  /// In en, this message translates to:
  /// **'No recipes found. The answer needs at least one recipe.'**
  String get aiImportErrNoRecipes;

  /// AI import: the pasted text cannot be read as JSON.
  ///
  /// In en, this message translates to:
  /// **'This is not valid recipe JSON. Check that the whole answer was copied.'**
  String get aiImportErrInvalidJson;

  /// AI import: the pasted JSON ends before a bracket is closed.
  ///
  /// In en, this message translates to:
  /// **'A bracket is opened and never closed. The answer may have been cut off.'**
  String get aiImportErrCutOff;

  /// AI import: a recipe field name stands outside any recipe object in the pasted JSON.
  ///
  /// In en, this message translates to:
  /// **'\"{field}\" stands outside the brackets of a recipe. A bracket or a quote may be missing, or it is a remark to take out.'**
  String aiImportErrOutsideBrackets(String field);

  /// AI import: the answer holds several JSON blocks and one meant as a recipe cannot be read.
  ///
  /// In en, this message translates to:
  /// **'Block {block} of {count} could not be read. A bracket or a quote may be missing.'**
  String aiImportErrBlockUnreadable(int block, int count);

  /// AI import: a recipe without a title. The field name stays in English.
  ///
  /// In en, this message translates to:
  /// **'The \"title\" field is missing.'**
  String get aiImportErrMissingTitle;

  /// AI import: a recipe without an ingredients list. The field name stays in English.
  ///
  /// In en, this message translates to:
  /// **'The \"ingredients\" list is missing.'**
  String get aiImportErrMissingIngredients;

  /// AI import: a recipe with an empty ingredients list.
  ///
  /// In en, this message translates to:
  /// **'The \"ingredients\" list is empty. A recipe needs at least one ingredient.'**
  String get aiImportErrNoIngredients;

  /// AI import: an ingredient entry that is not a JSON object.
  ///
  /// In en, this message translates to:
  /// **'Ingredient {number} is not a valid object.'**
  String aiImportErrIngredientInvalid(int number);

  /// AI import: an ingredient without a name. The field name stays in English.
  ///
  /// In en, this message translates to:
  /// **'Ingredient {number} has no \"name\".'**
  String aiImportErrIngredientNoName(int number);

  /// AI import: a recipe without a steps list. The field name stays in English.
  ///
  /// In en, this message translates to:
  /// **'The \"steps\" list is missing.'**
  String get aiImportErrMissingSteps;

  /// AI import: a recipe with an empty steps list.
  ///
  /// In en, this message translates to:
  /// **'The \"steps\" list is empty. A recipe needs at least one step.'**
  String get aiImportErrNoSteps;

  /// AI import: a step entry that is not a JSON object.
  ///
  /// In en, this message translates to:
  /// **'Step {number} is not a valid object.'**
  String aiImportErrStepInvalid(int number);

  /// AI import: a step without its instruction text. The field name stays in English.
  ///
  /// In en, this message translates to:
  /// **'Step {number} has no \"instruction\".'**
  String aiImportErrStepNoInstruction(int number);

  /// Barcode scan result: where the product data comes from.
  ///
  /// In en, this message translates to:
  /// **'Data from Open Food Facts (community-sourced)'**
  String get barcodeDataSource;

  /// Barcode scan result, after the data source: when the product record was last changed, a month and a year.
  ///
  /// In en, this message translates to:
  /// **'updated {date}'**
  String barcodeDataUpdated(String date);

  /// Barcode scan result: the product record has few fields filled in.
  ///
  /// In en, this message translates to:
  /// **'This record looks incomplete. Some details may be missing or out of date.'**
  String get barcodeRecordIncomplete;

  /// Import guides: tag on the guides of the most used apps.
  ///
  /// In en, this message translates to:
  /// **'POPULAR'**
  String get importGuidePopularTag;

  /// Import guides: title of the step that picks the exported file in this app.
  ///
  /// In en, this message translates to:
  /// **'Open in Recipe Spellbook'**
  String get importGuideOpenInApp;

  /// Import guides: title of the last step.
  ///
  /// In en, this message translates to:
  /// **'Review & Import'**
  String get importGuideReviewImport;

  /// Import guides: title of the step that exports from the other app.
  ///
  /// In en, this message translates to:
  /// **'Export Recipes'**
  String get importGuideExportRecipes;

  /// Import guides: title of the first step, with the other app's name.
  ///
  /// In en, this message translates to:
  /// **'Open {app}'**
  String importGuideOpenApp(String app);

  /// Import guides: step title, with a file format such as ZIP or CSV.
  ///
  /// In en, this message translates to:
  /// **'Export as {format}'**
  String importGuideExportAs(String format);

  /// Import guides: step title, with a website.
  ///
  /// In en, this message translates to:
  /// **'Go to {site}'**
  String importGuideGoToSite(String site);

  /// Import guides: how to pick the exported file in this app. 'File' is the button of the add recipe sheet.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Spellbook, tap +, choose \"Import a file\", and select the {file} file.'**
  String importGuidePickFile(String file);

  /// Import guides: first step for an app whose export is in its settings.
  ///
  /// In en, this message translates to:
  /// **'Open {app} and go to Settings.'**
  String importGuideOpenSettings(String app);

  /// Import guides: first step for a self-hosted recipe manager.
  ///
  /// In en, this message translates to:
  /// **'Log in to your {app} instance on a computer.'**
  String importGuideLogIn(String app);

  /// No description provided for @importGuidePaprikaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import all recipes from Paprika 3 with photos'**
  String get importGuidePaprikaSubtitle;

  /// No description provided for @importGuidePaprikaStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Paprika 3 on your device. Go to Settings or the File menu.'**
  String get importGuidePaprikaStep1;

  /// No description provided for @importGuidePaprikaStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Export All Recipes'**
  String get importGuidePaprikaStep2Title;

  /// No description provided for @importGuidePaprikaStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Export\" and choose \"Paprika Export Format\" (.paprikarecipes). This creates a file with all your recipes and photos.'**
  String get importGuidePaprikaStep2;

  /// No description provided for @importGuidePaprikaStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'On iOS/Android: Settings > Export. On Desktop: File > Export.'**
  String get importGuidePaprikaStep2Tip;

  /// No description provided for @importGuidePaprikaStep4.
  ///
  /// In en, this message translates to:
  /// **'Preview your recipes, deselect any you don\'t want, then tap Import. Photos will be included automatically.'**
  String get importGuidePaprikaStep4;

  /// No description provided for @importGuideMelaSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import recipes from Mela recipe manager'**
  String get importGuideMelaSubtitle;

  /// No description provided for @importGuideMelaStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Export\" and choose to export all recipes. This creates a .melarecipes file.'**
  String get importGuideMelaStep2;

  /// No description provided for @importGuideMelaStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'You can also share individual recipes as .melarecipe files.'**
  String get importGuideMelaStep2Tip;

  /// No description provided for @importGuideMelaStep4.
  ///
  /// In en, this message translates to:
  /// **'Preview and import your recipes. Categories will be converted to tags.'**
  String get importGuideMelaStep4;

  /// No description provided for @importGuideCroutonSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import recipes from Crouton app'**
  String get importGuideCroutonSubtitle;

  /// No description provided for @importGuideCroutonStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Export Data'**
  String get importGuideCroutonStep2Title;

  /// No description provided for @importGuideCroutonStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap \"Export\" to create a .crumb file with all your recipes.'**
  String get importGuideCroutonStep2;

  /// No description provided for @importGuideCroutonStep4.
  ///
  /// In en, this message translates to:
  /// **'Preview your recipes and import them. Ingredient sections are preserved.'**
  String get importGuideCroutonStep4;

  /// No description provided for @importGuideRecipeKeeperSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Recipe Keeper (ZIP or HTML)'**
  String get importGuideRecipeKeeperSubtitle;

  /// No description provided for @importGuideRecipeKeeperStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Keeper and go to Settings > Export.'**
  String get importGuideRecipeKeeperStep1;

  /// No description provided for @importGuideRecipeKeeperStep2.
  ///
  /// In en, this message translates to:
  /// **'Choose \"Export as ZIP\" or \"Export as HTML\". The ZIP format includes photos.'**
  String get importGuideRecipeKeeperStep2;

  /// No description provided for @importGuideRecipeKeeperStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'ZIP export is recommended. It includes all your recipe photos.'**
  String get importGuideRecipeKeeperStep2Tip;

  /// No description provided for @importGuideRecipeKeeperStep3.
  ///
  /// In en, this message translates to:
  /// **'Open Recipe Spellbook, tap +, choose \"Import a file\", and select the ZIP / HTML file.'**
  String get importGuideRecipeKeeperStep3;

  /// No description provided for @importGuideRecipeKeeperStep4.
  ///
  /// In en, this message translates to:
  /// **'All recipes will be detected automatically. Review and import with photos.'**
  String get importGuideRecipeKeeperStep4;

  /// No description provided for @importGuideCopyMeThatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from CopyMeThat HTML export'**
  String get importGuideCopyMeThatSubtitle;

  /// No description provided for @importGuideCopyMeThatStep1.
  ///
  /// In en, this message translates to:
  /// **'Log in to CopyMeThat.com on your computer.'**
  String get importGuideCopyMeThatStep1;

  /// No description provided for @importGuideCopyMeThatStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings > Export and download the HTML file with all your recipes.'**
  String get importGuideCopyMeThatStep2;

  /// No description provided for @importGuideCopyMeThatStep4.
  ///
  /// In en, this message translates to:
  /// **'All recipes from the HTML file will be parsed and ready to import.'**
  String get importGuideCopyMeThatStep4;

  /// No description provided for @importGuideMealieSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Mealie self-hosted recipe manager'**
  String get importGuideMealieSubtitle;

  /// No description provided for @importGuideMealieStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to Admin > Backups and create a new backup. Download the JSON export.'**
  String get importGuideMealieStep2;

  /// No description provided for @importGuideMealieStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'You can also export individual recipes as JSON from the recipe page.'**
  String get importGuideMealieStep2Tip;

  /// No description provided for @importGuideMealieStep4.
  ///
  /// In en, this message translates to:
  /// **'Mealie recipe data is well-structured. All fields will be imported accurately.'**
  String get importGuideMealieStep4;

  /// No description provided for @importGuideTandoorSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Tandoor Recipes'**
  String get importGuideTandoorSubtitle;

  /// No description provided for @importGuideTandoorStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to Admin > Export. Select your recipes and download as JSON.'**
  String get importGuideTandoorStep2;

  /// No description provided for @importGuideTandoorStep4.
  ///
  /// In en, this message translates to:
  /// **'Keywords and ingredient details are preserved. Review and import.'**
  String get importGuideTandoorStep4;

  /// No description provided for @importGuideCookmateSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Cookmate .mcb export'**
  String get importGuideCookmateSubtitle;

  /// No description provided for @importGuideCookmateStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Cookmate (previously \"My CookBook\") and go to Settings.'**
  String get importGuideCookmateStep1;

  /// No description provided for @importGuideCookmateStep2.
  ///
  /// In en, this message translates to:
  /// **'Tap Export and choose the .mcb format. This includes recipes and photos.'**
  String get importGuideCookmateStep2;

  /// No description provided for @importGuideCookmateStep4.
  ///
  /// In en, this message translates to:
  /// **'All recipes with categories and photos will be imported.'**
  String get importGuideCookmateStep4;

  /// No description provided for @importGuidePlanToEatSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Plan to Eat CSV export'**
  String get importGuidePlanToEatSubtitle;

  /// No description provided for @importGuidePlanToEatStep1.
  ///
  /// In en, this message translates to:
  /// **'Log in to your Plan to Eat account on a computer.'**
  String get importGuidePlanToEatStep1;

  /// No description provided for @importGuidePlanToEatStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings > Export Data and download your recipes as a CSV file.'**
  String get importGuidePlanToEatStep2;

  /// No description provided for @importGuidePlanToEatStep4.
  ///
  /// In en, this message translates to:
  /// **'All columns are parsed: title, ingredients, directions, tags, times, and more.'**
  String get importGuidePlanToEatStep4;

  /// No description provided for @importGuideMasterCookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import MasterCook .mxp files'**
  String get importGuideMasterCookSubtitle;

  /// No description provided for @importGuideMasterCookStep1.
  ///
  /// In en, this message translates to:
  /// **'Open MasterCook and select the recipes you want to export.'**
  String get importGuideMasterCookStep1;

  /// No description provided for @importGuideMasterCookStep2.
  ///
  /// In en, this message translates to:
  /// **'Go to File > Export and choose the .mxp format.'**
  String get importGuideMasterCookStep2;

  /// No description provided for @importGuideMasterCookStep4.
  ///
  /// In en, this message translates to:
  /// **'Fixed-width formatting is parsed automatically. Review and import your recipes.'**
  String get importGuideMasterCookStep4;

  /// No description provided for @importGuideMealMasterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import Meal-Master .mmf files'**
  String get importGuideMealMasterSubtitle;

  /// No description provided for @importGuideMealMasterStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Locate your files'**
  String get importGuideMealMasterStep1Title;

  /// No description provided for @importGuideMealMasterStep1.
  ///
  /// In en, this message translates to:
  /// **'Find your Meal-Master .mmf or .mk files on your computer.'**
  String get importGuideMealMasterStep1;

  /// No description provided for @importGuideMealMasterStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'Meal-Master files can contain hundreds of recipes in a single file.'**
  String get importGuideMealMasterStep2Tip;

  /// No description provided for @importGuideMealMasterStep3.
  ///
  /// In en, this message translates to:
  /// **'All recipes are parsed from the file. Two-column ingredient layouts are supported.'**
  String get importGuideMealMasterStep3;

  /// No description provided for @importGuideCooklangSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import Cooklang .cook recipe files'**
  String get importGuideCooklangSubtitle;

  /// No description provided for @importGuideCooklangStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Find your .cook files'**
  String get importGuideCooklangStep1Title;

  /// No description provided for @importGuideCooklangStep1.
  ///
  /// In en, this message translates to:
  /// **'Locate your Cooklang recipe files. They\'re plain text files with .cook extension.'**
  String get importGuideCooklangStep1;

  /// No description provided for @importGuideCooklangStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'Cooklang markup (@ingredients, #cookware, ~timers) is automatically parsed.'**
  String get importGuideCooklangStep2Tip;

  /// No description provided for @importGuideCooklangStep3.
  ///
  /// In en, this message translates to:
  /// **'Ingredients are extracted from the markup and steps are formatted as readable text.'**
  String get importGuideCooklangStep3;

  /// No description provided for @importGuideLivingCookbookSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import Living Cookbook .fdx files'**
  String get importGuideLivingCookbookSubtitle;

  /// No description provided for @importGuideLivingCookbookStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Living Cookbook and go to File > Export.'**
  String get importGuideLivingCookbookStep1;

  /// No description provided for @importGuideLivingCookbookStep2.
  ///
  /// In en, this message translates to:
  /// **'Choose the FDX (Food Data Exchange) format and export your recipes.'**
  String get importGuideLivingCookbookStep2;

  /// No description provided for @importGuideLivingCookbookStep4.
  ///
  /// In en, this message translates to:
  /// **'XML data is parsed into structured recipes with ingredients and procedures.'**
  String get importGuideLivingCookbookStep4;

  /// No description provided for @importGuideSamsungFoodSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Import from Samsung Food JSON export'**
  String get importGuideSamsungFoodSubtitle;

  /// No description provided for @importGuideSamsungFoodStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Request your data'**
  String get importGuideSamsungFoodStep1Title;

  /// No description provided for @importGuideSamsungFoodStep1.
  ///
  /// In en, this message translates to:
  /// **'Open Samsung Food app or website and go to Settings > Privacy > Download My Data.'**
  String get importGuideSamsungFoodStep1;

  /// No description provided for @importGuideSamsungFoodStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Download the export'**
  String get importGuideSamsungFoodStep2Title;

  /// No description provided for @importGuideSamsungFoodStep2.
  ///
  /// In en, this message translates to:
  /// **'You\'ll receive a download link (may take some time). Download the JSON file.'**
  String get importGuideSamsungFoodStep2;

  /// No description provided for @importGuideSamsungFoodStep2Tip.
  ///
  /// In en, this message translates to:
  /// **'If you previously used Whisk, the format is the same.'**
  String get importGuideSamsungFoodStep2Tip;

  /// No description provided for @importGuideSamsungFoodStep4.
  ///
  /// In en, this message translates to:
  /// **'Samsung Food recipe data will be parsed and ready to import.'**
  String get importGuideSamsungFoodStep4;

  /// Publish/update stopped part way because the server says today's photo upload allowance is used up. Not retried until tomorrow.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached today\'s photo upload limit. Try again tomorrow.'**
  String get communityPublishDailyLimitReached;

  /// A publish or update went through, but the server did not keep some photos (they were not the publisher's own Community uploads). They are sent again with the next update.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{The server did not keep 1 photo, so it was left out. It is sent again with the next update.} other{The server did not keep {count} photos, so they were left out. They are sent again with the next update.}}'**
  String communityPublishPhotosDropped(int count);

  /// Restore a backup: the file picker was closed without a file.
  ///
  /// In en, this message translates to:
  /// **'No file selected.'**
  String get backupRestoreNoFile;

  /// Restore a backup: a file in the ZIP unpacks to more than the app can handle (a damaged file or a zip bomb). Nothing was imported.
  ///
  /// In en, this message translates to:
  /// **'This backup unpacks to more than the app can handle, so nothing was imported. It may be damaged.'**
  String get backupRestoreTooLarge;

  /// Restore a backup: it held nothing to import.
  ///
  /// In en, this message translates to:
  /// **'Nothing to import.'**
  String get backupRestoreNothing;

  /// Restore a backup: what came in. {items} is a comma-separated list such as '2 cookbooks, 40 recipes', possibly followed by '(3 duplicates skipped)'.
  ///
  /// In en, this message translates to:
  /// **'Imported: {items}'**
  String backupRestoreImported(String items);

  /// Restore a backup: part of the list in backupRestoreImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 cookbook} other{{count} cookbooks}}'**
  String backupRestoreCookbooks(int count);

  /// Restore a backup: part of the list in backupRestoreImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe} other{{count} recipes}}'**
  String backupRestoreRecipes(int count);

  /// Restore a backup: part of the list in backupRestoreImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 shopping list} other{{count} shopping lists}}'**
  String backupRestoreShoppingLists(int count);

  /// Restore a backup: part of the list in backupRestoreImported. Meals planned in the meal planner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 planned meal} other{{count} planned meals}}'**
  String backupRestoreMealPlans(int count);

  /// Restore a backup: part of the list in backupRestoreImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tag} other{{count} tags}}'**
  String backupRestoreTags(int count);

  /// Restore a backup: recipes already in the library that were not added again. Follows the list in backupRestoreImported.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{(1 duplicate skipped)} other{({count} duplicates skipped)}}'**
  String backupRestoreSkipped(int count);

  /// Import preview: where the recipes came from, for a JSON export of this app.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Recipe Spellbook export (1 recipe)} other{Recipe Spellbook export ({count} recipes)}}'**
  String importPreviewOwnExport(int count);

  /// Barcode result: NOVA group 1 (unprocessed or minimally processed food).
  ///
  /// In en, this message translates to:
  /// **'Unprocessed'**
  String get barcodeNovaUnprocessed;

  /// Barcode result: NOVA group 2 (processed culinary ingredients such as oil or sugar).
  ///
  /// In en, this message translates to:
  /// **'Processed ingredients'**
  String get barcodeNovaProcessedIngredients;

  /// Barcode result: NOVA group 3 (processed food).
  ///
  /// In en, this message translates to:
  /// **'Processed food'**
  String get barcodeNovaProcessedFood;

  /// Barcode result: NOVA group 4 (ultra-processed food).
  ///
  /// In en, this message translates to:
  /// **'Ultra-processed'**
  String get barcodeNovaUltraProcessed;

  /// Barcode result: a NOVA group the app does not know.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get barcodeScoreUnknown;

  /// Barcode result: Nutri-Score A.
  ///
  /// In en, this message translates to:
  /// **'Excellent'**
  String get barcodeNutriScoreExcellent;

  /// Barcode result: Nutri-Score B.
  ///
  /// In en, this message translates to:
  /// **'Good'**
  String get barcodeNutriScoreGood;

  /// Barcode result: Nutri-Score C.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get barcodeNutriScoreAverage;

  /// Barcode result: Nutri-Score D.
  ///
  /// In en, this message translates to:
  /// **'Poor'**
  String get barcodeNutriScorePoor;

  /// Barcode result: Nutri-Score E.
  ///
  /// In en, this message translates to:
  /// **'Bad'**
  String get barcodeNutriScoreBad;

  /// Barcode result: heading of the food additives section.
  ///
  /// In en, this message translates to:
  /// **'Additives'**
  String get barcodeAdditives;

  /// Barcode result: how many additives the product lists, beside the Additives heading.
  ///
  /// In en, this message translates to:
  /// **'{count} found'**
  String barcodeAdditivesFound(int count);

  /// Barcode result: how many of the additives call for caution.
  ///
  /// In en, this message translates to:
  /// **'{count} caution'**
  String barcodeAdditivesCaution(int count);

  /// Barcode result: how many of the additives are of moderate concern.
  ///
  /// In en, this message translates to:
  /// **'{count} moderate'**
  String barcodeAdditivesModerate(int count);

  /// Barcode result: an additive the app has no information on.
  ///
  /// In en, this message translates to:
  /// **'Not in database'**
  String get barcodeAdditiveNotInDatabase;

  /// Shopping list banner: a list shared with you where you may tick items but not add or remove them.
  ///
  /// In en, this message translates to:
  /// **'Shared list: you can tick items off, but not add or remove them'**
  String get shoppingSharedCanTick;

  /// Shopping list banner: a list shared with you that you can only look at.
  ///
  /// In en, this message translates to:
  /// **'Shared list: view only'**
  String get shoppingSharedViewOnly;

  /// Shopping: a shopping list file was imported with this many items.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Imported 1 item} other{Imported {count} items}}'**
  String shoppingImportedItems(int count);

  /// Shopping: the picked file is not a shopping list exported from this app.
  ///
  /// In en, this message translates to:
  /// **'This file is not a Recipe Spellbook shopping list export.'**
  String get shoppingImportWrongFile;

  /// Order online sheet: stores reachable through Instacart (store names stay as they are).
  ///
  /// In en, this message translates to:
  /// **'Costco, Publix, Safeway, Aldi, Sprouts and 1,500+ more stores'**
  String get groceryInstacartStores;

  /// Order online sheet: stores reachable through Kroger (store names stay as they are).
  ///
  /// In en, this message translates to:
  /// **'Kroger, Fred Meyer, Ralphs, Harris Teeter and more'**
  String get groceryKrogerStores;

  /// Import from a link: the site refused the request (HTTP 401, 403, 451).
  ///
  /// In en, this message translates to:
  /// **'The site blocked our request. Copy the recipe text and paste it instead.'**
  String get webImportBlocked;

  /// Import from a link: the site answered 429 (too many requests).
  ///
  /// In en, this message translates to:
  /// **'The site is turning away requests for now. Try again in a minute.'**
  String get webImportRateLimited;

  /// Import from a link: the site answered with a server error (HTTP 5xx).
  ///
  /// In en, this message translates to:
  /// **'The site is having problems right now (HTTP {code}). Try again later.'**
  String webImportSiteError(int code);

  /// Import from a link: the page did not load, with this HTTP status.
  ///
  /// In en, this message translates to:
  /// **'The page could not be loaded (HTTP {code}).'**
  String webImportHttpError(int code);

  /// Import from a link: the link is a file, not a web page. kind is pdf, image, video, audio, zip or other.
  ///
  /// In en, this message translates to:
  /// **'{kind, select, pdf{No recipe found: that link is a PDF, not a web page.} image{No recipe found: that link is an image, not a web page.} video{No recipe found: that link is a video, not a web page.} audio{No recipe found: that link is an audio file, not a web page.} zip{No recipe found: that link is a ZIP file, not a web page.} other{No recipe found: that link is a file, not a web page.}}'**
  String webImportNotAWebPage(String kind);

  /// Import from a link: the page is larger than the app reads.
  ///
  /// In en, this message translates to:
  /// **'No recipe found: that page is too large to read.'**
  String get webImportPageTooLarge;

  /// Import from a link: the page is in a character set the app has no table for.
  ///
  /// In en, this message translates to:
  /// **'That page uses a text encoding ({charset}) this app cannot read.'**
  String webImportUnreadableEncoding(String charset);

  /// Import from a link: a YouTube page whose description holds no recipe.
  ///
  /// In en, this message translates to:
  /// **'No recipe found in that video\'s description.'**
  String get webImportNoRecipeInVideo;

  /// Import from a link: the site did not answer in time.
  ///
  /// In en, this message translates to:
  /// **'The website took too long to respond. Try again later.'**
  String get webImportTimedOut;

  /// On a recipe in What can I make?: garnish or serving ingredients (under a Garnish or To serve section, or marked optional) that are not in the pantry. They do not count as missing.
  ///
  /// In en, this message translates to:
  /// **'Optional: {items}'**
  String pantryCookOptionalMissing(String items);

  /// Header line in What can I make? while a cookbook is chosen: how many recipes in that cookbook use what is in the pantry. Follows the items count, as in: 61 items in your pantry · 109 recipes in Cocktails use them.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No recipes in {cookbook} use them yet} =1{1 recipe in {cookbook} uses them} other{{count} recipes in {cookbook} use them}}'**
  String pantryCookRecipesInCookbookUsing(int count, String cookbook);

  /// Settings entry and page title: turn the sections of the Home screen on and off.
  ///
  /// In en, this message translates to:
  /// **'Home screen'**
  String get settingsHomeScreen;

  /// Subtitle of the Home screen entry in Settings.
  ///
  /// In en, this message translates to:
  /// **'Choose what shows on Home'**
  String get settingsHomeScreenSubtitle;

  /// Top of Settings > Home screen.
  ///
  /// In en, this message translates to:
  /// **'Turn off what you do not use to keep Home tidy. The greeting, the search bar and the add button always stay.'**
  String get homeSettingsIntro;

  /// Group title in Settings > Home screen: the week's meals, the shopping list, what the pantry covers and dinner ideas.
  ///
  /// In en, this message translates to:
  /// **'Planning'**
  String get homeSettingsGroupPlanning;

  /// Group title in Settings > Home screen.
  ///
  /// In en, this message translates to:
  /// **'Tips and reminders'**
  String get homeSettingsGroupTips;

  /// Home section switch: the All recipes, Favorites and Cookbooks chips under the search bar.
  ///
  /// In en, this message translates to:
  /// **'Library shortcuts'**
  String get homeSectionLibraryChips;

  /// No description provided for @homeSectionLibraryChipsDesc.
  ///
  /// In en, this message translates to:
  /// **'All recipes, Favorites and Cookbooks under the search bar'**
  String get homeSectionLibraryChipsDesc;

  /// No description provided for @homeSectionNextSevenDaysDesc.
  ///
  /// In en, this message translates to:
  /// **'The meals you planned for the week ahead'**
  String get homeSectionNextSevenDaysDesc;

  /// Home section switch: the shopping list at a glance.
  ///
  /// In en, this message translates to:
  /// **'Shopping list'**
  String get homeSectionShoppingList;

  /// No description provided for @homeSectionShoppingListDesc.
  ///
  /// In en, this message translates to:
  /// **'How much is still to buy'**
  String get homeSectionShoppingListDesc;

  /// No description provided for @homeSectionWhatCanIMakeDesc.
  ///
  /// In en, this message translates to:
  /// **'How many recipes your pantry covers'**
  String get homeSectionWhatCanIMakeDesc;

  /// No description provided for @homeSectionDinnerDesc.
  ///
  /// In en, this message translates to:
  /// **'A few dinner ideas, each with a reason'**
  String get homeSectionDinnerDesc;

  /// No description provided for @homeSectionJumpBackInDesc.
  ///
  /// In en, this message translates to:
  /// **'Today\'s meals, pinned and recently viewed recipes'**
  String get homeSectionJumpBackInDesc;

  /// No description provided for @homeSectionFavoritesDesc.
  ///
  /// In en, this message translates to:
  /// **'Your favorite recipes in a row'**
  String get homeSectionFavoritesDesc;

  /// Home section switch: the course and category chips to browse the cookbook by.
  ///
  /// In en, this message translates to:
  /// **'Courses and categories'**
  String get homeSectionBrowse;

  /// No description provided for @homeSectionBrowseDesc.
  ///
  /// In en, this message translates to:
  /// **'Browse the cookbook by course and category'**
  String get homeSectionBrowseDesc;

  /// No description provided for @homeSectionCookbooksDesc.
  ///
  /// In en, this message translates to:
  /// **'Your cookbook shelf, to switch with a tap'**
  String get homeSectionCookbooksDesc;

  /// No description provided for @homeSectionCravingDesc.
  ///
  /// In en, this message translates to:
  /// **'Suggests a recipe for your mood'**
  String get homeSectionCravingDesc;

  /// Home section switch: the New here? card that points to the how-to guides.
  ///
  /// In en, this message translates to:
  /// **'Guides tip'**
  String get homeSectionGuides;

  /// No description provided for @homeSectionGuidesDesc.
  ///
  /// In en, this message translates to:
  /// **'New here? A card with the how-to guides, until you close it'**
  String get homeSectionGuidesDesc;

  /// Home section switch: the banner shown when cloud sync is off.
  ///
  /// In en, this message translates to:
  /// **'Backup reminder'**
  String get homeSectionBackup;

  /// No description provided for @homeSectionBackupDesc.
  ///
  /// In en, this message translates to:
  /// **'A reminder when cloud sync is off and recipes are not backed up'**
  String get homeSectionBackupDesc;

  /// Home section switch: the Update available notice for a cookbook saved from Community.
  ///
  /// In en, this message translates to:
  /// **'Cookbook updates'**
  String get homeSectionCookbookUpdates;

  /// No description provided for @homeSectionCookbookUpdatesDesc.
  ///
  /// In en, this message translates to:
  /// **'A notice when a cookbook from Community has an update'**
  String get homeSectionCookbookUpdatesDesc;

  /// Under Jump back in in Settings > Home screen: show today's planned recipes in it.
  ///
  /// In en, this message translates to:
  /// **'Today\'s planned meals'**
  String get homeJumpBackInMeals;

  /// No description provided for @homeJumpBackInPinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned recipes'**
  String get homeJumpBackInPinned;

  /// No description provided for @homeJumpBackInRecent.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed recipes'**
  String get homeJumpBackInRecent;

  /// Label of the slider (3 to 20) under Recently viewed recipes in Settings > Home screen.
  ///
  /// In en, this message translates to:
  /// **'How many recently viewed to show'**
  String get homeJumpBackInRecentCount;

  /// Small text button at the bottom of Home that opens Settings > Home screen.
  ///
  /// In en, this message translates to:
  /// **'Edit Home screen'**
  String get homeEditHomeScreen;

  /// On Home, above Edit Home screen, when every optional section is turned off in Settings > Home screen.
  ///
  /// In en, this message translates to:
  /// **'Every section of Home is turned off.'**
  String get homeAllSectionsHidden;

  /// Cookbook menu and cookbook edit screen: make the whole cookbook into one PDF (cover, contents, every recipe) to print or share.
  ///
  /// In en, this message translates to:
  /// **'Print or save as PDF'**
  String get cookbookPdfAction;

  /// No description provided for @cookbookPdfSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A cover, contents and every recipe, ready to print or share'**
  String get cookbookPdfSubtitle;

  /// No description provided for @cookbookPdfIncludePhotos.
  ///
  /// In en, this message translates to:
  /// **'Include photos'**
  String get cookbookPdfIncludePhotos;

  /// No description provided for @cookbookPdfPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Without photos the file is smaller and uses less ink.'**
  String get cookbookPdfPhotosHint;

  /// No description provided for @cookbookPdfPageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get cookbookPdfPageSize;

  /// The US Letter paper size (8.5 by 11 inches), in the PDF options.
  ///
  /// In en, this message translates to:
  /// **'Letter'**
  String get cookbookPdfLetter;

  /// The A4 paper size, in the PDF options.
  ///
  /// In en, this message translates to:
  /// **'A4'**
  String get cookbookPdfA4;

  /// No description provided for @cookbookPdfMake.
  ///
  /// In en, this message translates to:
  /// **'Make PDF'**
  String get cookbookPdfMake;

  /// No description provided for @cookbookPdfPreparing.
  ///
  /// In en, this message translates to:
  /// **'Getting the recipes ready'**
  String get cookbookPdfPreparing;

  /// No description provided for @cookbookPdfProgress.
  ///
  /// In en, this message translates to:
  /// **'Adding recipe {current} of {total}'**
  String cookbookPdfProgress(int current, int total);

  /// No description provided for @cookbookPdfFinishing.
  ///
  /// In en, this message translates to:
  /// **'Putting the pages together'**
  String get cookbookPdfFinishing;

  /// No description provided for @cookbookPdfReady.
  ///
  /// In en, this message translates to:
  /// **'Your PDF is ready'**
  String get cookbookPdfReady;

  /// No description provided for @cookbookPdfPages.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 page} other{{count} pages}}'**
  String cookbookPdfPages(int count);

  /// After making a cookbook PDF: recipes that could not be laid out and are missing from it (rare).
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe could not be added.} other{{count} recipes could not be added.}}'**
  String cookbookPdfLeftOut(int count);

  /// No description provided for @cookbookPdfFailed.
  ///
  /// In en, this message translates to:
  /// **'The PDF could not be made. Please try again.'**
  String get cookbookPdfFailed;

  /// No description provided for @cookbookPdfNoRecipes.
  ///
  /// In en, this message translates to:
  /// **'This cookbook has no recipes yet.'**
  String get cookbookPdfNoRecipes;

  /// Heading of the table of contents page in a cookbook PDF.
  ///
  /// In en, this message translates to:
  /// **'Contents'**
  String get cookbookPdfContents;

  /// In a cookbook PDF's contents: the group of recipes that have no course.
  ///
  /// In en, this message translates to:
  /// **'Other recipes'**
  String get cookbookPdfOtherRecipes;

  /// Printed recipe: how many it serves, as the recipe gives it (such as 4 or 4-6).
  ///
  /// In en, this message translates to:
  /// **'Serves {servings}'**
  String printLabelServes(String servings);

  /// Settings > Notifications switch, and the name of the Android notification channel, for the reminders the evening before a planned meal.
  ///
  /// In en, this message translates to:
  /// **'Prep reminders'**
  String get prepRemindersName;

  /// Under the Prep reminders switch, and the Android notification channel description.
  ///
  /// In en, this message translates to:
  /// **'The evening before a planned meal: what to take out of the freezer, soak or marinate'**
  String get prepRemindersDesc;

  /// Title of the notification the evening before planned meals that need prep.
  ///
  /// In en, this message translates to:
  /// **'Prep for tomorrow'**
  String get prepReminderTitle;

  /// One line of the prep notification. items: pantry items in the freezer (one, or a list made with prepReminderItems); recipe: the recipe title.
  ///
  /// In en, this message translates to:
  /// **'Take the {items} out of the freezer for {recipe}.'**
  String prepReminderThaw(String items, String recipe);

  /// One line of the prep notification: dried beans or grains to soak. items: ingredient names; recipe: the recipe title.
  ///
  /// In en, this message translates to:
  /// **'Soak the {items} for {recipe}.'**
  String prepReminderSoak(String items, String recipe);

  /// One line of the prep notification: meat or fish to marinate. items: ingredient names; recipe: the recipe title.
  ///
  /// In en, this message translates to:
  /// **'Marinate the {items} for {recipe}.'**
  String prepReminderMarinate(String items, String recipe);

  /// One line of the prep notification when the recipe needs hours or a night ahead (chilling, rising, resting) and nothing more precise was found.
  ///
  /// In en, this message translates to:
  /// **'{recipe} needs time ahead. Check the recipe tonight.'**
  String prepReminderAhead(String recipe);

  /// Joins the last of several items to the others (already joined with commas) in a prep notification line.
  ///
  /// In en, this message translates to:
  /// **'{items} and {last}'**
  String prepReminderItems(String items, String last);

  /// End of a prep notification that names only its first line.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String prepReminderMore(int count);

  /// Settings > Notifications: the time of day prep reminders come, the evening before.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get prepReminderTime;

  /// Small line on a planned meal in the planner when the recipe needs prep the day before (thawing, soaking, marinating, chilling).
  ///
  /// In en, this message translates to:
  /// **'Prep the day before'**
  String get plannerPrepAhead;

  /// No description provided for @translateRecipe.
  ///
  /// In en, this message translates to:
  /// **'Translate recipe'**
  String get translateRecipe;

  /// No description provided for @translateToLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translate to {language}'**
  String translateToLanguage(String language);

  /// No description provided for @translatingRecipe.
  ///
  /// In en, this message translates to:
  /// **'Translating...'**
  String get translatingRecipe;

  /// No description provided for @translatedToLanguage.
  ///
  /// In en, this message translates to:
  /// **'Translated to {language}'**
  String translatedToLanguage(String language);

  /// No description provided for @showOriginal.
  ///
  /// In en, this message translates to:
  /// **'Show original'**
  String get showOriginal;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose language'**
  String get chooseLanguage;

  /// No description provided for @saveTranslation.
  ///
  /// In en, this message translates to:
  /// **'Save translation'**
  String get saveTranslation;

  /// No description provided for @saveTranslationConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Save translation?'**
  String get saveTranslationConfirmTitle;

  /// No description provided for @saveTranslationConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The recipe in your library changes to the {language} translation. The original text is kept, and you can go back to it.'**
  String saveTranslationConfirmMessage(String language);

  /// No description provided for @translationSaved.
  ///
  /// In en, this message translates to:
  /// **'Translation saved to recipe'**
  String get translationSaved;

  /// No description provided for @translationFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not translate recipe. Check your connection and try again.'**
  String get translationFailed;

  /// Prep time on the one-line summary under a recipe title, e.g. "10 min prep".
  ///
  /// In en, this message translates to:
  /// **'{time} prep'**
  String recipeTimePrep(String time);

  /// Cooking time on the one-line summary under a recipe title, e.g. "25 min cook".
  ///
  /// In en, this message translates to:
  /// **'{time} cook'**
  String recipeTimeCook(String time);

  /// Large button in cooking mode that moves to the next step.
  ///
  /// In en, this message translates to:
  /// **'Next step'**
  String get cookingNextStep;

  /// Preview of the following step in cooking mode.
  ///
  /// In en, this message translates to:
  /// **'Next: {step}'**
  String cookingUpNext(String step);

  /// Button on the next planned meal on Home: opens the planner on that day to change it
  ///
  /// In en, this message translates to:
  /// **'Change meal'**
  String get homeChangeMeal;

  /// Button on the next planned meal on Home: opens its recipe in cooking mode
  ///
  /// In en, this message translates to:
  /// **'Start cooking'**
  String get homeStartCooking;

  /// Heading over recipes viewed yesterday
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// Button on the Browse page that also shows courses or categories with no recipes
  ///
  /// In en, this message translates to:
  /// **'Show empty ones'**
  String get browseShowEmpty;

  /// Button on the Browse page that hides courses or categories with no recipes
  ///
  /// In en, this message translates to:
  /// **'Hide empty ones'**
  String get browseHideEmpty;

  /// Above recipes without a category or course, each with one-tap suggestions
  ///
  /// In en, this message translates to:
  /// **'Tap a suggestion to file a recipe.'**
  String get uncategorizedHint;

  /// Under the name of the cookbook that is currently open, after its recipe count
  ///
  /// In en, this message translates to:
  /// **'{count}, open now'**
  String cookbookOpenNow(String count);

  /// Search filter: recipes the pantry covers completely or almost
  ///
  /// In en, this message translates to:
  /// **'In my pantry'**
  String get searchInPantry;

  /// Add a recipe: read it from a photo
  ///
  /// In en, this message translates to:
  /// **'Scan a page or photo'**
  String get addSheetPhoto;

  /// Under addSheetPhoto
  ///
  /// In en, this message translates to:
  /// **'Printed or handwritten'**
  String get addSheetPhotoSub;

  /// Add a recipe: paste its text
  ///
  /// In en, this message translates to:
  /// **'Paste recipe text'**
  String get addSheetText;

  /// Under addSheetText
  ///
  /// In en, this message translates to:
  /// **'From notes, email or a chat'**
  String get addSheetTextSub;

  /// Add a recipe: import a file
  ///
  /// In en, this message translates to:
  /// **'Import a file'**
  String get addSheetFile;

  /// Under addSheetFile
  ///
  /// In en, this message translates to:
  /// **'From another recipe app or a backup'**
  String get addSheetFileSub;

  /// Add a recipe: type it in by hand
  ///
  /// In en, this message translates to:
  /// **'Write it yourself'**
  String get addSheetWrite;

  /// Button in the link field of the add sheet
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get addSheetPaste;

  /// Button on the recipe photo in the editor
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get editChangePhoto;

  /// Button on the cookbook cover in the editor
  ///
  /// In en, this message translates to:
  /// **'Change cover'**
  String get editChangeCover;

  /// Short button with a plus: adds an ingredient line
  ///
  /// In en, this message translates to:
  /// **'Ingredient'**
  String get addBarIngredient;

  /// Short button with a plus: adds a step
  ///
  /// In en, this message translates to:
  /// **'Step'**
  String get addBarStep;

  /// Action under the step being edited: add or change its photo
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get stepPhoto;

  /// Button under the steps: edit all of them in one text box
  ///
  /// In en, this message translates to:
  /// **'Edit everything as text'**
  String get editAllAsText;

  /// Followers of a Community creator
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 follower} other{{count} followers}}'**
  String countFollowers(int count);

  /// Average rating of a published cookbook and how many people rated it
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{rated {rating} by 1 person} other{rated {rating} by {count} people}}'**
  String communityRatedBy(String rating, int count);

  /// Average rating of your own published cookbook
  ///
  /// In en, this message translates to:
  /// **'Rated {rating}'**
  String communityRatedShort(String rating);

  /// Summary above your publications: how many, and all their saves (already formatted, for example 2,140 saves)
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 published, {saves} in total} other{{count} published, {saves} in total}}'**
  String communityPublishedTotal(int count, String saves);

  /// Button on a publication whose cookbook changed since it was published
  ///
  /// In en, this message translates to:
  /// **'Publish your latest changes'**
  String get communityPublishLatest;

  /// Action beside the recipe list of a shared cookbook: pick only some recipes to save
  ///
  /// In en, this message translates to:
  /// **'Choose some'**
  String get communityChooseSome;

  /// Main button of a shared cookbook
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Save this recipe} other{Save all {count} recipes}}'**
  String communitySaveAll(int count);

  /// Main button of a shared recipe
  ///
  /// In en, this message translates to:
  /// **'Save to my recipes'**
  String get communitySaveToMine;

  /// Progress line of the publish flow, followed by what to do
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}.'**
  String communityPublishStep(int current, int total);

  /// First step of publishing
  ///
  /// In en, this message translates to:
  /// **'Pick a cookbook to share.'**
  String get communityPublishPick;

  /// Second step of publishing
  ///
  /// In en, this message translates to:
  /// **'Check how it will look.'**
  String get communityPublishCheck;

  /// Under a cookbook that can be published. {recipes} is already formatted, for example 18 recipes
  ///
  /// In en, this message translates to:
  /// **'{recipes}, ready to publish'**
  String communityReadyToPublish(String recipes);

  /// Heading over cookbooks with too few recipes to publish
  ///
  /// In en, this message translates to:
  /// **'Needs more recipes'**
  String get communityNeedsMore;

  /// Why a cookbook cannot be published yet
  ///
  /// In en, this message translates to:
  /// **'A cookbook needs at least {count}.'**
  String communityNeedsMoreHint(int count);

  /// Button that adds the recipes a cookbook still needs
  ///
  /// In en, this message translates to:
  /// **'Add {count} more'**
  String communityAddMore(int count);

  /// What publishing does, under the cookbook list
  ///
  /// In en, this message translates to:
  /// **'People get a copy as it is today. You can publish changes later.'**
  String get communityPublishSnapshot;

  /// Settings group: theme, text size, language, Home
  ///
  /// In en, this message translates to:
  /// **'Look and text'**
  String get settingsGroupLook;

  /// What the Look and text settings group holds
  ///
  /// In en, this message translates to:
  /// **'Theme, text size, language'**
  String get settingsGroupLookSub;

  /// What the Recipes settings group holds
  ///
  /// In en, this message translates to:
  /// **'Units, ingredients, nutrition'**
  String get settingsGroupRecipesSub;

  /// What the Shopping and planning settings group holds
  ///
  /// In en, this message translates to:
  /// **'Aisles, pantry, reminders'**
  String get settingsGroupPlanningSub;

  /// Settings group: tags, courses, categories
  ///
  /// In en, this message translates to:
  /// **'Tags and categories'**
  String get settingsGroupLabels;

  /// What the Tags and categories settings group holds
  ///
  /// In en, this message translates to:
  /// **'How recipes are sorted'**
  String get settingsGroupLabelsSub;

  /// Settings group: export, import, transfer, trash, delete
  ///
  /// In en, this message translates to:
  /// **'Backup and data'**
  String get settingsGroupData;

  /// What the Backup and data settings group holds
  ///
  /// In en, this message translates to:
  /// **'Export, transfer, trash'**
  String get settingsGroupDataSub;

  /// Shown when no allergy is picked
  ///
  /// In en, this message translates to:
  /// **'None set'**
  String get settingsAllergiesNone;

  /// Explains the convert units switch
  ///
  /// In en, this message translates to:
  /// **'When a recipe uses the other system'**
  String get convertUnitsSub;

  /// Import a backup and update what is already there
  ///
  /// In en, this message translates to:
  /// **'Import and update existing'**
  String get importUpdateTitle;

  /// Explains import and update
  ///
  /// In en, this message translates to:
  /// **'Updates matching cookbooks and recipes, and adds new ones'**
  String get importUpdateSub;

  /// Button to the Premium page
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get getPremium;

  /// Premium is a one-time purchase
  ///
  /// In en, this message translates to:
  /// **'One payment, no subscription'**
  String get premiumOnceNote;

  /// One sentence on what Premium does
  ///
  /// In en, this message translates to:
  /// **'Premium syncs your recipes to every device and shares them with your family.'**
  String get premiumPitch;

  /// Line above the trash list
  ///
  /// In en, this message translates to:
  /// **'Recipes are deleted for good when their time runs out.'**
  String get trashIntro;

  /// Line at the top of the allergies page
  ///
  /// In en, this message translates to:
  /// **'Pick what to avoid. Recipes that contain it show a warning.'**
  String get allergyIntro;

  /// Safety note on the allergies page
  ///
  /// In en, this message translates to:
  /// **'Warnings read ingredient names and can miss things. Always check the label.'**
  String get allergyCheckLabel;

  /// Heading above the other themes
  ///
  /// In en, this message translates to:
  /// **'Other themes'**
  String get themeOthers;

  /// Row that opens the custom theme editor
  ///
  /// In en, this message translates to:
  /// **'Make your own theme'**
  String get themeMakeOwn;

  /// Follow the light or dark setting of the device
  ///
  /// In en, this message translates to:
  /// **'Match device'**
  String get themeMatchDevice;

  /// Heading on the More tab: ways to add recipes
  ///
  /// In en, this message translates to:
  /// **'Bring recipes in'**
  String get moreBringIn;

  /// Heading on the More tab
  ///
  /// In en, this message translates to:
  /// **'Sharing and help'**
  String get moreSharingHelp;

  /// Short title of the ingredient substitutions page
  ///
  /// In en, this message translates to:
  /// **'Substitutions'**
  String get substitutionsShort;

  /// Row that opens the changelog on the website
  ///
  /// In en, this message translates to:
  /// **'What’s new'**
  String get aboutWhatsNew;

  /// Switch: convert ingredient units automatically
  ///
  /// In en, this message translates to:
  /// **'Convert units for me'**
  String get autoConvertTitle;

  /// Quiet link under the Get Premium button
  ///
  /// In en, this message translates to:
  /// **'Restore a purchase'**
  String get restoreAPurchase;

  /// Account page row: how many people follow you
  ///
  /// In en, this message translates to:
  /// **'Followers'**
  String get accountFollowersRow;

  /// Large title of the Premium page
  ///
  /// In en, this message translates to:
  /// **'Your recipes, on every device'**
  String get premiumHeadline;

  /// Under the Premium title. {price} is the store price, for example $6.99
  ///
  /// In en, this message translates to:
  /// **'Pay {price} once. No subscription.'**
  String premiumPayOnce(String price);

  /// Note on the Premium page
  ///
  /// In en, this message translates to:
  /// **'Unlimited recipes stay free either way.'**
  String get premiumFreeStays;

  /// Large title of the Family page before joining one
  ///
  /// In en, this message translates to:
  /// **'One kitchen, everyone\'s phone'**
  String get familyHeadline;

  /// Under the Family title
  ///
  /// In en, this message translates to:
  /// **'Up to 30 people. Everything stays in step.'**
  String get familyPitch;

  /// Family page: what is shared
  ///
  /// In en, this message translates to:
  /// **'Shared cookbooks'**
  String get familyPitchCookbooks;

  /// Family page: what is shared
  ///
  /// In en, this message translates to:
  /// **'One shopping list'**
  String get familyPitchList;

  /// Family page: what is shared
  ///
  /// In en, this message translates to:
  /// **'The same meal plan'**
  String get familyPitchPlan;

  /// Button on the Family page: join with an invite code or link
  ///
  /// In en, this message translates to:
  /// **'I have a code'**
  String get familyHaveCode;

  /// Button on the Family page: create a family
  ///
  /// In en, this message translates to:
  /// **'Start a family'**
  String get familyStart;

  /// Role shown beside a family member
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get familyOwnerWord;

  /// Search field of the Help page
  ///
  /// In en, this message translates to:
  /// **'What do you need help with?'**
  String get helpSearchHint;

  /// Section title on the Help page
  ///
  /// In en, this message translates to:
  /// **'Get in touch'**
  String get helpGetInTouch;

  /// Help page row
  ///
  /// In en, this message translates to:
  /// **'Email us'**
  String get helpEmailUs;

  /// Help page row
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get helpReportProblem;

  /// Help page row
  ///
  /// In en, this message translates to:
  /// **'Suggest something'**
  String get helpSuggest;

  /// Help page row that opens every question
  ///
  /// In en, this message translates to:
  /// **'See all questions'**
  String get helpSeeAll;

  /// Help page row, opens the import guides
  ///
  /// In en, this message translates to:
  /// **'Import from Instagram or TikTok'**
  String get helpImportSocial;

  /// Help page row, opens the guide for moving recipes
  ///
  /// In en, this message translates to:
  /// **'Move recipes to a new phone'**
  String get helpMoveDevice;

  /// Title of the page that copies the library to another device
  ///
  /// In en, this message translates to:
  /// **'Move to another device'**
  String get transferMoveTitle;

  /// Under the title of the transfer page
  ///
  /// In en, this message translates to:
  /// **'Copies your recipes, cookbooks and meal plans once.'**
  String get transferOnceNote;

  /// Transfer page choice: send from this device
  ///
  /// In en, this message translates to:
  /// **'This device has my recipes'**
  String get transferThisHas;

  /// Transfer page choice, second line
  ///
  /// In en, this message translates to:
  /// **'Shows a code for the other one'**
  String get transferThisHasSub;

  /// Transfer page choice: receive on this device
  ///
  /// In en, this message translates to:
  /// **'This is the new device'**
  String get transferThisNew;

  /// Transfer page choice, second line, where there is a camera
  ///
  /// In en, this message translates to:
  /// **'Enter the code or scan it'**
  String get transferThisNewSub;

  /// Transfer page choice, second line, without a camera
  ///
  /// In en, this message translates to:
  /// **'Enter the code from the other one'**
  String get transferThisNewSubTyped;

  /// Foot of the transfer page
  ///
  /// In en, this message translates to:
  /// **'Want them to stay in step? That is Premium sync.'**
  String get transferStepNote;

  /// Card at the top of the import guides
  ///
  /// In en, this message translates to:
  /// **'The fastest way'**
  String get guidesFastest;

  /// Card at the top of the import guides
  ///
  /// In en, this message translates to:
  /// **'Open the recipe anywhere, tap Share, then pick Recipe Spellbook.'**
  String get guidesFastestBody;

  /// Section title in the import guides
  ///
  /// In en, this message translates to:
  /// **'Social apps'**
  String get guidesSocial;

  /// Section title in the import guides
  ///
  /// In en, this message translates to:
  /// **'Everything else'**
  String get guidesElse;

  /// Title of the full page barcode scanner
  ///
  /// In en, this message translates to:
  /// **'Scan the back cover'**
  String get isbnScanBack;

  /// Under the frame of the barcode scanner
  ///
  /// In en, this message translates to:
  /// **'Fit the barcode inside the frame'**
  String get isbnFitFrame;

  /// Button on the barcode scanner that opens the typed form
  ///
  /// In en, this message translates to:
  /// **'Type the number instead'**
  String get isbnTypeInstead;

  /// Tooltip of the camera light button
  ///
  /// In en, this message translates to:
  /// **'Flash'**
  String get flashLabel;

  /// Under the example chart in the nutrition settings
  ///
  /// In en, this message translates to:
  /// **'Example, per serving'**
  String get nutritionExample;

  /// Row in the nutrition settings: donut or bars
  ///
  /// In en, this message translates to:
  /// **'Chart'**
  String get nutritionChartRow;

  /// Row in the nutrition settings: chart colors
  ///
  /// In en, this message translates to:
  /// **'Colors'**
  String get nutritionColorsRow;

  /// Row in the nutrition settings: which nutrients are listed
  ///
  /// In en, this message translates to:
  /// **'Nutrients shown'**
  String get nutritionShownRow;

  /// Row that works out nutrition for every recipe without it
  ///
  /// In en, this message translates to:
  /// **'Fill in missing nutrition'**
  String get nutritionFillTitle;

  /// Second line of the row above
  ///
  /// In en, this message translates to:
  /// **'For every recipe'**
  String get nutritionFillSub;

  /// Under the best swap for an ingredient: how many other swaps there are
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 more} other{{count} more}}'**
  String substitutionsMore(int count);

  /// One line under a recipe: what it still needs that is not in the pantry
  ///
  /// In en, this message translates to:
  /// **'Need {items}'**
  String pantryCookNeed(String items);

  /// Items still needed, shortened. {items} is a list, {count} how many more there are
  ///
  /// In en, this message translates to:
  /// **'{items} and {count} more'**
  String pantryCookNeedMore(String items, int count);

  /// Button beside an ingredient a recipe needs: adds it to the pantry
  ///
  /// In en, this message translates to:
  /// **'I have this'**
  String get pantryCookHaveThis;

  /// Tooltip on the line that says what a recipe still needs
  ///
  /// In en, this message translates to:
  /// **'See what it needs'**
  String get pantryCookDetails;

  /// Planner, adding a meal: button that picks a time of day for it, before one is set.
  ///
  /// In en, this message translates to:
  /// **'Set a time'**
  String get plannerSetTime;

  /// Desktop settings: row label in front of the switch between the device setting, light and dark.
  ///
  /// In en, this message translates to:
  /// **'Light or dark'**
  String get settingsLightOrDark;

  /// Recipe editor: Save was pressed without a title; the title field gets the cursor.
  ///
  /// In en, this message translates to:
  /// **'Give the recipe a title first'**
  String get recipeTitleMissing;

  /// Recipe page: the minus button beside the servings.
  ///
  /// In en, this message translates to:
  /// **'Fewer servings'**
  String get servingsFewer;

  /// Recipe page: the plus button beside the servings.
  ///
  /// In en, this message translates to:
  /// **'More servings'**
  String get servingsMore;

  /// Recipe page: how often the recipe was cooked and when last. The date is short, such as May 3.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Cooked once, on {date}} other{Cooked {count} times, last on {date}}}'**
  String cookLogSummary(int count, String date);

  /// Title of the list of times a recipe was cooked.
  ///
  /// In en, this message translates to:
  /// **'Cooking log'**
  String get cookLogTitle;

  /// Cooking log: label of the optional note of an entry.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get cookLogNote;

  /// Cooking log: example inside the empty note field.
  ///
  /// In en, this message translates to:
  /// **'Less salt next time'**
  String get cookLogNoteHint;

  /// Dialog title after finishing cooking mode. The entry is already saved; a note can be added.
  ///
  /// In en, this message translates to:
  /// **'Enjoy your meal'**
  String get cookLogFinished;

  /// Dialog text after finishing cooking mode.
  ///
  /// In en, this message translates to:
  /// **'This is now in your cooking log. Anything to remember for next time?'**
  String get cookLogFinishedBody;

  /// Message after an entry was added to the cooking log.
  ///
  /// In en, this message translates to:
  /// **'Added to your cooking log'**
  String get cookLogAdded;

  /// Question before an entry is deleted from the cooking log.
  ///
  /// In en, this message translates to:
  /// **'Delete this entry from the cooking log?'**
  String get cookLogDeleteConfirm;

  /// Cooking log: button that changes the date of an entry; the placeholder is the date.
  ///
  /// In en, this message translates to:
  /// **'Cooked on {date}'**
  String cookLogDate(String date);

  /// Recipe editor: label above the further photos of a recipe.
  ///
  /// In en, this message translates to:
  /// **'More photos'**
  String get morePhotosTitle;

  /// Recipe editor: how many further photos there are of the most there can be.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String morePhotosCount(int count, int max);

  /// Which photo of the recipe is on screen, also for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Photo {current} of {total}'**
  String photoPosition(int current, int total);

  /// Recipe editor: label of the field for a link to a video of the recipe.
  ///
  /// In en, this message translates to:
  /// **'Video link'**
  String get videoLinkLabel;

  /// Recipe editor: the text in the video link field is no web address.
  ///
  /// In en, this message translates to:
  /// **'This is not a web link'**
  String get videoLinkInvalid;

  /// Recipe page: opens the video link in the browser or its app; the placeholder is the site, such as youtube.com.
  ///
  /// In en, this message translates to:
  /// **'Watch the video on {site}'**
  String videoWatch(String site);

  /// The video link could not be opened.
  ///
  /// In en, this message translates to:
  /// **'The video could not be opened'**
  String get videoOpenFailed;

  /// Bar with running timers on other screens: goes back to cooking mode.
  ///
  /// In en, this message translates to:
  /// **'Back to cooking'**
  String get cookingReturn;

  /// Cooking mode with several recipes open: switches to another one.
  ///
  /// In en, this message translates to:
  /// **'Switch to {recipe}'**
  String cookingSwitchTo(String recipe);

  /// Dialog the first time a cooking timer starts on Android, when the system may delay alarms.
  ///
  /// In en, this message translates to:
  /// **'Let timers ring on time'**
  String get exactAlarmTitle;

  /// Text of that dialog. The next screen is the Android setting "Alarms & reminders".
  ///
  /// In en, this message translates to:
  /// **'When your phone sleeps, Android can hold back a timer by several minutes. Allow alarms and reminders for Recipe Spellbook on the next screen to be told on time.'**
  String get exactAlarmBody;

  /// Button of that dialog that opens the Android setting.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get exactAlarmAllow;

  /// Cooking mode while listening: the words a cook can say, in the language of the app. They must be words the app understands (lib/utils/voice_commands.dart).
  ///
  /// In en, this message translates to:
  /// **'Listening. Say next, back, stop, or timer 5 minutes'**
  String get cookModeVoiceHint;

  /// Community: shown when a signed-out person tries to block someone.
  ///
  /// In en, this message translates to:
  /// **'Sign in to block someone'**
  String get communitySignInToBlock;

  /// Button that blocks a person in the Community.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get communityBlock;

  /// Menu item: block this person. name: who.
  ///
  /// In en, this message translates to:
  /// **'Block {name}'**
  String communityBlockPerson(String name);

  /// Title of the question before blocking a person. name: who.
  ///
  /// In en, this message translates to:
  /// **'Block {name}?'**
  String communityBlockTitle(String name);

  /// Question before blocking a person: what it does.
  ///
  /// In en, this message translates to:
  /// **'Their cookbooks and recipes disappear from your Community, and you stop following each other. Recipes you already saved stay in your library. You can unblock them any time in your account.'**
  String get communityBlockBody;

  /// Message after blocking a person. name: who.
  ///
  /// In en, this message translates to:
  /// **'{name} is blocked'**
  String communityBlocked(String name);

  /// Message after blocking a person when the server could not save it, so it only counts on this device. name: who.
  ///
  /// In en, this message translates to:
  /// **'{name} is hidden on this device. We could not save it to your account yet, so your other devices may still show what they share.'**
  String communityBlockedHereOnly(String name);

  /// Button that unblocks a person in the Community.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get communityUnblock;

  /// Message after unblocking a person. name: who.
  ///
  /// In en, this message translates to:
  /// **'{name} is no longer blocked'**
  String communityUnblocked(String name);

  /// Error when unblocking a person did not go through.
  ///
  /// In en, this message translates to:
  /// **'Could not unblock. Check your connection and try again.'**
  String get communityUnblockFailed;

  /// Title in place of the page of a person you blocked. name: who.
  ///
  /// In en, this message translates to:
  /// **'You blocked {name}'**
  String communityYouBlocked(String name);

  /// Below the title in place of the page of a person you blocked.
  ///
  /// In en, this message translates to:
  /// **'Unblock them to see what they share again.'**
  String get communityYouBlockedBody;

  /// Title of the report sheet for a recipe published on its own.
  ///
  /// In en, this message translates to:
  /// **'Report this recipe'**
  String get communityReportRecipeTitle;

  /// Title after a report was sent.
  ///
  /// In en, this message translates to:
  /// **'Report sent'**
  String get communityReportSentTitle;

  /// After a report was sent: thanks, and the offer to block. name: the author.
  ///
  /// In en, this message translates to:
  /// **'Thank you. We will look at it soon. You can also block {name}, so you no longer see what they share.'**
  String communityReportSentBody(String name);

  /// Label of the optional text field in the report sheet.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get communityReportNote;

  /// Help below the optional text field in the report sheet.
  ///
  /// In en, this message translates to:
  /// **'Tell us what is wrong, so we find it faster.'**
  String get communityReportNoteHint;

  /// Button that sends the report.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get communityReportSend;

  /// Account page and page title: the people you blocked in the Community.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get blockedPeople;

  /// Above the list of blocked people.
  ///
  /// In en, this message translates to:
  /// **'You do not see what these people share in the Community.'**
  String get blockedPeopleIntro;

  /// The page of blocked people when there are none.
  ///
  /// In en, this message translates to:
  /// **'You have not blocked anyone. You can block someone from their page or from the menu of anything they shared in the Community.'**
  String get blockedPeopleEmpty;

  /// Below a blocked person: the block is not saved to the account yet.
  ///
  /// In en, this message translates to:
  /// **'On this device only for now'**
  String get blockedOnThisDevice;

  /// Moderation: button that opens what was published or the person's page.
  ///
  /// In en, this message translates to:
  /// **'Open and review'**
  String get adminOpenAndReview;

  /// Moderation: button that bans an account.
  ///
  /// In en, this message translates to:
  /// **'Ban'**
  String get adminBan;

  /// Moderation: button that records a warning for an account.
  ///
  /// In en, this message translates to:
  /// **'Warn'**
  String get adminWarn;

  /// Moderation: question before banning. name: the account.
  ///
  /// In en, this message translates to:
  /// **'Ban {name}?'**
  String adminBanTitle(String name);

  /// Moderation: what a ban does.
  ///
  /// In en, this message translates to:
  /// **'They are signed out everywhere and cannot sign in again. What they published is hidden from the Community. You can undo this under Handled account reports.'**
  String get adminBanBody;

  /// Moderation: question before recording a warning. name: the account.
  ///
  /// In en, this message translates to:
  /// **'Warn {name}?'**
  String adminWarnTitle(String name);

  /// Moderation: what a warning does.
  ///
  /// In en, this message translates to:
  /// **'The report is closed with a warning on record. Their account and what they published stay as they are.'**
  String get adminWarnBody;

  /// Moderation: message after a ban. name: the account.
  ///
  /// In en, this message translates to:
  /// **'{name} is banned'**
  String adminBanned(String name);

  /// Moderation: message after a warning. name: the account.
  ///
  /// In en, this message translates to:
  /// **'Warning recorded for {name}'**
  String adminWarned(String name);

  /// Moderation: button that lifts a ban.
  ///
  /// In en, this message translates to:
  /// **'Lift ban'**
  String get adminUnban;

  /// Moderation: message after a ban was lifted. name: the account.
  ///
  /// In en, this message translates to:
  /// **'{name} can sign in again'**
  String adminUnbanned(String name);

  /// Moderation: lifting a ban did not go through.
  ///
  /// In en, this message translates to:
  /// **'Could not lift the ban. The server may not support this yet.'**
  String get adminUnbanFailed;

  /// Moderation: heading of the account reports that were closed.
  ///
  /// In en, this message translates to:
  /// **'Handled account reports'**
  String get adminHandledReports;

  /// Moderation: question before removing a publication. title: its title.
  ///
  /// In en, this message translates to:
  /// **'Remove \"{title}\"?'**
  String adminRemoveTitle(String title);

  /// Moderation: what removing a publication does.
  ///
  /// In en, this message translates to:
  /// **'It disappears from the Community for everyone. Copies people already saved stay with them.'**
  String get adminRemoveBody;

  /// Moderation: message after approving. title: the publication.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" is published'**
  String adminApprovedItem(String title);

  /// Moderation: message after removing. title: the publication.
  ///
  /// In en, this message translates to:
  /// **'\"{title}\" was removed'**
  String adminRemovedItem(String title);

  /// Moderation: some of the lists did not load.
  ///
  /// In en, this message translates to:
  /// **'Some of this could not be loaded. Refresh to try again.'**
  String get adminLoadPartFailed;

  /// Moderation: a report without a reason.
  ///
  /// In en, this message translates to:
  /// **'No reason given'**
  String get adminReasonNone;

  /// Moderation: why something was flagged: its words.
  ///
  /// In en, this message translates to:
  /// **'Words that may not be allowed'**
  String get adminReasonBadText;

  /// Moderation: why something was flagged: a person reported it.
  ///
  /// In en, this message translates to:
  /// **'Reported by someone'**
  String get adminReasonUserReport;

  /// Moderation: why something was flagged: the photo check did not run.
  ///
  /// In en, this message translates to:
  /// **'The photos were not checked automatically. Look at them before you decide.'**
  String get adminReasonUnscanned;

  /// After changing something you published, when the change is held until someone looked at it.
  ///
  /// In en, this message translates to:
  /// **'Saved. Your change is under review and shows once it is approved.'**
  String get communityUpdateUnderReview;

  /// Summary after updating all publications: how many are held for review, and their titles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 is under review: {titles}} other{{count} are under review: {titles}}}'**
  String publicationsUpdateAllUnderReview(int count, String titles);

  /// What a live share link is.
  ///
  /// In en, this message translates to:
  /// **'People who join see your changes as you make them. The link works until you turn it off.'**
  String get shareLiveExplained;

  /// What a one-time share link is.
  ///
  /// In en, this message translates to:
  /// **'A copy as it is right now. Anyone with the link can open and save it for 24 hours. Later changes are not in it.'**
  String get shareCopyExplained;

  /// Under the switch to include own notes in a one-time link.
  ///
  /// In en, this message translates to:
  /// **'Off: your own notes stay with you. Your rating is never shared.'**
  String get shareNotesHint;

  /// Button that makes a share link stop working.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get shareTurnOff;

  /// After turning a live link off.
  ///
  /// In en, this message translates to:
  /// **'The link is off. People who already joined stay.'**
  String get shareLiveLinkOff;

  /// After turning a one-time link off.
  ///
  /// In en, this message translates to:
  /// **'The link no longer works'**
  String get shareCopyLinkOff;

  /// Turning a link off did not go through.
  ///
  /// In en, this message translates to:
  /// **'Could not turn the link off. It still works. Check your connection and try again.'**
  String get shareTurnOffFailed;

  /// Button that ends all sharing of a cookbook or list.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get shareStop;

  /// Question before ending all sharing. name: the cookbook or list.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing \"{name}\"?'**
  String shareStopTitle(String name);

  /// What ending all sharing does.
  ///
  /// In en, this message translates to:
  /// **'The invite link stops working and everyone else loses access. Nothing is deleted from your own devices.'**
  String get shareStopBody;

  /// Ending all sharing did not fully go through.
  ///
  /// In en, this message translates to:
  /// **'Could not stop sharing completely. Someone may still have access. Check your connection and try again.'**
  String get shareStopFailed;

  /// Question before taking a person off something shared. name: the person.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String shareRemovePersonTitle(String name);

  /// What taking a person off something shared does.
  ///
  /// In en, this message translates to:
  /// **'They lose access. The invite link stops working too, so they cannot come back with it. Create a new link to invite others.'**
  String get shareRemovePersonBody;

  /// After taking a person off something shared. name: the person.
  ///
  /// In en, this message translates to:
  /// **'{name} no longer has access'**
  String sharePersonRemoved(String name);

  /// Taking a person off something shared did not fully go through.
  ///
  /// In en, this message translates to:
  /// **'Could not remove them completely. Check your connection and try again.'**
  String get shareRemoveFailed;

  /// Changing what a person may do did not go through.
  ///
  /// In en, this message translates to:
  /// **'Could not change the permission. Try again.'**
  String get sharePermissionFailed;

  /// The people and links of something shared did not load.
  ///
  /// In en, this message translates to:
  /// **'Could not load who has access. Check your connection.'**
  String get shareLoadFailed;

  /// Time a one-time link still works.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Works for 1 more hour} other{Works for {count} more hours}}'**
  String shareHoursLeft(int count);

  /// Page with every share link that works now.
  ///
  /// In en, this message translates to:
  /// **'My shared links'**
  String get myShareLinks;

  /// No share links work now.
  ///
  /// In en, this message translates to:
  /// **'No links are out right now. Links you share show here, so you can turn them off.'**
  String get myShareLinksEmpty;

  /// Heading above live share links.
  ///
  /// In en, this message translates to:
  /// **'Live links'**
  String get myShareLinksLive;

  /// Heading above one-time share links.
  ///
  /// In en, this message translates to:
  /// **'One-time links'**
  String get myShareLinksCopies;

  /// The family page could not find out whether there is a family.
  ///
  /// In en, this message translates to:
  /// **'Could not load your family. Check your connection and try again.'**
  String get familyLoadFailed;

  /// Renaming, removing, leaving, deleting or a new code did not go through.
  ///
  /// In en, this message translates to:
  /// **'That did not work and nothing changed. Check your connection and try again.'**
  String get familyActionFailed;

  /// What removing a person from the family ends. name: the person.
  ///
  /// In en, this message translates to:
  /// **'{name} loses the cookbooks and lists the family shares with them, and the family loses theirs. They leave the family pantry too. The family code changes, so they need a new invite to come back.'**
  String familyRemoveEnds(String name);

  /// What leaving the family ends.
  ///
  /// In en, this message translates to:
  /// **'You lose the cookbooks and lists the family shares with you, and they lose yours. You also leave the family pantry. Your own recipes stay with you. To come back you need an invite.'**
  String get familyLeaveEnds;

  /// What deleting the family ends.
  ///
  /// In en, this message translates to:
  /// **'Everyone is removed. The cookbooks and lists you share with each other and the family pantry are no longer shared, and the family code stops working. Everyone keeps their own recipes. This cannot be undone.'**
  String get familyDeleteEnds;

  /// Button that buys Premium when the price is not known here.
  ///
  /// In en, this message translates to:
  /// **'Get Premium'**
  String get premiumGet;

  /// Shown instead of the price when it is not known here.
  ///
  /// In en, this message translates to:
  /// **'You see the price before you pay.'**
  String get priceBeforePay;

  /// Button that asks the store for the price again.
  ///
  /// In en, this message translates to:
  /// **'Load the price again'**
  String get priceLoadAgain;

  /// Purchases are turned off.
  ///
  /// In en, this message translates to:
  /// **'Purchases are turned off on this device or for this store account. Check the store settings.'**
  String get purchaseNotAllowed;

  /// The store does not sell it now.
  ///
  /// In en, this message translates to:
  /// **'The store cannot sell Premium right now. Try again later.'**
  String get purchaseUnavailable;

  /// The purchase was made with another account of this app.
  ///
  /// In en, this message translates to:
  /// **'This purchase belongs to another Recipe Spellbook account. Sign in with that one to use it.'**
  String get purchaseOtherAccount;

  /// Another purchase is under way.
  ///
  /// In en, this message translates to:
  /// **'Another purchase is still going on. Give it a moment.'**
  String get purchaseBusy;

  /// The purchase failed for a reason the store did not explain.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again in a moment.'**
  String get purchaseDidNotGoThrough;

  /// Recipe filters: heading over the ingredients a recipe must have.
  ///
  /// In en, this message translates to:
  /// **'Has these ingredients'**
  String get filterWithIngredients;

  /// Recipe filters: heading over the ingredients a recipe must not have.
  ///
  /// In en, this message translates to:
  /// **'Does not have'**
  String get filterWithoutIngredients;

  /// Recipe filters: hint in the field that adds an ingredient to the filter.
  ///
  /// In en, this message translates to:
  /// **'Add an ingredient'**
  String get filterAddIngredient;

  /// Recipe filters: heading over the longest time a recipe may take.
  ///
  /// In en, this message translates to:
  /// **'Ready within'**
  String get filterMaxTime;

  /// Recipe filters: heading over the lowest star rating.
  ///
  /// In en, this message translates to:
  /// **'Rated at least'**
  String get filterMinRating;

  /// Recipe filters, read aloud for a chip that shows a number of stars.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 star or more} other{{count} stars or more}}'**
  String filterStars(int count);

  /// Recipe filters: switch that leaves only favorites.
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get filterFavoritesOnly;

  /// Recipe filters: switch that leaves out recipes with something the user is allergic to.
  ///
  /// In en, this message translates to:
  /// **'Free of my allergies'**
  String get filterAllergyFree;

  /// Recipe filters: heading over the filters the user kept.
  ///
  /// In en, this message translates to:
  /// **'Saved filters'**
  String get filterSaved;

  /// Recipe filters: button that keeps the filter under a name.
  ///
  /// In en, this message translates to:
  /// **'Save this filter'**
  String get filterSave;

  /// Recipe filters: label of the field for the name of a saved filter.
  ///
  /// In en, this message translates to:
  /// **'Filter name'**
  String get filterName;

  /// Shown after a saved filter was deleted, with Undo.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String filterDeleted(String name);

  /// Meal planner: action that copies the meals of the shown day to another date.
  ///
  /// In en, this message translates to:
  /// **'Copy this day'**
  String get plannerCopyDay;

  /// Meal planner: action that copies the meals of the shown week to another week.
  ///
  /// In en, this message translates to:
  /// **'Copy this week'**
  String get plannerCopyWeek;

  /// Title of the date picker that asks where to copy the meals to.
  ///
  /// In en, this message translates to:
  /// **'Copy to'**
  String get plannerCopyTo;

  /// Title of the date picker that asks which week to copy the meals to; any day of that week will do.
  ///
  /// In en, this message translates to:
  /// **'Pick any day of the week to copy to'**
  String get plannerCopyWeekTo;

  /// Meal planner: shown after several meals were planned at once, with Undo.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 meal added} other{{count} meals added}}'**
  String plannerMealsAdded(int count);

  /// Meal planner: shown when a copy added nothing, because the same meals are on those days already.
  ///
  /// In en, this message translates to:
  /// **'These meals are already planned there'**
  String get plannerMealsAlreadyThere;

  /// Meal planner: action that keeps the shown week under a name.
  ///
  /// In en, this message translates to:
  /// **'Save this week as a menu'**
  String get plannerSaveMenu;

  /// Meal planner: the weeks the user kept under a name.
  ///
  /// In en, this message translates to:
  /// **'My menus'**
  String get plannerMenus;

  /// Meal planner: shown when there are no saved menus.
  ///
  /// In en, this message translates to:
  /// **'No menus yet. Save a week you like and plan it again any time.'**
  String get plannerMenusEmpty;

  /// Meal planner: label of the field for the name of a saved menu.
  ///
  /// In en, this message translates to:
  /// **'Menu name'**
  String get plannerMenuName;

  /// Meal planner: shown after a week was kept as a menu.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" saved to your menus'**
  String plannerMenuSaved(String name);

  /// Meal planner: shown after a saved menu was deleted, with Undo.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" deleted'**
  String plannerMenuDeleted(String name);

  /// Title of the date picker that asks on which date a saved menu starts.
  ///
  /// In en, this message translates to:
  /// **'First day of the menu'**
  String get plannerMenuStart;

  /// A number of planned meals.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No meals} =1{1 meal} other{{count} meals}}'**
  String plannerMealCount(int count);

  /// Meal planner: action that plans a meal again on the same weekday.
  ///
  /// In en, this message translates to:
  /// **'Repeat every week'**
  String get plannerRepeatWeekly;

  /// Meal planner: question over the number of weeks to repeat a meal for.
  ///
  /// In en, this message translates to:
  /// **'For how many more weeks?'**
  String get plannerRepeatHowLong;

  /// A number of weeks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 week} other{{count} weeks}}'**
  String plannerWeeks(int count);

  /// Meal planner: page with the nutrition of the planned meals.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get plannerNutrition;

  /// Meal planner nutrition: says that the numbers are what one person eats.
  ///
  /// In en, this message translates to:
  /// **'For one person'**
  String get plannerNutritionPerPerson;

  /// Meal planner nutrition: how many planned meals are not in the numbers.
  ///
  /// In en, this message translates to:
  /// **'{missing, plural, =1{1 of {total} meals has no nutrition and is not counted} other{{missing} of {total} meals have no nutrition and are not counted}}'**
  String plannerNutritionMissing(int missing, int total);

  /// Meal planner nutrition: shown when no planned meal has nutrition.
  ///
  /// In en, this message translates to:
  /// **'None of the planned recipes have nutrition yet. You can add it on a recipe\'s page.'**
  String get plannerNutritionNone;

  /// Meal planner nutrition: heading over the sum of the shown week.
  ///
  /// In en, this message translates to:
  /// **'Whole week'**
  String get plannerNutritionWeekTotal;

  /// Meal planner: action that makes a calendar file of the planned meals.
  ///
  /// In en, this message translates to:
  /// **'Send to calendar'**
  String get plannerSendToCalendar;

  /// Meal planner: explains the calendar file.
  ///
  /// In en, this message translates to:
  /// **'Makes a calendar file (.ics) that any calendar app can open. Sending it again updates the same events.'**
  String get plannerSendToCalendarHint;

  /// Meal planner: the shown day, as a range to send.
  ///
  /// In en, this message translates to:
  /// **'This day'**
  String get plannerThisDay;

  /// Meal planner: opens a date range picker.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get plannerChooseDates;

  /// Shown after the calendar file was saved on a computer.
  ///
  /// In en, this message translates to:
  /// **'Calendar file saved'**
  String get plannerCalendarSaved;

  /// Meal planner: shown when the chosen dates have no planned meals.
  ///
  /// In en, this message translates to:
  /// **'No meals planned on these dates'**
  String get plannerNoMealsInDates;

  /// Cookbook picker when another app shared a recipe to this one
  ///
  /// In en, this message translates to:
  /// **'Pick the cookbook for what you shared.'**
  String get sharedChooseCookbookMessage;

  /// Recipe sent from the browser that was too long for a link: it is on the clipboard and waits for a tap on Paste recipe
  ///
  /// In en, this message translates to:
  /// **'This recipe is long, so your browser copied it. Tap Paste recipe to bring it in.'**
  String get clipPastePrompt;

  /// Button that pastes the recipe the browser copied
  ///
  /// In en, this message translates to:
  /// **'Paste recipe'**
  String get clipPasteAction;

  /// Button next to Paste recipe: fetches the web page instead of pasting
  ///
  /// In en, this message translates to:
  /// **'Read the page instead'**
  String get clipReadPageInstead;

  /// Shown when the clipboard no longer holds the recipe the browser copied
  ///
  /// In en, this message translates to:
  /// **'The clipboard holds something else now. Save the recipe from your browser again, or read the page instead.'**
  String get clipPasteOther;

  /// Plain line next to the button that translates a recipe
  ///
  /// In en, this message translates to:
  /// **'The text of the recipe is sent to Google to translate it.'**
  String get translateSentToGoogle;

  /// Checkbox in the list of languages to translate a recipe into: also translate the user's own notes, which are left out otherwise
  ///
  /// In en, this message translates to:
  /// **'Include my notes'**
  String get translateIncludeNotes;

  /// On a recipe whose text was replaced by a saved translation, next to Back to original
  ///
  /// In en, this message translates to:
  /// **'This text is a saved translation.'**
  String get savedTranslationNote;

  /// Button: gives a recipe the text it had before a translation was saved over it
  ///
  /// In en, this message translates to:
  /// **'Back to original'**
  String get backToOriginal;

  /// Asked before a saved translation is replaced by the original text
  ///
  /// In en, this message translates to:
  /// **'The recipe gets back the text it had before the translation. Changes made to the text since then are lost.'**
  String get backToOriginalMessage;

  /// Shown once the original text is back
  ///
  /// In en, this message translates to:
  /// **'The original text is back'**
  String get backToOriginalDone;

  /// First-run screen link and title of the page it opens: import from another recipe app
  ///
  /// In en, this message translates to:
  /// **'Bring my recipes from another app'**
  String get bringRecipesTitle;

  /// Above the list of recipe apps
  ///
  /// In en, this message translates to:
  /// **'Where are your recipes now?'**
  String get bringRecipesQuestion;

  /// Row that opens the file picker straight away
  ///
  /// In en, this message translates to:
  /// **'I already have the file'**
  String get bringRecipesHaveFile;

  /// Row that opens Transfer Data
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook on another device'**
  String get bringRecipesOtherDevice;

  /// Button under the steps for one app: opens the file picker
  ///
  /// In en, this message translates to:
  /// **'Choose the file'**
  String get bringRecipesChooseFile;

  /// Guide step on a computer
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get guideCopyLinkTitle;

  /// Guide step on a computer, for social media and web pages
  ///
  /// In en, this message translates to:
  /// **'Open the recipe in your browser and copy the address of the page.'**
  String get guideCopyLinkDesc;

  /// Guide step on a computer
  ///
  /// In en, this message translates to:
  /// **'Paste it here'**
  String get guidePasteLinkTitle;

  /// Guide step on a computer; the last word is the button of that name
  ///
  /// In en, this message translates to:
  /// **'In Recipe Spellbook, click + and then Paste.'**
  String get guidePasteLinkDesc;

  /// Top of the import guides on a computer
  ///
  /// In en, this message translates to:
  /// **'Copy the address of the recipe page, click +, then Paste.'**
  String get guidesFastestBodyDesktop;

  /// Shown on a recipe when none of the allergies of the user were found in it.
  ///
  /// In en, this message translates to:
  /// **'None of your allergens found. Always check the labels.'**
  String get allergyNothingFound;

  /// Shown on a recipe whose ingredients the app cannot read, so it cannot say anything about allergies.
  ///
  /// In en, this message translates to:
  /// **'Allergies could not be checked for this recipe. Read the ingredients and labels yourself.'**
  String get allergyNotChecked;

  /// Added to an allergy warning when some lines of the recipe could not be read.
  ///
  /// In en, this message translates to:
  /// **'Some ingredients could not be checked.'**
  String get allergyPartlyChecked;

  /// Scanned product: allergens of the user it contains.
  ///
  /// In en, this message translates to:
  /// **'Contains {allergens}'**
  String barcodeAllergyContains(String allergens);

  /// Scanned product: allergens of the user it may contain traces of.
  ///
  /// In en, this message translates to:
  /// **'May contain traces of {allergens}'**
  String barcodeAllergyTraces(String allergens);

  /// Scanned product: it lists none of the allergens of the user.
  ///
  /// In en, this message translates to:
  /// **'None of your allergens are listed. Check the label to be sure.'**
  String get barcodeAllergyNone;

  /// Scanned product: there is no allergen information about it.
  ///
  /// In en, this message translates to:
  /// **'No allergen information for this product. Check the label.'**
  String get barcodeAllergyUnknown;

  /// Button: make a shopping item a favorite.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get shoppingFavoriteAdd;

  /// Button: a shopping item is no longer a favorite.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get shoppingFavoriteRemove;

  /// Empty state of the favorite shopping items sheet.
  ///
  /// In en, this message translates to:
  /// **'Star an item on your list, and it will be here to add in one tap.'**
  String get shoppingFavoritesEmpty;

  /// Label of the choice how often a favorite item is put back on the list.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get shoppingRepeat;

  /// The favorite item does not repeat.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get shoppingRepeatNever;

  /// How often a favorite item is put back on the list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Every day} other{Every {count} days}}'**
  String shoppingRepeatEvery(int count);

  /// Message after repeating items that were due were put on the list.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 repeating item added} other{{count} repeating items added}}'**
  String shoppingRepeatAdded(int count);

  /// Field for a note on a shopping item.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get shoppingItemNote;

  /// Shown when the server ended the login, so nothing syncs any more
  ///
  /// In en, this message translates to:
  /// **'Please sign in again to keep syncing.'**
  String get sessionEndedMessage;

  /// Account page: button that ends the login on all other devices
  ///
  /// In en, this message translates to:
  /// **'Sign out everywhere'**
  String get signOutEverywhere;

  /// Confirmation text for signing out everywhere
  ///
  /// In en, this message translates to:
  /// **'This signs out every other phone, tablet and computer that uses your account. This device stays signed in.'**
  String get signOutEverywhereBody;

  /// Shown after signing out everywhere
  ///
  /// In en, this message translates to:
  /// **'All your other devices are signed out.'**
  String get signOutEverywhereDone;

  /// Shown when signing out everywhere did not work
  ///
  /// In en, this message translates to:
  /// **'That did not work. Check your connection and try again.'**
  String get signOutEverywhereFailed;

  /// Title of the question asked when another account signs in on a device with recipes
  ///
  /// In en, this message translates to:
  /// **'Whose recipes are these?'**
  String get accountSwitchTitle;

  /// Under accountSwitchTitle: how many recipes of another account are here
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{There is 1 recipe from another account on this device.} other{There are {count} recipes from another account on this device.}}'**
  String accountSwitchBody(int count);

  /// Choice: the recipes on this device become part of the account signing in
  ///
  /// In en, this message translates to:
  /// **'Add these recipes to this account'**
  String get accountSwitchAdd;

  /// Explains accountSwitchAdd
  ///
  /// In en, this message translates to:
  /// **'They become part of your own recipes and sync with your other devices.'**
  String get accountSwitchAddDetail;

  /// Choice: the account signing in gets a library of its own on this device
  ///
  /// In en, this message translates to:
  /// **'Keep them separate'**
  String get accountSwitchSeparate;

  /// Explains accountSwitchSeparate
  ///
  /// In en, this message translates to:
  /// **'You get a library of your own here. Nothing is deleted: the other recipes come back when their account signs in again.'**
  String get accountSwitchSeparateDetail;

  /// Title of the page that shows what is synced and what is not
  ///
  /// In en, this message translates to:
  /// **'Sync status'**
  String get syncStatusTitle;

  /// Subtitle of the row that opens the Sync status page
  ///
  /// In en, this message translates to:
  /// **'See what is saved in the cloud and what is not'**
  String get syncStatusDetail;

  /// Label in front of the date of the last successful sync
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get syncStatusLast;

  /// Value when this device never synced, or never made a backup
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get syncStatusNever;

  /// Shown when nothing is refused or waiting
  ///
  /// In en, this message translates to:
  /// **'Everything is saved in the cloud.'**
  String get syncStatusAllGood;

  /// Shown on the Sync status page when this account does not sync
  ///
  /// In en, this message translates to:
  /// **'Cloud Sync is off. Your recipes are only on this device.'**
  String get syncStatusOff;

  /// How many photos have not been uploaded yet
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo is not in the cloud yet} other{{count} photos are not in the cloud yet}}'**
  String syncStatusPhotosWaiting(int count);

  /// Heading over the recipes the server refused
  ///
  /// In en, this message translates to:
  /// **'Could not be synced'**
  String get syncRefusedTitle;

  /// Explains the list of refused recipes
  ///
  /// In en, this message translates to:
  /// **'These are only on this device for now. Everything else keeps syncing.'**
  String get syncRefusedIntro;

  /// Why a recipe was refused; field is a word like Notes
  ///
  /// In en, this message translates to:
  /// **'Too long: {field}. Shorten it and it will sync.'**
  String syncRefusedTooLong(String field);

  /// Why a recipe was refused; field is a word like Ingredients
  ///
  /// In en, this message translates to:
  /// **'Something is not right here: {field}. Check it and save the recipe again.'**
  String syncRefusedField(String field);

  /// Why a recipe was refused
  ///
  /// In en, this message translates to:
  /// **'This recipe is too large to sync. Shorten it or split it in two.'**
  String get syncRefusedTooLarge;

  /// Why a recipe was refused, when nothing more is known
  ///
  /// In en, this message translates to:
  /// **'The server did not accept this recipe. Open it, check it and save it again.'**
  String get syncRefusedOther;

  /// Refused things that are not recipes, such as shopping items or planned meals
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 other item, like a shopping item or a planned meal, was not accepted} other{{count} other items, like shopping items or planned meals, were not accepted}}'**
  String syncRefusedRows(int count);

  /// Settings: automatic backups
  ///
  /// In en, this message translates to:
  /// **'Automatic backups'**
  String get autoBackupTitle;

  /// Explains automatic backups
  ///
  /// In en, this message translates to:
  /// **'A full copy of your recipes and photos, saved by itself'**
  String get autoBackupDetail;

  /// Heading over the choice daily or weekly
  ///
  /// In en, this message translates to:
  /// **'How often'**
  String get autoBackupHowOften;

  /// Choice under autoBackupHowOften
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get autoBackupDaily;

  /// Choice under autoBackupHowOften
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get autoBackupWeekly;

  /// Heading over how many backups are kept; older ones are deleted
  ///
  /// In en, this message translates to:
  /// **'Backups to keep'**
  String get autoBackupKeep;

  /// Row: where backups are saved
  ///
  /// In en, this message translates to:
  /// **'Folder'**
  String get autoBackupFolder;

  /// Value of autoBackupFolder: kept inside the app
  ///
  /// In en, this message translates to:
  /// **'Inside the app'**
  String get autoBackupInApp;

  /// Under the folder choice when backups are kept inside the app
  ///
  /// In en, this message translates to:
  /// **'Backups inside the app are lost when you uninstall it. Now and then, share one to keep it somewhere else.'**
  String get autoBackupInAppHint;

  /// Button: pick a folder for backups
  ///
  /// In en, this message translates to:
  /// **'Choose a folder'**
  String get autoBackupChooseFolder;

  /// Button: keep backups inside the app again
  ///
  /// In en, this message translates to:
  /// **'Keep them inside the app'**
  String get autoBackupUseApp;

  /// Label in front of the date of the last backup
  ///
  /// In en, this message translates to:
  /// **'Last backup'**
  String get autoBackupLast;

  /// Button: make a backup now
  ///
  /// In en, this message translates to:
  /// **'Back up now'**
  String get autoBackupNow;

  /// Shown while a backup is made
  ///
  /// In en, this message translates to:
  /// **'Backing up...'**
  String get autoBackupRunning;

  /// Shown after a backup was saved
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get autoBackupDone;

  /// Shown when a backup could not be made
  ///
  /// In en, this message translates to:
  /// **'The backup could not be saved. Your older backups are still there.'**
  String get autoBackupFailed;

  /// Shown when there is no room for a backup
  ///
  /// In en, this message translates to:
  /// **'There is not enough space for a backup. Free some up and try again.'**
  String get autoBackupNoSpace;

  /// Shown when the chosen backup folder cannot be written to
  ///
  /// In en, this message translates to:
  /// **'The app cannot save to this folder. Choose another one.'**
  String get autoBackupNoFolder;

  /// Heading over the list of backups
  ///
  /// In en, this message translates to:
  /// **'Saved backups'**
  String get autoBackupList;

  /// Title of the question before a backup is restored
  ///
  /// In en, this message translates to:
  /// **'Restore this backup?'**
  String get autoBackupRestoreTitle;

  /// Explains what restoring a backup does
  ///
  /// In en, this message translates to:
  /// **'Recipes that are missing here are added. Recipes that are newer here stay as they are. Nothing is deleted.'**
  String get autoBackupRestoreBody;

  /// Settings: copies of the library the app makes before risky changes
  ///
  /// In en, this message translates to:
  /// **'Safety copies'**
  String get safetyCopiesTitle;

  /// Explains safety copies
  ///
  /// In en, this message translates to:
  /// **'Go back to how things were before an update, a restore or a reset'**
  String get safetyCopiesDetail;

  /// Shown when there are no safety copies
  ///
  /// In en, this message translates to:
  /// **'No safety copies yet. The app makes one by itself before an update, a restore or a reset, and keeps the last three.'**
  String get safetyCopiesEmpty;

  /// Why a safety copy was made
  ///
  /// In en, this message translates to:
  /// **'Before an app update'**
  String get safetyCopyUpgrade;

  /// Why a safety copy was made
  ///
  /// In en, this message translates to:
  /// **'Before a restore'**
  String get safetyCopyRestore;

  /// Why a safety copy was made
  ///
  /// In en, this message translates to:
  /// **'Before local data was deleted'**
  String get safetyCopyReset;

  /// Why a safety copy was made
  ///
  /// In en, this message translates to:
  /// **'Before going back to a copy'**
  String get safetyCopyGoBack;

  /// Button: go back to this safety copy
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get safetyCopyUse;

  /// Title of the question before going back to a safety copy
  ///
  /// In en, this message translates to:
  /// **'Go back to this copy?'**
  String get safetyCopyUseTitle;

  /// Explains going back to a safety copy
  ///
  /// In en, this message translates to:
  /// **'Your recipes go back to how they were on {date}. How they are now is kept as a copy too, so you can undo this.'**
  String safetyCopyUseBody(String date);

  /// Shown after going back to a safety copy
  ///
  /// In en, this message translates to:
  /// **'Done. Your recipes are back.'**
  String get safetyCopyUsed;

  /// Shown when a safety copy cannot be used
  ///
  /// In en, this message translates to:
  /// **'This copy could not be used. Nothing was changed.'**
  String get safetyCopyFailed;

  /// Heading over the deleted recipes in the trash, below the deleted cookbooks
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get trashRecipesHeading;

  /// Question before a cookbook in the trash is deleted for good
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\" and all recipes in it for good? This cannot be undone.'**
  String trashCookbookDelete(String name);

  /// Shown while the app syncs before it deletes the data on this device
  ///
  /// In en, this message translates to:
  /// **'Saving everything to the cloud first...'**
  String get resetSaving;

  /// Warning before local data is deleted although the sync did not work
  ///
  /// In en, this message translates to:
  /// **'Not everything could be saved to the cloud. What is only on this device would be lost.'**
  String get resetNotSaved;

  /// After a restore: photos that could not be brought back
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo could not be restored.} other{{count} photos could not be restored.}}'**
  String restorePhotosFailed(int count);

  /// Shown when a restore stopped because the device is full
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this device, so nothing was imported. Free some up and try again.'**
  String get restoreDiskFull;

  /// After a restore that found nothing new in the backup
  ///
  /// In en, this message translates to:
  /// **'Everything in this backup is already here.'**
  String get restoreAlreadyHere;

  /// What to do after an action failed for no known reason. Follows the name of what failed.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get errorTryAgainHint;

  /// Shown when something could not be saved because the device has no space left
  ///
  /// In en, this message translates to:
  /// **'There is not enough space on this device. Free some up and try again.'**
  String get errorDeviceFull;

  /// Shown when a cookbook has too many megabytes of photos to be published
  ///
  /// In en, this message translates to:
  /// **'This cookbook has too many photos to publish. Leave some out and try again.'**
  String get communityPublishTooLarge;

  /// Warning over the import preview: some recipes of the picked file are damaged and are missing from the list
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 recipe in this file could not be read and is not in the list.} other{{count} recipes in this file could not be read and are not in the list.}}'**
  String importRecipesUnreadable(int count);

  /// AI import, over several found recipes with checkboxes
  ///
  /// In en, this message translates to:
  /// **'Untick any you don\'t want to import.'**
  String get aiUntickHint;

  /// AI import, how many of the found recipes stay ticked
  ///
  /// In en, this message translates to:
  /// **'{count} of {total} will be imported.'**
  String aiKeepCount(int count, int total);

  /// AI import button while no recipe is ticked
  ///
  /// In en, this message translates to:
  /// **'Nothing selected'**
  String get aiNothingSelected;

  /// Link that folds the AI prompt text away
  ///
  /// In en, this message translates to:
  /// **'Hide prompt'**
  String get aiHidePrompt;

  /// Link that shows the AI prompt text
  ///
  /// In en, this message translates to:
  /// **'View prompt'**
  String get aiViewPrompt;

  /// Screen reader text of a ticked checkbox in the AI import
  ///
  /// In en, this message translates to:
  /// **'Import {title}'**
  String aiIncludeRecipe(String title);

  /// Screen reader text of an unticked checkbox in the AI import
  ///
  /// In en, this message translates to:
  /// **'Leave out {title}'**
  String aiLeaveOutRecipe(String title);

  /// Under the link to the unit settings; system is US or Metric
  ///
  /// In en, this message translates to:
  /// **'Default: {system}'**
  String unitsDefaultIs(String system);

  /// Under the link to the unit settings when amounts are never converted
  ///
  /// In en, this message translates to:
  /// **'Default: always as written'**
  String get unitsDefaultOriginal;

  /// Link in the unit sheet of a recipe to the settings
  ///
  /// In en, this message translates to:
  /// **'Change the default in settings'**
  String get unitsChangeDefault;

  /// Hint in a number field, with an example number
  ///
  /// In en, this message translates to:
  /// **'e.g. {example}'**
  String exampleValue(String example);

  /// Snackbar after moving recipes to another cookbook
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Moved to \"{name}\"} other{Moved {count} recipes to \"{name}\"}}'**
  String recipesMovedTo(int count, String name);

  /// Snackbar after copying recipes to another cookbook
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Copied to \"{name}\"} other{Copied {count} recipes to \"{name}\"}}'**
  String recipesCopiedTo(int count, String name);

  /// Sort order of the quick access page: planned meals first, then pinned, then recent
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get quickAccessSortPriority;

  /// Button of the shopping list builder while a linked recipe is still to be chosen
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe for every ingredient'**
  String get listGenPickAll;

  /// Warning in the shopping list builder
  ///
  /// In en, this message translates to:
  /// **'Only the first {count} recipes are used. Some linked recipes may be missing.'**
  String listGenTooManyRecipes(int count);

  /// Warning in the shopping list builder: recipes linked in recipes linked in recipes
  ///
  /// In en, this message translates to:
  /// **'These recipes are linked many levels deep. Some of them may be missing.'**
  String get listGenLinksTooDeep;

  /// Title of the list the app makes in the shop (Instacart)
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook shopping list'**
  String get storeListTitle;

  /// Progress while the list is made in the shop; store is a brand name
  ///
  /// In en, this message translates to:
  /// **'Creating the list on {store}...'**
  String storeCreatingList(String store);

  /// Warning in the nutrition sheet: a value looks wrong
  ///
  /// In en, this message translates to:
  /// **'Fiber ({grams} g) seems very high. Most recipes have 5 to 30 g in total.'**
  String nutriWarnFiber(int grams);

  /// Warning in the nutrition sheet: more sugar than carbohydrates cannot be
  ///
  /// In en, this message translates to:
  /// **'Sugar ({sugar} g) is more than all carbs ({carbs} g). Check the ingredient matches.'**
  String nutriWarnSugar(int sugar, int carbs);

  /// Warning in the nutrition sheet: a value looks wrong
  ///
  /// In en, this message translates to:
  /// **'Protein ({grams} g) is unusually high. Check the ingredient matches.'**
  String nutriWarnProtein(int grams);

  /// Warning in the nutrition sheet: calories do not fit protein, carbs and fat
  ///
  /// In en, this message translates to:
  /// **'The calories do not fit the protein, carbs and fat. Expected about {calories} kcal.'**
  String nutriWarnCalories(int calories);

  /// Warning in the nutrition sheet: a value looks wrong
  ///
  /// In en, this message translates to:
  /// **'Fat ({grams} g) seems high. Check the butter and oil amounts.'**
  String nutriWarnFat(int grams);

  /// Pill over an imported recipe; source is a site or app name
  ///
  /// In en, this message translates to:
  /// **'Imported from {source}'**
  String importedFromSource(String source);

  /// Pill over a recipe imported from a website
  ///
  /// In en, this message translates to:
  /// **'Imported from the web'**
  String get importedFromWeb;

  /// The source of a recipe when it is just some website, in place of an app name
  ///
  /// In en, this message translates to:
  /// **'the web'**
  String get platformWeb;

  /// Progress while a backup is made
  ///
  /// In en, this message translates to:
  /// **'Collecting data...'**
  String get backupCollecting;

  /// Progress while a backup is made: photos that are only in the cloud
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Downloading {count} photo...} other{Downloading {count} photos...}}'**
  String backupDownloadingPhotos(int count);

  /// Progress while a backup is made
  ///
  /// In en, this message translates to:
  /// **'Writing data...'**
  String get backupWriting;

  /// Progress while a backup is made
  ///
  /// In en, this message translates to:
  /// **'Compressing...'**
  String get backupCompressing;

  /// Progress while the backup file is written
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Writing the backup with {count} photo...} other{Writing the backup with {count} photos...}}'**
  String backupWritingPhotos(int count);

  /// Title of the save dialog for exported recipes
  ///
  /// In en, this message translates to:
  /// **'Save recipes'**
  String get exportSaveRecipes;

  /// Title of the save dialog for a full backup
  ///
  /// In en, this message translates to:
  /// **'Save full backup'**
  String get exportSaveBackup;

  /// Subject line when exported recipes are shared
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook export'**
  String get exportSubject;

  /// Subject line when a full backup is shared
  ///
  /// In en, this message translates to:
  /// **'Recipe Spellbook full backup'**
  String get backupSubject;

  /// Name for a cookbook in a backup that has none
  ///
  /// In en, this message translates to:
  /// **'Imported cookbook'**
  String get importedCookbookName;

  /// Name of an imported cookbook or list when one with that name is here already
  ///
  /// In en, this message translates to:
  /// **'{name} (imported)'**
  String nameImported(String name);

  /// Title of a duplicated recipe
  ///
  /// In en, this message translates to:
  /// **'{name} (Copy)'**
  String nameCopy(String name);

  /// Shown for a community member who has set no name
  ///
  /// In en, this message translates to:
  /// **'Anonymous chef'**
  String get communityAnonymousChef;

  /// A cookbook or recipe without a title
  ///
  /// In en, this message translates to:
  /// **'Untitled'**
  String get untitled;

  /// Note added to an imported recipe: the time that is neither prep nor cook
  ///
  /// In en, this message translates to:
  /// **'Resting or chilling: {time}'**
  String recipeRestingNote(String time);

  /// Who shared something, when no name is known
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get shareSomeone;

  /// A member of a shared cookbook without a name
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get cookbookMember;

  /// Screen reader text of a screenshot in a guide
  ///
  /// In en, this message translates to:
  /// **'Screenshot: {title}'**
  String guidePictureLabel(String title);
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'es', 'fr', 'it', 'ja', 'ko', 'nl', 'pl', 'pt', 'ru', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de': return AppLocalizationsDe();
    case 'en': return AppLocalizationsEn();
    case 'es': return AppLocalizationsEs();
    case 'fr': return AppLocalizationsFr();
    case 'it': return AppLocalizationsIt();
    case 'ja': return AppLocalizationsJa();
    case 'ko': return AppLocalizationsKo();
    case 'nl': return AppLocalizationsNl();
    case 'pl': return AppLocalizationsPl();
    case 'pt': return AppLocalizationsPt();
    case 'ru': return AppLocalizationsRu();
    case 'zh': return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
